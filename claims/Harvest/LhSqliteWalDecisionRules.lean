import claims.OppackSources.LhSqliteWalDecisionRules
import claims.WalSnap

namespace Assure.Harvest.SqliteWal

open Assure.Vocab Assure.Ops Assure.LhSqliteWalDecisionRules

/-- A single site after a collector has assigned its decision word. -/
def collectedFact (word : String) : Fact :=
  ⟨"site", "l6f9b9.site", .known, none, none, [], "collector",
    [("site", .str "site"), ("reader_view", .str word)]⟩

/-- A singleton site group. -/
def collectedSite (word : String) : EachGroup :=
  let fact := collectedFact word
  ⟨[fact.capture ⟨"site"⟩], [], some fact, [fact]⟩

/-- The generated ranked site table returns the model's decision on a known singleton
site, when its fact carries the corresponding collector word. The theorem concerns the
Lean rule and model. Runtime agreement and correct source extraction require evidence. -/
theorem site_word_agrees (init : WalSnap.Db) (ops : List WalSnap.Op) :
    (eachCase rule0.table rule0.expects
      (collectedSite (if WalSnap.readsLatest init ops then "latest" else "lagged"))).word =
        (if WalSnap.readsLatest init ops then Value.str "holds" else Value.str "fails") := by
  cases h : WalSnap.readsLatest init ops <;> rfl

/-- A supported site whose inputs could not be read never yields a positive decision. -/
theorem unknown_site_word :
    (eachCase rule0.table rule0.expects (collectedSite "unknown")).word =
      Value.str "not_observed" := by
  rfl

/-- The composed rules give one named obligation for a single modeled site, with its
word equal to the model decision. It uses both generated tables in their printed order. -/
theorem obligation_word_agrees (init : WalSnap.Db) (ops : List WalSnap.Op) :
    ((Assure.RuleSet.compose rules [] [collectedFact
      (if WalSnap.readsLatest init ops then "latest" else "lagged")]).filterMap
        (fun f => if f.kind == "l6f9b9a.obligation" then f.getV "word" else none)) =
      [if WalSnap.readsLatest init ops then "holds" else "fails"] := by
  cases h : WalSnap.readsLatest init ops <;> rfl

end Assure.Harvest.SqliteWal
