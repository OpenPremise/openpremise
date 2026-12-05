import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.PythonFastapiIdentityRules
import profiles.VocabularySynKind
import profiles.VocabularyPysynKind
import profiles.VocabularyTrunkKind
import profiles.PgDeclaredSu1Word

/-! One entry of the model word's table, in a file of its own: the entry `fastapiEntry` for the group
kernel/profiles/python/fastapi/identity (the printed term profiles/PythonFastapiIdentityRules.lean, three rows), its
showing line of the ids its own rules stamp (`fastapiEntry_ids`), and its lines (`fastapiEntry_lines`, the `EntryLines`
of profiles/ModelWordEntry.lean). Its line that its run is the scheduler model's schedule stands in
profiles/ModelWordEntryFastapiScheduled.lean.

THE RUN IS THE GROUP'S OWN ROWS ALONE: no row of the term reads a kind that another group's rows emit; the kinds it
reads that the term does not declare are kinds of the tree's own vocabulary (`syn.call`, `syn.definition` and
`syn.scope`, looked in by member lookups), which no group's row emits. The scheduler's model runs the term's rows
in the rule file's own order (profiles/PythonFastapiIdentityLoad.lean, `scheduled`), so the run and the entry's own
rows are the one list `rules`.

THE LOOKUPS are the term's `lookups`, every lookup its two kinds files declare: six member lookups and no copy, so
the entry carries no copy (`fastapiEntry_copies`).

THE KINDS' DECLARATIONS are the group's makers' kinds, then its answer kinds, then the kinds of each vocabulary file
the profile's HEAD.json names under `tree_vocabulary`, in its order: kernel/vocab/SYN-KINDS.json, PYSYN-KINDS.json
and TRUNK-KINDS.json, as the tree's printer prints them (profiles/VocabularySynKind.lean, VocabularyPysynKind.lean,
VocabularyTrunkKind.lean). THE GAP KINDS are GENERATED, not written by hand: they are the gap kinds of those three
prints in the same order; the first holds the one gap kind `syn.gap`, the other two hold none
(`fastapiEntry_pysyn_gaps_empty`, `fastapiEntry_trunk_gaps_empty`), and the list `Vocabulary.SynKind.gapKinds` is the
same text as the hand line `PgDeclaredSu1.gapKinds` the standing entries use (`fastapiEntry_syn_gaps_hand`). THE CAP
is `PgDeclaredSu1.lookupCap` (profiles/PgDeclaredSu1Word.lean), the evaluator's one cap for a member lookup, written
there by hand: the entry's figure is a copy of it that no gate holds to the evaluator yet.

THE ANSWER KIND AND THE DECIDED WORDS are its profile's, by name (profiles/ModelWordProfiles.lean): `answer` is
`pythonFastapiAnswerKind`, and `decided` is `pythonFastapiHoldsWords ++ pythonFastapiDisprovenWords`, which is
`["holds", "fails"]`. The table lists this entry under `pythonFastapiWord` (`python/fastapi`), in `entries` of
profiles/ModelWordTable.lean.

WHAT AN ENTRY SAYS: only that the word program's word for these ids, from a run's facts file, is the model's word on
those facts at this entry's run, lookups, kinds, gap kinds and cap.

NOT ESTABLISHED HERE: that an evaluator's run is the model's run (or that an evaluator runs the rows in this order);
that the term is what the evaluator's load decodes from the group's four files; that the cap and the gap kinds are
the ones the evaluator runs with; and anything of what a word MEANS. Where a gap withholds one fact of a kind, this
model's run sets the whole kind aside and writes no answer for any row that reads it, while the kernel's evaluator
still runs such a row past the one fact and may answer. For such a run the program's word is neither, and the kernel's
answer is not checked by this table. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The entry for kernel/profiles/python/fastapi/identity: the printed term's rows as run and as own rows, its member
lookups, the group's and the three vocabulary files' kinds, the generated gap kinds, the hand cap, its profile's
answer kind (`pythonFastapiAnswerKind`) and its profile's decided words. -/
def fastapiEntry : Entry where
  run := PythonFastapiIdentityRules.rules
  own := PythonFastapiIdentityRules.rules
  members := PythonFastapiIdentityRules.members
  lookups := PythonFastapiIdentityRules.lookups
  decls := (PythonFastapiIdentityRules.makerKinds ++ PythonFastapiIdentityRules.answerKinds) ++
    (Vocabulary.SynKind.kinds ++ Vocabulary.PysynKind.kinds ++ Vocabulary.TrunkKind.kinds)
  gaps := Vocabulary.SynKind.gapKinds ++ Vocabulary.PysynKind.gapKinds ++ Vocabulary.TrunkKind.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pythonFastapiAnswerKind
  decided := pythonFastapiHoldsWords ++ pythonFastapiDisprovenWords

/-- The ids computed from the entry's own rules are the one id `IDENT-1`. -/
theorem fastapiEntry_ids : idsOf fastapiEntry = ["IDENT-1"] := by decide

/-- No kind stands twice in the entry's kinds' declarations. -/
theorem fastapiEntry_decls_nodup : (fastapiEntry.decls.map (fun (k : KindDecl) => k.kind)).Nodup := by decide

/-- The hand line of gap kinds the standing entries use is the same text as the printed gap kinds of
kernel/vocab/SYN-KINDS.json. -/
theorem fastapiEntry_syn_gaps_hand : PgDeclaredSu1.gapKinds = Vocabulary.SynKind.gapKinds := rfl

/-- The printed file kernel/vocab/PYSYN-KINDS.json declares no gap kind. -/
theorem fastapiEntry_pysyn_gaps_empty : Vocabulary.PysynKind.gapKinds = [] := rfl

/-- The printed file kernel/vocab/TRUNK-KINDS.json declares no gap kind. -/
theorem fastapiEntry_trunk_gaps_empty : Vocabulary.TrunkKind.gapKinds = [] := rfl

/-- The entry's generated gap kinds are the hand line `PgDeclaredSu1.gapKinds` the standing entries use. -/
theorem fastapiEntry_gaps : fastapiEntry.gaps = PgDeclaredSu1.gapKinds := rfl

/-- The rows of the entry's run that bear the rule id of a row of its `own` are the list `own`, row for row. -/
theorem fastapiEntry_own : fastapiEntry.run.filter (inOwn fastapiEntry) = fastapiEntry.own := by
  rfl

/-- Every name a row of the entry's run keys on is taken for a key on its relation's facts. -/
theorem fastapiEntry_keys :
    ∀ r ∈ fastapiEntry.run, ∀ n ∈ keyNames r, KeyTaken fastapiEntry r.relation n := by
  decide

/-- Every name a row of the entry's run tests in its table's rows is written on its relation's facts. -/
theorem fastapiEntry_tests :
    ∀ r ∈ fastapiEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
      NameWritten fastapiEntry r.relation p.field.name := by
  decide

/-- Every name an expected entry of a row of the entry's run stamps is written on its relation's facts. -/
theorem fastapiEntry_stamps :
    ∀ r ∈ fastapiEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp, NameWritten fastapiEntry r.relation p.1 := by
  decide

/-- The entry passes the check, its own rows are its run's rows that bear their rule ids, no row names a copied key
or stamp field `word` or `missing`, and no member lookup is on an answer; every id a row of its own stamps
is stamped by a row of its own that emits its answer kind; and its decided words hold no repeat and not
`neither`; and its lookups hold the six lines of `LookupLines`, the line `reads` from its three parts
(`reads_of_parts`, profiles/ModelWordEntryReads.lean). -/
theorem fastapiEntry_lines : EntryLines fastapiEntry where
  ok := by decide
  own := fastapiEntry_own
  answer_names := by
    show ∀ r ∈ fastapiEntry.run,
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
        reads_of_parts (fastapiEntry_keys r hr) (fastapiEntry_tests r hr) (fastapiEntry_stamps r hr) }

/-- `fastapiEntry` CARRIES NO COPY: its lookups hold no copy in the one form the model carries, so the
table's word for its ids is the word over the run with no copy filled (`modelWord_of_entry_no_copies`). -/
theorem fastapiEntry_copies : fastapiEntry.copies = [] := by decide

end Assure.ModelWord
