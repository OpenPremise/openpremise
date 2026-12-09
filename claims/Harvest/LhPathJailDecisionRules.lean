import claims.OppackSources.LhPathJailDecisionRules
import claims.PathJail

namespace Assure.Harvest.PathJail

open Assure.Vocab Assure.Ops Assure.LhPathJailDecisionRules

/-- A single site after a collector has assigned its decision word. -/
def collectedFact (word : String) : Fact :=
  ⟨"site", "l1912b.site", .known, none, none, [], "collector",
    [("site", .str "site"), ("jail", .str word)]⟩

/-- A singleton site group. -/
def collectedSite (word : String) : EachGroup :=
  let fact := collectedFact word
  ⟨[fact.capture ⟨"site"⟩], [], some fact, [fact]⟩

/-- The generated ranked site table returns the model's decision on a known singleton
site, when its fact carries the corresponding collector word. The theorem concerns the
Lean rule and model. Runtime agreement and correct source extraction require evidence. -/
theorem site_word_agrees (root path : String) :
    (eachCase rule0.table rule0.expects
      (collectedSite (if PathJail.isJailed root path then "inside" else "outside"))).word =
        (if PathJail.isJailed root path then Value.str "holds" else Value.str "fails") := by
  cases h : PathJail.isJailed root path <;> rfl

/-- A supported site whose inputs could not be read never yields a positive decision. -/
theorem unknown_site_word :
    (eachCase rule0.table rule0.expects (collectedSite "unknown")).word =
      Value.str "not_observed" := by
  rfl

/-- The composed rules give one named obligation for a single modeled site, with its
word equal to the model decision. It uses both generated tables in their printed order. -/
theorem obligation_word_agrees (root path : String) :
    ((Assure.RuleSet.compose rules [] [collectedFact
      (if PathJail.isJailed root path then "inside" else "outside")]).filterMap
        (fun f => if f.kind == "l1912ba.obligation" then f.getV "word" else none)) =
      [if PathJail.isJailed root path then "holds" else "fails"] := by
  cases h : PathJail.isJailed root path <;> rfl

end Assure.Harvest.PathJail
