import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.JavascriptExpressGuardRules
import profiles.VocabularySynKind
import profiles.VocabularyTrunkKind
import profiles.PgDeclaredSu1Word

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The model word reads the exact profile term and the two tree vocabularies of HEAD.json. -/
def expressEntry : Entry where
  run := JavascriptExpressGuardRules.rules
  own := JavascriptExpressGuardRules.rules
  members := JavascriptExpressGuardRules.members
  lookups := JavascriptExpressGuardRules.lookups
  decls := (JavascriptExpressGuardRules.makerKinds ++ JavascriptExpressGuardRules.answerKinds) ++
    (Vocabulary.SynKind.kinds ++ Vocabulary.TrunkKind.kinds)
  gaps := Vocabulary.SynKind.gapKinds ++ Vocabulary.TrunkKind.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := expressAnswerKind
  decided := expressHoldsWords ++ expressDisprovenWords

theorem expressEntry_ids : idsOf expressEntry = ["EXPRESS-AUTH-1"] := by decide

theorem expressEntry_lines : EntryLines expressEntry where
  ok := by decide
  own := by rfl
  answer_names := by
    show ∀ r ∈ expressEntry.run,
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
      have keys : ∀ r ∈ expressEntry.run, ∀ n ∈ keyNames r, KeyTaken expressEntry r.relation n := by decide
      have tests : ∀ r ∈ expressEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
          NameWritten expressEntry r.relation p.field.name := by decide
      have stamps : ∀ r ∈ expressEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp,
          NameWritten expressEntry r.relation p.1 := by decide
      exact fun r hr => reads_of_parts (keys r hr) (tests r hr) (stamps r hr)
  }

theorem expressEntry_copies : expressEntry.copies = [] := by decide

end Assure.ModelWord
