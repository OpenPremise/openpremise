import profiles.FactsWord
import grammar.OpsCoverExtent

/-! Exact coverage checked against a positional replay. The reference gets its gap extents from the
written facts and runs each scheduled rule over the filled facts and the answers accumulated so far. -/

namespace Assure.RuleSet

open Assure.Ops
open Assure.Ops.Cover (CRow CGap Gap)

def EachRule.toCRow (r : EachRule) : CRow :=
  { reads := r.reads, emit := r.row.emit, op := if r.row.operation = .decideEach then 14 else 0,
    rel := r.relation, binds := (r.reads.drop r.row.input_kind.length).erase r.relation,
    key := r.keys.map (fun k => k.field.name) }

/-- The covered flag and answers at each position of a kind-withheld composition. -/
def composeTrace : List EachRule → Progress → List (Bool × List Fact)
  | [], _ => []
  | r :: rs, p =>
    (r.covered p.withheld, if r.covered p.withheld then [] else r.answers p.facts) ::
      composeTrace rs (step p r)

theorem composeTrace_length : ∀ (rules : List EachRule) (progress : Progress),
    (composeTrace rules progress).length = rules.length
  | [], _ => rfl
  | _ :: rs, _ => by
    simp only [composeTrace, List.length_cons, composeTrace_length rs]

/-- Replay the cover at a particular schedule position. The current rule supplies its own
answers, even when two rules have the same cover projection. Earlier answers remain available
both to the cut and to the next rule's relation. -/
def referenceTraceFrom (gaps : List CGap) :
    List EachRule → Cover.CState Fact → List Fact → List (Bool × List Fact)
  | [], _, _ => []
  | r :: rs, state, facts =>
    let row := r.toCRow
    let covered := Cover.coveredAt Cover.factView gaps (fun _ => false) state row
    let answers := if covered then [] else r.answers facts
    let next := state.next Cover.factView gaps (fun _ => false) (fun _ => answers) row
    (covered, answers) :: referenceTraceFrom gaps rs next (facts ++ answers)

/-- Start from the filled view with no produced answers, using original facts for gap extent. -/
def referenceTrace (rules : List EachRule) (gaps : List Gap) (written seen : List Fact) :
    List (Bool × List Fact) :=
  referenceTraceFrom (gaps.map (Gap.toCover written)) rules Cover.CState.init seen

private theorem referenceTraceFrom_length (gaps : List CGap) :
    ∀ rules (state : Cover.CState Fact) (facts : List Fact),
      (referenceTraceFrom gaps rules state facts).length = rules.length
  | [], _, _ => rfl
  | _ :: rs, _, _ => by
    simp only [referenceTraceFrom, List.length_cons, referenceTraceFrom_length gaps rs]

theorem referenceTrace_length (rules : List EachRule) (gaps : List Gap) (written seen : List Fact) :
    (referenceTrace rules gaps written seen).length = rules.length :=
  referenceTraceFrom_length _ rules _ seen

private theorem foldl_step_facts : ∀ rs p, (rs.foldl step p).facts =
    p.facts ++ (composeTrace rs p).flatMap Prod.snd
  | [], _ => by simp [composeTrace]
  | r :: rs, p => by
    rw [List.foldl_cons, foldl_step_facts rs (step p r)]
    cases h : r.covered p.withheld <;> simp [composeTrace, step, h, List.append_assoc]

theorem compose_drop_eq_trace (rules : List EachRule) (withheld : List String) (seen : List Fact) :
    (compose rules withheld seen).drop seen.length =
      (composeTrace rules ⟨seen, withheld⟩).flatMap Prod.snd := by
  unfold compose
  rw [foldl_step_facts]
  exact List.drop_left

private theorem referenceTraceFrom_noGaps : ∀ rules (s : Cover.CState Fact) (seen : List Fact),
    s.covered = [] → s.reached = [] →
    referenceTraceFrom [] rules s seen = composeTrace rules ⟨seen, []⟩
  | [], _, _, _, _ => rfl
  | r :: rs, s, seen, hc, hr => by
    have hcover : Cover.coveredAt Cover.factView [] (fun _ => false) s r.toCRow = false := by
      simp [Cover.coveredAt, Cover.gapCovers, Cover.gapsCover, Cover.readsAny, hc, hr]
    have hkind : r.covered [] = false := by simp [EachRule.covered]
    let next := s.next Cover.factView [] (fun _ => false) (fun _ => r.answers seen) r.toCRow
    have hnextCovered : next.covered = [] := by
      simp [next, Cover.CState.next, hcover, hc]
    have hnextReached : next.reached = [] := by
      simp [next, Cover.CState.next, Cover.readsAny, hcover, hr]
    simpa only [referenceTraceFrom, composeTrace, hcover, hkind, step, Bool.false_eq_true, ite_false]
      using congrArg ((false, r.answers seen) :: ·)
        (referenceTraceFrom_noGaps rs next (seen ++ r.answers seen) hnextCovered hnextReached)

theorem referenceTrace_noGaps (rules : List EachRule) (written seen : List Fact) :
    referenceTrace rules [] written seen = composeTrace rules ⟨seen, []⟩ :=
  referenceTraceFrom_noGaps rules Cover.CState.init seen rfl rfl

/-- A kind can be removed from the candidate withholding when it is named by a gap, read by
a rule, and every matching gap leaves every rule that reads it. The positional check also
tests the resulting downstream cover and answers. -/
def leftKind (rows : List CRow) (gaps : List CGap) (kind : String) : Bool :=
  let matching := gaps.filter (fun g => g.withholds == kind)
  let readers := rows.filter (fun r => r.reads.contains kind)
  !matching.isEmpty && !readers.isEmpty && matching.all (fun g => readers.all (fun r => g.leaves r))

def chosenWithheld (rules : List EachRule) (gaps : List Gap) (old : List String)
    (written seen : List Fact) : List String :=
  let rows := rules.map EachRule.toCRow
  let compact := gaps.map (Gap.toCover written)
  let candidate := old.filter (fun kind => !leftKind rows compact kind)
  if composeTrace rules ⟨seen, candidate⟩ = referenceTrace rules gaps written seen then candidate else old

theorem chosenWithheld_exact_or_old (rules : List EachRule) (gaps : List Gap) (old : List String)
    (written seen : List Fact) :
    chosenWithheld rules gaps old written seen = old ∨
      composeTrace rules ⟨seen, chosenWithheld rules gaps old written seen⟩ =
        referenceTrace rules gaps written seen := by
  unfold chosenWithheld
  dsimp only
  split
  · rename_i h
    exact Or.inr h
  · exact Or.inl rfl

theorem chosenWithheld_empty_old (rules : List EachRule) (gaps : List Gap) (written seen : List Fact) :
    chosenWithheld rules gaps [] written seen = [] := by
  unfold chosenWithheld
  dsimp only
  split <;> rfl

/-- Emit a word where the chosen composition, the positional reference and the legacy
composition all give it. This preserves soundness against both published runs. -/
def agreeWord (chosen reference legacy : String) : String :=
  if chosen = reference ∧ chosen = legacy then chosen else "neither"

theorem agreeWord_eq_of_all (w : String) : agreeWord w w w = w := by simp [agreeWord]

theorem agreeWord_sound {chosen reference legacy w : String}
    (h : agreeWord chosen reference legacy = w) (hw : w ≠ "neither") :
    chosen = w ∧ reference = w ∧ legacy = w := by
  unfold agreeWord at h
  split at h
  · rename_i agreement
    exact ⟨h, agreement.1.symm.trans h, agreement.2.symm.trans h⟩
  · exact (hw h.symm).elim

end Assure.RuleSet
