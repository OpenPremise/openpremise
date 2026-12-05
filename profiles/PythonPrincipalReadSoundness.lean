import Init.Data.String.Lemmas.Iterate
import Init.Data.String.Lemmas.Pattern.TakeDrop.Char
import profiles.PythonFlaskPrincipalReadRules
import profiles.PythonDjangoPrincipalReadRules

/-! Soundness of the two IDENT-6 tables over their principal-read summaries. A route case
records whether execution reaches a principal access before denial and whether a principal
is present there. The reader's identification of those cases is an explicit hypothesis.
The proof applies to every known answer produced by the actual O14 rule, for arbitrary
facts, counts, gaps, and group sizes. The output word is read from the emitted fact. -/

namespace Assure.PrincipalReadSoundness

open Assure.Vocab Assure.Ops Assure.RuleSet

structure RouteCase where
  principalPresent : Bool
  stoppedBeforeRead : Bool
  usesPrincipal : Bool
  deriving DecidableEq

def RouteCase.unguardedRead (c : RouteCase) : Bool :=
  c.usesPrincipal && !c.stoppedBeforeRead && !c.principalPresent

/-- An observed case is possible in the application. An empty gap covers all cases.
The summary's absence flag records exactly the observed unsigned accesses. -/
structure Reading (m : Fact) (deployed : List RouteCase) where
  observed : List RouteCase
  faithful : ∀ c ∈ observed, c ∈ deployed
  complete : m.getV "gap" = some "" → ∀ c ∈ deployed, c ∈ observed
  absence : m.getV "absence_reaches_read" =
    some (if observed.any RouteCase.unguardedRead then "true" else "false")

def inputGroups (r : EachRule) (facts : List Fact) : List EachGroup :=
  groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects

def ReaderFidelity (r : EachRule) (facts : List Fact) (deployed : List RouteCase) : Prop :=
  ∀ g ∈ inputGroups r facts, ∀ m ∈ g.members,
    m.status = .known → Nonempty (Reading m deployed)

def RuleSound (r : EachRule) : Prop :=
  ∀ (facts : List Fact) (deployed : List RouteCase), ReaderFidelity r facts deployed →
    ∀ a ∈ r.answers facts, a.status = .known →
      (a.value? "word" = some (.str "holds") → ∀ c ∈ deployed, c.unguardedRead = false) ∧
      (a.value? "word" = some (.str "fails") → ∃ c ∈ deployed, c.unguardedRead = true)

private def lit (field text : String) : Predicate :=
  ⟨.literal, ⟨field⟩, text, [], none⟩

private def positive : List Predicate :=
  [lit "gap" "", lit "absence_reaches_read" "false", ⟨.cmp, ⟨"count"⟩, "1", [], some .ge⟩]

private def negative : List Predicate := [lit "absence_reaches_read" "true"]

private theorem literalText (field text : String) (m : Fact)
    (yes : (lit field text).holds m = .yes) : m.getV field = some text := by
  cases h : m.getV field with
  | none => simp [lit, Predicate.holds, h] at yes
  | some value =>
    by_cases eq : value = text
    · simp [eq]
    · simp [lit, Predicate.holds, h, eq] at yes

private theorem fromGroup (r : EachRule) (facts : List Fact) (a : Fact)
    (member : a ∈ r.answers facts) (known : a.status = .known) :
    ∃ g ∈ inputGroups r facts, answerOf r.row r.keys r.table r.stamp r.expects g = a := by
  change a ∈ (decideEach r.row ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩
    r.keys r.table r.stamp r.expects r.cap).facts at member
  simp only [decideEach] at member
  split at member
  · exact List.mem_map.mp member
  · simp only [List.mem_singleton] at member
    subst a
    cases known

private theorem winningMember (r : EachRule) (g : EachGroup) (word : String)
    (distinct : AnswerNamesDistinct r.keys r.stamp r.expects)
    (known : (answerOf r.row r.keys r.table r.stamp r.expects g).status = .known)
    (output : (answerOf r.row r.keys r.table r.stamp r.expects g).value? "word" =
      some (.str word)) :
    ∃ row ∈ r.table.rows, ∃ m ∈ g.members, m.status = .known ∧
      row.reason_ref = some word ∧ allHold row.«when» m = .yes := by
  obtain ⟨row, m, hc⟩ := (answer_known_iff _ _ _ _ _ _).mp known
  obtain ⟨_, _, fired, found⟩ := (eachCase_known_iff _ _ _ _ _).mp hc
  obtain ⟨i, hi, _, _⟩ := firingRow_index _ _ _ fired
  obtain ⟨hm, hk, yes, _⟩ := restsOn_spec found
  have hw := answer_word r.row r.keys r.table r.stamp r.expects g distinct
  rw [output, hc] at hw
  refine ⟨row, row_of_index hi, m, hm, hk, ?_, yes⟩
  simp only [EachCase.word] at hw
  cases hr : row.reason_ref with
  | none => rw [hr] at hw; simp at hw
  | some w => rw [hr] at hw; simp at hw; rw [hw]

private theorem tableSound (r : EachRule) (distinct : AnswerNamesDistinct r.keys r.stamp r.expects)
    (pos : ∀ row ∈ r.table.rows, row.reason_ref = some "holds" → row.«when» = positive)
    (neg : ∀ row ∈ r.table.rows, row.reason_ref = some "fails" → row.«when» = negative) :
    RuleSound r := by
  intro facts deployed fidelity a ha known
  obtain ⟨g, hg, rfl⟩ := fromGroup r facts a ha known
  constructor
  · intro result c member
    obtain ⟨row, hr, m, hm, hk, hw, yes⟩ := winningMember r g "holds" distinct known result
    rw [pos row hr hw] at yes
    have gap := literalText "gap" "" m (allHold_yes yes _ (by simp [positive]))
    have absent := literalText "absence_reaches_read" "false" m (allHold_yes yes _ (by simp [positive]))
    obtain ⟨read⟩ := fidelity g hg m hm hk
    have observed := read.complete gap c member
    rw [read.absence] at absent
    cases actual : c.unguardedRead with
    | false => rfl
    | true =>
      have anyBad : read.observed.any RouteCase.unguardedRead = true :=
        List.any_eq_true.mpr ⟨c, observed, actual⟩
      simp [anyBad] at absent
  · intro result
    obtain ⟨row, hr, m, hm, hk, hw, yes⟩ := winningMember r g "fails" distinct known result
    rw [neg row hr hw] at yes
    have absent := literalText "absence_reaches_read" "true" m (allHold_yes yes _ (by simp [negative]))
    obtain ⟨read⟩ := fidelity g hg m hm hk
    rw [read.absence] at absent
    have anyBad : read.observed.any RouteCase.unguardedRead = true := by
      cases present : read.observed.any RouteCase.unguardedRead with
      | true => rfl
      | false => simp [present] at absent
    obtain ⟨c, hc, bad⟩ := List.any_eq_true.mp anyBad
    exact ⟨c, read.faithful c hc, bad⟩

set_option maxRecDepth 10000
set_option maxHeartbeats 5000000

theorem flask_ident6_sound : RuleSound PythonFlaskPrincipalReadRules.rule0 :=
  tableSound _ (by unfold AnswerNamesDistinct; decide +kernel) (by decide +kernel) (by decide +kernel)

theorem django_ident6_sound : RuleSound PythonDjangoPrincipalReadRules.rule0 :=
  tableSound _ (by unfold AnswerNamesDistinct; decide +kernel) (by decide +kernel) (by decide +kernel)

theorem flask_ident6_holds (facts : List Fact) (deployed : List RouteCase)
    (fidelity : ReaderFidelity PythonFlaskPrincipalReadRules.rule0 facts deployed)
    (a : Fact) (member : a ∈ PythonFlaskPrincipalReadRules.rule0.answers facts) (known : a.status = .known)
    (word : a.value? "word" = some (.str "holds")) :
    ∀ c ∈ deployed, c.unguardedRead = false :=
  (flask_ident6_sound facts deployed fidelity a member known).1 word

theorem flask_ident6_fails (facts : List Fact) (deployed : List RouteCase)
    (fidelity : ReaderFidelity PythonFlaskPrincipalReadRules.rule0 facts deployed)
    (a : Fact) (member : a ∈ PythonFlaskPrincipalReadRules.rule0.answers facts) (known : a.status = .known)
    (word : a.value? "word" = some (.str "fails")) :
    ∃ c ∈ deployed, c.unguardedRead = true :=
  (flask_ident6_sound facts deployed fidelity a member known).2 word

theorem django_ident6_holds (facts : List Fact) (deployed : List RouteCase)
    (fidelity : ReaderFidelity PythonDjangoPrincipalReadRules.rule0 facts deployed)
    (a : Fact) (member : a ∈ PythonDjangoPrincipalReadRules.rule0.answers facts) (known : a.status = .known)
    (word : a.value? "word" = some (.str "holds")) :
    ∀ c ∈ deployed, c.unguardedRead = false :=
  (django_ident6_sound facts deployed fidelity a member known).1 word

theorem django_ident6_fails (facts : List Fact) (deployed : List RouteCase)
    (fidelity : ReaderFidelity PythonDjangoPrincipalReadRules.rule0 facts deployed)
    (a : Fact) (member : a ∈ PythonDjangoPrincipalReadRules.rule0.answers facts) (known : a.status = .known)
    (word : a.value? "word" = some (.str "fails")) :
    ∃ c ∈ deployed, c.unguardedRead = true :=
  (django_ident6_sound facts deployed fidelity a member known).2 word

/-- Exercise every word with a full summary. Flipping a single absence bit must reverse
the decided answer even when an independent route was unread. -/
private def emitted (r : EachRule) (count : Int) (absence : Bool) (gap : String) :
    List (Status × Option Value) :=
  let m : Fact := ⟨"summary", r.relation, .known, none, none, [], "source",
    [("doc", .str "app"), ("count", .int count), ("gap", .str gap),
     ("absence_reaches_read", .bool absence), ("path", .null), ("line", .null),
     ("route", .null), ("view", .null)]⟩
  (r.answers [m]).map (fun a => (a.status, a.value? "word"))

private def witnessWords (r : EachRule) (unread : String) : Prop :=
  emitted r 2 false "" = [(.known, some (.str "holds"))] ∧
  emitted r 2 true "" = [(.known, some (.str "fails"))] ∧
  emitted r 2 true "gap" = [(.known, some (.str "fails"))] ∧
  emitted r 2 false "gap" = [(.known, some (.str unread))] ∧
  emitted r 0 false "" = [(.known, some (.str "no_case"))]

private theorem toIntZero : ("0" : String).toInt? = some (0 : Int) := by
  have h : "0".toSlice.dropPrefix? '-' = none := String.Slice.dropPrefix?_eq_none_iff.mpr (by
    simp [String.startsWith_char_eq_head?])
  rw [String.toInt?, String.Slice.toInt?, h, String.Slice.toNat?, String.Slice.foldl_eq_foldl_toList]
  simp [String.Slice.isNat, String.Slice.forIn_eq_forIn_toList]

private theorem toIntOne : ("1" : String).toInt? = some (1 : Int) := by
  have h : "1".toSlice.dropPrefix? '-' = none := String.Slice.dropPrefix?_eq_none_iff.mpr (by
    simp [String.startsWith_char_eq_head?])
  rw [String.toInt?, String.Slice.toInt?, h, String.Slice.toNat?, String.Slice.foldl_eq_foldl_toList]
  simp [String.Slice.isNat, String.Slice.forIn_eq_forIn_toList]

private theorem digitsOne : String.ofList (intDigits 1) = "1" := rfl
private theorem digitsZero : String.ofList (intDigits 0) = "0" := rfl
private theorem countOne :
    (Predicate.mk .cmp ⟨"count"⟩ "1" [] (some .ge)).bound? = some 1 := by
  simp [Predicate.bound?, toIntOne, digitsOne]
private theorem countZero :
    (Predicate.mk .cmp ⟨"count"⟩ "0" [] (some .eq)).bound? = some 0 := by
  simp [Predicate.bound?, toIntZero, digitsZero]

theorem flask_ident6_witnesses : witnessWords PythonFlaskPrincipalReadRules.rule0 "route_form_unread" := by
  refine ⟨?_, rfl, rfl, rfl, ?_⟩ <;>
    simp +decide [emitted, EachRule.answers, decideEach, PythonFlaskPrincipalReadRules.rule0, groupsOf,
      stampKeys, isStampField, outerGroups, valueKeys, groupSetV, answerOf, eachCase,
      firstUnmatched, firingRow, restsOn, allHold, Predicate.holds, countOne, countZero,
      CmpOp.test, EachCase.word, Fact.value?, firstKeys, Fact.getV, Fact.capture, Value.render,
      fixedNames, keepAllPolicy, PrecedenceRow.fires, copiedKeys, stampValues]

theorem django_ident6_witnesses : witnessWords PythonDjangoPrincipalReadRules.rule0 "walk_not_read" := by
  refine ⟨?_, rfl, rfl, rfl, ?_⟩ <;>
    simp +decide [emitted, EachRule.answers, decideEach, PythonDjangoPrincipalReadRules.rule0, groupsOf,
      stampKeys, isStampField, outerGroups, valueKeys, groupSetV, answerOf, eachCase,
      firstUnmatched, firingRow, restsOn, allHold, Predicate.holds, countOne, countZero,
      CmpOp.test, EachCase.word, Fact.value?, firstKeys, Fact.getV, Fact.capture, Value.render,
      fixedNames, keepAllPolicy, PrecedenceRow.fires, copiedKeys, stampValues]

end Assure.PrincipalReadSoundness
