import grammar.E1SchedCycle

/-! M-E1-SCHED, document order. Whether a profile reads does not depend on the order of its rows: a row's checks read
the rows before it only through rule_id's uniqueness within its profile, so reading succeeds exactly when every row
passes its own checks and no two rows share (profile, rule_id), both order-free. And when no two rows tie on (rank,
priority, source_order), every order of the document's rows runs the same rows in the same order: the place a row was
read at, the only thing the order changes, then never decides. -/

namespace Assure.E1Sched

open Assure.Vocab

/-- A row's checks that read no other row: the shape, the column constraints and `Row.valid`'s non-placement clauses. -/
def localChecks (V : Vocabulary) (raw : RawRow) : List (String × Bool) :=
  shapeChecks raw ++ rowSchema.map (fun c => (c.name, colOk V raw c)) ++
  validClauses.map (fun c => (c.1, c.2 (decode raw)))

/-- Two rows with the same (profile, rule_id). -/
def sameKey (a b : Vocab.Row) : Bool := a.profile == b.profile && a.rule_id == b.rule_id

theorem rowChecks_eq (V : Vocabulary) (prev : List Vocab.Row) (raw : RawRow) :
    rowChecks V prev raw = localChecks V raw ++ [("rule_id", fresh prev (decode raw))] := rfl

theorem passes_iff_local (V : Vocabulary) (prev : List Vocab.Row) (raw : RawRow) :
    Passes V prev raw ↔ (∀ p ∈ localChecks V raw, p.2 = true) ∧ fresh prev (decode raw) = true := by
  unfold Passes
  rw [rowChecks_eq]
  simp only [List.mem_append, List.mem_singleton]
  constructor
  · intro h
    exact ⟨fun p hp => h p (Or.inl hp), h _ (Or.inr rfl)⟩
  · rintro ⟨h1, h2⟩ p (hp | rfl)
    · exact h1 p hp
    · exact h2

theorem fresh_append (prev : List Vocab.Row) (d e : Vocab.Row) :
    fresh (prev ++ [d]) e = (fresh prev e && !sameKey d e) := by
  simp [fresh, sameKey, List.any_append, Bool.not_or]

theorem sameKey_symm (a b : Vocab.Row) : sameKey a b = sameKey b a := by
  simp only [sameKey]
  rw [Bool.beq_comm (a := a.profile), Bool.beq_comm (a := a.rule_id)]

theorem passes_all_iff (V : Vocabulary) : ∀ (rs : List RawRow) (prev : List Vocab.Row),
    (∀ i (h : i < rs.length), Passes V (prev ++ (rs.take i).map decode) rs[i]) ↔
      (∀ x ∈ rs, ∀ p ∈ localChecks V x, p.2 = true) ∧ (∀ x ∈ rs, fresh prev (decode x) = true) ∧
      (rs.map decode).Pairwise (fun a b => sameKey a b = false)
  | [], prev => by simp
  | x :: xs, prev => by
    have ih := passes_all_iff V xs (prev ++ [decode x])
    constructor
    · intro h
      have h0 := h 0 (by simp)
      simp only [List.take_zero, List.map_nil, List.append_nil, List.getElem_cons_zero] at h0
      have hrest : ∀ i (hi : i < xs.length), Passes V (prev ++ [decode x] ++ (xs.take i).map decode) xs[i] := by
        intro i hi
        have := h (i + 1) (by simp; omega)
        simpa [List.take_succ_cons, List.append_assoc] using this
      obtain ⟨hl, hf, hp⟩ := ih.1 hrest
      obtain ⟨hl0, hf0⟩ := (passes_iff_local V prev x).1 h0
      refine ⟨?_, ?_, ?_⟩
      · intro y hy
        rcases List.mem_cons.1 hy with rfl | hy
        · exact hl0
        · exact hl y hy
      · intro y hy
        rcases List.mem_cons.1 hy with rfl | hy
        · exact hf0
        · have := hf y hy
          rw [fresh_append] at this
          simp only [Bool.and_eq_true] at this
          exact this.1
      · simp only [List.map_cons, List.pairwise_cons, List.mem_map]
        refine ⟨?_, hp⟩
        rintro _ ⟨y, hy, rfl⟩
        have := hf y hy
        rw [fresh_append] at this
        simp only [Bool.and_eq_true, Bool.not_eq_true'] at this
        exact this.2
    · rintro ⟨hl, hf, hp⟩
      simp only [List.map_cons, List.pairwise_cons, List.mem_map] at hp
      have hrest := ih.2 ⟨fun y hy => hl y (List.mem_cons_of_mem _ hy), fun y hy => by
          rw [fresh_append]
          simp only [Bool.and_eq_true, Bool.not_eq_true']
          exact ⟨hf y (List.mem_cons_of_mem _ hy), hp.1 _ ⟨y, hy, rfl⟩⟩, hp.2⟩
      intro i hi
      cases i with
      | zero =>
        simpa using (passes_iff_local V prev x).2 ⟨hl x (by simp), hf x (by simp)⟩
      | succ i =>
        have := hrest i (by simp at hi; omega)
        simpa [List.take_succ_cons, List.append_assoc] using this

/-- **Reading succeeds exactly when** every row passes its own checks and no two rows share (profile, rule_id). -/
theorem readRows_ok_exists_iff (V : Vocabulary) (rs : List RawRow) :
    (∃ rows, readRows V rs = .ok rows) ↔
      (∀ x ∈ rs, ∀ p ∈ localChecks V x, p.2 = true) ∧
      (rs.map decode).Pairwise (fun a b => sameKey a b = false) := by
  constructor
  · rintro ⟨rows, h⟩
    have := (passes_all_iff V rs []).1 (by simpa using ((readRows_ok_iff V rs rows).1 h).1)
    exact ⟨this.1, this.2.2⟩
  · rintro ⟨hl, hp⟩
    refine ⟨decodeFrom 0 rs, (readRows_ok_iff V rs _).2 ⟨fun i hi => ?_, rfl⟩⟩
    have := (passes_all_iff V rs []).2 ⟨hl, fun x _ => by simp [fresh], hp⟩ i hi
    simpa using this

/-- **Whether a profile reads does not depend on the order of its rows.** -/
theorem readRows_perm_ok (V : Vocabulary) {rs₁ rs₂ : List RawRow} (hp : rs₁.Perm rs₂) :
    (∃ o, readRows V rs₁ = .ok o) ↔ (∃ o, readRows V rs₂ = .ok o) := by
  rw [readRows_ok_exists_iff, readRows_ok_exists_iff]
  have hsym : ∀ {a b : Vocab.Row}, sameKey a b = false → sameKey b a = false := fun h => by
    rw [sameKey_symm]; exact h
  constructor
  · rintro ⟨hl, hpw⟩
    exact ⟨fun x hx => hl x (hp.mem_iff.2 hx), (hp.map decode).pairwise hpw hsym⟩
  · rintro ⟨hl, hpw⟩
    exact ⟨fun x hx => hl x (hp.mem_iff.1 hx), (hp.map decode).symm.pairwise hpw hsym⟩

/-! ## The run order under document order -/

/-- Two greedy run orders of the same rows, the key total on distinct rows, are the same list. -/
theorem greedy_unique : ∀ {l₁ l₂ : List Row}, l₁.Perm l₂ → Greedy l₁ → Greedy l₂ →
    (∀ a ∈ l₁, ∀ b ∈ l₁, a ≠ b → keyLt a b = true ∨ keyLt b a = true) → l₁ = l₂
  | [], _, hp, _, _, _ => List.Perm.nil_eq hp
  | _ :: _, [], hp, _, _, _ => absurd hp.length_eq (by simp)
  | x :: p₁, y :: p₂, hp, g₁, g₂, ht => by
    have hmem : ∀ z, z ∈ x :: p₁ ↔ z ∈ y :: p₂ := fun z => hp.mem_iff
    by_cases hxy : x = y
    · subst hxy
      rw [greedy_unique hp.cons_inv g₁.2.2 g₂.2.2
        (fun a ha b hb hab => ht a (List.mem_cons_of_mem _ ha) b (List.mem_cons_of_mem _ hb) hab)]
    · have hx₂ : x ∈ p₂ := by
        rcases List.mem_cons.1 ((hmem x).1 (by simp)) with h | h
        · exact absurd h hxy
        · exact h
      have hy₁ : y ∈ p₁ := by
        rcases List.mem_cons.1 ((hmem y).2 (by simp)) with h | h
        · exact absurd h.symm hxy
        · exact h
      rcases ht x (by simp) y (List.mem_cons_of_mem _ hy₁) hxy with h | h
      · have := g₂.2.1 x hx₂ h
        rw [← ready_congr hmem, g₁.1] at this
        cases this
      · have := g₁.2.1 y hy₁ h
        rw [ready_congr hmem, g₂.1] at this
        cases this

/-- A relabelling of rows that keeps edges, ranks and the key keeps a run order greedy. -/
theorem greedy_map (σ : Row → Row) : ∀ (l : List Row),
    (∀ a ∈ l, ∀ b ∈ l, edge (σ a) (σ b) = edge a b) → (∀ a ∈ l, (σ a).rank = a.rank) →
    (∀ a ∈ l, ∀ b ∈ l, keyLt (σ a) (σ b) = keyLt a b) → Greedy l → Greedy (l.map σ)
  | [], _, _, _, _ => trivial
  | x :: post, he, hr, hk, g => by
    have hready : ∀ y ∈ x :: post, ready ((x :: post).map σ) (σ y) = ready (x :: post) y := by
      intro y hy
      apply Bool.eq_iff_iff.2
      simp only [ready, List.all_map, List.all_eq_true, Function.comp_apply, Bool.and_eq_true, Bool.not_eq_true',
        decide_eq_true_eq]
      constructor
      · intro h z hz
        have := h z hz
        rw [he z hz y hy, hr z hz, hr y hy] at this
        exact this
      · intro h z hz
        rw [he z hz y hy, hr z hz, hr y hy]
        exact h z hz
    refine ⟨?_, ?_, greedy_map σ post (fun a ha b hb => he a (List.mem_cons_of_mem _ ha) b
      (List.mem_cons_of_mem _ hb)) (fun a ha => hr a (List.mem_cons_of_mem _ ha))
      (fun a ha b hb => hk a (List.mem_cons_of_mem _ ha) b (List.mem_cons_of_mem _ hb)) g.2.2⟩
    · have := hready x (by simp)
      simp only [List.map_cons] at this
      rw [this]
      exact g.1
    · intro y' hy' hlt
      simp only [List.mem_map] at hy'
      obtain ⟨y, hy, rfl⟩ := hy'
      rw [hk y (List.mem_cons_of_mem _ hy) x (by simp)] at hlt
      have := hready y (List.mem_cons_of_mem _ hy)
      simp only [List.map_cons] at this
      rw [this]
      exact g.2.1 y hy hlt

theorem keyLt_irrefl (a : Row) : keyLt a a = false := by
  simp [keyLt]

/-- Off a tie on (rank, priority, source_order), the key reads the rows only (not their places). -/
theorem keyLt_of_v {a b c d : Row} (hac : a.v = c.v) (hbd : b.v = d.v)
    (ht : (a.rank, a.v.priority, a.v.source_order) ≠ (b.rank, b.v.priority, b.v.source_order)) :
    keyLt a b = keyLt c d := by
  have hra : a.rank = c.rank := by simp [Row.rank, hac]
  have hrb : b.rank = d.rank := by simp [Row.rank, hbd]
  simp only [ne_eq, Prod.mk.injEq] at ht
  apply Bool.eq_iff_iff.2
  simp only [keyLt, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, ← hac, ← hbd, ← hra, ← hrb]
  constructor <;> intro h <;> omega

theorem decodeFrom_v : ∀ (pos : Nat) (rs : List RawRow) (r : Row), r ∈ decodeFrom pos rs → r.v = decode r.cells := by
  intro pos rs r hr
  obtain ⟨i, hi, rfl⟩ := mem_decodeFrom pos rs r hr
  rfl

theorem decodeFrom_cells : ∀ (pos : Nat) (rs : List RawRow) (r : Row), r ∈ decodeFrom pos rs → r.cells ∈ rs := by
  intro pos rs r hr
  obtain ⟨i, hi, rfl⟩ := mem_decodeFrom pos rs r hr
  exact List.getElem_mem hi

theorem decodeFrom_cover : ∀ (pos : Nat) (rs : List RawRow) (x : RawRow), x ∈ rs →
    ∃ r ∈ decodeFrom pos rs, r.cells = x
  | _, [], x, hx => by simp at hx
  | pos, y :: ys, x, hx => by
    rcases List.mem_cons.1 hx with rfl | hx
    · exact ⟨⟨pos, decode x, x⟩, by simp [decodeFrom], rfl⟩
    · obtain ⟨r, hr, hc⟩ := decodeFrom_cover (pos + 1) ys x hx
      exact ⟨r, by simp [decodeFrom, hr], hc⟩

/-- A relation that holds pairwise over the decoded rows holds between two read rows at different places. -/
theorem decodeFrom_pairwise {R : Vocab.Row → Vocab.Row → Prop} (hsym : ∀ {a b}, R a b → R b a)
    (rs : List RawRow) (hpw : (rs.map decode).Pairwise R) :
    ∀ a ∈ decodeFrom 0 rs, ∀ b ∈ decodeFrom 0 rs, a.pos ≠ b.pos → R a.v b.v := by
  intro a ha b hb hab
  obtain ⟨i, hi, rfl⟩ := mem_decodeFrom 0 rs a ha
  obtain ⟨j, hj, rfl⟩ := mem_decodeFrom 0 rs b hb
  have hpw' := List.pairwise_iff_getElem.1 hpw
  simp only [Nat.zero_add, ne_eq] at hab ⊢
  rcases Nat.lt_or_gt_of_ne hab with h | h
  · have := hpw' i j (by simp; omega) (by simp; omega) h
    simpa using this
  · have := hpw' j i (by simp; omega) (by simp; omega) h
    exact hsym (by simpa using this)

/-- In a read, two rows with the same cells are the same row. -/
theorem decodeFrom_inj (rs : List RawRow) (hpw : (rs.map decode).Pairwise (fun a b => sameKey a b = false)) :
    ∀ a ∈ decodeFrom 0 rs, ∀ b ∈ decodeFrom 0 rs, a.cells = b.cells → a = b := by
  intro a ha b hb hc
  have hsym : ∀ {a b : Vocab.Row}, sameKey a b = false → sameKey b a = false := fun h => by
    rw [sameKey_symm]; exact h
  have hnd := (decodeFrom_pos 0 rs) ▸ List.nodup_range' (s := 0) (n := rs.length)
  by_cases hp : a.pos = b.pos
  · exact nodup_map_inj hnd ha hb hp
  · have := decodeFrom_pairwise hsym rs hpw a ha b hb hp
    rw [decodeFrom_v 0 rs a ha, decodeFrom_v 0 rs b hb, hc] at this
    simp [sameKey] at this

theorem nodup_of_map {f : Row → Nat} : ∀ {l : List Row}, (l.map f).Nodup → l.Nodup
  | [], _ => List.nodup_nil
  | x :: xs, h => by
    simp only [List.map_cons, List.nodup_cons, List.mem_map] at h
    exact List.nodup_cons.2 ⟨fun hx => h.1 ⟨x, hx, rfl⟩, nodup_of_map h.2⟩

theorem nodup_map_of_inj {σ : Row → Row} : ∀ {l : List Row}, l.Nodup →
    (∀ a ∈ l, ∀ b ∈ l, σ a = σ b → a = b) → (l.map σ).Nodup
  | [], _, _ => List.nodup_nil
  | x :: xs, hnd, hinj => by
    simp only [List.map_cons, List.nodup_cons, List.mem_map]
    refine ⟨?_, nodup_map_of_inj (List.nodup_cons.1 hnd).2
      (fun a ha b hb => hinj a (List.mem_cons_of_mem _ ha) b (List.mem_cons_of_mem _ hb))⟩
    rintro ⟨y, hy, he⟩
    have := hinj y (List.mem_cons_of_mem _ hy) x (by simp) he
    subst this
    exact (List.nodup_cons.1 hnd).1 hy

/-- **Determinism under document order.** Two orders of a profile's rows that both load, with no two rows tied on
(rank, priority, source_order), run the same rows (as written) in the same order. -/
theorem load_perm_cells (V : Vocabulary) {rs₁ rs₂ : List RawRow} {out₁ out₂ : List Row} (hp : rs₁.Perm rs₂)
    (h₁ : load V rs₁ = .ok out₁) (h₂ : load V rs₂ = .ok out₂)
    (hk : (rs₁.map decode).Pairwise
      (fun a b => (a.phase.rank, a.priority, a.source_order) ≠ (b.phase.rank, b.priority, b.source_order))) :
    out₁.map (·.cells) = out₂.map (·.cells) := by
  classical
  obtain ⟨rows₁, hr₁, hs₁⟩ := (load_ok_iff V rs₁ out₁).1 h₁
  obtain ⟨rows₂, hr₂, hs₂⟩ := (load_ok_iff V rs₂ out₂).1 h₂
  have e₁ := ((readRows_ok_iff V rs₁ rows₁).1 hr₁).2
  have e₂ := ((readRows_ok_iff V rs₂ rows₂).1 hr₂).2
  have hpw₁ := ((readRows_ok_exists_iff V rs₁).1 ⟨rows₁, hr₁⟩).2
  have hpw₂ := ((readRows_ok_exists_iff V rs₂).1 ⟨rows₂, hr₂⟩).2
  have hnd₁ := (readRows_pos hr₁).2
  have hnd₂ := (readRows_pos hr₂).2
  subst e₁ e₂
  have inj₁ := decodeFrom_inj rs₁ hpw₁
  have inj₂ := decodeFrom_inj rs₂ hpw₂
  have hsymk : ∀ {a b : Vocab.Row}, (a.phase.rank, a.priority, a.source_order) ≠
      (b.phase.rank, b.priority, b.source_order) → (b.phase.rank, b.priority, b.source_order) ≠
      (a.phase.rank, a.priority, a.source_order) := fun h e => h e.symm
  have hk₂ := decodeFrom_pairwise hsymk rs₂ ((hp.map decode).pairwise hk hsymk)
  -- σ: each row of the second read to the row of the first read with its cells
  let σ : Row → Row := fun r => if h : ∃ r₁ ∈ decodeFrom 0 rs₁, r₁.cells = r.cells then Classical.choose h else r
  have hσ : ∀ r ∈ decodeFrom 0 rs₂, σ r ∈ decodeFrom 0 rs₁ ∧ (σ r).cells = r.cells := by
    intro r hr
    have hex : ∃ r₁ ∈ decodeFrom 0 rs₁, r₁.cells = r.cells :=
      decodeFrom_cover 0 rs₁ r.cells (hp.mem_iff.2 (decodeFrom_cells 0 rs₂ r hr))
    simp only [σ, hex, ↓reduceDIte]
    exact Classical.choose_spec hex
  have hσv : ∀ r ∈ decodeFrom 0 rs₂, (σ r).v = r.v := by
    intro r hr
    rw [decodeFrom_v 0 rs₁ _ (hσ r hr).1, (hσ r hr).2, decodeFrom_v 0 rs₂ r hr]
  have hσinj : ∀ a ∈ decodeFrom 0 rs₂, ∀ b ∈ decodeFrom 0 rs₂, σ a = σ b → a = b := by
    intro a ha b hb he
    apply inj₂ a ha b hb
    rw [← (hσ a ha).2, ← (hσ b hb).2, he]
  have hpos : ∀ a ∈ decodeFrom 0 rs₂, ∀ b ∈ decodeFrom 0 rs₂, ((σ a).pos == (σ b).pos) = (a.pos == b.pos) := by
    intro a ha b hb
    apply Bool.eq_iff_iff.2
    simp only [beq_iff_eq]
    constructor
    · intro h
      rw [hσinj a ha b hb (nodup_map_inj hnd₁ (hσ a ha).1 (hσ b hb).1 h)]
    · intro h
      rw [nodup_map_inj hnd₂ ha hb h]
  have hedge : ∀ a ∈ decodeFrom 0 rs₂, ∀ b ∈ decodeFrom 0 rs₂, edge (σ a) (σ b) = edge a b := by
    intro a ha b hb
    simp only [edge, hσv a ha, hσv b hb, bne, hpos a ha b hb]
  have hrank : ∀ a ∈ decodeFrom 0 rs₂, (σ a).rank = a.rank := by
    intro a ha
    simp [Row.rank, hσv a ha]
  have hkey : ∀ a ∈ decodeFrom 0 rs₂, ∀ b ∈ decodeFrom 0 rs₂, keyLt (σ a) (σ b) = keyLt a b := by
    intro a ha b hb
    by_cases hab : a.pos = b.pos
    · have := nodup_map_inj hnd₂ ha hb hab
      subst this
      rw [keyLt_irrefl, keyLt_irrefl]
    · have ht := hk₂ a ha b hb hab
      symm
      apply keyLt_of_v (hσv a ha).symm (hσv b hb).symm
      simpa [Row.rank] using ht
  have hmemσ : ∀ z, z ∈ (decodeFrom 0 rs₂).map σ ↔ z ∈ decodeFrom 0 rs₁ := by
    intro z
    simp only [List.mem_map]
    constructor
    · rintro ⟨r, hr, rfl⟩
      exact (hσ r hr).1
    · intro hz
      obtain ⟨r, hr, hc⟩ := decodeFrom_cover 0 rs₂ z.cells (hp.mem_iff.1 (decodeFrom_cells 0 rs₁ z hz))
      refine ⟨r, hr, inj₁ _ (hσ r hr).1 z hz ?_⟩
      rw [(hσ r hr).2, hc]
  have hperm₁ : (decodeFrom 0 rs₁).Perm ((decodeFrom 0 rs₂).map σ) :=
    (List.perm_ext_iff_of_nodup (nodup_of_map hnd₁) (nodup_map_of_inj (nodup_of_map hnd₂) hσinj)).2
      (fun z => (hmemσ z).symm)
  have hout₂ : ∀ r ∈ out₂, r ∈ decodeFrom 0 rs₂ := fun r hr => (schedule_perm hs₂).mem_iff.1 hr
  have hperm : out₁.Perm (out₂.map σ) :=
    (schedule_perm hs₁).trans (hperm₁.trans ((schedule_perm hs₂).symm.map σ))
  have hg₁ := (scheduleRows_ok hs₁).2.2
  have hg₂ := greedy_map σ out₂ (fun a ha b hb => hedge a (hout₂ a ha) b (hout₂ b hb))
    (fun a ha => hrank a (hout₂ a ha)) (fun a ha b hb => hkey a (hout₂ a ha) b (hout₂ b hb))
    (scheduleRows_ok hs₂).2.2
  have htot : ∀ a ∈ out₁, ∀ b ∈ out₁, a ≠ b → keyLt a b = true ∨ keyLt b a = true := by
    intro a ha b hb hab
    have ha' := (schedule_perm hs₁).mem_iff.1 ha
    have hb' := (schedule_perm hs₁).mem_iff.1 hb
    have hpne : a.pos ≠ b.pos := fun h => hab (nodup_map_inj hnd₁ ha' hb' h)
    simp only [keyLt, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
    omega
  have heq := greedy_unique hperm hg₁ hg₂ htot
  rw [heq, List.map_map]
  exact List.map_congr_left (fun r hr => (hσ r (hout₂ r hr)).2)

/-- Between two reads of the same rows in two orders, a relabelling of the second's rows as the first's that keeps
their cells and decoded rows and every edge, and reaches every row of the first. -/
theorem exists_relabel (V : Vocabulary) {rs₁ rs₂ : List RawRow} {rows₁ rows₂ : List Row} (hp : rs₁.Perm rs₂)
    (hr₁ : readRows V rs₁ = .ok rows₁) (hr₂ : readRows V rs₂ = .ok rows₂) :
    ∃ σ : Row → Row, (∀ r ∈ rows₂, σ r ∈ rows₁ ∧ (σ r).v = r.v) ∧ (∀ z ∈ rows₁, ∃ r ∈ rows₂, σ r = z) ∧
      ∀ a ∈ rows₂, ∀ b ∈ rows₂, edge (σ a) (σ b) = edge a b := by
  classical
  have e₁ := ((readRows_ok_iff V rs₁ rows₁).1 hr₁).2
  have e₂ := ((readRows_ok_iff V rs₂ rows₂).1 hr₂).2
  have hpw₁ := ((readRows_ok_exists_iff V rs₁).1 ⟨rows₁, hr₁⟩).2
  have hpw₂ := ((readRows_ok_exists_iff V rs₂).1 ⟨rows₂, hr₂⟩).2
  have hnd₁ := (readRows_pos hr₁).2
  have hnd₂ := (readRows_pos hr₂).2
  subst e₁ e₂
  have inj₁ := decodeFrom_inj rs₁ hpw₁
  have inj₂ := decodeFrom_inj rs₂ hpw₂
  let σ : Row → Row := fun r => if h : ∃ r₁ ∈ decodeFrom 0 rs₁, r₁.cells = r.cells then Classical.choose h else r
  have hσ : ∀ r ∈ decodeFrom 0 rs₂, σ r ∈ decodeFrom 0 rs₁ ∧ (σ r).cells = r.cells := by
    intro r hr
    have hex : ∃ r₁ ∈ decodeFrom 0 rs₁, r₁.cells = r.cells :=
      decodeFrom_cover 0 rs₁ r.cells (hp.mem_iff.2 (decodeFrom_cells 0 rs₂ r hr))
    simp only [σ, hex, ↓reduceDIte]
    exact Classical.choose_spec hex
  have hσv : ∀ r ∈ decodeFrom 0 rs₂, (σ r).v = r.v := by
    intro r hr
    rw [decodeFrom_v 0 rs₁ _ (hσ r hr).1, (hσ r hr).2, decodeFrom_v 0 rs₂ r hr]
  have hσinj : ∀ a ∈ decodeFrom 0 rs₂, ∀ b ∈ decodeFrom 0 rs₂, σ a = σ b → a = b := by
    intro a ha b hb he
    apply inj₂ a ha b hb
    rw [← (hσ a ha).2, ← (hσ b hb).2, he]
  have hpos : ∀ a ∈ decodeFrom 0 rs₂, ∀ b ∈ decodeFrom 0 rs₂, ((σ a).pos == (σ b).pos) = (a.pos == b.pos) := by
    intro a ha b hb
    apply Bool.eq_iff_iff.2
    simp only [beq_iff_eq]
    constructor
    · intro h
      rw [hσinj a ha b hb (nodup_map_inj hnd₁ (hσ a ha).1 (hσ b hb).1 h)]
    · intro h
      rw [nodup_map_inj hnd₂ ha hb h]
  refine ⟨σ, fun r hr => ⟨(hσ r hr).1, hσv r hr⟩, fun z hz => ?_, fun a ha b hb => ?_⟩
  · obtain ⟨r, hr, hc⟩ := decodeFrom_cover 0 rs₂ z.cells (hp.mem_iff.1 (decodeFrom_cells 0 rs₁ z hz))
    refine ⟨r, hr, inj₁ _ (hσ r hr).1 z hz ?_⟩
    rw [(hσ r hr).2, hc]
  · simp only [edge, hσv a ha, hσv b hb, bne, hpos a ha b hb]

theorem transGen_step_mem_left {l : List Row} {a b : Row} (h : Relation.TransGen (Step l) a b) : a ∈ l := by
  induction h with
  | single h => exact h.1
  | tail _ _ ih => exact ih

/-- A cycle among the second read's rows is one among the first's. -/
theorem cycle_transfer (V : Vocabulary) {rs₁ rs₂ : List RawRow} {rows₁ rows₂ : List Row} (hp : rs₁.Perm rs₂)
    (hr₁ : readRows V rs₁ = .ok rows₁) (hr₂ : readRows V rs₂ = .ok rows₂) :
    (∃ c, Relation.TransGen (Step rows₂) c c) → ∃ c, Relation.TransGen (Step rows₁) c c := by
  obtain ⟨σ, hσ, -, hedge⟩ := exists_relabel V hp hr₁ hr₂
  rintro ⟨c, hc⟩
  have key : ∀ a b, Relation.TransGen (Step rows₂) a b → a ∈ rows₂ →
      Relation.TransGen (Step rows₁) (σ a) (σ b) := by
    intro a b hab ha
    induction hab with
    | single h =>
      exact .single ⟨(hσ _ h.1).1, (hσ _ h.2.1).1, by rw [hedge _ h.1 _ h.2.1]; exact h.2.2⟩
    | tail _ h ih =>
      exact .tail ih ⟨(hσ _ h.1).1, (hσ _ h.2.1).1, by rw [hedge _ h.1 _ h.2.1]; exact h.2.2⟩
  exact ⟨σ c, key c c hc (transGen_step_mem_left hc)⟩

/-- **Whether a profile loads does not depend on the order of its rows.** -/
theorem load_perm_ok (V : Vocabulary) {rs₁ rs₂ : List RawRow} (hp : rs₁.Perm rs₂) :
    (∃ o, load V rs₁ = .ok o) ↔ (∃ o, load V rs₂ = .ok o) := by
  have side : ∀ {rs₁ rs₂ : List RawRow}, rs₁.Perm rs₂ → (∃ o, load V rs₁ = .ok o) → ∃ o, load V rs₂ = .ok o := by
    intro rs₁ rs₂ hp ⟨o, ho⟩
    obtain ⟨rows₁, hr₁, hs₁⟩ := (load_ok_iff V rs₁ o).1 ho
    obtain ⟨rows₂, hr₂⟩ := (readRows_perm_ok V hp).1 ⟨rows₁, hr₁⟩
    obtain ⟨σ, hσ, -, -⟩ := exists_relabel V hp hr₁ hr₂
    have hpl₁ := (scheduleRows_ok hs₁).1
    have hac₁ := schedule_acyclic hs₁
    have hok : ∃ out, scheduleRows rows₂ = .ok out := by
      apply Classical.byContradiction
      intro hno
      have hrefuse : ∀ out, scheduleRows rows₂ ≠ .ok out := fun out h => hno ⟨out, h⟩
      rcases (schedule_refuses_iff rows₂).1 hrefuse with ⟨r, hr, hpr⟩ | hcyc
      · have := hpl₁ (σ r) (hσ r hr).1
        rw [(hσ r hr).2, hpr] at this
        cases this
      · obtain ⟨c, hc⟩ := cycle_transfer V hp hr₁ hr₂ hcyc
        exact hac₁ c hc
    obtain ⟨out, hout⟩ := hok
    exact ⟨out, (load_ok_iff V rs₂ out).2 ⟨rows₂, hr₂, hout⟩⟩
  exact ⟨side hp, side hp.symm⟩

end Assure.E1Sched
