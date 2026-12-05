import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.PythonDjangoIdentityRules
import profiles.VocabularySynKind
import profiles.VocabularyPysynKind
import profiles.VocabularyTrunkKind
import profiles.PgDeclaredSu1Word

/-! One entry of the model word's table, in a file of its own: the entry `djangoEntry` for the group
kernel/profiles/python/django/identity (the printed term profiles/PythonDjangoIdentityRules.lean, six rows), its
showing line of the ids its own rules stamp (`djangoEntry_ids`), and its lines (`djangoEntry_lines`, the `EntryLines`
of profiles/ModelWordEntry.lean). Its line that its run is the scheduler model's schedule stands in
profiles/ModelWordEntryDjangoScheduled.lean.

THE RUN IS THE GROUP'S OWN ROWS ALONE: no row of the term reads a kind that another group's rows emit, and every kind
its rows read the term declares itself; it declares no member lookup and no copy lookup. The scheduler's model runs
the term's rows in the rule file's own order (profiles/PythonDjangoIdentityLoad.lean, `scheduled`), so the run and
the entry's own rows are the one list `rules`.

THE LOOKUPS are the term's `lookups`, the empty list, so the entry carries no copy (`djangoEntry_copies`).

THE KINDS' DECLARATIONS are the group's makers' kinds, then its answer kinds, then the kinds of each vocabulary file
the profile's HEAD.json names under `tree_vocabulary`, in its order: kernel/vocab/SYN-KINDS.json, PYSYN-KINDS.json
and TRUNK-KINDS.json, as the tree's printer prints them (profiles/VocabularySynKind.lean, VocabularyPysynKind.lean,
VocabularyTrunkKind.lean). THE GAP KINDS are GENERATED, not written by hand: they are the gap kinds of those three
prints in the same order; the first holds the one gap kind `syn.gap`, the other two hold none
(`djangoEntry_pysyn_gaps_empty`, `djangoEntry_trunk_gaps_empty`), and the list `Vocabulary.SynKind.gapKinds` is the
same text as the hand line `PgDeclaredSu1.gapKinds` the standing entries use (`djangoEntry_syn_gaps_hand`). THE CAP
is `PgDeclaredSu1.lookupCap` (profiles/PgDeclaredSu1Word.lean), the evaluator's one cap for a member lookup, written
there by hand: the entry's figure is a copy of it that no gate holds to the evaluator yet.

THE ANSWER KIND AND THE DECIDED WORDS are its profile's, by name (profiles/ModelWordProfiles.lean): `answer` is
`pythonDjangoAnswerKind`, and `decided` is `pythonDjangoHoldsWords ++ pythonDjangoDisprovenWords`, which is
`["holds", "fails"]`. The table lists this entry under `pythonDjangoWord` (`python/django`), in `entries` of
profiles/ModelWordTable.lean.

WHAT AN ENTRY SAYS: only that the word program's word for these ids, from a run's facts file, is the model's word on
those facts at this entry's run, lookups, kinds, gap kinds and cap.

NOT ESTABLISHED HERE: that an evaluator's run is the model's run (or that an evaluator runs the rows in this order);
that the term is what the evaluator's load decodes from the group's four files; that the cap and the gap kinds are
the ones the evaluator runs with; and anything of what a word MEANS. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The entry for kernel/profiles/python/django/identity: the printed term's rows as run and as own rows, its member
lookups, the group's and the three vocabulary files' kinds, the generated gap kinds, the hand cap, its profile's
answer kind (`pythonDjangoAnswerKind`) and its profile's decided words. -/
def djangoEntry : Entry where
  run := PythonDjangoIdentityRules.rules
  own := PythonDjangoIdentityRules.rules
  members := PythonDjangoIdentityRules.members
  lookups := PythonDjangoIdentityRules.lookups
  decls := (PythonDjangoIdentityRules.makerKinds ++ PythonDjangoIdentityRules.answerKinds) ++
    (Vocabulary.SynKind.kinds ++ Vocabulary.PysynKind.kinds ++ Vocabulary.TrunkKind.kinds)
  gaps := Vocabulary.SynKind.gapKinds ++ Vocabulary.PysynKind.gapKinds ++ Vocabulary.TrunkKind.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pythonDjangoAnswerKind
  decided := pythonDjangoHoldsWords ++ pythonDjangoDisprovenWords

/-- The ids computed from the entry's own rules are the two ids `IDENT-1` and `IDENT-8`. -/
theorem djangoEntry_ids : idsOf djangoEntry = ["IDENT-1", "IDENT-8"] := by decide

/-- No kind stands twice in the entry's kinds' declarations. -/
theorem djangoEntry_decls_nodup : (djangoEntry.decls.map (fun (k : KindDecl) => k.kind)).Nodup := by decide

/-- The hand line of gap kinds the standing entries use is the same text as the printed gap kinds of
kernel/vocab/SYN-KINDS.json. -/
theorem djangoEntry_syn_gaps_hand : PgDeclaredSu1.gapKinds = Vocabulary.SynKind.gapKinds := rfl

/-- The printed file kernel/vocab/PYSYN-KINDS.json declares no gap kind. -/
theorem djangoEntry_pysyn_gaps_empty : Vocabulary.PysynKind.gapKinds = [] := rfl

/-- The printed file kernel/vocab/TRUNK-KINDS.json declares no gap kind. -/
theorem djangoEntry_trunk_gaps_empty : Vocabulary.TrunkKind.gapKinds = [] := rfl

/-- The entry's generated gap kinds are the hand line `PgDeclaredSu1.gapKinds` the standing entries use. -/
theorem djangoEntry_gaps : djangoEntry.gaps = PgDeclaredSu1.gapKinds := rfl

/-- The rows of the entry's run that bear the rule id of a row of its `own` are the list `own`, row for row. -/
theorem djangoEntry_own : djangoEntry.run.filter (inOwn djangoEntry) = djangoEntry.own := by
  rfl

/-- Every name a row of the entry's run keys on is taken for a key on its relation's facts. -/
theorem djangoEntry_keys :
    ∀ r ∈ djangoEntry.run, ∀ n ∈ keyNames r, KeyTaken djangoEntry r.relation n := by
  decide

/-- Every name a row of the entry's run tests in its table's rows is written on its relation's facts. -/
theorem djangoEntry_tests :
    ∀ r ∈ djangoEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
      NameWritten djangoEntry r.relation p.field.name := by
  decide

/-- Every name an expected entry of a row of the entry's run stamps is written on its relation's facts. -/
theorem djangoEntry_stamps :
    ∀ r ∈ djangoEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp, NameWritten djangoEntry r.relation p.1 := by
  decide

/-- The entry passes the check, its own rows are its run's rows that bear their rule ids, no row names a copied key
or stamp field `word` or `missing`, and no member lookup is on an answer; every id a row of its own stamps
is stamped by a row of its own that emits its answer kind; and its decided words hold no repeat and not
`neither`; and its lookups hold the six lines of `LookupLines`, the line `reads` from its three parts
(`reads_of_parts`, profiles/ModelWordEntryReads.lean). -/
theorem djangoEntry_lines : EntryLines djangoEntry where
  ok := by decide
  own := djangoEntry_own
  answer_names := by
    show ∀ r ∈ djangoEntry.run,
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
        reads_of_parts (djangoEntry_keys r hr) (djangoEntry_tests r hr) (djangoEntry_stamps r hr) }

/-- `djangoEntry` CARRIES NO COPY: its lookups hold no copy in the one form the model carries, so the
table's word for its ids is the word over the run with no copy filled (`modelWord_of_entry_no_copies`). -/
theorem djangoEntry_copies : djangoEntry.copies = [] := by decide

end Assure.ModelWord
