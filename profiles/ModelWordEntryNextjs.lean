import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.JavascriptNextjsGuardRules
import profiles.VocabularySynKind
import profiles.VocabularyTrunkKind
import profiles.PgDeclaredSu1Word

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The model word reads the exact profile term and the two tree vocabularies of HEAD.json. -/
def nextjsEntry : Entry where
  run := JavascriptNextjsGuardRules.rules
  own := JavascriptNextjsGuardRules.rules
  members := JavascriptNextjsGuardRules.members
  lookups := JavascriptNextjsGuardRules.lookups
  decls := (JavascriptNextjsGuardRules.makerKinds ++ JavascriptNextjsGuardRules.answerKinds) ++
    (Vocabulary.SynKind.kinds ++ Vocabulary.TrunkKind.kinds)
  gaps := Vocabulary.SynKind.gapKinds ++ Vocabulary.TrunkKind.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := nextjsAnswerKind
  decided := nextjsHoldsWords ++ nextjsDisprovenWords

theorem nextjsEntry_ids : idsOf nextjsEntry = ["NEXTJS-AUTH-1"] := by decide

theorem nextjsEntry_lines : EntryLines nextjsEntry where
  ok := by decide
  own := by rfl
  answer_names := by
    show ∀ r ∈ nextjsEntry.run,
      "word" ∉ answerLeadNames r.keys r.stamp r.expects ∧ "missing" ∉ answerLeadNames r.keys r.stamp r.expects
    decide
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups := {
    carried := by decide
    members := by decide
    declared := by decide
    names := by decide
    unasked := by decide
    reads := by
      have keys : ∀ r ∈ nextjsEntry.run, ∀ n ∈ keyNames r, KeyTaken nextjsEntry r.relation n := by decide
      have tests : ∀ r ∈ nextjsEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
          NameWritten nextjsEntry r.relation p.field.name := by decide
      have stamps : ∀ r ∈ nextjsEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp,
          NameWritten nextjsEntry r.relation p.1 := by decide
      exact fun r hr => reads_of_parts (keys r hr) (tests r hr) (stamps r hr)
  }

theorem nextjsEntry_copies : nextjsEntry.copies = [] := by decide

end Assure.ModelWord
