import grammar.E1SchedRead

/-! M-E1-SCHED, the scheduler's theorems: the schedule is a permutation of the rows, in STRATA rank order, every
intra-stratum emit→read edge pointing forward, and out of key order only where an edge requires it; it refuses a
misplaced row at `phase`, names only rows on a cycle, and never schedules rows that hold a cycle; caps are carried
unchanged; and the schedule depends on the rows alone, not on the order of the list they come in. Each theorem is
over every row list. -/

namespace Assure.E1Sched

open Assure.Vocab

/-! ## `Row.valid` is the reader's clauses and the scheduler's placement -/

/-- `Row.valid` holds exactly when the reader's clauses (`validClauses`) and the scheduler's placement (`placed`)
hold. -/
theorem valid_iff (r : Vocab.Row) :
    r.valid = true ↔ (∀ c ∈ validClauses, c.2 r = true) ∧ placed r = true := by
  simp only [Vocab.Row.valid, validClauses, placed, List.mem_cons, List.mem_nil_iff, or_false,
    forall_eq_or_imp, forall_eq]
  cases r.cap <;> cases r.coverage_required <;> cases r.question.closureConditional <;>
    simp [and_assoc, and_comm, and_left_comm]

/-! ## The key order -/

theorem keyLt_rank {a b : Row} (h : keyLt a b = true) : a.rank ≤ b.rank := by
  simp [keyLt] at h
  omega

theorem keyLe_total (a b : Row) : (keyLe a b || keyLe b a) = true := by
  simp only [keyLe, keyLt, Bool.or_eq_true, Bool.not_eq_true', Bool.or_eq_false_iff, Bool.and_eq_false_imp,
    beq_iff_eq, decide_eq_false_iff_not, Nat.not_lt]
  omega

theorem keyLe_trans (a b c : Row) (h₁ : keyLe a b = true) (h₂ : keyLe b c = true) : keyLe a c = true := by
  simp only [keyLe, keyLt, Bool.not_eq_true', Bool.or_eq_false_iff, Bool.and_eq_false_imp, beq_iff_eq,
    decide_eq_false_iff_not, Nat.not_lt] at *
  omega

/-- Two rows each `≤` the other agree on the whole key, the place included. -/
theorem keyLe_antisymm {a b : Row} (h₁ : keyLe a b = true) (h₂ : keyLe b a = true) : a.pos = b.pos := by
  simp only [keyLe, keyLt, Bool.not_eq_true', Bool.or_eq_false_iff, Bool.and_eq_false_imp, beq_iff_eq,
    decide_eq_false_iff_not, Nat.not_lt] at *
  omega

theorem insertBy_perm (le : Row → Row → Bool) (x : Row) : ∀ l, (insertBy le x l).Perm (x :: l)
  | [] => List.Perm.refl _
  | y :: ys => by
    unfold insertBy
    split
    · exact List.Perm.refl _
    · exact ((insertBy_perm le x ys).cons y).trans (List.Perm.swap x y ys)

theorem sortBy_perm (le : Row → Row → Bool) : ∀ l, (sortBy le l).Perm l
  | [] => List.Perm.refl _
  | x :: xs => (insertBy_perm le x _).trans ((sortBy_perm le xs).cons x)

theorem insertBy_sorted (x : Row) : ∀ l, l.Pairwise (fun a b => keyLe a b = true) →
    (insertBy keyLe x l).Pairwise (fun a b => keyLe a b = true)
  | [], _ => List.pairwise_singleton _ _
  | y :: ys, h => by
    unfold insertBy
    split
    · rename_i hxy
      refine List.Pairwise.cons (fun z hz => ?_) h
      rcases List.mem_cons.1 hz with rfl | hz
      · exact hxy
      · exact keyLe_trans _ _ _ hxy ((List.pairwise_cons.1 h).1 z hz)
    · rename_i hxy
      have hyx : keyLe y x = true := by
        have := keyLe_total x y
        simp only [Bool.or_eq_true] at this
        rcases this with h' | h'
        · exact absurd h' hxy
        · exact h'
      refine List.Pairwise.cons (fun z hz => ?_) (insertBy_sorted x ys (List.pairwise_cons.1 h).2)
      rcases List.mem_cons.1 ((insertBy_perm keyLe x ys).mem_iff.1 hz) with rfl | hz
      · exact hyx
      · exact (List.pairwise_cons.1 h).1 z hz

theorem sortRows_sorted : ∀ (rows : List Row), (sortRows rows).Pairwise (fun a b => keyLe a b = true)
  | [] => List.Pairwise.nil
  | x :: xs => insertBy_sorted x _ (sortRows_sorted xs)

theorem sortRows_perm (rows : List Row) : (sortRows rows).Perm rows := sortBy_perm keyLe rows

/-! ## `split` and `ready` -/

theorem split_some (p : Row → Bool) (l : List Row) :
    ∀ a x b, split p l = some (a, x, b) → l = a ++ x :: b ∧ p x = true ∧ ∀ y ∈ a, p y = false := by
  induction l with
  | nil => intro a x b h; simp [split] at h
  | cons y ys ih =>
    intro a x b h
    unfold split at h
    cases hy : p y with
    | true =>
      simp only [hy, ↓reduceIte, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl, rfl⟩ := h
      exact ⟨rfl, hy, by simp⟩
    | false =>
      simp only [hy, Bool.false_eq_true, ↓reduceIte] at h
      cases hs : split p ys with
      | none => rw [hs] at h; cases h
      | some t =>
        rw [hs] at h
        obtain ⟨a', x', b'⟩ := t
        simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl, rfl⟩ := h
        obtain ⟨h1, h2, h3⟩ := ih a' x' b' hs
        refine ⟨by rw [h1]; rfl, h2, ?_⟩
        intro z hz
        simp only [List.mem_cons] at hz
        rcases hz with rfl | hz
        · exact hy
        · exact h3 z hz

theorem split_none (p : Row → Bool) (l : List Row) : split p l = none → ∀ y ∈ l, p y = false := by
  induction l with
  | nil => simp
  | cons y ys ih =>
    intro h z hz
    unfold split at h
    cases hy : p y with
    | true => simp [hy] at h
    | false =>
      simp only [hy, Bool.false_eq_true, ↓reduceIte] at h
      cases hs : split p ys with
      | none =>
        simp only [List.mem_cons] at hz
        rcases hz with rfl | hz
        · exact hy
        · exact ih hs z hz
      | some t => rw [hs] at h; cases h

/-- `ready` reads its list only through membership. -/
theorem ready_congr {l₁ l₂ : List Row} (h : ∀ z, z ∈ l₁ ↔ z ∈ l₂) (x : Row) : ready l₁ x = ready l₂ x := by
  unfold ready
  apply Bool.eq_iff_iff.2
  simp only [List.all_eq_true, h]

theorem ready_edge {l : List Row} {x : Row} (h : ready l x = true) : ∀ y ∈ l, edge y x = false := by
  intro y hy
  simp only [ready, List.all_eq_true, Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h
  exact (h y hy).1

theorem ready_rank {l : List Row} {x : Row} (h : ready l x = true) : ∀ y ∈ l, x.rank ≤ y.rank := by
  intro y hy
  simp only [ready, List.all_eq_true, Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h
  exact (h y hy).2

/-! ## The run order: greedy over the ready rows -/

/-- A run order in which each row, when it runs, has nothing left to wait for among the rows from it on, and every
later row with a smaller key was then still waiting. -/
def Greedy : List Row → Prop
  | [] => True
  | x :: post => ready (x :: post) x = true ∧ (∀ y ∈ post, keyLt y x = true → ready (x :: post) y = false) ∧
      Greedy post

theorem kahn_ok (f : Nat) : ∀ (rem out : List Row), kahn f rem = .ok out →
    rem.Pairwise (fun a b => keyLe a b = true) → out.Perm rem ∧ Greedy out := by
  induction f with
  | zero =>
    intro rem out h _
    cases rem with
    | nil => simp [kahn] at h; subst h; exact ⟨List.Perm.refl _, trivial⟩
    | cons r rs => simp [kahn] at h
  | succ f ih =>
    intro rem out h hp
    cases rem with
    | nil => simp [kahn] at h; subst h; exact ⟨List.Perm.refl _, trivial⟩
    | cons r rs =>
      simp only [kahn] at h
      cases hs : split (ready (r :: rs)) (r :: rs) with
      | none => simp only [hs] at h; cases h
      | some t =>
        obtain ⟨a, x, b⟩ := t
        simp only [hs] at h
        obtain ⟨hl, hx, ha⟩ := split_some _ _ a x b hs
        cases hk : kahn f (a ++ b) with
        | error e => rw [hk] at h; cases h
        | ok out' =>
          rw [hk] at h
          cases h
          rw [hl] at hp
          have hp' : (a ++ b).Pairwise (fun a b => keyLe a b = true) :=
            List.Pairwise.sublist ((List.sublist_cons_self x b).append_left a) hp
          obtain ⟨hperm, hg⟩ := ih (a ++ b) out' hk hp'
          have hperm2 : (x :: out').Perm (r :: rs) := by
            rw [hl]
            exact ((hperm.cons x).trans List.perm_middle.symm)
          have hmem : ∀ z, z ∈ x :: out' ↔ z ∈ r :: rs := fun z => hperm2.mem_iff
          refine ⟨hperm2, ?_, ?_, hg⟩
          · rw [ready_congr hmem]; exact hx
          · intro y hy hlt
            rw [ready_congr hmem]
            have hy' : y ∈ a ++ b := hperm.mem_iff.1 hy
            rcases List.mem_append.1 hy' with hya | hyb
            · exact ha y hya
            · have hxb := (List.pairwise_cons.1 (List.pairwise_append.1 hp).2.1).1 y hyb
              simp [keyLe, hlt] at hxb

/-- What a successful schedule is: every row placed, a permutation of the rows, run greedily. -/
theorem scheduleRows_ok {rows out : List Row} (h : scheduleRows rows = .ok out) :
    (∀ r ∈ rows, placed r.v = true) ∧ out.Perm rows ∧ Greedy out := by
  unfold scheduleRows at h
  cases hf : rows.find? (fun r => !placed r.v) with
  | some r => rw [hf] at h; cases h
  | none =>
    rw [hf] at h
    obtain ⟨hperm, hg⟩ := kahn_ok _ _ _ h (sortRows_sorted rows)
    refine ⟨fun r hr => ?_, hperm.trans (sortRows_perm rows), hg⟩
    have := List.find?_eq_none.1 hf r hr
    simpa using this

theorem greedy_suffix : ∀ (pre l : List Row), Greedy (pre ++ l) → Greedy l
  | [], _, h => h
  | _ :: pre, l, h => greedy_suffix pre l h.2.2

/-! ## Theorem 2: permutation, stratum order, edges forward, key order except where an edge requires -/

/-- **The schedule is a permutation of the rows.** -/
theorem schedule_perm {rows out : List Row} (h : scheduleRows rows = .ok out) : out.Perm rows :=
  (scheduleRows_ok h).2.1

/-- **Every intra-stratum emit→read edge points forward**: no row after `b` feeds `b`. -/
theorem schedule_edge_forward {rows out : List Row} (h : scheduleRows rows = .ok out) :
    ∀ pre b post, out = pre ++ b :: post → ∀ a ∈ post, edge a b = false := by
  intro pre b post ho a ha
  have hg := greedy_suffix pre _ (ho ▸ (scheduleRows_ok h).2.2)
  exact ready_edge hg.1 a (List.mem_cons_of_mem _ ha)

/-- The same, pairwise: for `i < j`, the row at `j` does not feed the row at `i`. -/
theorem schedule_edges_pairwise {rows out : List Row} (h : scheduleRows rows = .ok out) :
    out.Pairwise (fun a b => edge b a = false) := by
  have hg := (scheduleRows_ok h).2.2
  clear h
  induction out with
  | nil => exact List.Pairwise.nil
  | cons x post ih =>
    exact List.Pairwise.cons (fun y hy => ready_edge hg.1 y (List.mem_cons_of_mem _ hy)) (ih hg.2.2)

/-- **The schedule runs the strata in STRATA rank order.** -/
theorem schedule_rank_sorted {rows out : List Row} (h : scheduleRows rows = .ok out) :
    out.Pairwise (fun a b => a.rank ≤ b.rank) := by
  have hg := (scheduleRows_ok h).2.2
  clear h
  induction out with
  | nil => exact List.Pairwise.nil
  | cons x post ih =>
    exact List.Pairwise.cons (fun y hy => ready_rank hg.1 y (List.mem_cons_of_mem _ hy)) (ih hg.2.2)

/-- **Key order except where an edge requires otherwise.** When a row `x` runs before a row `y` with a smaller key
(rank, priority, source_order, place), `y` was waiting then: a row not yet run, of `y`'s stratum, emits a fact kind
`y` reads. -/
theorem schedule_key_order {rows out : List Row} (h : scheduleRows rows = .ok out) :
    ∀ pre x post, out = pre ++ x :: post → ∀ y ∈ post, keyLt y x = true →
      ∃ z ∈ x :: post, edge z y = true := by
  intro pre x post ho y hy hlt
  have hg := greedy_suffix pre _ (ho ▸ (scheduleRows_ok h).2.2)
  have hny := hg.2.1 y hy hlt
  have hxr := ready_rank hg.1
  simp only [ready, List.all_eq_false, Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at hny
  obtain ⟨z, hz, hnz⟩ := hny
  refine ⟨z, hz, ?_⟩
  have hyx := keyLt_rank hlt
  have hxz := hxr z hz
  cases he : edge z y
  · exact absurd ⟨he, by omega⟩ hnz
  · rfl

/-- Without edges between them, two rows run in key order. -/
theorem schedule_key_order_free {rows out : List Row} (h : scheduleRows rows = .ok out) :
    ∀ pre x post, out = pre ++ x :: post → ∀ y ∈ post, (∀ z ∈ x :: post, edge z y = false) →
      keyLt y x = false := by
  intro pre x post ho y hy hfree
  cases hlt : keyLt y x
  · rfl
  · obtain ⟨z, hz, he⟩ := schedule_key_order h pre x post ho y hy hlt
    rw [hfree z hz] at he
    cases he

/-! ## Theorem 4: caps -/

/-- **Caps carry unchanged**: every scheduled row is one of the rows given, its cap and cells as they were. -/
theorem schedule_caps {rows out : List Row} (h : scheduleRows rows = .ok out) :
    ∀ r ∈ out, r ∈ rows := fun _ hr => (schedule_perm h).mem_iff.1 hr

/-- The caps, row by row, are a permutation of the caps given. -/
theorem schedule_caps_perm {rows out : List Row} (h : scheduleRows rows = .ok out) :
    (out.map (fun r => (r.pos, r.v.cap))).Perm (rows.map (fun r => (r.pos, r.v.cap))) :=
  (schedule_perm h).map _

/-! ## Theorem 3: the refusals -/

/-- An edge between two rows of a list. -/
def Step (l : List Row) (a b : Row) : Prop := a ∈ l ∧ b ∈ l ∧ edge a b = true

theorem transGen_mono {r s : Row → Row → Prop} (hrs : ∀ a b, r a b → s a b) {a b : Row}
    (h : Relation.TransGen r a b) : Relation.TransGen s a b := by
  induction h with
  | single h => exact .single (hrs _ _ h)
  | tail _ h ih => exact .tail ih (hrs _ _ h)

theorem transGen_step_mem {l : List Row} {a b : Row} (h : Relation.TransGen (Step l) a b) : b ∈ l := by
  cases h with
  | single h => exact h.2.1
  | tail _ h => exact h.2.1

theorem reachIn_sound (L : List Row) (v : Row) (hv : v ∈ L) :
    ∀ k y, y ∈ reachIn L k v → Relation.TransGen (Step L) v y := by
  intro k
  induction k with
  | zero =>
    intro y hy
    simp only [reachIn, List.mem_filter] at hy
    exact .single ⟨hv, hy.1, hy.2⟩
  | succ k ih =>
    intro y hy
    simp only [reachIn, List.mem_append, List.mem_filter, Bool.and_eq_true, List.any_eq_true] at hy
    rcases hy with hy | ⟨hyL, ⟨x, hx, hxy⟩, -⟩
    · exact ih y hy
    · have hvx := ih x hx
      exact .tail hvx ⟨transGen_step_mem hvx, hyL, hxy⟩

/-- A row a cycle refusal names is a row left that reaches, through edges among the rows left, a row at its place. -/
theorem cycleRows_sound (L : List Row) :
    ∀ n ∈ cycleRows L, ∃ v ∈ L, n = (v.pos, v.v.rule_id) ∧
      ∃ w, w.pos = v.pos ∧ Relation.TransGen (Step L) v w := by
  intro n hn
  simp only [cycleRows, List.mem_map] at hn
  obtain ⟨v, hv, rfl⟩ := hn
  have hv' := (sortBy_perm nameLe _).mem_iff.1 hv
  simp only [List.mem_filter] at hv'
  obtain ⟨⟨hvL, -⟩, hcyc⟩ := hv'
  refine ⟨v, hvL, rfl, ?_⟩
  simp only [onCycle, List.any_eq_true, beq_iff_eq] at hcyc
  obtain ⟨w, hw, hpos⟩ := hcyc
  exact ⟨w, hpos, reachIn_sound L v hvL _ w hw⟩

theorem kahn_error (f : Nat) : ∀ (rem : List Row) (e : Refusal), kahn f rem = .error e →
    ∃ L, (∀ z ∈ L, z ∈ rem) ∧ e = .cycle (cycleRows L) := by
  induction f with
  | zero =>
    intro rem e h
    cases rem with
    | nil => simp [kahn] at h
    | cons r rs => simp [kahn] at h; exact ⟨r :: rs, fun z hz => hz, h.symm⟩
  | succ f ih =>
    intro rem e h
    cases rem with
    | nil => simp [kahn] at h
    | cons r rs =>
      simp only [kahn] at h
      cases hs : split (ready (r :: rs)) (r :: rs) with
      | none => simp only [hs, Except.error.injEq] at h; exact ⟨r :: rs, fun z hz => hz, h.symm⟩
      | some t =>
        obtain ⟨a, x, b⟩ := t
        simp only [hs] at h
        obtain ⟨hl, -, -⟩ := split_some _ _ a x b hs
        cases hk : kahn f (a ++ b) with
        | error e' =>
          simp only [hk, Except.error.injEq] at h
          obtain ⟨L, hL, he⟩ := ih (a ++ b) e' hk
          refine ⟨L, fun z hz => ?_, h ▸ he⟩
          rw [hl]
          rcases List.mem_append.1 (hL z hz) with h1 | h1
          · exact List.mem_append_left _ h1
          · exact List.mem_append_right _ (List.mem_cons_of_mem _ h1)
        | ok out' => rw [hk] at h; cases h

/-- **The placement refusal.** The scheduler refuses `.row p c` exactly when `c` is `phase` and the first row, in the
order given, that is not placed (a closure-stratum operator, or coverage_required true, before the closure stratum)
is at place `p`. -/
theorem schedule_phase_iff (rows : List Row) (p : Nat) (c : String) :
    scheduleRows rows = .error (.row p c) ↔
      c = "phase" ∧ ∃ pre r post, rows = pre ++ r :: post ∧ placed r.v = false ∧
        (∀ q ∈ pre, placed q.v = true) ∧ r.pos = p := by
  unfold scheduleRows
  cases hf : rows.find? (fun r => !placed r.v) with
  | some r =>
    obtain ⟨hr, pre, post, hrows, hpre⟩ := List.find?_eq_some_iff_append.1 hf
    simp only [Except.error.injEq, Refusal.row.injEq]
    constructor
    · rintro ⟨rfl, rfl⟩
      exact ⟨rfl, pre, r, post, hrows, by simpa using hr, fun q hq => by simpa using hpre q hq, rfl⟩
    · rintro ⟨rfl, pre', r', post', hrows', hr', hpre', rfl⟩
      have : rows.find? (fun r => !placed r.v) = some r' :=
        List.find?_eq_some_iff_append.2 ⟨by simp [hr'], pre', post', hrows', fun q hq => by simp [hpre' q hq]⟩
      rw [hf] at this
      cases this
      exact ⟨rfl, rfl⟩
  | none =>
    constructor
    · intro h
      obtain ⟨L, -, he⟩ := kahn_error _ _ _ h
      cases he
    · rintro ⟨-, pre, r, post, hrows, hr, -, -⟩
      have := List.find?_eq_none.1 hf r (by rw [hrows]; simp)
      simp [hr] at this

/-- A row is misplaced exactly when its operator is a closure-stratum operator or it has coverage_required true, and
its stratum is before the closure stratum. -/
theorem placed_false_iff (r : Vocab.Row) :
    placed r = false ↔ (r.operation.closureStratum = true ∨ r.coverage_required = true) ∧
      r.phase.rank < Stratum.closure.rank := by
  unfold placed
  cases r.operation.closureStratum <;> cases r.coverage_required <;> simp <;> omega

/-- **A coverage_required row before the closure stratum is refused**, at `phase` (the first misplaced row in the order
given is named, `schedule_phase_iff`). -/
theorem schedule_refuses_coverage (rows : List Row)
    (h : ∃ r ∈ rows, r.v.coverage_required = true ∧ r.v.phase.rank < Stratum.closure.rank) :
    ∃ p, scheduleRows rows = .error (.row p "phase") := by
  unfold scheduleRows
  cases hf : rows.find? (fun r => !placed r.v) with
  | some r => exact ⟨r.pos, rfl⟩
  | none =>
    obtain ⟨r, hr, hc, hlt⟩ := h
    have := List.find?_eq_none.1 hf r hr
    have hp : placed r.v = false := (placed_false_iff r.v).2 ⟨Or.inr hc, hlt⟩
    simp [hp] at this

/-- **The cycle refusal names only rows on a cycle**: each named row is one of the rows, and reaches, through
intra-stratum emit→read edges among the rows, a row at its own place. -/
theorem schedule_cycle_sound (rows : List Row) (ns : List (Nat × String))
    (h : scheduleRows rows = .error (.cycle ns)) :
    ∀ n ∈ ns, ∃ v ∈ rows, n = (v.pos, v.v.rule_id) ∧
      ∃ w, w.pos = v.pos ∧ Relation.TransGen (Step rows) v w := by
  unfold scheduleRows at h
  cases hf : rows.find? (fun r => !placed r.v) with
  | some r => rw [hf] at h; cases h
  | none =>
    rw [hf] at h
    obtain ⟨L, hL, he⟩ := kahn_error _ _ _ h
    cases he
    intro n hn
    obtain ⟨v, hv, rfl, w, hw, hvw⟩ := cycleRows_sound L n hn
    have hsub : ∀ z ∈ L, z ∈ rows := fun z hz => (sortRows_perm rows).mem_iff.1 (hL z hz)
    exact ⟨v, hsub v hv, rfl, w, hw,
      transGen_mono (fun a b hab => ⟨hsub a hab.1, hsub b hab.2.1, hab.2.2⟩) hvw⟩

/-- With distinct places (as `readRows` gives, `readRows_pos`), a named row is on a cycle through itself. -/
theorem schedule_cycle_sound_nodup (rows : List Row) (ns : List (Nat × String))
    (h : scheduleRows rows = .error (.cycle ns)) (hnd : (rows.map (·.pos)).Nodup) :
    ∀ n ∈ ns, ∃ v ∈ rows, n = (v.pos, v.v.rule_id) ∧ Relation.TransGen (Step rows) v v := by
  intro n hn
  obtain ⟨v, hv, hn', w, hw, hvw⟩ := schedule_cycle_sound rows ns h n hn
  have hwm := transGen_step_mem hvw
  have : w = v := by
    clear hn' hvw h hn
    induction rows with
    | nil => simp at hv
    | cons x xs ih =>
      simp only [List.map_cons, List.nodup_cons, List.mem_map] at hnd
      simp only [List.mem_cons] at hv hwm
      rcases hv with rfl | hv <;> rcases hwm with rfl | hwm
      · rfl
      · exact absurd ⟨w, hwm, hw⟩ hnd.1
      · exact absurd ⟨v, hv, hw.symm⟩ hnd.1
      · exact ih hnd.2 hv hwm
  subst this
  exact ⟨w, hv, hn', hvw⟩

/-- A greedy run order holds no cycle among its own rows. -/
theorem greedy_acyclic : ∀ (l : List Row), Greedy l → ∀ c, ¬ Relation.TransGen (Step l) c c
  | [], _, c, h => by have := transGen_step_mem h; simp at this
  | x :: post, hg, c, h => by
    have hx := ready_edge hg.1
    -- no row feeds `x`, so a path among `x :: post` that starts in `post` stays in `post`
    have key : ∀ a b, Relation.TransGen (Step (x :: post)) a b → b ∈ post ∧
        (a ∈ post → Relation.TransGen (Step post) a b) := by
      intro a b hab
      induction hab with
      | @single b hs =>
        have hb : b ∈ post := by
          rcases List.mem_cons.1 hs.2.1 with heq | hb
          · subst heq
            exact absurd hs.2.2 (by rw [hx a hs.1]; simp)
          · exact hb
        exact ⟨hb, fun ha => .single ⟨ha, hb, hs.2.2⟩⟩
      | @tail b c' _ hs ih =>
        have hc : c' ∈ post := by
          rcases List.mem_cons.1 hs.2.1 with heq | hc
          · subst heq
            exact absurd hs.2.2 (by rw [hx b hs.1]; simp)
          · exact hc
        exact ⟨hc, fun ha => .tail (ih.2 ha) ⟨ih.1, hc, hs.2.2⟩⟩
    have hc := (key c c h).1
    exact greedy_acyclic post hg.2.2 c ((key c c h).2 hc)

/-- **A cycle is refused**: rows holding an intra-stratum emit→read cycle are never scheduled. -/
theorem schedule_acyclic {rows out : List Row} (h : scheduleRows rows = .ok out) :
    ∀ c, ¬ Relation.TransGen (Step rows) c c := by
  obtain ⟨-, hperm, hg⟩ := scheduleRows_ok h
  intro c hc
  apply greedy_acyclic out hg c
  exact transGen_mono (fun a b hab => ⟨hperm.mem_iff.2 hab.1, hperm.mem_iff.2 hab.2.1, hab.2.2⟩) hc

/-- **The scheduler refuses** rows holding a misplaced row or a cycle. -/
theorem schedule_refuses (rows : List Row)
    (h : (∃ r ∈ rows, placed r.v = false) ∨ ∃ c, Relation.TransGen (Step rows) c c) :
    ∀ out, scheduleRows rows ≠ .ok out := by
  intro out hok
  rcases h with ⟨r, hr, hp⟩ | ⟨c, hc⟩
  · rw [(scheduleRows_ok hok).1 r hr] at hp; cases hp
  · exact schedule_acyclic hok c hc

/-! ## Theorem 3, the converse: rows placed and acyclic are scheduled -/

/-- A finite non-empty set in which every element has a predecessor holds a cycle. -/
theorem exists_cycle {α : Type} : ∀ (M : List α) (R : α → α → Prop), M ≠ [] → (∀ b ∈ M, ∃ a ∈ M, R a b) →
    ∃ c, Relation.TransGen R c c
  | [], _, hne, _ => absurd rfl hne
  | x :: M', R, _, h => by
    by_cases hxx : R x x
    · exact ⟨x, .single hxx⟩
    by_cases hM' : M' = []
    · subst hM'
      obtain ⟨a, ha, hR⟩ := h x (by simp)
      simp only [List.mem_cons, List.not_mem_nil, or_false] at ha
      subst ha
      exact absurd hR hxx
    -- contract `x`: an edge into `x` followed by an edge out of it is one edge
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
    obtain ⟨c, hc⟩ := exists_cycle M' R' hM' h'
    refine ⟨c, ?_⟩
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

theorem edge_phase {a b : Row} (h : edge a b = true) : a.v.phase = b.v.phase := by
  simp only [edge, Bool.and_eq_true, beq_iff_eq] at h
  exact h.1.1

theorem exists_min_rank : ∀ (l : List Row), l ≠ [] → ∃ m ∈ l, ∀ y ∈ l, m.rank ≤ y.rank
  | [], h => absurd rfl h
  | [x], _ => ⟨x, by simp, by simp⟩
  | x :: y :: l, _ => by
    obtain ⟨m, hm, hmin⟩ := exists_min_rank (y :: l) (by simp)
    by_cases hxm : x.rank ≤ m.rank
    · refine ⟨x, by simp, fun z hz => ?_⟩
      rcases List.mem_cons.1 hz with rfl | hz
      · exact Nat.le_refl _
      · exact Nat.le_trans hxm (hmin z hz)
    · refine ⟨m, List.mem_cons_of_mem _ hm, fun z hz => ?_⟩
      rcases List.mem_cons.1 hz with rfl | hz
      · omega
      · exact hmin z hz

/-- Rows left with no cycle among them hold a row with nothing left to wait for. -/
theorem exists_ready (rem : List Row) (hne : rem ≠ []) (hac : ∀ c, ¬ Relation.TransGen (Step rem) c c) :
    ∃ x ∈ rem, ready rem x = true := by
  obtain ⟨m, hm, hmin⟩ := exists_min_rank rem hne
  let M := rem.filter (fun r => r.rank == m.rank)
  apply Classical.byContradiction
  intro hno
  have hall : ∀ x ∈ rem, ready rem x = false := by
    intro x hx
    cases hr : ready rem x
    · rfl
    · exact absurd ⟨x, hx, hr⟩ hno
  have hpred : ∀ b ∈ M, ∃ a ∈ M, Step rem a b := by
    intro b hb
    simp only [M, List.mem_filter, beq_iff_eq] at hb
    have hnb := hall b hb.1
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
  obtain ⟨c, hc⟩ := exists_cycle M (Step rem) hMne hpred
  exact hac c hc

theorem step_mono {l₁ l₂ : List Row} (h : ∀ z ∈ l₁, z ∈ l₂) {a b : Row} (hab : Step l₁ a b) : Step l₂ a b :=
  ⟨h a hab.1, h b hab.2.1, hab.2.2⟩

theorem kahn_complete : ∀ (n : Nat) (rem : List Row), rem.length = n →
    (∀ c, ¬ Relation.TransGen (Step rem) c c) → ∃ out, kahn n rem = .ok out := by
  intro n
  induction n with
  | zero =>
    intro rem hl _
    cases rem with
    | nil => exact ⟨[], by simp [kahn]⟩
    | cons r rs => simp at hl
  | succ n ih =>
    intro rem hl hac
    cases rem with
    | nil => simp at hl
    | cons r rs =>
      obtain ⟨x0, hx0, hr0⟩ := exists_ready (r :: rs) (by simp) hac
      cases hs : split (ready (r :: rs)) (r :: rs) with
      | none => have := split_none _ _ hs x0 hx0; rw [hr0] at this; cases this
      | some t =>
        obtain ⟨a, x, b⟩ := t
        obtain ⟨hl', -, -⟩ := split_some _ _ a x b hs
        have hsub : ∀ z ∈ a ++ b, z ∈ r :: rs := by
          intro z hz
          rw [hl']
          rcases List.mem_append.1 hz with h1 | h1
          · exact List.mem_append_left _ h1
          · exact List.mem_append_right _ (List.mem_cons_of_mem _ h1)
        have hlen : (a ++ b).length = n := by
          have := congrArg List.length hl'
          simp at this hl
          simp
          omega
        obtain ⟨out', hout'⟩ := ih (a ++ b) hlen
          (fun c hc => hac c (transGen_mono (fun _ _ h => step_mono hsub h) hc))
        exact ⟨x :: out', by simp [kahn, hs, hout']⟩

/-- **Completeness of the refusals**: rows all placed and holding no intra-stratum emit→read cycle are scheduled. -/
theorem schedule_complete (rows : List Row) (hpl : ∀ r ∈ rows, placed r.v = true)
    (hac : ∀ c, ¬ Relation.TransGen (Step rows) c c) : ∃ out, scheduleRows rows = .ok out := by
  have hf : rows.find? (fun r => !placed r.v) = none :=
    List.find?_eq_none.2 (fun r hr => by simp [hpl r hr])
  have hmem : ∀ z ∈ sortRows rows, z ∈ rows := fun z hz => (sortRows_perm rows).mem_iff.1 hz
  obtain ⟨out, hout⟩ := kahn_complete rows.length (sortRows rows) (sortRows_perm rows).length_eq
    (fun c hc => hac c (transGen_mono (fun _ _ h => step_mono hmem h) hc))
  exact ⟨out, by unfold scheduleRows; rw [hf]; exact hout⟩

/-- **Theorem 3.** The scheduler refuses exactly when a row is placed before the closure stratum against its
operator or its coverage_required, or the rows hold an intra-stratum emit→read cycle. -/
theorem schedule_refuses_iff (rows : List Row) :
    (∀ out, scheduleRows rows ≠ .ok out) ↔
      (∃ r ∈ rows, placed r.v = false) ∨ ∃ c, Relation.TransGen (Step rows) c c := by
  constructor
  · intro h
    apply Classical.byContradiction
    intro hno
    have hpl : ∀ r ∈ rows, placed r.v = true := by
      intro r hr
      cases hp : placed r.v
      · exact absurd (Or.inl ⟨r, hr, hp⟩) hno
      · rfl
    have hac : ∀ c, ¬ Relation.TransGen (Step rows) c c := fun c hc => hno (Or.inr ⟨c, hc⟩)
    obtain ⟨out, hout⟩ := schedule_complete rows hpl hac
    exact h out hout
  · exact schedule_refuses rows

/-! ## Theorem 5: the schedule depends on the rows, not on the order of their list -/

theorem nodup_map_inj {f : Row → Nat} : ∀ {l : List Row}, (l.map f).Nodup → ∀ {a b}, a ∈ l → b ∈ l → f a = f b → a = b
  | [], _, _, _, ha, _, _ => by simp at ha
  | x :: xs, hnd, a, b, ha, hb, hab => by
    simp only [List.map_cons, List.nodup_cons, List.mem_map] at hnd
    simp only [List.mem_cons] at ha hb
    rcases ha with rfl | ha <;> rcases hb with rfl | hb
    · rfl
    · exact absurd ⟨b, hb, hab.symm⟩ hnd.1
    · exact absurd ⟨a, ha, hab⟩ hnd.1
    · exact nodup_map_inj hnd.2 ha hb hab

/-- Two key-sorted permutations of rows at distinct places are the same list. -/
theorem sorted_unique : ∀ {l₁ l₂ : List Row}, l₁.Perm l₂ → l₁.Pairwise (fun a b => keyLe a b = true) →
    l₂.Pairwise (fun a b => keyLe a b = true) → (l₁.map (·.pos)).Nodup → l₁ = l₂
  | [], l₂, hp, _, _, _ => List.Perm.nil_eq hp
  | a :: l₁, [], hp, _, _, _ => absurd hp.length_eq (by simp)
  | a :: l₁, b :: l₂, hp, h₁, h₂, hnd => by
    have hb : b ∈ a :: l₁ := hp.mem_iff.2 (by simp)
    have ha : a ∈ b :: l₂ := hp.mem_iff.1 (by simp)
    have hab : keyLe a b = true := by
      rcases List.mem_cons.1 hb with rfl | hb
      · simp [keyLe, keyLt]
      · exact (List.pairwise_cons.1 h₁).1 b hb
    have hba : keyLe b a = true := by
      rcases List.mem_cons.1 ha with rfl | ha
      · simp [keyLe, keyLt]
      · exact (List.pairwise_cons.1 h₂).1 a ha
    have heq : a = b := nodup_map_inj hnd (by simp) hb (keyLe_antisymm hab hba)
    subst heq
    have hp' := hp.cons_inv
    rw [sorted_unique hp' (List.pairwise_cons.1 h₁).2 (List.pairwise_cons.1 h₂).2
      (List.nodup_cons.1 (by simpa using hnd)).2]

/-- **Determinism under permutation.** Rows at distinct places, all placed, schedule the same (the same run order, or
the same refusal) whatever the order of the list they are given in: the order key ends in the place, so the list's
order never decides a tie. (Unplaced rows are refused at `phase` in either order, `schedule_phase_iff`; which row is
named is the first in the order given.) -/
theorem schedule_perm_invariant {rows₁ rows₂ : List Row} (hp : rows₁.Perm rows₂)
    (hnd : (rows₁.map (·.pos)).Nodup) (hpl : ∀ r ∈ rows₁, placed r.v = true) :
    scheduleRows rows₁ = scheduleRows rows₂ := by
  have hf₁ : rows₁.find? (fun r => !placed r.v) = none :=
    List.find?_eq_none.2 (fun r hr => by simp [hpl r hr])
  have hf₂ : rows₂.find? (fun r => !placed r.v) = none :=
    List.find?_eq_none.2 (fun r hr => by simp [hpl r (hp.mem_iff.2 hr)])
  have hs : sortRows rows₁ = sortRows rows₂ :=
    sorted_unique ((sortRows_perm rows₁).trans (hp.trans (sortRows_perm rows₂).symm)) (sortRows_sorted rows₁)
      (sortRows_sorted rows₂) (((sortRows_perm rows₁).map (·.pos)).nodup_iff.2 hnd)
  unfold scheduleRows
  rw [hf₁, hf₂, hs, hp.length_eq]

end Assure.E1Sched
