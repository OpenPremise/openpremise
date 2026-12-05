import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.PythonFlaskIdentityRules
import profiles.VocabularySynKind
import profiles.VocabularyPysynKind
import profiles.VocabularyTrunkKind
import profiles.PgDeclaredSu1Word

/-! The Flask model word entry runs the three printed identity rows in order. The route
and obligation rows both stamp `AUTH-1`, and only the obligation row emits `flaska.obligation`.
The vocabulary comes from the group and the three handed tree kind files. The group declares
zero lookups. The entry takes the four holds readings and the disproven reading from the profile's
word file in their declared order. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The entry for kernel/profiles/python/flask/identity: the printed term's rows as run and as own rows, its member
lookups, the group's and the three vocabulary files' kinds, the generated gap kinds, the hand cap, its profile's
answer kind (`pythonFlaskAnswerKind`) and its profile's decided words. -/
def flaskEntry : Entry where
  run := PythonFlaskIdentityRules.rules
  own := PythonFlaskIdentityRules.rules
  members := PythonFlaskIdentityRules.members
  lookups := PythonFlaskIdentityRules.lookups
  decls := (PythonFlaskIdentityRules.makerKinds ++ PythonFlaskIdentityRules.answerKinds) ++
    (Vocabulary.SynKind.kinds ++ Vocabulary.PysynKind.kinds ++ Vocabulary.TrunkKind.kinds)
  gaps := Vocabulary.SynKind.gapKinds ++ Vocabulary.PysynKind.gapKinds ++ Vocabulary.TrunkKind.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pythonFlaskAnswerKind
  decided := pythonFlaskHoldsWords ++ pythonFlaskDisprovenWords

/-- The ids computed from the entry's own rules are the one id `AUTH-1`. -/
theorem flaskEntry_ids : idsOf flaskEntry = ["AUTH-1"] := by decide

/-- The Flask answer kind comes from the profile's claims table. -/
theorem flaskEntry_answer : flaskEntry.answer = "flaska.obligation" := rfl

/-- The profile reads four words as holds and one word as disproven. -/
theorem flaskEntry_decided :
    flaskEntry.decided = ["holds", "holds_on_stated_machinery", "holds_on_stated_machinery_and_factory_calls", "holds_on_stated_factory_calls", "fails"] := rfl

/-- The evaluator's lookup cap, also recorded by `MAX_LOOKUP_IDS` in `kernel/src/eval/lookup.rs`. -/
theorem flaskEntry_lookup_cap : flaskEntry.cap = 64 := rfl

/-- The per-row caps from the Flask identity rule file. -/
theorem flaskEntry_row_caps : flaskEntry.run.map (fun r => r.cap) = [4095, 4096, 4096] := rfl

/-- No kind stands twice in the entry's kinds' declarations. -/
theorem flaskEntry_decls_nodup : (flaskEntry.decls.map (fun (k : KindDecl) => k.kind)).Nodup := by decide

/-- The hand line of gap kinds the standing entries use is the same text as the printed gap kinds of
kernel/vocab/SYN-KINDS.json. -/
theorem flaskEntry_syn_gaps_hand : PgDeclaredSu1.gapKinds = Vocabulary.SynKind.gapKinds := rfl

/-- The printed file kernel/vocab/PYSYN-KINDS.json declares no gap kind. -/
theorem flaskEntry_pysyn_gaps_empty : Vocabulary.PysynKind.gapKinds = [] := rfl

/-- The printed file kernel/vocab/TRUNK-KINDS.json declares no gap kind. -/
theorem flaskEntry_trunk_gaps_empty : Vocabulary.TrunkKind.gapKinds = [] := rfl

/-- The entry's generated gap kinds are the hand line `PgDeclaredSu1.gapKinds` the standing entries use. -/
theorem flaskEntry_gaps : flaskEntry.gaps = PgDeclaredSu1.gapKinds := rfl

/-- The rows of the entry's run that bear the rule id of a row of its `own` are the list `own`, row for row. -/
theorem flaskEntry_own : flaskEntry.run.filter (inOwn flaskEntry) = flaskEntry.own := by
  rfl

/-- Every name a row of the entry's run keys on is taken for a key on its relation's facts. -/
theorem flaskEntry_keys :
    ∀ r ∈ flaskEntry.run, ∀ n ∈ keyNames r, KeyTaken flaskEntry r.relation n := by
  decide

/-- Every name a row of the entry's run tests in its table's rows is written on its relation's facts. -/
theorem flaskEntry_tests :
    ∀ r ∈ flaskEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
      NameWritten flaskEntry r.relation p.field.name := by
  decide

/-- Every name an expected entry of a row of the entry's run stamps is written on its relation's facts. -/
theorem flaskEntry_stamps :
    ∀ r ∈ flaskEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp, NameWritten flaskEntry r.relation p.1 := by
  decide

/-- The entry passes the check, its own rows are its run's rows that bear their rule ids, no row names a copied key
or stamp field `word` or `missing`, and no member lookup is on an answer; every id a row of its own stamps
is stamped by a row of its own that emits its answer kind; and its decided words hold no repeat and not
`neither`; and its lookups hold the six lines of `LookupLines`, the line `reads` from its three parts
(`reads_of_parts`, profiles/ModelWordEntryReads.lean). -/
theorem flaskEntry_lines : EntryLines flaskEntry where
  ok := by decide
  own := flaskEntry_own
  answer_names := by
    show ∀ r ∈ flaskEntry.run,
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
        reads_of_parts (flaskEntry_keys r hr) (flaskEntry_tests r hr) (flaskEntry_stamps r hr) }

/-- This entry's run never fills a copy lookup. -/
theorem flaskEntry_copies : flaskEntry.copies = [] := by decide

end Assure.ModelWord
