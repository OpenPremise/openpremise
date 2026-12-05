import grammar.E1SchedLoad

/-! M-E1-SCHED, the cycle refusal names at least one row: over rows at distinct places (as every load's rows are),
the search `reachIn` saturates within as many steps as there are rows, so a row on a cycle is found on it, and a
stuck stratum always holds such a row. -/

namespace Assure.E1Sched

open Assure.Vocab

/-! ## `reachIn` saturates -/

/-- A set of rows is closed when every edge out of it lands at a place it holds. -/
def Closed (L S : List Row) : Prop := ∀ x ∈ S, ∀ y ∈ L, edge x y = true → ∃ y' ∈ S, y'.pos = y.pos

theorem reachIn_sub (L : List Row) (v : Row) : ∀ k, ∀ y ∈ reachIn L k v, y ∈ L
  | 0, y, hy => by simp only [reachIn, List.mem_filter] at hy; exact hy.1
  | k + 1, y, hy => by
    simp only [reachIn, List.mem_append, List.mem_filter] at hy
    rcases hy with hy | hy
    · exact reachIn_sub L v k y hy
    · exact hy.1

theorem reachIn_nodup (L : List Row) (v : Row) (hnd : (L.map (·.pos)).Nodup) :
    ∀ k, ((reachIn L k v).map (·.pos)).Nodup
  | 0 => by
    simp only [reachIn]
    exact hnd.sublist (List.filter_sublist.map _)
  | k + 1 => by
    simp only [reachIn, List.map_append]
    refine List.nodup_append.2 ⟨reachIn_nodup L v hnd k, hnd.sublist (List.filter_sublist.map _), ?_⟩
    intro a ha b hb hab
    simp only [List.mem_map, List.mem_filter, Bool.and_eq_true, Bool.not_eq_true', List.any_eq_false,
      beq_iff_eq] at ha hb
    obtain ⟨x, hx, rfl⟩ := ha
    obtain ⟨_, ⟨-, -, hy⟩, rfl⟩ := hb
    exact hy x hx hab

theorem reachIn_mono (L : List Row) (v : Row) : ∀ k, ∀ y ∈ reachIn L k v, y ∈ reachIn L (k + 1) v := by
  intro k y hy
  simp only [reachIn, List.mem_append]
  exact Or.inl hy

theorem reachIn_mono_le (L : List Row) (v : Row) (k : Nat) : ∀ n, ∀ y ∈ reachIn L k v, y ∈ reachIn L (k + n) v
  | 0, _, hy => hy
  | n + 1, y, hy => reachIn_mono L v (k + n) y (reachIn_mono_le L v k n y hy)

/-- Each step either adds a row or finds the set closed (and then it stays). -/
theorem reachIn_grow (L : List Row) (v : Row) (k : Nat) :
    Closed L (reachIn L k v) ∨ (reachIn L k v).length + 1 ≤ (reachIn L (k + 1) v).length := by
  let s := reachIn L k v
  let new := L.filter (fun y => s.any (edge · y) && !s.any (·.pos == y.pos))
  have hdef : reachIn L (k + 1) v = s ++ new := rfl
  cases hnew : new with
  | nil =>
    left
    intro x hx y hy he
    have hny : y ∉ new := by rw [hnew]; simp
    have hany : s.any (edge · y) = true := List.any_eq_true.2 ⟨x, hx, he⟩
    cases hpos : s.any (·.pos == y.pos) with
    | true =>
      obtain ⟨y', hy', hp⟩ := List.any_eq_true.1 hpos
      exact ⟨y', hy', by simpa using hp⟩
    | false =>
      exact absurd (List.mem_filter.2 ⟨hy, by simp [hany, hpos]⟩) hny
  | cons a as =>
    right
    rw [hdef, hnew]
    simp only [List.length_append, List.length_cons, s]
    omega

theorem closed_step (L : List Row) (v : Row) (k : Nat) (h : Closed L (reachIn L k v)) :
    reachIn L (k + 1) v = reachIn L k v := by
  show reachIn L k v ++ L.filter _ = reachIn L k v
  rw [List.filter_eq_nil_iff.2, List.append_nil]
  intro y hy
  simp only [Bool.and_eq_true, Bool.not_eq_true', List.any_eq_true, not_and, Bool.not_eq_false,
    List.any_eq_true, beq_iff_eq]
  intro ⟨x, hx, he⟩
  obtain ⟨y', hy', hp⟩ := h x hx y hy he
  exact ⟨y', hy', hp⟩

theorem reachIn_closed_or_long (L : List Row) (v : Row) : ∀ k,
    Closed L (reachIn L k v) ∨ k + 1 ≤ (reachIn L k v).length
  | 0 => by
    cases h : reachIn L 0 v with
    | nil => left; intro x hx; simp at hx
    | cons a as => right; simp
  | k + 1 => by
    rcases reachIn_closed_or_long L v k with hc | hl
    · left
      rw [closed_step L v k hc]
      exact hc
    · rcases reachIn_grow L v k with hc | hg
      · left
        rw [closed_step L v k hc]
        exact hc
      · right
        omega

/-- Within as many steps as there are rows, the reached set is closed. -/
theorem reachIn_saturates (L : List Row) (v : Row) (hnd : (L.map (·.pos)).Nodup) :
    Closed L (reachIn L L.length v) := by
  rcases reachIn_closed_or_long L v L.length with hc | hl
  · exact hc
  · have hle : ((reachIn L L.length v).map (·.pos)).length ≤ (L.map (·.pos)).length :=
      List.Nodup.length_le_of_subset (reachIn_nodup L v hnd _) (by
        intro p hp
        simp only [List.mem_map] at hp ⊢
        obtain ⟨y, hy, rfl⟩ := hp
        exact ⟨y, reachIn_sub L v _ y hy, rfl⟩)
    simp only [List.length_map] at hle
    omega

/-- Over rows at distinct places, a row on a cycle is found on it. -/
theorem onCycle_complete (L : List Row) (v : Row) (hnd : (L.map (·.pos)).Nodup)
    (h : Relation.TransGen (Step L) v v) : onCycle L v = true := by
  have hcl := reachIn_saturates L v hnd
  have key : ∀ w, Relation.TransGen (Step L) v w → w ∈ reachIn L L.length v := by
    intro w hw
    induction hw with
    | @single b hs =>
      have : b ∈ reachIn L 0 v := by simp only [reachIn, List.mem_filter]; exact ⟨hs.2.1, hs.2.2⟩
      simpa using reachIn_mono_le L v 0 L.length _ this
    | tail _ hs ih =>
      obtain ⟨y', hy', hp⟩ := hcl _ ih _ hs.2.1 hs.2.2
      have := nodup_map_inj hnd (reachIn_sub L v _ y' hy') hs.2.1 hp
      rw [← this]
      exact hy'
  simp only [onCycle, List.any_eq_true, beq_iff_eq]
  exact ⟨v, key v h, rfl⟩

/-! ## A stuck stratum holds a row on a cycle -/

theorem exists_cycle_mem {α : Type} : ∀ (M : List α) (R : α → α → Prop), M ≠ [] → (∀ b ∈ M, ∃ a ∈ M, R a b) →
    ∃ c ∈ M, Relation.TransGen R c c
  | [], _, hne, _ => absurd rfl hne
  | x :: M', R, _, h => by
    by_cases hxx : R x x
    · exact ⟨x, by simp, .single hxx⟩
    by_cases hM' : M' = []
    · subst hM'
      obtain ⟨a, ha, hR⟩ := h x (by simp)
      simp only [List.mem_cons, List.not_mem_nil, or_false] at ha
      subst ha
      exact absurd hR hxx
    let R' : α → α → Prop := fun a b => R a b ∨ (R a x ∧ R x b)
    have h' : ∀ b ∈ M', ∃ a ∈ M', R' a b := by
      intro b hb
      obtain ⟨a, ha, hab⟩ := h b (List.mem_cons_of_mem _ hb)
      rcases List.mem_cons.1 ha with hax | ha'
      · subst hax
        obtain ⟨z, hz, hzx⟩ := h a (by simp)
        rcases List.mem_cons.1 hz with hzx' | hz'
        · subst hzx'; exact absurd hzx hxx
        · exact ⟨z, hz', Or.inr ⟨hzx, hab⟩⟩
      · exact ⟨a, ha', Or.inl hab⟩
    obtain ⟨c, hcM, hc⟩ := exists_cycle_mem M' R' hM' h'
    refine ⟨c, List.mem_cons_of_mem _ hcM, ?_⟩
    have expand : ∀ a b, Relation.TransGen R' a b → Relation.TransGen R a b := by
      intro a b hab
      induction hab with
      | single h => rcases h with h | ⟨h₁, h₂⟩
                    · exact .single h
                    · exact .tail (.single h₁) h₂
      | tail _ h ih => rcases h with h | ⟨h₁, h₂⟩
                       · exact .tail ih h
                       · exact .tail (.tail ih h₁) h₂
    exact expand c c hc

/-- Rows left none of which is ready hold, in the earliest stratum left, a row on a cycle among them. -/
theorem stuck_cycle (rem : List Row) (hne : rem ≠ []) (hno : ∀ x ∈ rem, ready rem x = false) :
    ∃ c ∈ rem, (∀ y ∈ rem, c.rank ≤ y.rank) ∧ Relation.TransGen (Step rem) c c := by
  obtain ⟨m, hm, hmin⟩ := exists_min_rank rem hne
  let M := rem.filter (fun r => r.rank == m.rank)
  have hpred : ∀ b ∈ M, ∃ a ∈ M, Step rem a b := by
    intro b hb
    simp only [M, List.mem_filter, beq_iff_eq] at hb
    have hnb := hno b hb.1
    simp only [ready, List.all_eq_false, Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at hnb
    obtain ⟨a, ha, hna⟩ := hnb
    have he : edge a b = true := by
      cases he : edge a b
      · exact absurd ⟨he, by have := hmin a ha; omega⟩ hna
      · rfl
    have hra : a.rank = m.rank := by
      have := edge_phase he
      simp only [Row.rank, this]
      exact hb.2
    exact ⟨a, by simp [M, ha, hra], ha, hb.1, he⟩
  have hMne : M ≠ [] := by
    intro hM
    have : m ∈ M := by simp [M, hm]
    rw [hM] at this
    simp at this
  obtain ⟨c, hcM, hc⟩ := exists_cycle_mem M (Step rem) hMne hpred
  simp only [M, List.mem_filter, beq_iff_eq] at hcM
  exact ⟨c, hcM.1, fun y hy => by rw [hcM.2]; exact hmin y hy, hc⟩

theorem kahn_cycle_nonempty : ∀ (f : Nat) (rem : List Row) (ns : List (Nat × String)), rem.length ≤ f →
    (rem.map (·.pos)).Nodup → kahn f rem = .error (.cycle ns) → ns ≠ [] := by
  intro f
  induction f with
  | zero =>
    intro rem ns hl _ h
    cases rem with
    | nil => simp [kahn] at h
    | cons r rs => simp at hl
  | succ f ih =>
    intro rem ns hl hnd h
    cases rem with
    | nil => simp [kahn] at h
    | cons r rs =>
      simp only [kahn] at h
      cases hs : split (ready (r :: rs)) (r :: rs) with
      | none =>
        simp only [hs, Except.error.injEq, Refusal.cycle.injEq] at h
        subst h
        obtain ⟨c, hc, hmin, hcyc⟩ := stuck_cycle (r :: rs) (by simp) (split_none _ _ hs)
        have hon := onCycle_complete (r :: rs) c hnd hcyc
        have hin : c ∈ sortBy nameLe (((r :: rs).filter
            (fun r' => (r :: rs).all (fun y => decide (r'.rank ≤ y.rank)))).filter (onCycle (r :: rs))) := by
          apply (sortBy_perm nameLe _).mem_iff.2
          simp only [List.mem_filter, List.all_eq_true, decide_eq_true_eq]
          exact ⟨⟨hc, hmin⟩, hon⟩
        intro hnil
        simp only [cycleRows, List.map_eq_nil_iff] at hnil
        rw [hnil] at hin
        simp at hin
      | some t =>
        obtain ⟨a, x, b⟩ := t
        simp only [hs] at h
        obtain ⟨hl', -, -⟩ := split_some _ _ a x b hs
        cases hk : kahn f (a ++ b) with
        | error e' =>
          simp only [hk, Except.error.injEq] at h
          subst h
          have hlen : (a ++ b).length ≤ f := by
            have := congrArg List.length hl'
            simp at this hl
            simp
            omega
          have hnd' : ((a ++ b).map (·.pos)).Nodup := by
            rw [hl'] at hnd
            exact hnd.sublist (((List.sublist_cons_self x b).append_left a).map _)
          exact ih (a ++ b) ns hlen hnd' hk
        | ok out' => simp [hk] at h

/-- **The cycle refusal names at least one row**, over rows at distinct places. -/
theorem schedule_cycle_nonempty (rows : List Row) (ns : List (Nat × String)) (hnd : (rows.map (·.pos)).Nodup)
    (h : scheduleRows rows = .error (.cycle ns)) : ns ≠ [] := by
  unfold scheduleRows at h
  cases hf : rows.find? (fun r => !placed r.v) with
  | some r => rw [hf] at h; cases h
  | none =>
    rw [hf] at h
    exact kahn_cycle_nonempty rows.length (sortRows rows) ns (Nat.le_of_eq (sortRows_perm rows).length_eq)
      (((sortRows_perm rows).map (·.pos)).nodup_iff.2 hnd) h

/-- **A load's cycle refusal names at least one row, each on a cycle through itself.** -/
theorem load_cycle (V : Vocabulary) (rs : List RawRow) (ns : List (Nat × String))
    (h : load V rs = .error (.cycle ns)) :
    ∃ rows, readRows V rs = .ok rows ∧ ns ≠ [] ∧
      ∀ n ∈ ns, ∃ v ∈ rows, n = (v.pos, v.v.rule_id) ∧ Relation.TransGen (Step rows) v v := by
  unfold load at h
  cases hr : readRows V rs with
  | error e =>
    rw [hr] at h
    cases h
    obtain ⟨i, hi, c, he, -⟩ := (readRows_error_iff V rs _).1 hr
    cases he
  | ok rows =>
    rw [hr] at h
    have hnd := (readRows_pos hr).2
    exact ⟨rows, rfl, schedule_cycle_nonempty rows ns hnd h, schedule_cycle_sound_nodup rows ns h hnd⟩

/-! ## The cycle refusal names every row on a cycle in the earliest stratum holding one -/

/-- With no edge into `x`, a path among `x :: L` that starts in `L` stays in `L`. -/
theorem transGen_drop (x : Row) (L : List Row) (hx : ∀ y ∈ x :: L, edge y x = false) :
    ∀ a b, Relation.TransGen (Step (x :: L)) a b → b ∈ L ∧ (a ∈ L → Relation.TransGen (Step L) a b) := by
  intro a b hab
  induction hab with
  | @single b hs =>
    have hb : b ∈ L := by
      rcases List.mem_cons.1 hs.2.1 with heq | hb
      · subst heq
        exact absurd hs.2.2 (by rw [hx a hs.1]; simp)
      · exact hb
    exact ⟨hb, fun ha => .single ⟨ha, hb, hs.2.2⟩⟩
  | @tail b c' _ hs ih =>
    have hc : c' ∈ L := by
      rcases List.mem_cons.1 hs.2.1 with heq | hc
      · subst heq
        exact absurd hs.2.2 (by rw [hx b hs.1]; simp)
      · exact hc
    exact ⟨hc, fun ha => .tail (ih.2 ha) ⟨ih.1, hc, hs.2.2⟩⟩

theorem kahn_cycle_complete (rows : List Row) : ∀ (f : Nat) (rem : List Row) (ns : List (Nat × String)),
    rem.length ≤ f → (rem.map (·.pos)).Nodup → (∀ z ∈ rem, z ∈ rows) →
    (∀ c, Relation.TransGen (Step rows) c c → Relation.TransGen (Step rem) c c) →
    kahn f rem = .error (.cycle ns) →
    ∀ v, Relation.TransGen (Step rows) v v → (∀ w, Relation.TransGen (Step rows) w w → v.rank ≤ w.rank) →
      (v.pos, v.v.rule_id) ∈ ns := by
  intro f
  induction f with
  | zero =>
    intro rem ns hl _ _ _ h
    cases rem with
    | nil => simp [kahn] at h
    | cons r rs => simp at hl
  | succ f ih =>
    intro rem ns hl hnd hsub hJ h v hv hmin
    cases rem with
    | nil => simp [kahn] at h
    | cons r rs =>
      simp only [kahn] at h
      cases hs : split (ready (r :: rs)) (r :: rs) with
      | none =>
        simp only [hs, Except.error.injEq, Refusal.cycle.injEq] at h
        subst h
        have hvr := hJ v hv
        have hvm : v ∈ r :: rs := transGen_step_mem hvr
        obtain ⟨c, hc, hcmin, hcyc⟩ := stuck_cycle (r :: rs) (by simp) (split_none _ _ hs)
        have hvc : v.rank ≤ c.rank :=
          hmin c (transGen_mono (fun _ _ hab => step_mono hsub hab) hcyc)
        have hon := onCycle_complete (r :: rs) v hnd hvr
        simp only [cycleRows, List.mem_map]
        refine ⟨v, (sortBy_perm nameLe _).mem_iff.2 ?_, rfl⟩
        simp only [List.mem_filter, List.all_eq_true, decide_eq_true_eq]
        exact ⟨⟨hvm, fun y hy => Nat.le_trans hvc (hcmin y hy)⟩, hon⟩
      | some t =>
        obtain ⟨a, x, b⟩ := t
        simp only [hs] at h
        obtain ⟨hl', hx, -⟩ := split_some _ _ a x b hs
        cases hk : kahn f (a ++ b) with
        | error e' =>
          simp only [hk, Except.error.injEq] at h
          subst h
          have hlen : (a ++ b).length ≤ f := by
            have := congrArg List.length hl'
            simp at this hl
            simp
            omega
          have hnd' : ((a ++ b).map (·.pos)).Nodup := by
            rw [hl'] at hnd
            exact hnd.sublist (((List.sublist_cons_self x b).append_left a).map _)
          have hmem : ∀ z, z ∈ r :: rs ↔ z ∈ x :: (a ++ b) := by
            intro z
            rw [hl']
            exact List.perm_middle.mem_iff
          have hsub' : ∀ z ∈ a ++ b, z ∈ rows := fun z hz => hsub z ((hmem z).2 (List.mem_cons_of_mem _ hz))
          have hxe : ∀ y ∈ x :: (a ++ b), edge y x = false := fun y hy => ready_edge hx y ((hmem y).2 hy)
          have hJ' : ∀ c, Relation.TransGen (Step rows) c c → Relation.TransGen (Step (a ++ b)) c c := by
            intro c hc
            have h1 := transGen_mono (s := Step (x :: (a ++ b)))
              (fun p q hpq => ⟨(hmem p).1 hpq.1, (hmem q).1 hpq.2.1, hpq.2.2⟩) (hJ c hc)
            have h2 := transGen_drop x (a ++ b) hxe c c h1
            exact h2.2 h2.1
          exact ih (a ++ b) ns hlen hnd' hsub' hJ' hk v hv hmin
        | ok out' => simp [hk] at h

/-- **The cycle refusal names every row on a cycle in the earliest stratum holding a cycle**, over rows at distinct
places; with `schedule_cycle_sound_nodup` (each named row is on a cycle) these are the rows it names. -/
theorem schedule_cycle_complete (rows : List Row) (ns : List (Nat × String)) (hnd : (rows.map (·.pos)).Nodup)
    (h : scheduleRows rows = .error (.cycle ns)) :
    ∀ v ∈ rows, Relation.TransGen (Step rows) v v →
      (∀ w ∈ rows, Relation.TransGen (Step rows) w w → v.rank ≤ w.rank) → (v.pos, v.v.rule_id) ∈ ns := by
  intro v _ hv hmin
  unfold scheduleRows at h
  cases hf : rows.find? (fun r => !placed r.v) with
  | some r => rw [hf] at h; cases h
  | none =>
    rw [hf] at h
    have hmem : ∀ z, z ∈ sortRows rows ↔ z ∈ rows := fun z => (sortRows_perm rows).mem_iff
    exact kahn_cycle_complete rows rows.length (sortRows rows) ns (Nat.le_of_eq (sortRows_perm rows).length_eq)
      (((sortRows_perm rows).map (·.pos)).nodup_iff.2 hnd) (fun z hz => (hmem z).1 hz)
      (fun c hc => transGen_mono (s := Step (sortRows rows))
        (fun p q hpq => ⟨(hmem p).2 hpq.1, (hmem q).2 hpq.2.1, hpq.2.2⟩) hc) h v hv
      (fun w hw => hmin w (transGen_step_mem hw) hw)

/-- **A load's cycle refusal, exactly**: it names at least one row, every named row is on a cycle through itself, and
every row on a cycle in the earliest stratum holding a cycle is named. -/
theorem load_cycle_exact (V : Vocabulary) (rs : List RawRow) (ns : List (Nat × String))
    (h : load V rs = .error (.cycle ns)) :
    ∃ rows, readRows V rs = .ok rows ∧ ns ≠ [] ∧
      (∀ n ∈ ns, ∃ v ∈ rows, n = (v.pos, v.v.rule_id) ∧ Relation.TransGen (Step rows) v v) ∧
      (∀ v ∈ rows, Relation.TransGen (Step rows) v v →
        (∀ w ∈ rows, Relation.TransGen (Step rows) w w → v.rank ≤ w.rank) → (v.pos, v.v.rule_id) ∈ ns) := by
  obtain ⟨rows, hr, hne, hsound⟩ := load_cycle V rs ns h
  have hs : scheduleRows rows = .error (.cycle ns) := by
    unfold load at h
    rw [hr] at h
    exact h
  exact ⟨rows, hr, hne, hsound, schedule_cycle_complete rows ns (readRows_pos hr).2 hs⟩

end Assure.E1Sched
