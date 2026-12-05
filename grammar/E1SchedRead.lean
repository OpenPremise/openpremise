import grammar.E1Sched

/-! M-E1-SCHED, the reader's theorems: `readRows` reads exactly when every row passes every check (ROW-SCHEMA.json's
shape and column constraints, `Row.valid`'s non-placement clauses, rule_id's uniqueness within its profile), and
otherwise refuses the first failing row at its first failing check. Each theorem is over every vocabulary and every
list of raw rows. -/

namespace Assure.E1Sched

open Assure.Vocab

/-! ## The first failing check -/

/-- No check fails exactly when every check passes. -/
theorem firstFail_none_iff (l : List (String × Bool)) : firstFail l = none ↔ ∀ p ∈ l, p.2 = true := by
  induction l with
  | nil => simp [firstFail]
  | cons x xs ih =>
    obtain ⟨c, b⟩ := x
    cases b <;> simp_all [firstFail]

/-- The refusal names column `c` exactly when the checks are some passing checks, then a failing check at `c`. -/
theorem firstFail_some_iff (l : List (String × Bool)) (c : String) :
    firstFail l = some c ↔ ∃ l₁ l₂, l = l₁ ++ (c, false) :: l₂ ∧ ∀ p ∈ l₁, p.2 = true := by
  induction l with
  | nil => simp [firstFail]
  | cons x xs ih =>
    obtain ⟨c', b⟩ := x
    cases b with
    | false =>
      simp only [firstFail, List.find?_cons, Bool.not_false, Option.map_some, Option.some.injEq]
      constructor
      · rintro rfl
        exact ⟨[], xs, rfl, by simp⟩
      · rintro ⟨l₁, l₂, h, hp⟩
        cases l₁ with
        | nil => simp at h; exact h.1
        | cons p l₁ =>
          simp only [List.cons_append, List.cons.injEq] at h
          have := hp p (by simp)
          rw [← h.1] at this
          simp at this
    | true =>
      have hrest : firstFail ((c', true) :: xs) = firstFail xs := by
        simp [firstFail]
      rw [hrest, ih]
      constructor
      · rintro ⟨l₁, l₂, h, hp⟩
        refine ⟨(c', true) :: l₁, l₂, by simp [h], ?_⟩
        intro p hm
        simp only [List.mem_cons] at hm
        rcases hm with rfl | hm
        · rfl
        · exact hp p hm
      · rintro ⟨l₁, l₂, h, hp⟩
        cases l₁ with
        | nil => simp at h
        | cons p l₁ =>
          simp only [List.cons_append, List.cons.injEq] at h
          exact ⟨l₁, l₂, h.2, fun q hq => hp q (by simp [hq])⟩

/-! ## One row, and the reader -/

/-- The checks a row passes, given the rows read before it. -/
def Passes (V : Vocabulary) (prev : List Vocab.Row) (raw : RawRow) : Prop :=
  ∀ p ∈ rowChecks V prev raw, p.2 = true

theorem readRow_ok (V : Vocabulary) (prev : List Vocab.Row) (pos : Nat) (raw : RawRow) (r : Row) :
    readRow V prev pos raw = .ok r ↔ Passes V prev raw ∧ r = ⟨pos, decode raw, raw⟩ := by
  unfold readRow Passes
  cases h : firstFail (rowChecks V prev raw) with
  | none =>
    rw [firstFail_none_iff] at h
    simp only [Except.ok.injEq]
    exact ⟨fun e => ⟨h, e.symm⟩, fun e => e.2.symm⟩
  | some c =>
    simp only [reduceCtorEq, false_iff, not_and]
    intro hp
    obtain ⟨l₁, l₂, hl, _⟩ := (firstFail_some_iff _ _).1 h
    have := hp (c, false) (by rw [hl]; simp)
    simp at this

theorem readRow_error (V : Vocabulary) (prev : List Vocab.Row) (pos : Nat) (raw : RawRow) (e : Refusal) :
    readRow V prev pos raw = .error e ↔ ∃ c, e = .row pos c ∧ firstFail (rowChecks V prev raw) = some c := by
  unfold readRow
  cases firstFail (rowChecks V prev raw) with
  | none => simp
  | some c =>
    simp only [Except.error.injEq, Option.some.injEq]
    exact ⟨fun h => ⟨c, h.symm, rfl⟩, fun ⟨c', h, h'⟩ => h' ▸ h.symm⟩

/-- The raw rows from place `pos` on, decoded at their places. -/
def decodeFrom : Nat → List RawRow → List Row
  | _, [] => []
  | pos, raw :: rest => ⟨pos, decode raw, raw⟩ :: decodeFrom (pos + 1) rest

/-- `readFrom`, the reader from place `pos` on: it reads exactly when each row passes its checks given the rows before
it, and the rows read are the raw rows decoded, at their places. -/
theorem readFrom_ok_iff (V : Vocabulary) (rs : List RawRow) :
    ∀ (prev : List Vocab.Row) (pos : Nat) (rows : List Row),
    readFrom V prev pos rs = .ok rows ↔
      (∀ i (h : i < rs.length), Passes V (prev ++ (rs.take i).map decode) rs[i]) ∧
      rows = decodeFrom pos rs := by
  induction rs with
  | nil => intro prev pos rows; simp [readFrom, decodeFrom, eq_comm]
  | cons raw rest ih =>
    intro prev pos rows
    unfold readFrom
    cases h1 : readRow V prev pos raw with
    | error e =>
      simp only [reduceCtorEq, false_iff, not_and]
      intro hall
      have h0 := hall 0 (by simp)
      simp only [List.take_zero, List.map_nil, List.append_nil, List.getElem_cons_zero] at h0
      obtain ⟨c, -, hc⟩ := (readRow_error V prev pos raw e).1 h1
      obtain ⟨l₁, l₂, hl, _⟩ := (firstFail_some_iff _ _).1 hc
      have := h0 (c, false) (by rw [hl]; simp)
      simp at this
    | ok r =>
      obtain ⟨hp, rfl⟩ := (readRow_ok V prev pos raw r).1 h1
      cases h2 : readFrom V (prev ++ [decode raw]) (pos + 1) rest with
      | error e =>
        simp only [h2, reduceCtorEq, false_iff, not_and]
        intro hall
        have hrest : ¬ ((∀ i (h : i < rest.length), Passes V ((prev ++ [decode raw]) ++ (rest.take i).map decode)
            rest[i]) ∧ True) := by
          intro ⟨hh, _⟩
          have := (ih (prev ++ [decode raw]) (pos + 1) (decodeFrom (pos + 1) rest)).2
            ⟨hh, rfl⟩
          rw [h2] at this
          exact absurd this (by simp)
        exact absurd ⟨fun i h => by
          have := hall (i + 1) (by simp; omega)
          simpa [List.take_succ_cons, List.append_assoc] using this, trivial⟩ hrest
      | ok rs' =>
        have hih := ih (prev ++ [decode raw]) (pos + 1) rs'
        simp only [h2, true_iff] at hih
        have hall : ∀ i (h : i < (raw :: rest).length),
            Passes V (prev ++ ((raw :: rest).take i).map decode) (raw :: rest)[i] := by
          intro i hi
          cases i with
          | zero => simpa using hp
          | succ i =>
            have := hih.1 i (by simp at hi; omega)
            simpa [List.take_succ_cons, List.append_assoc] using this
        have hrows : (⟨pos, decode raw, raw⟩ : Row) :: rs' = decodeFrom pos (raw :: rest) := by
          rw [decodeFrom, hih.2]
        simp only [h2, Except.ok.injEq]
        constructor
        · rintro rfl
          exact ⟨hall, hrows⟩
        · rintro ⟨-, rfl⟩
          exact hrows

theorem passes_iff (V : Vocabulary) (prev : List Vocab.Row) (raw : RawRow) :
    Passes V prev raw ↔ firstFail (rowChecks V prev raw) = none := (firstFail_none_iff _).symm

/-- `readFrom` refuses exactly at the first row that does not pass, naming its place and its first failing check's
column. -/
theorem readFrom_error_iff (V : Vocabulary) (rs : List RawRow) :
    ∀ (prev : List Vocab.Row) (pos : Nat) (e : Refusal),
    readFrom V prev pos rs = .error e ↔
      ∃ i, ∃ (h : i < rs.length), ∃ c, e = .row (pos + i) c ∧
        (∀ j (hj : j < i), Passes V (prev ++ (rs.take j).map decode) (rs[j]'(by omega))) ∧
        firstFail (rowChecks V (prev ++ (rs.take i).map decode) rs[i]) = some c := by
  induction rs with
  | nil => intro prev pos e; simp [readFrom]
  | cons raw rest ih =>
    intro prev pos e
    unfold readFrom
    cases h1 : readRow V prev pos raw with
    | error e' =>
      obtain ⟨c, rfl, hc⟩ := (readRow_error V prev pos raw e').1 h1
      simp only [Except.error.injEq]
      constructor
      · rintro rfl
        exact ⟨0, by simp, c, by simp, fun j hj => absurd hj (Nat.not_lt_zero _), by simpa using hc⟩
      · rintro ⟨i, hi, c', rfl, hpre, hc'⟩
        cases i with
        | zero =>
          simp only [List.take_zero, List.map_nil, List.append_nil, List.getElem_cons_zero] at hc'
          rw [hc] at hc'
          cases hc'
          rfl
        | succ i =>
          have h0 := hpre 0 (by omega)
          simp only [List.take_zero, List.map_nil, List.append_nil, List.getElem_cons_zero] at h0
          rw [passes_iff, hc] at h0
          cases h0
    | ok r =>
      obtain ⟨hp, rfl⟩ := (readRow_ok V prev pos raw r).1 h1
      have hih := ih (prev ++ [decode raw]) (pos + 1)
      cases h2 : readFrom V (prev ++ [decode raw]) (pos + 1) rest with
      | error e' =>
        simp only [h2, Except.error.injEq]
        obtain ⟨i, hi, c, he', hpre, hc⟩ := (hih e').1 h2
        constructor
        · rintro rfl
          refine ⟨i + 1, by simp; omega, c, by rw [he']; simp; omega, ?_, ?_⟩
          · intro j hj
            cases j with
            | zero => simpa using hp
            | succ j =>
              have := hpre j (by omega)
              simpa [List.take_succ_cons, List.append_assoc] using this
          · simpa [List.take_succ_cons, List.append_assoc] using hc
        · rintro ⟨i', hi', c', rfl, hpre', hc'⟩
          cases i' with
          | zero =>
            simp only [List.take_zero, List.map_nil, List.append_nil, List.getElem_cons_zero] at hc'
            rw [(passes_iff _ _ _).1 hp] at hc'
            cases hc'
          | succ i' =>
            have hx : e' = .row (pos + 1 + i') c' := by
              have := (hih (.row (pos + 1 + i') c')).2 ⟨i', by simp at hi'; omega, c', rfl, fun j hj => by
                have := hpre' (j + 1) (by omega)
                simpa [List.take_succ_cons, List.append_assoc] using this, by
                simpa [List.take_succ_cons, List.append_assoc] using hc'⟩
              rw [h2] at this
              cases this
              rfl
            rw [hx, show pos + 1 + i' = pos + (i' + 1) by omega]
      | ok rs' =>
        simp only [h2, reduceCtorEq, false_iff]
        rintro ⟨i', hi', c', rfl, hpre', hc'⟩
        cases i' with
        | zero =>
          simp only [List.take_zero, List.map_nil, List.append_nil, List.getElem_cons_zero] at hc'
          rw [(passes_iff _ _ _).1 hp] at hc'
          cases hc'
        | succ i' =>
          have := (hih (.row (pos + 1 + i') c')).2 ⟨i', by simp at hi'; omega, c', rfl, fun j hj => by
            have := hpre' (j + 1) (by omega)
            simpa [List.take_succ_cons, List.append_assoc] using this, by
            simpa [List.take_succ_cons, List.append_assoc] using hc'⟩
          rw [h2] at this
          cases this

/-- **Reader soundness and completeness.** `readRows` reads exactly when every row passes every check given the
rows before it (ROW-SCHEMA.json's shape and column constraints, `Row.valid`'s non-placement clauses, rule_id unique
within its profile), and the rows read are the raw rows decoded at their places. -/
theorem readRows_ok_iff (V : Vocabulary) (rs : List RawRow) (rows : List Row) :
    readRows V rs = .ok rows ↔
      (∀ i (h : i < rs.length), Passes V ((rs.take i).map decode) rs[i]) ∧ rows = decodeFrom 0 rs := by
  have := readFrom_ok_iff V rs [] 0 rows
  simpa [readRows] using this

/-- **The reader's refusal.** `readRows` refuses exactly when some row does not pass; the refusal names the first such
row (every row before it passes) and the column of that row's first failing check (`firstFail_some_iff`: every check
before it passes). -/
theorem readRows_error_iff (V : Vocabulary) (rs : List RawRow) (e : Refusal) :
    readRows V rs = .error e ↔
      ∃ i, ∃ (h : i < rs.length), ∃ c, e = .row i c ∧
        (∀ j (hj : j < i), Passes V ((rs.take j).map decode) (rs[j]'(by omega))) ∧
        firstFail (rowChecks V ((rs.take i).map decode) rs[i]) = some c := by
  have := readFrom_error_iff V rs [] 0 e
  simpa [readRows] using this

end Assure.E1Sched
