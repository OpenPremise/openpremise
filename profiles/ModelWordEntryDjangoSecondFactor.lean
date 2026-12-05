import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.PythonDjangoSecondFactorRules
import profiles.VocabularySynKind
import profiles.VocabularyPysynKind
import profiles.VocabularyTrunkKind
import profiles.PgDeclaredSu1Word

/-! One entry of the model word's table, in a file of its own: the entry `djangoSecondFactorEntry` for the group
kernel/profiles/python/django/second-factor (the printed term profiles/PythonDjangoSecondFactorRules.lean, one row),
its showing line of the id its own rule stamps (`djangoSecondFactorEntry_ids`), and its lines
(`djangoSecondFactorEntry_lines`, the `EntryLines` of profiles/ModelWordEntry.lean). Its line that its run is the
scheduler model's schedule stands in profiles/ModelWordEntryDjangoSecondFactorScheduled.lean.

THE RUN IS THE GROUP'S OWN ROW ALONE: no row of the term reads a kind that another group's rows emit, and every kind
its row reads the term declares itself; it declares no member lookup and no copy lookup. The scheduler's model runs
the term's row in the rule file's own order (profiles/PythonDjangoSecondFactorLoad.lean, `scheduled`), so the run
and the entry's own rows are the one list `rules`.

THE ANSWER KIND AND THE DECIDED WORDS are its profile's, by name (profiles/ModelWordProfiles.lean): `answer` is
`pythonDjangoSecondFactorAnswerKind`, and `decided` is `pythonDjangoHoldsWords ++ pythonDjangoDisprovenWords`, which
is `["holds", "fails"]`. The table lists this entry under `pythonDjangoWord` (`python/django`), in `entries` of
profiles/ModelWordTable.lean.

WHAT AN ENTRY SAYS: only that the word program's word for this id, from a run's facts file, is the model's word on
those facts at this entry's run, lookups, kinds, gap kinds and cap.

NOT ESTABLISHED HERE: that an evaluator's run is the model's run; that the term is what the evaluator's load decodes
from the group's four files; that the cap and the gap kinds are the ones the evaluator runs with; and anything of
what a word MEANS. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The entry for kernel/profiles/python/django/second-factor: the printed term's rows as run and as own rows, its
member lookups, the group's and the three vocabulary files' kinds, the generated gap kinds, the hand cap, its
answer kind (`pythonDjangoSecondFactorAnswerKind`) and its profile's decided words. -/
def djangoSecondFactorEntry : Entry where
  run := PythonDjangoSecondFactorRules.rules
  own := PythonDjangoSecondFactorRules.rules
  members := PythonDjangoSecondFactorRules.members
  lookups := PythonDjangoSecondFactorRules.lookups
  decls := (PythonDjangoSecondFactorRules.makerKinds ++ PythonDjangoSecondFactorRules.answerKinds) ++
    (Vocabulary.SynKind.kinds ++ Vocabulary.PysynKind.kinds ++ Vocabulary.TrunkKind.kinds)
  gaps := Vocabulary.SynKind.gapKinds ++ Vocabulary.PysynKind.gapKinds ++ Vocabulary.TrunkKind.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pythonDjangoSecondFactorAnswerKind
  decided := pythonDjangoHoldsWords ++ pythonDjangoDisprovenWords

/-- The id computed from the entry's own rule is `IDENT-3`. -/
theorem djangoSecondFactorEntry_ids : idsOf djangoSecondFactorEntry = ["IDENT-3"] := by decide

/-- No kind stands twice in the entry's kinds' declarations. -/
theorem djangoSecondFactorEntry_decls_nodup : (djangoSecondFactorEntry.decls.map (fun (k : KindDecl) => k.kind)).Nodup := by decide

/-- The rows of the entry's run that bear the rule id of a row of its `own` are the list `own`, row for row. -/
theorem djangoSecondFactorEntry_own : djangoSecondFactorEntry.run.filter (inOwn djangoSecondFactorEntry) = djangoSecondFactorEntry.own := by
  rfl

/-- Every name a row of the entry's run keys on is taken for a key on its relation's facts. -/
theorem djangoSecondFactorEntry_keys :
    ∀ r ∈ djangoSecondFactorEntry.run, ∀ n ∈ keyNames r, KeyTaken djangoSecondFactorEntry r.relation n := by
  decide

/-- Every name a row of the entry's run tests in its table's rows is written on its relation's facts. -/
theorem djangoSecondFactorEntry_tests :
    ∀ r ∈ djangoSecondFactorEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
      NameWritten djangoSecondFactorEntry r.relation p.field.name := by
  decide

/-- Every name an expected entry of a row of the entry's run stamps is written on its relation's facts. -/
theorem djangoSecondFactorEntry_stamps :
    ∀ r ∈ djangoSecondFactorEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp, NameWritten djangoSecondFactorEntry r.relation p.1 := by
  decide

/-- The entry passes the check and its lookups hold the six lines of `LookupLines`. -/
theorem djangoSecondFactorEntry_lines : EntryLines djangoSecondFactorEntry where
  ok := by decide
  own := djangoSecondFactorEntry_own
  answer_names := by
    show ∀ r ∈ djangoSecondFactorEntry.run,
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
        reads_of_parts (djangoSecondFactorEntry_keys r hr) (djangoSecondFactorEntry_tests r hr) (djangoSecondFactorEntry_stamps r hr) }

/-- `djangoSecondFactorEntry` CARRIES NO COPY: its lookups hold no copy in the one form the model carries. -/
theorem djangoSecondFactorEntry_copies : djangoSecondFactorEntry.copies = [] := by decide

end Assure.ModelWord
