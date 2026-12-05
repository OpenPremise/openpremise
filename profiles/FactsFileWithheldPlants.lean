import profiles.FactsFileWithheld
import profiles.RuleSetCopy

/-! Positional cover regression cases over synthetic rows and written facts. -/

namespace Assure.RuleSet.CoverPlants

open Assure.Vocab Assure.Ops
open Assure.Ops.Cover (Gap)

private def rule (id relation emit field literal word : String) : EachRule :=
  { row := ⟨id, "cover-plant", 1, .sourceSnapshot, 0, 0, [relation], ["over"], [], .decideEach,
      [], none, some 1, false, .other, .unread, none, .scoped, emit, [], [], [], []⟩
    reads := [relation, relation]
    relation := relation
    order := .source
    keys := [⟨⟨"doc"⟩, .string⟩]
    table := ⟨[⟨1, [⟨.literal, ⟨field⟩, literal, [], none⟩], .selection, some word⟩]⟩
    stamp := ⟨[⟨⟨"obligation"⟩, none, some "COVER-PLANT"⟩]⟩
    expects := []
    cap := 1 }

private def first := rule "cover-first" "plant.source" "plant.part" "signal" "ready" "first"
private def second := rule "cover-second" "plant.source" "plant.part" "signal" "ready" "second"
private def finish := rule "cover-finish" "plant.part" "plant.answer" "word" "second" "fails"

private def source (key : Value) : Fact :=
  ⟨"plant.source:1", "plant.source", .known, none, none, [], "plant", [("doc", key), ("note", .null)]⟩

private def metadata : Fact :=
  ⟨"plant.metadata:1", "plant.metadata", .known, none, none, [], "plant",
    [("selector", .str "only"), ("observation", .str "ready")]⟩

private def signalCopy : WordCopy :=
  ⟨"plant.source", "signal", "plant.metadata", .literal "only", "selector", "observation"⟩

private def written : List Fact := [source (.str "app"), metadata]
private def seen : List Fact := seenByModelC [] [] [signalCopy] 1 written

private def words (trace : List (Bool × List Fact)) : List (Bool × List (Option String)) :=
  trace.map (fun entry => (entry.1, entry.2.map (fun fact => fact.getV "word")))

/-- Equal cover projections carry different operator answers by position. -/
theorem equal_projections_distinct_answers :
    first.toCRow = second.toCRow ∧
      words (referenceTrace [first, second] [] written seen) =
        [(false, [some "first"]), (false, [some "second"])] :=
  ⟨rfl, by decide⟩

/-- The final row reads the actual second answer. Both earlier answers depend on the copy fill,
which does not appear in the original written document. -/
theorem accumulated_answers_after_copy :
    words (referenceTrace [first, second, finish] [] written seen) =
      [(false, [some "first"]), (false, [some "second"]), (false, [some "fails"])] ∧
    wordOfRun "plant.answer" "COVER-PLANT"
      (written ++ (referenceTrace [first, second, finish] [] written seen).flatMap Prod.snd)
      ["holds", "fails"] = "fails" ∧
    wordOfRun "plant.answer" "COVER-PLANT"
      (written ++ (referenceTrace [first, second, finish] [] written written).flatMap Prod.snd)
      ["holds", "fails"] = "neither" := by
  decide

private def sourceGap : Gap := ⟨"plant.source", "fact", some "plant.source:1"⟩

private def cutFinish : EachRule :=
  { finish with keys := [⟨⟨"word"⟩, .string⟩], cap := 2 }

/-- The source gap leaves both direct readers. The filled answers pass the chain cut, while
the answers from the unfilled input have a null key and cover the final row. -/
theorem post_copy_answers_change_chain_cut :
    let schedule := [first, second, cutFinish]
    (referenceTrace schedule [sourceGap] written seen).map Prod.fst = [false, false, false] ∧
    (referenceTrace schedule [sourceGap] written written).map Prod.fst = [false, false, true] ∧
    chosenWithheld schedule [sourceGap] ["plant.source"] written seen = [] ∧
    chosenWithheld schedule [sourceGap] ["plant.source"] written written = ["plant.source"] := by
  decide

private def nullKeyWritten : List Fact := [source .null, metadata]

/-- The named fact is read at fact extent. Its null key covers the direct reader and then its
downstream reader. Both emit no facts. -/
theorem admitted_extent_null_key_covers :
    Cover.kindWide nullKeyWritten sourceGap = false ∧
    Cover.keyNull (source .null) "doc" = true ∧
    referenceTrace [first, finish] [sourceGap] nullKeyWritten
      (seenByModelC [] [] [signalCopy] 1 nullKeyWritten) = [(true, []), (true, [])] := by
  decide

end Assure.RuleSet.CoverPlants
