import profiles.ModelWordEntry
import profiles.FactsFileWithheld
import profiles.GapAdmission

/-! Production admission for an entry carrying copies, typed empty relations and counts.
The positional replay reads extent from the original document. A known-empty row contributes
its rule ID to subsequent answers. A missing completeness observation withholds the row
and propagates its emitted kind to later readers in both executions. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet
open Assure.Ops.Cover (CGap)

private abbrev RowTrace := List (Bool × List Fact)

private def filled (e : Entry) (d : List Fact) : List Fact :=
  seenByModelC e.gaps e.members e.copies e.cap d

/-- Record each ordinary typed step's withholding flag and its newly emitted answers. -/
private def kindTrace (e : Entry) (d : List Fact) : List EachRule → ProgressE → RowTrace
  | [], _ => []
  | r :: rs, p =>
    let n := stepE e.gaps e.empties d p r
    (n.withheld.length != p.withheld.length, n.facts.drop p.facts.length) :: kindTrace e d rs n

private theorem step_preserves_prefix (e : Entry) (d : List Fact) (p : ProgressE) (r : EachRule) :
    p.facts ++ (stepE e.gaps e.empties d p r).facts.drop p.facts.length =
      (stepE e.gaps e.empties d p r).facts := by
  by_cases hc : r.covered p.withheld = true
  · simp [stepE, hc]
  · by_cases hl : ((p.facts.filter (fun f => f.kind == r.relation)).isEmpty &&
        listWithheld e.empties r.relation d) = true
    · simp [stepE, hc, hl]
    · simp [stepE, hc, hl]

private theorem fold_kindTrace (e : Entry) (d : List Fact) :
    ∀ (rs : List EachRule) (p : ProgressE),
      (rs.foldl (stepE e.gaps e.empties d) p).facts =
        p.facts ++ (kindTrace e d rs p).flatMap Prod.snd
  | [], p => by simp [kindTrace]
  | r :: rs, p => by
    let n := stepE e.gaps e.empties d p r
    calc
      ((r :: rs).foldl (stepE e.gaps e.empties d) p).facts =
          n.facts ++ (kindTrace e d rs n).flatMap Prod.snd := fold_kindTrace e d rs n
      _ = (p.facts ++ n.facts.drop p.facts.length) ++ (kindTrace e d rs n).flatMap Prod.snd :=
          congrArg (fun fs => fs ++ (kindTrace e d rs n).flatMap Prod.snd)
            (step_preserves_prefix e d p r).symm
      _ = _ := by simp [kindTrace, n, List.append_assoc]

def Entry.composed (e : Entry) (d : List Fact) (withheld : List String) : List (Bool × List Fact) :=
  kindTrace e d e.run ⟨filled e d, withheld, []⟩

private theorem legacy_trace (e : Entry) (d : List Fact) :
    modelRunAtE e.run e.members e.copies e.empties e.gaps e.cap d =
      d ++ (e.composed d (withheldOf e.gaps d)).flatMap Prod.snd := by
  unfold modelRunAtE modelRunE composeE Entry.composed filled
  rw [fold_kindTrace e d e.run]
  simp only [List.drop_left]

/-- Positional gap coverage and typed-list withholding use different evidence.
The same covered flag drives reference-state propagation and controls whether answers run. -/
private def positionalTrace (e : Entry) (d : List Fact) (extents : List CGap) :
    List EachRule → Cover.CState Fact → List Fact → List String → RowTrace
  | [], _, _, _ => []
  | r :: rs, state, facts, empty =>
    let row := r.toCRow
    let relEmpty := (facts.filter (fun f => f.kind == r.relation)).isEmpty
    let missing := relEmpty && listWithheld e.empties r.relation d
    let covered := Cover.coveredAt Cover.factView extents (fun _ => missing) state row
    let nextEmpty :=
      if !covered && relEmpty && wholeEmpty e.gaps e.empties r.relation d
      then empty ++ [r.row.rule_id] else empty
    let answers := if covered then [] else r.answersE nextEmpty facts
    let next := state.next Cover.factView extents (fun _ => missing) (fun _ => answers) row
    (covered, answers) :: positionalTrace e d extents rs next (facts ++ answers) nextEmpty

/-- An empty extent inventory starts the ordinary typed execution with no external
withheld kinds. For an observed extent, the cover advances once per scheduled position. -/
def Entry.reference (e : Entry) (d : List Fact) : List (Bool × List Fact) :=
  match GapAdmission.compactGaps e.files d with
  | [] => e.composed d []
  | g :: gs =>
    positionalTrace e d ((g :: gs).map (Cover.Gap.toCover d)) e.run Cover.CState.init (filled e d) []

def Entry.chosen (e : Entry) (d : List Fact) : List String :=
  let old := withheldOf e.gaps d
  let extents := GapAdmission.gaps e.files d
  let rows := e.run.map EachRule.toCRow
  let candidate := old.filter (fun kind => !leftKind rows extents kind)
  if e.composed d candidate = e.reference d then candidate else old

theorem Entry.chosen_exact_or_old (e : Entry) (d : List Fact) :
    e.chosen d = withheldOf e.gaps d ∨ e.composed d (e.chosen d) = e.reference d := by
  unfold Entry.chosen
  dsimp only
  split
  · rename_i h
    exact Or.inr h
  · exact Or.inl rfl

private def docWord (e : Entry) (req : String) (d : List Fact) : String :=
  let legacy := wordOfRun e.answer req (modelRunAtE e.run e.members e.copies e.empties e.gaps e.cap d) e.decided
  if GapAdmission.compactGaps e.files d = [] ∧ withheldOf e.gaps d = [] then legacy
  else
    let word := fun t : RowTrace => wordOfRun e.answer req (d ++ t.flatMap Prod.snd) e.decided
    agreeWord (word (e.composed d (e.chosen d))) (word (e.reference d)) legacy

private theorem docWord_decided {e : Entry} {req w : String} {d : List Fact}
    (h : docWord e req d = w) (hw : w ≠ "neither") :
    wordOfRun e.answer req (modelRunAtE e.run e.members e.copies e.empties e.gaps e.cap d) e.decided = w ∧
    wordOfRun e.answer req (d ++ (e.reference d).flatMap Prod.snd) e.decided = w := by
  by_cases hn : GapAdmission.compactGaps e.files d = [] ∧ withheldOf e.gaps d = []
  · have hold : wordOfRun e.answer req
        (modelRunAtE e.run e.members e.copies e.empties e.gaps e.cap d) e.decided = w := by
      simpa only [docWord, ite_eq_left hn] using h
    refine ⟨hold, ?_⟩
    rw [legacy_trace e d, hn.2] at hold
    simpa only [Entry.reference, hn.1] using hold
  · have agreement : agreeWord
        (wordOfRun e.answer req (d ++ (e.composed d (e.chosen d)).flatMap Prod.snd) e.decided)
        (wordOfRun e.answer req (d ++ (e.reference d).flatMap Prod.snd) e.decided)
        (wordOfRun e.answer req (modelRunAtE e.run e.members e.copies e.empties e.gaps e.cap d) e.decided) = w := by
      simpa only [docWord, ite_eq_right hn] using h
    obtain ⟨_, href, hold⟩ := agreeWord_sound agreement hw
    exact ⟨hold, href⟩

/-- A byte-level answer first admits the entire unprojected document, including gap links,
then applies the copy and count conditions of factsWordK. -/
def Entry.admittedWord (e : Entry) (req : String) (bytes : ByteArray) : Option String := do
  let d ← writtenOfFacts? e.run e.members e.decls bytes
  if e.files.isEmpty || !GapAdmission.validOperands e.files d || !GapAdmission.accept e.files d then none
  else if CopiesOnce e.decls e.copies d ∧ CountsOk e.decls e.gaps e.counts d then
    some (docWord e req d)
  else none

/-- An admitted complete document keeps the main reader's word, including its
typed empty-list decisions and its refusal of an invalid copy or count. -/
theorem Entry.admittedWord_noGaps {e : Entry} {req : String} {bytes : ByteArray} {d : List Fact}
    (hx : writtenOfFacts? e.run e.members e.decls bytes = some d)
    (hf : e.files.isEmpty = false) (hv : GapAdmission.validOperands e.files d = true)
    (ha : GapAdmission.accept e.files d = true) (hg : GapAdmission.compactGaps e.files d = [])
    (ho : withheldOf e.gaps d = []) :
    e.admittedWord req bytes =
      factsWordK e.run e.members e.copies e.empties e.counts e.decls e.gaps e.cap e.answer req bytes e.decided := by
  by_cases hc : CopiesOnce e.decls e.copies d ∧ CountsOk e.decls e.gaps e.counts d
  · simp [Entry.admittedWord, factsWordK, hx, hf, hv, ha, hc, docWord, hg, ho]
  · simp [Entry.admittedWord, factsWordK, hx, hf, hv, ha, hc]

theorem Entry.admittedWord_refused {e : Entry} {req : String} {d : List Fact}
    (hr : WrittenReadable d) (ha : GapAdmission.accept e.files d = false) :
    e.admittedWord req (factsFileBytes d) = none := by
  cases hx : writtenOfFacts? e.run e.members e.decls (factsFileBytes d) with
  | none => simp [Entry.admittedWord, hx]
  | some own =>
    obtain ⟨hb, hr', _⟩ := writtenOfFacts?_sound hx
    have hs := factsFile_names_one hr hr' hb
    subst own
    simp [Entry.admittedWord, hx, ha]

theorem Entry.admittedWord_decided {e : Entry} {req w : String} {bytes : ByteArray}
    (h : e.admittedWord req bytes = some w) (hw : w ≠ "neither") :
    factsWordK e.run e.members e.copies e.empties e.counts e.decls e.gaps e.cap e.answer req bytes e.decided = some w ∧
      ∀ d, WrittenReadable d → bytes = factsFileBytes d →
        w = wordOfRun e.answer req (d ++ (e.reference d).flatMap Prod.snd) e.decided := by
  cases hx : writtenOfFacts? e.run e.members e.decls bytes with
  | none => simp [Entry.admittedWord, hx] at h
  | some own =>
    unfold Entry.admittedWord at h
    rw [hx] at h
    change (if e.files.isEmpty || !GapAdmission.validOperands e.files own ||
      !GapAdmission.accept e.files own then none
      else if CopiesOnce e.decls e.copies own ∧ CountsOk e.decls e.gaps e.counts own then
        some (docWord e req own)
      else none) = some w at h
    split at h
    · cases h
    · split at h
      · rename_i hc
        obtain ⟨hold, href⟩ := docWord_decided (Option.some.inj h) hw
        refine ⟨by simp [factsWordK, hx, hc, hold], ?_⟩
        intro d hr hb
        obtain ⟨hb', hr', _⟩ := writtenOfFacts?_sound hx
        have hs := factsFile_names_one hr hr' (hb.symm.trans hb')
        subst own
        exact href.symm
      · cases h

end Assure.ModelWord
