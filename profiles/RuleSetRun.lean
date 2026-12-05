import profiles.RuleSet
import grammar.OpsFoldPart
import grammar.OpsEachAbsence

/-! What the composition of a rule set gives (profiles/RuleSet.lean, `compose`), proved over the operator model
(grammar/OpsEach.lean, grammar/OpsFold.lean, grammar/OpsFoldPart.lean, grammar/OpsEachAbsence.lean) and changing
nothing in it: how a predicate
of a table's line reads on a fact; the groups of a row keyed on one field; a row's answers and what an answer that
carries a word says of its group; a table of word rows; where a fact of the run comes from; and, from those, what a
fold's answer says of the answers it folds (`fold_read`, `fold_clear`) and what a base row's answer says of the facts
of its group (`GroupRead`, `base_read`). Every statement is general in the rule set and is proved. -/

namespace Assure.RuleSet

open Assure.Vocab Assure.Ops

/-! ## How a predicate reads -/

/-- A literal predicate that reads yes on a fact finds its own value under its field's name. -/
theorem literal_yes {n v : String} {s : List String} {o : Option CmpOp} {f : Fact}
    (h : (⟨.literal, ⟨n⟩, v, s, o⟩ : Predicate).holds f = .yes) : f.getV n = some v := by
  simp only [Predicate.holds] at h
  cases hv : f.getV n with
  | none => rw [hv] at h; cases h
  | some x =>
    rw [hv] at h
    by_cases hx : x = v
    · rw [hx]
    · simp [hx] at h

/-- A literal predicate that reads no on a fact finds, under its field's name, a text that is not its value. -/
theorem literal_no {n v : String} {s : List String} {o : Option CmpOp} {f : Fact}
    (h : (⟨.literal, ⟨n⟩, v, s, o⟩ : Predicate).holds f = .no) : ∃ x, f.getV n = some x ∧ x ≠ v := by
  simp only [Predicate.holds] at h
  cases hv : f.getV n with
  | none => rw [hv] at h; cases h
  | some x =>
    rw [hv] at h
    by_cases hx : x = v
    · simp [hx] at h
    · exact ⟨x, rfl, hx⟩

/-- A member predicate that reads yes on a fact finds, under its field's name, a text of its set. -/
theorem member_yes {n v : String} {s : List String} {o : Option CmpOp} {f : Fact}
    (h : (⟨.member, ⟨n⟩, v, s, o⟩ : Predicate).holds f = .yes) : ∃ x, f.getV n = some x ∧ x ∈ s := by
  simp only [Predicate.holds] at h
  cases hv : f.getV n with
  | none => rw [hv] at h; cases h
  | some x =>
    rw [hv] at h
    by_cases hx : x ∈ s
    · exact ⟨x, rfl, hx⟩
    · simp [hx] at h

/-! ## A table of word rows -/

/-- In a list with no repeated word, the words before a word are the longest run of words that differ from it. -/
theorem split_before {ws pre post : List String} {w : String} (hnd : ws.Nodup) (h : ws = pre ++ w :: post) :
    pre = ws.takeWhile (fun x => x != w) := by
  subst h
  induction pre with
  | nil => simp
  | cons a pre ih =>
    rw [List.cons_append, List.nodup_cons] at hnd
    have hne : a ≠ w := by
      intro hw
      exact hnd.1 (by rw [hw]; simp)
    rw [List.cons_append, List.takeWhile_cons]
    simp only [bne_iff_ne, ne_eq, hne, not_false_eq_true, ite_true]
    rw [← ih hnd.2]

/-- The row a table of word rows fires is the row of a word of the list; no member carries a word listed before it,
and, where a word is listed before it, every member carries a word. -/
theorem word_table_read {ms : List Fact} {i : Nat} {ws : List String} {line : PrecedenceRow} {w : String}
    (hnd : ws.Nodup) (hfr : firingRow ms (Fold.rowsFrom i ws) = some line) (hr : line.reason_ref = some w) :
    w ∈ ws ∧ (∀ v ∈ ws.takeWhile (fun x => x != w), ∀ m ∈ ms, m.getV "word" ≠ some v) ∧
    (ws.takeWhile (fun x => x != w) ≠ [] → ∀ m ∈ ms, ∃ x : String, m.getV "word" = some x) := by
  obtain ⟨pre, w', post, hws, hline, hpre, hne⟩ := Fold.firingRow_rowsFrom_some ms i ws line hfr
  have hw : w' = w := by
    rw [hline] at hr
    simp only [Fold.wordRow, Option.some.injEq] at hr
    exact hr
  subst hw
  rw [← split_before hnd hws]
  exact ⟨by rw [hws]; simp, hpre, hne⟩

/-! ## The groups of a row keyed on one field, with no expected entry -/

/-- The fold of `firstKeys` from any start keeps every key of the start, and holds the key of every fact of the
list. -/
theorem foldKeys_mem (k : Fact → List (Option String)) :
    ∀ (fs : List Fact) (acc : List (List (Option String))) (v : List (Option String)),
      (v ∈ acc ∨ ∃ f ∈ fs, k f = v) →
      v ∈ fs.foldl (fun acc f => if acc.contains (k f) then acc else acc ++ [k f]) acc := by
  intro fs
  induction fs with
  | nil =>
    intro acc v h
    rcases h with h | ⟨f, hf, _⟩
    · exact h
    · cases hf
  | cons x xs ih =>
    intro acc v h
    rw [List.foldl_cons]
    apply ih
    by_cases hc : acc.contains (k x) = true
    · simp only [hc, ↓reduceIte]
      rcases h with h | ⟨f, hf, hv⟩
      · exact Or.inl h
      · rcases List.mem_cons.mp hf with hfx | hfx
        · subst hfx
          subst hv
          exact Or.inl (List.contains_iff_mem.mp hc)
        · exact Or.inr ⟨f, hfx, hv⟩
    · simp only [hc]
      rcases h with h | ⟨f, hf, hv⟩
      · exact Or.inl (List.mem_append_left _ h)
      · rcases List.mem_cons.mp hf with hfx | hfx
        · subst hfx
          subst hv
          exact Or.inl (List.mem_append_right _ (List.mem_singleton.mpr rfl))
        · exact Or.inr ⟨f, hfx, hv⟩

/-- The key of every fact of a list is among the list's first keys. -/
theorem mem_firstKeys (k : Fact → List (Option String)) :
    ∀ (fs : List Fact) (f : Fact), f ∈ fs → k f ∈ firstKeys k fs := by
  intro fs f hf
  unfold firstKeys
  exact foldKeys_mem k fs [] (k f) (Or.inr ⟨f, hf, rfl⟩)

/-- With no expected entry, the groups of a row keyed on one field are the `groupSetV` groups on that field, each
with its first member. -/
theorem groupsOf_one (relation : Relation) (ik : IdentityKey) :
    groupsOf relation [ik] [] = (groupSetV relation [ik] keepAllPolicy).groups.map
      (fun g => (⟨g.key, [], g.members.facts.head?, g.members.facts⟩ : EachGroup)) := by
  rfl

/-- Every fact of the relation is a member of one of the groups of a row keyed on one field, with no expected
entry. -/
theorem mem_group_of_mem (relation : Relation) (ik : IdentityKey) (f : Fact) (hf : f ∈ relation.facts) :
    ∃ g ∈ groupsOf relation [ik] [], f ∈ g.members := by
  have hk := mem_firstKeys (fun (x : Fact) => [ik].map (fun i => x.getV i.field.name)) relation.facts f hf
  have hin : f ∈ relation.facts.filter
      (fun x => [ik].map (fun i => x.getV i.field.name) == [ik].map (fun i => f.getV i.field.name)) :=
    List.mem_filter.mpr ⟨hf, beq_self_eq_true _⟩
  cases hh : (relation.facts.filter
      (fun x => [ik].map (fun i => x.getV i.field.name) == [ik].map (fun i => f.getV i.field.name))).head? with
  | none =>
    rw [List.head?_eq_none_iff] at hh
    rw [hh] at hin
    cases hin
  | some rep =>
    refine ⟨⟨[ik].map (fun i => rep.capture i.field), [], some rep, relation.facts.filter
      (fun x => [ik].map (fun i => x.getV i.field.name) == [ik].map (fun i => f.getV i.field.name))⟩, ?_, hin⟩
    rw [groupsOf_one]
    refine List.mem_map.mpr ⟨⟨[ik].map (fun i => rep.capture i.field), ⟨relation.facts.filter
      (fun x => [ik].map (fun i => x.getV i.field.name) == [ik].map (fun i => f.getV i.field.name)),
      relation.order⟩⟩, ?_, ?_⟩
    · unfold groupSetV
      simp only [List.mem_filterMap]
      refine ⟨[ik].map (fun i => f.getV i.field.name), hk, ?_⟩
      rw [hh]
      rfl
    · simp only [hh]

/-- A group of a row keyed on one field, with no expected entry, has a member whose capture of the field is its
key. -/
theorem group_key_rep (relation : Relation) (ik : IdentityKey) (g : EachGroup)
    (hg : g ∈ groupsOf relation [ik] []) : ∃ rep ∈ g.members, g.key = [rep.capture ik.field] := by
  rw [groupsOf_one] at hg
  simp only [List.mem_map] at hg
  obtain ⟨g0, hg0, rfl⟩ := hg
  simp only [groupSetV, List.mem_filterMap, Option.map_eq_some_iff] at hg0
  obtain ⟨v, -, rep, hrep, rfl⟩ := hg0
  simp only [keepAllPolicy]
  exact ⟨rep, List.mem_of_mem_head? hrep, rfl⟩

/-- In a group of a row keyed on one field, with no expected entry, whose key has no null value, every member reads
one same text on the field. -/
theorem group_key_read (relation : Relation) (ik : IdentityKey) (g : EachGroup)
    (hg : g ∈ groupsOf relation [ik] []) (hnk : g.nullKey = false) :
    ∃ s : String, ∀ m ∈ g.members, m.getV ik.field.name = some s := by
  obtain ⟨rep, hrep, hkey⟩ := group_key_rep relation ik g hg
  obtain ⟨-, hag⟩ := groupsOf_agreeC2 relation [ik] [] g hg
  cases hr : rep.getV ik.field.name with
  | none =>
    exfalso
    unfold EachGroup.nullKey at hnk
    rw [hkey] at hnk
    unfold Fact.capture at hnk
    rw [hr] at hnk
    simp only [List.any_cons, List.any_nil, Bool.or_false] at hnk
    split at hnk <;> cases hnk
  | some s =>
    refine ⟨s, ?_⟩
    intro m hm
    rw [← hr]
    exact hag m hm rep hrep ik.field.name (List.mem_singleton.mpr rfl)

/-- Every member of a group is a fact of the relation. -/
theorem group_members_sub (relation : Relation) (keys : List IdentityKey) (expects : List Expected) (g : EachGroup)
    (hg : g ∈ groupsOf relation keys expects) : ∀ m ∈ g.members, m ∈ relation.facts := by
  intro m hm
  exact (groupsOf_agreeC2 relation keys expects g hg).1.subset hm

/-- Where no two facts of the relation read one same text on the key field, a group whose key has no null value has
at most one member. -/
theorem group_single (relation : Relation) (ik : IdentityKey) (g : EachGroup)
    (hg : g ∈ groupsOf relation [ik] []) (hnk : g.nullKey = false)
    (hpw : relation.facts.Pairwise
      (fun f f' => ¬ ∃ s : String, f.getV ik.field.name = some s ∧ f'.getV ik.field.name = some s)) :
    g.members.length ≤ 1 := by
  obtain ⟨s, hs⟩ := group_key_read relation ik g hg hnk
  apply length_le_one_of_pairwise (hpw.sublist (groupsOf_agreeC2 relation [ik] [] g hg).1)
  intro a ha b hb hR
  exact hR ⟨s, hs a ha, hs b hb⟩

/-! ## A row's answers -/

/-- A row's answers are the answers of its groups where the groups are within the row's cap. -/
theorem answers_within {r : EachRule} {facts : List Fact}
    (hcap : (groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects).length ≤ r.cap) :
    r.answers facts =
      (groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects).map
        (answerOf r.row r.keys r.table r.stamp r.expects) := by
  unfold EachRule.answers decideEach
  simp only
  split
  · rfl
  · contradiction

/-- A row's answers are its one over-cap fact where the groups are more than the row's cap. -/
theorem answers_over {r : EachRule} {facts : List Fact}
    (hcap : ¬ (groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys
      r.expects).length ≤ r.cap) :
    r.answers facts = [overCapFact r.row r.keys r.stamp r.expects] := by
  unfold EachRule.answers decideEach
  simp only
  split
  · contradiction
  · rfl

/-- An answer of a row is the answer of one of the row's groups, or it is the row's over-cap fact. -/
theorem mem_answers {r : EachRule} {facts : List Fact} {a : Fact} (h : a ∈ r.answers facts) :
    (∃ g ∈ groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects,
        a = answerOf r.row r.keys r.table r.stamp r.expects g) ∨
    a = overCapFact r.row r.keys r.stamp r.expects := by
  by_cases hcap :
      (groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects).length ≤ r.cap
  · rw [answers_within hcap] at h
    obtain ⟨g, hg, hga⟩ := List.mem_map.mp h
    exact Or.inl ⟨g, hg, hga.symm⟩
  · rw [answers_over hcap] at h
    exact Or.inr (List.mem_singleton.mp h)

/-- An answer of a row is of the kind the row emits. -/
theorem answers_kind {r : EachRule} {facts : List Fact} {a : Fact} (h : a ∈ r.answers facts) :
    a.kind = r.row.emit := by
  rcases mem_answers h with ⟨g, -, hga⟩ | hov
  · rw [hga]
    rfl
  · rw [hov]
    rfl

/-- Where a row's groups are within its cap, the answer of each of its groups is one of the row's answers. -/
theorem answer_of_group {r : EachRule} {facts : List Fact}
    (hcap : (groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects).length ≤ r.cap)
    {g : EachGroup} (hg : g ∈ groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects) :
    answerOf r.row r.keys r.table r.stamp r.expects g ∈ r.answers facts := by
  rw [answers_within hcap]
  exact List.mem_map.mpr ⟨g, hg, rfl⟩

/-- Where the row's stamp names no field `word` and every answer of the row carries a word, the row's groups are
within its cap. -/
theorem within_cap_of_words {r : EachRule} {facts : List Fact}
    (hw : "word" ∉ (stampValues r.stamp).map (·.1))
    (h : ∀ a ∈ r.answers facts, ∃ x : String, a.getV "word" = some x) :
    (groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects).length ≤ r.cap := by
  by_cases hcap :
      (groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects).length ≤ r.cap
  · exact hcap
  · exfalso
    have hmem : overCapFact r.row r.keys r.stamp r.expects ∈ r.answers facts := by
      rw [answers_over hcap]
      exact List.mem_singleton.mpr rfl
    obtain ⟨x, hx⟩ := h _ hmem
    rw [Fold.overCap_word_null r.row r.keys r.stamp r.expects hw] at hx
    cases hx

/-- Where no copied key or stamp field is named `word` or `missing`: an answer that carries a word is known, its
group has no null key value and no unmatched entry, and its word is the firing row's: a known member meets that row,
and every member reads no on every row before it. -/
theorem answer_read {row : Row} {keys : List IdentityKey} {table : PrecedenceTable} {stamp : FieldMap}
    {expects : List Expected} {g : EachGroup} {w : String} (hd : AnswerNamesDistinct keys stamp expects)
    (hw : (answerOf row keys table stamp expects g).getV "word" = some w) :
    (answerOf row keys table stamp expects g).status = .known ∧ g.nullKey = false ∧
    firstUnmatched expects g = none ∧
    ∃ (i : Nat) (line : PrecedenceRow) (m : Fact), table.rows[i]? = some line ∧ line.reason_ref = some w ∧
      firingRow g.members table.rows = some line ∧ m ∈ g.members ∧ m.status = .known ∧
      allHold line.«when» m = .yes ∧
      ∀ j : Nat, j < i → ∀ line' : PrecedenceRow, table.rows[j]? = some line' →
        ∀ m' ∈ g.members, allHold line'.«when» m' = .no := by
  have hk : (answerOf row keys table stamp expects g).status = .known := by
    by_cases hs : (answerOf row keys table stamp expects g).status = .known
    · exact hs
    · rw [Fold.answer_word_none_unless_known row keys table stamp expects g hd hs] at hw
      cases hw
  obtain ⟨line, m, hc⟩ := (answer_known_iff row keys table stamp expects g).mp hk
  obtain ⟨hnk, hfu, hfr, hro⟩ := (eachCase_known_iff table expects g line m).mp hc
  rw [Fold.getV_word, answer_word row keys table stamp expects g hd, hc] at hw
  have hrw : line.reason_ref = some w := by
    cases hr : line.reason_ref with
    | none =>
      rw [EachCase.word, hr] at hw
      cases hw
    | some w' =>
      rw [EachCase.word, hr] at hw
      exact hw
  obtain ⟨i, hi, -, hbefore⟩ := firingRow_index g.members table.rows line hfr
  obtain ⟨hm, hmk, hmy, -⟩ := restsOn_spec hro
  exact ⟨hk, hnk, hfu, i, line, m, hi, hrw, hfr, hm, hmk, hmy,
    fun j hj line' hl' m' hm' => fires_no (hbefore j hj line' hl') m' hm'⟩

/-! ## The composition -/

/-- The step of a covered row keeps the facts and adds the row's emit kind to the withheld kinds. -/
theorem step_covered {p : Progress} {r : EachRule} (h : r.covered p.withheld = true) :
    step p r = ⟨p.facts, p.withheld ++ [r.row.emit]⟩ := by
  unfold step
  rw [ite_eq_left h]

/-- The step of a row that is not covered appends the row's answers to the facts and keeps the withheld kinds. -/
theorem step_uncovered {p : Progress} {r : EachRule} (h : r.covered p.withheld = false) :
    step p r = ⟨p.facts ++ r.answers p.facts, p.withheld⟩ := by
  unfold step
  rw [ite_eq_right (by rw [h]; decide)]

/-- One step keeps every fact the run already holds. -/
theorem step_facts_mono (p : Progress) (r : EachRule) : ∀ x ∈ p.facts, x ∈ (step p r).facts := by
  intro x hx
  cases hc : r.covered p.withheld with
  | true =>
    rw [step_covered hc]
    exact hx
  | false =>
    rw [step_uncovered hc]
    exact List.mem_append_left _ hx

/-- One step keeps every kind already withheld. -/
theorem step_withheld_mono (p : Progress) (r : EachRule) : ∀ k ∈ p.withheld, k ∈ (step p r).withheld := by
  intro k hk
  cases hc : r.covered p.withheld with
  | true =>
    rw [step_covered hc]
    exact List.mem_append_left _ hk
  | false =>
    rw [step_uncovered hc]
    exact hk

/-- A run of rows keeps every kind withheld before it. -/
theorem foldl_withheld_mono (rules : List EachRule) (p : Progress) :
    ∀ k ∈ p.withheld, k ∈ (rules.foldl step p).withheld := by
  induction rules generalizing p with
  | nil =>
    intro k hk
    exact hk
  | cons r0 rest ih =>
    intro k hk
    exact ih (step p r0) k (step_withheld_mono p r0 k hk)

/-- A run of rows keeps every fact held before it. -/
theorem foldl_facts_mono (rules : List EachRule) (p : Progress) :
    ∀ x ∈ p.facts, x ∈ (rules.foldl step p).facts := by
  induction rules generalizing p with
  | nil =>
    intro x hx
    exact hx
  | cons r0 rest ih =>
    intro x hx
    exact ih (step p r0) x (step_facts_mono p r0 x hx)

/-- A fact of a run was held before the run, or is an answer of a row that was not covered at its turn, over the
facts held at that turn. -/
theorem mem_run (rules : List EachRule) (p : Progress) (a : Fact) (h : a ∈ (rules.foldl step p).facts) :
    a ∈ p.facts ∨ ∃ (i : Nat) (r : EachRule), rules[i]? = some r ∧
      r.covered ((rules.take i).foldl step p).withheld = false ∧
      a ∈ r.answers ((rules.take i).foldl step p).facts := by
  induction rules generalizing p with
  | nil => exact Or.inl h
  | cons r0 rest ih =>
    rcases ih (step p r0) h with h1 | ⟨i, r, hi, hc, ha⟩
    · cases hcov : r0.covered p.withheld with
      | true =>
        rw [step_covered hcov] at h1
        exact Or.inl h1
      | false =>
        rw [step_uncovered hcov] at h1
        rcases List.mem_append.mp h1 with h2 | h2
        · exact Or.inl h2
        · exact Or.inr ⟨0, r0, rfl, hcov, h2⟩
    · exact Or.inr ⟨i + 1, r, hi, hc, ha⟩

/-- The answers of a row that was not covered at its turn, over the facts held at that turn, are facts of the
whole run. -/
theorem run_answers (rules : List EachRule) (p : Progress) (i : Nat) (r : EachRule) (hi : rules[i]? = some r)
    (hc : r.covered ((rules.take i).foldl step p).withheld = false) :
    ∀ a ∈ r.answers ((rules.take i).foldl step p).facts, a ∈ (rules.foldl step p).facts := by
  induction rules generalizing p i with
  | nil => exact absurd hi (by simp)
  | cons r0 rest ih =>
    cases i with
    | zero =>
      intro a ha
      have h0 : r0 = r := Option.some.inj hi
      subst h0
      have hc0 : r0.covered p.withheld = false := hc
      apply foldl_facts_mono rest (step p r0)
      rw [step_uncovered hc0]
      exact List.mem_append_right _ ha
    | succ i => exact ih (step p r0) i hi hc

/-- The answers of a row that was not covered at its turn are facts of every longer prefix of the run. -/
theorem run_prefix_answers (rules : List EachRule) (p : Progress) (i j : Nat) (r : EachRule) (hij : i < j)
    (hi : rules[i]? = some r) (hc : r.covered ((rules.take i).foldl step p).withheld = false) :
    ∀ a ∈ r.answers ((rules.take i).foldl step p).facts, a ∈ ((rules.take j).foldl step p).facts := by
  have hi' : (rules.take j)[i]? = some r := by
    rw [List.getElem?_take_of_lt hij]
    exact hi
  have ht : (rules.take j).take i = rules.take i := by
    rw [List.take_take, Nat.min_eq_left (Nat.le_of_lt hij)]
  have hrun := run_answers (rules.take j) p i r hi'
  rw [ht] at hrun
  exact hrun hc

/-- A fact of a prefix of the run was held before the run, or is an answer of an earlier row of the prefix that
was not covered at its turn, over the facts held at that turn. -/
theorem mem_prefix (rules : List EachRule) (p : Progress) (j : Nat) (a : Fact)
    (h : a ∈ ((rules.take j).foldl step p).facts) :
    a ∈ p.facts ∨ ∃ (i : Nat) (r : EachRule), i < j ∧ rules[i]? = some r ∧
      r.covered ((rules.take i).foldl step p).withheld = false ∧
      a ∈ r.answers ((rules.take i).foldl step p).facts := by
  rcases mem_run (rules.take j) p a h with h1 | ⟨i, r, hi, hc, ha⟩
  · exact Or.inl h1
  · by_cases hij : i < j
    · have ht : (rules.take j).take i = rules.take i := by
        rw [List.take_take, Nat.min_eq_left (Nat.le_of_lt hij)]
      rw [List.getElem?_take_of_lt hij] at hi
      rw [ht] at hc ha
      exact Or.inr ⟨i, r, hij, hi, hc, ha⟩
    · rw [List.getElem?_take, ite_eq_right hij] at hi
      exact absurd hi (by simp)

/-- A row that reads a withheld kind is covered. -/
theorem covered_of_withheld {r : EachRule} {withheld : List String} {k : String} (hk : k ∈ r.reads)
    (hw : k ∈ withheld) : r.covered withheld = true := by
  unfold EachRule.covered
  exact List.any_eq_true.2 ⟨k, hk, List.contains_iff_mem.2 hw⟩

/-- Where a row reads the emit kind of an earlier row and is not covered at its turn, the earlier row was not
covered at its own turn. -/
theorem covered_chain (rules : List EachRule) (p : Progress) (i j : Nat) (ri rj : EachRule) (hij : i < j)
    (hi : rules[i]? = some ri) (hj : rules[j]? = some rj) (hread : ri.row.emit ∈ rj.reads)
    (hcj : rj.covered ((rules.take j).foldl step p).withheld = false) :
    ri.covered ((rules.take i).foldl step p).withheld = false := by
  induction rules generalizing p i j with
  | nil => exact absurd hj (by simp)
  | cons r0 rest ih =>
    cases j with
    | zero => exact absurd hij (Nat.not_lt_zero i)
    | succ j =>
      cases i with
      | zero =>
        have h0 : r0 = ri := Option.some.inj hi
        subst h0
        show r0.covered p.withheld = false
        cases hci : r0.covered p.withheld with
        | false => rfl
        | true =>
          have hw : r0.row.emit ∈ ((rest.take j).foldl step (step p r0)).withheld := by
            apply foldl_withheld_mono (rest.take j) (step p r0)
            rw [step_covered hci]
            exact List.mem_append_right _ (List.mem_singleton.2 rfl)
          have hcov : rj.covered ((rest.take j).foldl step (step p r0)).withheld = true :=
            covered_of_withheld hread hw
          exact absurd (hcov.symm.trans hcj) (by decide)
      | succ i => exact ih (step p r0) i j (Nat.lt_of_succ_lt_succ hij) hi hj hcj

/-! ## A fold's reading and a base row's reading -/

/-- A fact that meets the line a table of word rows fires carries that line's word. -/
theorem word_line_meets {ms : List Fact} {i : Nat} {ws : List String} {line : PrecedenceRow} {w : String}
    (hfr : firingRow ms (Fold.rowsFrom i ws) = some line) (hr : line.reason_ref = some w) {m : Fact}
    (hy : allHold line.«when» m = .yes) : m.getV "word" = some w := by
  obtain ⟨_, w', _, -, hline, -, -⟩ := Fold.firingRow_rowsFrom_some ms i ws line hfr
  have hw : w' = w := by
    rw [hline] at hr
    simp only [Fold.wordRow, Option.some.injEq] at hr
    exact hr
  subst hw
  rw [hline] at hy
  exact Fold.meets_wordRow hy

/-- Where a word of a list is not before `w` in it, every word before `w` is before that word. -/
theorem takeWhile_before {ws : List String} {w w' : String} (hw' : w' ∈ ws)
    (hnot : w' ∉ ws.takeWhile (fun x => x != w)) :
    ∀ v ∈ ws.takeWhile (fun x => x != w), v ∈ ws.takeWhile (fun x => x != w') := by
  induction ws with
  | nil => cases hw'
  | cons a ws ih =>
    intro v hv
    by_cases haw : a = w
    · rw [List.takeWhile_cons] at hv
      simp [haw] at hv
    · rw [List.takeWhile_cons] at hv hnot
      simp only [bne_iff_ne, ne_eq, haw, not_false_eq_true, ite_true, List.mem_cons, not_or] at hv hnot
      have haw' : a ≠ w' := fun h => hnot.1 h.symm
      have hin : w' ∈ ws := by
        rcases List.mem_cons.mp hw' with h | h
        · exact absurd h hnot.1
        · exact h
      rw [List.takeWhile_cons]
      simp only [bne_iff_ne, ne_eq, haw', not_false_eq_true, ite_true, List.mem_cons]
      rcases hv with hv | hv
      · exact Or.inl hv
      · exact Or.inr (ih hin hnot.2 v hv)

/-- A fact is clear of the words before `w` in an order: it carries a word, and none of those before `w`. -/
def Clear (ws : List String) (w : String) (x : Fact) : Prop :=
  (∃ y : String, x.getV "word" = some y) ∧ ∀ v ∈ ws.takeWhile (fun y => y != w), x.getV "word" ≠ some v

/-- An answer of a fold with no key that carries the word `w` says: `w` is a word of the fold's table; of the facts
of the fold's relation none carries a word before `w`, each carries a word where a word stands before `w`, a known
one carries `w`, and every expected entry is matched by one of them. -/
theorem fold_read {r : EachRule} {facts : List Fact} {a : Fact} {w : String} {i : Nat} {ws : List String}
    (hkeys : r.keys = []) (htab : r.table.rows = Fold.rowsFrom i ws) (hnd : ws.Nodup)
    (hd : AnswerNamesDistinct r.keys r.stamp r.expects) (hsw : "word" ∉ (stampValues r.stamp).map (·.1))
    (ha : a ∈ r.answers facts) (hw : a.getV "word" = some w) :
    w ∈ ws ∧
    (∀ x ∈ facts, x.kind = r.relation → ∀ v ∈ ws.takeWhile (fun y => y != w), x.getV "word" ≠ some v) ∧
    (ws.takeWhile (fun y => y != w) ≠ [] →
      ∀ x ∈ facts, x.kind = r.relation → ∃ y : String, x.getV "word" = some y) ∧
    (∃ x ∈ facts, x.kind = r.relation ∧ x.status = .known ∧ x.getV "word" = some w) ∧
    (∀ e ∈ r.expects, ∃ x ∈ facts, x.kind = r.relation ∧ e.matchedBy x = true) := by
  rcases mem_answers ha with ⟨g, hg, hga⟩ | hov
  · rw [hkeys, groupsOf_empty_key] at hg
    have hg' := List.mem_singleton.mp hg
    have hmem : g.members = facts.filter (fun f => f.kind == r.relation) := by rw [hg']
    have hst : g.stamp = [] := by rw [hg']
    have hin : ∀ x ∈ facts, x.kind = r.relation → x ∈ g.members := by
      intro x hx hk
      rw [hmem]
      exact List.mem_filter.mpr ⟨hx, beq_iff_eq.mpr hk⟩
    have hout : ∀ x ∈ g.members, x ∈ facts ∧ x.kind = r.relation := by
      intro x hx
      rw [hmem] at hx
      obtain ⟨h1, h2⟩ := List.mem_filter.mp hx
      exact ⟨h1, beq_iff_eq.mp h2⟩
    rw [hga] at hw
    obtain ⟨-, -, hfu, _, line, m, -, hrw, hfr, hm, hmk, hmy, -⟩ := answer_read hd hw
    rw [htab] at hfr
    obtain ⟨hws, hbefore, hcar⟩ := word_table_read hnd hfr hrw
    refine ⟨hws, fun x hx hk v hv => hbefore v hv x (hin x hx hk), fun hne x hx hk => hcar hne x (hin x hx hk),
      ⟨m, (hout m hm).1, (hout m hm).2, hmk, word_line_meets hfr hrw hmy⟩, ?_⟩
    intro e he
    have hag : e.agrees g = true := by
      unfold Expected.agrees
      rw [hst]
      rfl
    obtain ⟨x, hx, hxm⟩ := (firstUnmatched_none_iff r.expects g).mp hfu e he hag
    exact ⟨x, (hout x hx).1, (hout x hx).2, hxm⟩
  · rw [hov, Fold.overCap_word_null r.row r.keys r.stamp r.expects hsw] at hw
    cases hw

/-- Where an answer of a fold with no key is clear of the words before `w0`, and a word stands before `w0`, every
fact of the fold's relation is clear of them. -/
theorem fold_clear {r : EachRule} {facts : List Fact} {a : Fact} {w0 : String} {i : Nat} {ws : List String}
    (hkeys : r.keys = []) (htab : r.table.rows = Fold.rowsFrom i ws) (hnd : ws.Nodup)
    (hd : AnswerNamesDistinct r.keys r.stamp r.expects) (hsw : "word" ∉ (stampValues r.stamp).map (·.1))
    (ha : a ∈ r.answers facts) (hne : ws.takeWhile (fun y => y != w0) ≠ []) (hc : Clear ws w0 a) :
    ∀ x ∈ facts, x.kind = r.relation → Clear ws w0 x := by
  obtain ⟨⟨w, hw⟩, hcl⟩ := hc
  obtain ⟨hmem, hbefore, hcar, -, -⟩ := fold_read hkeys htab hnd hd hsw ha hw
  have hnot : w ∉ ws.takeWhile (fun y => y != w0) := fun hin => hcl w hin hw
  have hsub := takeWhile_before hmem hnot
  have hne' : ws.takeWhile (fun y => y != w) ≠ [] := by
    cases hl : ws.takeWhile (fun y => y != w0) with
    | nil => exact absurd hl hne
    | cons v vs =>
      have hv := hsub v (by rw [hl]; exact List.mem_cons_self)
      intro hnil
      rw [hnil] at hv
      cases hv
  intro x hx hk
  exact ⟨hcar hne' x hx hk, fun v hv => hbefore x hx hk v (hsub v hv)⟩

/-- What a base row's answer that carries the word `w` says of its group `g`. -/
structure GroupRead (r : EachRule) (facts : List Fact) (ik : IdentityKey) (g : EachGroup) (w : String) : Prop where
  group : g ∈ groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ [ik] []
  nullKey : g.nullKey = false
  members : ∀ m ∈ g.members, m ∈ facts ∧ m.kind = r.relation
  key : ∃ s : String, ∀ m ∈ g.members, m.getV ik.field.name = some s
  line : ∃ (i : Nat) (line : PrecedenceRow) (m : Fact), r.table.rows[i]? = some line ∧ line.reason_ref = some w ∧
    m ∈ g.members ∧ m.status = .known ∧ allHold line.«when» m = .yes ∧
    ∀ j : Nat, j < i → ∀ line' : PrecedenceRow, r.table.rows[j]? = some line' →
      ∀ m' ∈ g.members, allHold line'.«when» m' = .no

/-- A group of a row keyed on one field with no expected entry, whose answer carries the word `w`, reads as
`GroupRead` says. -/
theorem group_read_of_word {r : EachRule} {facts : List Fact} {ik : IdentityKey} {g : EachGroup} {w : String}
    (hd : AnswerNamesDistinct r.keys r.stamp r.expects)
    (hg : g ∈ groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ [ik] [])
    (hw : (answerOf r.row r.keys r.table r.stamp r.expects g).getV "word" = some w) :
    GroupRead r facts ik g w := by
  obtain ⟨-, hnk, -, j, line, m, hj, hrw, -, hm, hmk, hmy, hbefore⟩ := answer_read hd hw
  refine ⟨hg, hnk, ?_, group_key_read _ ik g hg hnk, j, line, m, hj, hrw, hm, hmk, hmy, hbefore⟩
  intro m' hm'
  have h1 : m' ∈ facts.filter (fun f => f.kind == r.relation) := group_members_sub _ [ik] [] g hg m' hm'
  obtain ⟨h2, h3⟩ := List.mem_filter.mp h1
  exact ⟨h2, beq_iff_eq.mp h3⟩

/-- An answer of a base row keyed on one field, with no expected entry, that carries the word `w` is the answer of
a group that reads as `GroupRead` says. -/
theorem base_answer_read {r : EachRule} {facts : List Fact} {ik : IdentityKey} {a : Fact} {w : String}
    (hkeys : r.keys = [ik]) (hex : r.expects = []) (hd : AnswerNamesDistinct r.keys r.stamp r.expects)
    (hsw : "word" ∉ (stampValues r.stamp).map (·.1)) (ha : a ∈ r.answers facts) (hw : a.getV "word" = some w) :
    ∃ g : EachGroup, GroupRead r facts ik g w := by
  rcases mem_answers ha with ⟨g, hg, hga⟩ | hov
  · rw [hga] at hw
    rw [hkeys, hex] at hg
    exact ⟨g, group_read_of_word hd hg hw⟩
  · rw [hov, Fold.overCap_word_null r.row r.keys r.stamp r.expects hsw] at hw
    cases hw

/-- Where every answer of a base row keyed on one field, with no expected entry, carries a word, every fact of the
row's relation is a member of a group whose answer carries a word and that reads as `GroupRead` says. -/
theorem base_read {r : EachRule} {facts : List Fact} {ik : IdentityKey}
    (hkeys : r.keys = [ik]) (hex : r.expects = []) (hd : AnswerNamesDistinct r.keys r.stamp r.expects)
    (hsw : "word" ∉ (stampValues r.stamp).map (·.1))
    (hall : ∀ a ∈ r.answers facts, ∃ y : String, a.getV "word" = some y)
    {x : Fact} (hx : x ∈ facts) (hk : x.kind = r.relation) :
    ∃ (g : EachGroup) (a : Fact) (w : String), x ∈ g.members ∧ a ∈ r.answers facts ∧
      a.getV "word" = some w ∧
      GroupRead r facts ik g w := by
  have hcap := within_cap_of_words hsw hall
  have hxf : x ∈ facts.filter (fun f => f.kind == r.relation) := List.mem_filter.mpr ⟨hx, beq_iff_eq.mpr hk⟩
  obtain ⟨g, hg, hxg⟩ := mem_group_of_mem ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ ik x hxf
  have hg' : g ∈ groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects := by
    rw [hkeys, hex]
    exact hg
  have hans := answer_of_group hcap hg'
  obtain ⟨w, hw⟩ := hall _ hans
  exact ⟨g, _, w, hxg, hans, hw, group_read_of_word hd hg hw⟩

/-- A group that reads as `GroupRead` says has at most one member where no two facts of the row's relation read the
same text under the key's field. -/
theorem group_read_single {r : EachRule} {facts : List Fact} {ik : IdentityKey} {g : EachGroup} {w : String}
    (h : GroupRead r facts ik g w)
    (hpw : (facts.filter (fun f => f.kind == r.relation)).Pairwise
      (fun f f' => ¬ ∃ s : String, f.getV ik.field.name = some s ∧ f'.getV ik.field.name = some s)) :
    g.members.length ≤ 1 := by
  exact group_single ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ ik g h.group h.nullKey hpw

/-! ## The document as written and as the rows see it -/

/-- A fact of the document as written stands, at its place, as a fact of the document as the rows see it. -/
theorem seen_of_written : ∀ {written doc : List Fact}, SeenDocument written doc → ∀ {o : Fact}, o ∈ written →
    ∃ s ∈ doc, SeenAs o s
  | [], _, _, _, ho => by cases ho
  | _ :: _, [], h, _, _ => absurd h.1 (Nat.succ_ne_zero _)
  | w :: ws, s :: ss, h, o, ho => by
    rcases List.mem_cons.mp ho with hhead | hrest
    · subst hhead
      exact ⟨s, List.mem_cons_self, h.2 (o, s) List.mem_cons_self⟩
    · have h' : SeenDocument ws ss := ⟨Nat.succ.inj h.1, fun p hp => h.2 p (List.mem_cons_of_mem _ hp)⟩
      obtain ⟨t, ht, hto⟩ := seen_of_written h' hrest
      exact ⟨t, List.mem_cons_of_mem _ ht, hto⟩

/-- The fact the rows see is of the kind of the fact as written. -/
theorem seen_kind {written seen : Fact} (h : SeenAs written seen) : seen.kind = written.kind := by
  obtain ⟨fills, rfl⟩ := h
  rfl

end Assure.RuleSet
