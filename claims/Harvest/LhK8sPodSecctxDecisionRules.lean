import claims.OppackSources.LhK8sPodSecctxDecisionRules
import claims.LhK8sPodSecctxModel

namespace Assure.Harvest.K8sPodSecctx

open Assure.Vocab Assure.Ops Assure.LhK8sPodSecctxDecisionRules LhK8sPodSecctxModel.Check

/-- One digest-bound unit after the collector has produced its policy word. -/
def collectedFact (word : String) : Fact :=
  ⟨"site", "lfa88b.site", .known, none, none, [], "collector",
    [("site", .str "site"), ("decision", .str word)]⟩

def collectedSite (word : String) : EachGroup :=
  let fact := collectedFact word
  ⟨[fact.capture ⟨"site"⟩], [], some fact, [fact]⟩

/-- Conditional on extraction of the model decision, the ranked table agrees. -/
theorem site_word_agrees (input : Input) :
    (eachCase rule0.table rule0.expects
      (collectedSite (if compliant input then "satisfies" else "violates"))).word =
        (if compliant input then Value.str "holds" else Value.str "fails") := by
  cases h : compliant input <;> rfl

theorem unknown_site_word :
    (eachCase rule0.table rule0.expects (collectedSite "unknown")).word =
      Value.str "not_observed" := by
  rfl

def answers (word : String) :=
  (Assure.RuleSet.compose rules [] [collectedFact word]).filterMap
    (fun f => if f.kind == "lfa88ba.obligation" then f.getV "word" else none)

/-- Composition of both generated rules for a known singleton. This statement
    does not certify source extraction, runtime semantics or the Rust evaluator. -/
theorem obligation_word_agrees (input : Input) :
    answers (if compliant input then "satisfies" else "violates") =
      [if compliant input then "holds" else "fails"] := by
  cases h : compliant input <;> rfl

theorem unknown_obligation_word : answers "unknown" = ["not_observed"] := by
  rfl

end Assure.Harvest.K8sPodSecctx
