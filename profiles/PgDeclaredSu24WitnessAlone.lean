import profiles.PgDeclaredSu24WitnessFacts

/-! A part of the witness for SU-2, SU-3 and SU-4 (profiles/PgDeclaredSu24Witness.lean, whose opening text
says what the witness is and what it does not establish). This part holds the lemma that takes the grouping
out of the kernel's work: a row's answers over facts no two of which read the same key are one answer a fact,
in the facts' order (`eachAlone`, `answers_alone`); and, at the witness's documents, that the four case rows
answer the facts of `pd.su_case` so, over every list of membership rows (`case_alone`). -/

namespace Assure.PgDeclaredSu24.Witness

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSu24 Assure.PgDeclaredSuperuserJoined
  Assure.PgDeclaredSuperuserCut

/-! ## A row's answers over facts of distinct keys -/

/-- A row's answers taken one fact at a time: for each fact, in the facts' order, the answer for the group whose key
is the fact's captures of the key's fields, with no stamp, the fact as its first member and the fact as its one
member. -/
def eachAlone (r : EachRule) (fs : List Fact) : List Fact :=
  fs.map (fun f => answerOf r.row r.keys r.table r.stamp r.expects
    ⟨r.keys.map (fun ik => f.capture ik.field), [], some f, [f]⟩)

/-- Where the row keys on no stamp field, the key's fields that are no stamp fields are the whole key. -/
theorem valueKeys_of_stampKeys {keys : List IdentityKey} {expects : List Expected}
    (hs : stampKeys keys expects = []) : valueKeys keys expects = keys := by
  unfold valueKeys
  rw [List.filter_eq_self]
  intro ik hik
  have : ik ∉ keys.filter (fun ik => isStampField expects ik.field.name) := by
    intro hm
    have := List.mem_map_of_mem (f := fun ik : IdentityKey => ik.field.name) hm
    unfold stampKeys at hs
    rw [hs] at this
    simp at this
  simp only [List.mem_filter, not_and] at this
  simpa using this hik

/-- The fold of `firstKeys` from a start that holds no key twice, over facts whose keys are new to the start and no
two the same, appends each fact's key in the facts' order. -/
theorem foldKeys_nodup (k : Fact → List (Option String)) :
    ∀ (fs : List Fact) (acc : List (List (Option String))), (acc ++ fs.map k).Nodup →
      fs.foldl (fun acc f => if acc.contains (k f) then acc else acc ++ [k f]) acc = acc ++ fs.map k := by
  intro fs
  induction fs with
  | nil => intro acc _; simp
  | cons x xs ih =>
    intro acc h
    have hx : k x ∉ acc := by
      intro hm
      rw [List.nodup_append] at h
      exact h.2.2 _ hm _ (List.mem_cons_self) rfl
    have hc : acc.contains (k x) = false := by
      simpa using hx
    rw [List.foldl_cons, hc]
    simp only [Bool.false_eq_true, ↓reduceIte]
    rw [ih (acc ++ [k x]) (by simpa using h)]
    simp

/-- Over facts no two of which read the same key, the first keys are each fact's key, in the facts' order. -/
theorem firstKeys_nodup (k : Fact → List (Option String)) (fs : List Fact) (h : (fs.map k).Nodup) :
    firstKeys k fs = fs.map k := by
  unfold firstKeys
  simpa using foldKeys_nodup k fs [] (by simpa using h)

/-- Over facts no two of which read the same key, the facts that read a fact's key are that fact alone. -/
theorem filter_key_single (k : Fact → List (Option String)) :
    ∀ (fs : List Fact), (fs.map k).Nodup → ∀ f ∈ fs, fs.filter (fun g => k g == k f) = [f] := by
  intro fs
  induction fs with
  | nil => intro _ f hf; exact absurd hf List.not_mem_nil
  | cons x xs ih =>
    intro h f hf
    rw [List.map_cons, List.nodup_cons] at h
    rcases List.mem_cons.1 hf with rfl | hf'
    · rw [List.filter_cons_of_pos (by simp), List.filter_eq_nil_iff.2]
      intro g hg hgk
      exact h.1 (List.mem_map.2 ⟨g, hg, beq_iff_eq.1 hgk⟩)
    · have hne : k x ≠ k f := fun he => h.1 (he ▸ List.mem_map_of_mem hf')
      rw [List.filter_cons_of_neg (by simpa using hne)]
      exact ih h.2 f hf'

/-- A list's `filterMap` by a function that gives some value at each of its elements is its map by that value. -/
theorem filterMap_of_some {α β : Type} (F : α → Option β) (G : α → β) :
    ∀ l : List α, (∀ x ∈ l, F x = some (G x)) → l.filterMap F = l.map G
  | [], _ => rfl
  | x :: xs, h => by
    rw [List.filterMap_cons, h x List.mem_cons_self, List.map_cons,
      filterMap_of_some F G xs (fun y hy => h y (List.mem_cons_of_mem _ hy))]

/-- Over facts no two of which read the same key, `groupSetV` with duplicates kept has one group a fact, in the
facts' order: its key the fact's captures of the key's fields, its one member the fact. -/
theorem groupSetV_alone (fs : List Fact) (o : RelOrder) (keys : List IdentityKey)
    (h : (fs.map (fun f => keys.map (fun ik => f.getV ik.field.name))).Nodup) :
    (groupSetV ⟨fs, o⟩ keys keepAllPolicy).groups =
      fs.map (fun f => (⟨keys.map (fun ik => f.capture ik.field), ⟨[f], o⟩⟩ : Group)) := by
  simp only [groupSetV, keepAllPolicy]
  rw [firstKeys_nodup _ fs h, List.filterMap_map]
  refine filterMap_of_some _ _ fs (fun f hf => ?_)
  simp only [Function.comp_apply]
  rw [filter_key_single _ fs h f hf]
  rfl

/-- Where the row keys on no stamp field and on some field, over facts no two of which read the same key, the groups
are one group a fact, in the facts' order: its key the fact's captures of the key's fields, no stamp, the fact as
its first member and the fact as its one member. -/
theorem groupsOf_alone (fs : List Fact) (o : RelOrder) (keys : List IdentityKey) (expects : List Expected)
    (hs : stampKeys keys expects = []) (hk : keys ≠ [])
    (h : (fs.map (fun f => keys.map (fun ik => f.getV ik.field.name))).Nodup) :
    groupsOf ⟨fs, o⟩ keys expects =
      fs.map (fun f => (⟨keys.map (fun ik => f.capture ik.field), [], some f, [f]⟩ : EachGroup)) := by
  have hv := valueKeys_of_stampKeys hs
  unfold groupsOf outerGroups
  rw [hs, hv]
  cases keys with
  | nil => exact absurd rfl hk
  | cons ik ks =>
    simp only []
    rw [groupSetV_alone fs o (ik :: ks) h, List.map_map]
    rfl

/-- **The answers alone**: a row keyed on no stamp field and on some field, over facts each of the kind of its
relation, no two of which read the same key, and no more than its cap, answers one answer a fact, in the facts'
order (`eachAlone`). -/
theorem answers_alone (r : EachRule) (fs : List Fact) (hkind : ∀ f ∈ fs, f.kind = r.relation)
    (hs : stampKeys r.keys r.expects = []) (hv : valueKeys r.keys r.expects ≠ [])
    (hnd : (fs.map (fun f => r.keys.map (fun ik => f.getV ik.field.name))).Nodup) (hcap : fs.length ≤ r.cap) :
    r.answers fs = eachAlone r fs := by
  have hk : r.keys ≠ [] := by rw [← valueKeys_of_stampKeys hs]; exact hv
  have hf : fs.filter (fun f => f.kind == r.relation) = fs :=
    List.filter_eq_self.2 (fun f hf => beq_iff_eq.2 (hkind f hf))
  unfold EachRule.answers decideEach
  rw [hf, groupsOf_alone fs r.order r.keys r.expects hs hk hnd]
  simp only [List.length_map, hcap, ↓reduceIte, List.map_map]
  rfl

/-! ## The four case rows over the facts of `pd.su_case` -/

/-- No two facts of `pd.su_case` of a document of this form read the same role and target. -/
theorem case_keys_nodup (es : List (String × String)) :
    ((caseFacts es).map (fun f => [f.getV "role", f.getV "target"])).Nodup := by
  have hroles : roleNames.Nodup := by decide
  have hroster : roster16.Nodup := by decide
  have hfst : ((roleNames.zip caseShas).map Prod.fst).Nodup := by
    rw [List.map_fst_zip (Nat.le_of_eq caseShas_length)]; exact hroles
  unfold caseFacts
  rw [List.map_flatMap]
  unfold List.Nodup
  rw [List.pairwise_flatMap]
  constructor
  · intro p hp
    have hl : roster16.length ≤ p.2.length := Nat.le_of_eq (caseShas_each p.2 (List.of_mem_zip hp).2)
    have hq : ((roster16.zip p.2).map Prod.fst).Nodup := by rw [List.map_fst_zip hl]; exact hroster
    rw [List.map_map, List.pairwise_map]
    unfold List.Nodup at hq
    rw [List.pairwise_map] at hq
    refine hq.imp (fun hne he => hne ?_)
    simp only [Function.comp_apply] at he
    exact Option.some.inj (List.cons.inj (List.cons.inj he).2).1
  · unfold List.Nodup at hfst
    rw [List.pairwise_map] at hfst
    refine hfst.imp (fun hne x hx y hy he => hne ?_)
    rw [List.map_map] at hx hy
    obtain ⟨q, -, rfl⟩ := List.mem_map.1 hx
    obtain ⟨q', -, rfl⟩ := List.mem_map.1 hy
    exact Option.some.inj (List.cons.inj he).1

/-- A document of this form holds no more facts of `pd.su_case` than the four case rows' cap. -/
theorem caseFacts_length (es : List (String × String)) : (caseFacts es).length ≤ 16384 := by
  simp only [caseFacts, List.length_flatMap, List.length_map, List.length_zip]
  decide

/-- **The case rows alone**: over the facts of `pd.su_case` of a document of this form, for every list of membership
rows, each of the four case rows answers one answer a fact, in the facts' order (`eachAlone`). -/
theorem case_alone (es : List (String × String)) :
    PgDeclaredSuperuser24Rules.rule0.answers (caseFacts es) =
      eachAlone PgDeclaredSuperuser24Rules.rule0 (caseFacts es) ∧
    PgDeclaredSuperuser24Rules.rule1.answers (caseFacts es) =
      eachAlone PgDeclaredSuperuser24Rules.rule1 (caseFacts es) ∧
    PgDeclaredSuperuser24Rules.rule2.answers (caseFacts es) =
      eachAlone PgDeclaredSuperuser24Rules.rule2 (caseFacts es) ∧
    PgDeclaredSuperuser24Rules.rule3.answers (caseFacts es) =
      eachAlone PgDeclaredSuperuser24Rules.rule3 (caseFacts es) :=
  ⟨answers_alone _ _ (caseFacts_kind es) (by decide) (by decide) (case_keys_nodup es) (caseFacts_length es),
   answers_alone _ _ (caseFacts_kind es) (by decide) (by decide) (case_keys_nodup es) (caseFacts_length es),
   answers_alone _ _ (caseFacts_kind es) (by decide) (by decide) (case_keys_nodup es) (caseFacts_length es),
   answers_alone _ _ (caseFacts_kind es) (by decide) (by decide) (case_keys_nodup es) (caseFacts_length es)⟩

end Assure.PgDeclaredSu24.Witness
