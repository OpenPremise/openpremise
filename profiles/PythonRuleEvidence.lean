import profiles.RuleSetRun

/-! Reading a conclusive O14 result back through its actual generated rows. The leaf
property is about a satisfied predicate on a known maker fact. The separate reading
assumption connects those maker facts to executions. The fold results below require
neither a bound on the number of application cases nor a fixed number of maker facts. -/

namespace Assure.PythonRuleEvidence

open Assure.Vocab Assure.Ops Assure.RuleSet

def rowWords (r : EachRule) : List String :=
  r.table.rows.map (fun row => row.reason_ref.getD "")

def Matches (r : EachRule) (m : Fact) : Prop :=
  ∃ i : Nat, ∃ row : PrecedenceRow, r.table.rows[i]? = some row ∧
    row.reason_ref = some "fails" ∧ allHold row.«when» m = .yes

def failureTests (r : EachRule) : List (List Predicate) :=
  (r.table.rows.filter (fun row => row.reason_ref == some "fails")).map (·.«when»)

theorem matches_iff {r : EachRule} {m : Fact} :
    Matches r m ↔ ∃ tests ∈ failureTests r, allHold tests m = .yes := by
  constructor
  · rintro ⟨i, row, hi, reason, met⟩
    exact ⟨row.«when», List.mem_map.mpr
      ⟨row, List.mem_filter.mpr ⟨row_of_index hi, beq_iff_eq.mpr reason⟩, rfl⟩, met⟩
  · rintro ⟨tests, member, met⟩
    obtain ⟨row, hr, rfl⟩ := List.mem_map.mp member
    obtain ⟨hr, bad⟩ := List.mem_filter.mp hr
    obtain ⟨i, bound, eq⟩ := List.mem_iff_getElem.mp hr
    exact ⟨i, row, List.getElem?_eq_some_iff.mpr ⟨bound, eq⟩, beq_iff_eq.mp bad, met⟩

def RawIssue (r : EachRule) (doc : List Fact) : Prop :=
  ∃ m ∈ doc, m.kind = r.relation ∧ m.status = .known ∧ Matches r m

/-- Every row at or before a contradictory row also produces a contradiction. This
finite condition is evaluated against each generated leaf, including the listing. -/
def LeadingFailures (r : EachRule) : Prop :=
  ∀ i ∈ List.range r.table.rows.length, ∀ j ∈ List.range r.table.rows.length, i ≤ j →
    ∀ a ∈ r.table.rows[i]?.toList, ∀ b ∈ r.table.rows[j]?.toList,
      b.reason_ref = some "fails" → a.reason_ref = some "fails"

def GroupsCover (r : EachRule) : Prop :=
  ∀ (doc : List Fact) (m : Fact), m ∈ doc → m.kind = r.relation →
    ∃ g ∈ groupsOf ⟨doc.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects,
      m ∈ g.members

theorem coverKey (r : EachRule) (ik : IdentityKey) (keys : r.keys = [ik]) (ex : r.expects = []) :
    GroupsCover r := by
  intro doc m hm hk
  rw [keys, ex]
  exact mem_group_of_mem _ _ _ (List.mem_filter.mpr ⟨hm, beq_iff_eq.mpr hk⟩)

theorem coverAll (r : EachRule) (keys : r.keys = []) : GroupsCover r := by
  intro doc m hm hk
  rw [keys, groupsOf_empty_key]
  exact ⟨_, List.mem_singleton_self _, List.mem_filter.mpr ⟨hm, beq_iff_eq.mpr hk⟩⟩

structure Leaf (r : EachRule) : Prop where
  leading : LeadingFailures r
  covered : GroupsCover r
  distinct : AnswerNamesDistinct r.keys r.stamp r.expects
  stamp : "word" ∉ (stampValues r.stamp).map (·.1)

structure WordOrder (ws : List String) : Prop where
  unique : ws.Nodup
  earlier : "fails" ∈ ws.takeWhile (fun s => s != "holds")

structure FoldTable (r : EachRule) (i : Nat) (ws : List String) : Prop where
  keys : r.keys = []
  table : r.table.rows = Fold.rowsFrom i ws
  distinct : AnswerNamesDistinct r.keys r.stamp r.expects
  stamp : "word" ∉ (stampValues r.stamp).map (·.1)

/-- The two obligations of a stage: every upstream contradiction survives a complete
clear stage, and a downstream failure has an upstream contradiction. -/
structure Flow (out : List Fact) (ws : List String) (issue : Prop) : Prop where
  clear : (∀ a ∈ out, Clear ws "holds" a) → ¬ issue
  witness : ∀ a ∈ out, a.getV "word" = some "fails" → issue

private theorem earlierFailure {r : EachRule} (leading : LeadingFailures r)
    {i j : Nat} {a b : PrecedenceRow} (ha : r.table.rows[i]? = some a)
    (hb : r.table.rows[j]? = some b) (hij : i ≤ j) (bad : b.reason_ref = some "fails") :
    a.reason_ref = some "fails" :=
  leading i (List.mem_range.mpr (List.getElem?_eq_some_iff.mp ha).1)
    j (List.mem_range.mpr (List.getElem?_eq_some_iff.mp hb).1) hij a (by simp [ha]) b (by simp [hb]) bad

theorem leafFlow {r : EachRule} {ws : List String} (spec : Leaf r) (ord : WordOrder ws)
    (doc : List Fact) : Flow (r.answers doc) ws (RawIssue r doc) := by
  constructor
  · intro clear issue
    obtain ⟨m, hm, hk, _, j, failRow, hj, bad, yes⟩ := issue
    obtain ⟨g, hg, member⟩ := spec.covered doc m hm hk
    have cap := within_cap_of_words (r := r) (facts := doc) spec.stamp (fun a ha => (clear a ha).1)
    have generated := answer_of_group (r := r) (facts := doc) cap hg
    obtain ⟨⟨word, hw⟩, noEarlier⟩ := clear _ generated
    obtain ⟨_, _, _, i, row, _, hi, reason, _, _, _, _, before⟩ := answer_read spec.distinct hw
    by_cases prior : j < i
    · have no := before j prior failRow hj m member
      rw [yes] at no
      cases no
    · have fails := earlierFailure spec.leading hi hj (by omega) bad
      have eq : word = "fails" := Option.some.inj (reason.symm.trans fails)
      exact noEarlier "fails" ord.earlier (eq ▸ hw)
  · intro a ha word
    rcases mem_answers ha with ⟨g, hg, rfl⟩ | over
    · obtain ⟨_, _, _, i, row, m, hi, reason, _, hm, known, yes, _⟩ := answer_read spec.distinct word
      obtain ⟨mem, kind⟩ := List.mem_filter.mp (group_members_sub _ _ _ g hg m hm)
      exact ⟨m, mem, beq_iff_eq.mp kind, known, i, row, hi, reason, yes⟩
    · rw [over, Fold.overCap_word_null r.row r.keys r.stamp r.expects spec.stamp] at word
      cases word

private theorem keylessWrites {r : EachRule} (hk : r.keys = []) (facts : List Fact) :
    ∃ a, a ∈ r.answers facts := by
  by_cases h : (groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects).length ≤ r.cap
  · rw [answers_within h, hk, groupsOf_empty_key]
    exact ⟨_, List.mem_singleton_self _⟩
  · rw [answers_over h]
    exact ⟨_, List.mem_singleton_self _⟩

theorem foldFlow {r : EachRule} {ws : List String} {i : Nat} {facts : List Fact} {issue : Prop}
    (spec : FoldTable r i ws) (ord : WordOrder ws) (kinds : ∀ x ∈ facts, x.kind = r.relation)
    (src : Flow facts ws issue) : Flow (r.answers facts) ws issue := by
  constructor
  · intro clear
    obtain ⟨a, ha⟩ := keylessWrites spec.keys facts
    have early : ws.takeWhile (fun s => s != "holds") ≠ [] := by
      intro empty
      have h := ord.earlier
      rw [empty] at h
      cases h
    apply src.clear
    intro x hx
    exact fold_clear spec.keys spec.table ord.unique spec.distinct spec.stamp ha early
      (clear a ha) x hx (kinds x hx)
  · intro a ha word
    obtain ⟨_, _, _, ⟨x, hx, _, _, hw⟩, _⟩ :=
      fold_read spec.keys spec.table ord.unique spec.distinct spec.stamp ha word
    exact src.witness x hx hw

theorem appendFlow {l r : List Fact} {ws : List String} {left right : Prop}
    (a : Flow l ws left) (b : Flow r ws right) : Flow (l ++ r) ws (left ∨ right) := by
  constructor
  · intro clear
    exact fun alt => alt.elim (a.clear (fun x hx => clear x (List.mem_append_left _ hx)))
      (b.clear (fun x hx => clear x (List.mem_append_right _ hx)))
  · intro x hx hw
    rcases List.mem_append.mp hx with h | h
    · exact Or.inl (a.witness x h hw)
    · exact Or.inr (b.witness x h hw)

/-- The service can carry arbitrary sibling facts. Its final relation consists of the
outputs of the preceding generated stages, in their actual order. -/
def Sourced (r : EachRule) (actual generated : List Fact) : Prop :=
  actual.filter (fun f => f.kind == r.relation) = generated.filter (fun f => f.kind == r.relation)

theorem foldResult {r : EachRule} {i : Nat} {ws : List String} {actual inputs : List Fact}
    {issue : Prop} (spec : FoldTable r i ws) (ord : WordOrder ws)
    (kinds : ∀ x ∈ inputs, x.kind = r.relation) (src : Flow inputs ws issue)
    (origin : Sourced r actual inputs) {a : Fact} (ha : a ∈ r.answers actual) :
    (a.getV "word" = some "holds" → ¬ issue) ∧ (a.getV "word" = some "fails" → issue) := by
  have eq : r.answers actual = r.answers inputs := by
    unfold EachRule.answers
    rw [show actual.filter (fun f => f.kind == r.relation) = _ from origin]
  rw [eq] at ha
  constructor
  · intro word
    obtain ⟨_, before, carried, _, _⟩ :=
      fold_read spec.keys spec.table ord.unique spec.distinct spec.stamp ha word
    have early : ws.takeWhile (fun s => s != "holds") ≠ [] := by
      intro empty
      have h := ord.earlier
      rw [empty] at h
      cases h
    exact src.clear (fun x hx => ⟨carried early x hx (kinds x hx), before x hx (kinds x hx)⟩)
  · intro word
    obtain ⟨_, _, _, ⟨x, hx, _, _, hw⟩, _⟩ :=
      fold_read spec.keys spec.table ord.unique spec.distinct spec.stamp ha word
    exact src.witness x hx hw

/-- The reader supplies an interpretation of the known maker facts. A matching
contradiction predicate corresponds to an observed execution. Complete coverage is
required only when lifting the absence of such a predicate to all deployed cases. -/
structure Reading {C : Type} (r : EachRule) (doc : List Fact) (deployed : List C) (bad : C → Bool) where
  observed : Fact → List C
  faithful : ∀ m ∈ doc, m.kind = r.relation → m.status = .known →
    ∀ c ∈ observed m, c ∈ deployed
  contradiction : ∀ m ∈ doc, m.kind = r.relation → m.status = .known →
    (Matches r m ↔ ∃ c ∈ observed m, bad c = true)

theorem realWitness {C : Type} {r : EachRule} {doc : List Fact} {deployed : List C} {bad : C → Bool}
    (read : Reading r doc deployed bad) (issue : RawIssue r doc) : ∃ c ∈ deployed, bad c = true := by
  obtain ⟨m, hm, hk, known, matched⟩ := issue
  obtain ⟨c, hc, hit⟩ := (read.contradiction m hm hk known).mp matched
  exact ⟨c, read.faithful m hm hk known c hc, hit⟩

def Observed {C : Type} {r : EachRule} {doc : List Fact} {deployed : List C} {bad : C → Bool}
    (read : Reading r doc deployed bad) (c : C) : Prop :=
  ∃ m ∈ doc, m.kind = r.relation ∧ m.status = .known ∧ c ∈ read.observed m

theorem rawWitness {C : Type} {r : EachRule} {doc : List Fact} {deployed : List C} {bad : C → Bool}
    (read : Reading r doc deployed bad) {c : C} (seen : Observed read c) (hit : bad c = true) :
    RawIssue r doc := by
  obtain ⟨m, hm, hk, known, hc⟩ := seen
  exact ⟨m, hm, hk, known, (read.contradiction m hm hk known).mpr ⟨c, hc, hit⟩⟩

end Assure.PythonRuleEvidence
