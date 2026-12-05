import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.PythonDjangoTokenRulesRules
import profiles.VocabularySynKind
import profiles.VocabularyPysynKind
import profiles.VocabularyTrunkKind
import profiles.PgDeclaredSu1Word

/-! One entry of the model word's table, in a file of its own: the entry `djangoTokensEntry` for the group
kernel/profiles/python/django/token-rules (the printed term profiles/PythonDjangoTokenRulesRules.lean, two rows),
its showing line of the ids its own rules stamp (`djangoTokensEntry_ids`), and its lines (`djangoTokensEntry_lines`,
the `EntryLines` of profiles/ModelWordEntry.lean). Its line that its run is the scheduler model's schedule stands in
profiles/ModelWordEntryDjangoTokensScheduled.lean.

THE RUN IS THE GROUP'S OWN ROWS ALONE: no row of the term reads a kind that another group's rows emit, and every kind
its rows read the term declares itself; it declares no member lookup and no copy lookup. The scheduler's model runs
the term's rows in the rule file's own order (profiles/PythonDjangoTokenRulesLoad.lean, `scheduled`), so the run and
the entry's own rows are the one list `rules`.

THE ANSWER KIND AND THE DECIDED WORDS are its profile's, by name (profiles/ModelWordProfiles.lean): `answer` is
`pythonDjangoTokenAnswerKind`, and `decided` is `pythonDjangoHoldsWords ++ pythonDjangoDisprovenWords`, which is
`["holds", "fails"]`. The table lists this entry under `pythonDjangoWord` (`python/django`), in `entries` of
profiles/ModelWordTable.lean.

WHAT AN ENTRY SAYS: only that the word program's word for these ids, from a run's facts file, is the model's word on
those facts at this entry's run, lookups, kinds, gap kinds and cap.

NOT ESTABLISHED HERE: that an evaluator's run is the model's run; that the term is what the evaluator's load decodes
from the group's four files; that the cap and the gap kinds are the ones the evaluator runs with; and anything of
what a word MEANS. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The entry for kernel/profiles/python/django/token-rules: the printed term's rows as run and as own rows, its
member lookups, the group's and the three vocabulary files' kinds, the generated gap kinds, the hand cap, its
answer kind (`pythonDjangoTokenAnswerKind`) and its profile's decided words. -/
def djangoTokensEntry : Entry where
  run := PythonDjangoTokenRulesRules.rules
  own := PythonDjangoTokenRulesRules.rules
  members := PythonDjangoTokenRulesRules.members
  lookups := PythonDjangoTokenRulesRules.lookups
  decls := (PythonDjangoTokenRulesRules.makerKinds ++ PythonDjangoTokenRulesRules.answerKinds) ++
    (Vocabulary.SynKind.kinds ++ Vocabulary.PysynKind.kinds ++ Vocabulary.TrunkKind.kinds)
  gaps := Vocabulary.SynKind.gapKinds ++ Vocabulary.PysynKind.gapKinds ++ Vocabulary.TrunkKind.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pythonDjangoTokenAnswerKind
  decided := pythonDjangoHoldsWords ++ pythonDjangoDisprovenWords

/-- The ids computed from the entry's own rules are `IDENT-7` and `IDENT-9`. -/
theorem djangoTokensEntry_ids : idsOf djangoTokensEntry = ["IDENT-7", "IDENT-9"] := by decide

/-- No kind stands twice in the entry's kinds' declarations. -/
theorem djangoTokensEntry_decls_nodup : (djangoTokensEntry.decls.map (fun (k : KindDecl) => k.kind)).Nodup := by decide

/-- The rows of the entry's run that bear the rule id of a row of its `own` are the list `own`, row for row. -/
theorem djangoTokensEntry_own : djangoTokensEntry.run.filter (inOwn djangoTokensEntry) = djangoTokensEntry.own := by
  rfl

/-- Every name a row of the entry's run keys on is taken for a key on its relation's facts. -/
theorem djangoTokensEntry_keys :
    ∀ r ∈ djangoTokensEntry.run, ∀ n ∈ keyNames r, KeyTaken djangoTokensEntry r.relation n := by
  decide

/-- Every name a row of the entry's run tests in its table's rows is written on its relation's facts. -/
theorem djangoTokensEntry_tests :
    ∀ r ∈ djangoTokensEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
      NameWritten djangoTokensEntry r.relation p.field.name := by
  decide

/-- Every name an expected entry of a row of the entry's run stamps is written on its relation's facts. -/
theorem djangoTokensEntry_stamps :
    ∀ r ∈ djangoTokensEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp, NameWritten djangoTokensEntry r.relation p.1 := by
  decide

/-- The entry passes the check and its lookups hold the six lines of `LookupLines`. -/
theorem djangoTokensEntry_lines : EntryLines djangoTokensEntry where
  ok := by decide
  own := djangoTokensEntry_own
  answer_names := by
    show ∀ r ∈ djangoTokensEntry.run,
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
      reads := fun r hr =>
        reads_of_parts (djangoTokensEntry_keys r hr) (djangoTokensEntry_tests r hr) (djangoTokensEntry_stamps r hr) }

/-- `djangoTokensEntry` CARRIES NO COPY: its lookups hold no copy in the one form the model carries. -/
theorem djangoTokensEntry_copies : djangoTokensEntry.copies = [] := by decide

end Assure.ModelWord
