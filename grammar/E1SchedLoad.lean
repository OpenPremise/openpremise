import grammar.E1SchedOrder

/-! M-E1-SCHED, the load: reading happens before scheduling, a loaded row meets every ROW-SCHEMA.json column
constraint and `Row.valid`, its cap is the cap its document row wrote, and the read rows' places are distinct, so the
determinism theorem applies to them. Each theorem is over every vocabulary and every list of raw rows. -/

namespace Assure.E1Sched

open Assure.Vocab

theorem decodeFrom_pos : ∀ (pos : Nat) (rs : List RawRow),
    (decodeFrom pos rs).map (·.pos) = List.range' pos rs.length
  | _, [] => rfl
  | pos, _ :: rest => by
    simp only [decodeFrom, List.map_cons, List.length_cons, List.range'_succ]
    rw [decodeFrom_pos (pos + 1) rest]

theorem mem_decodeFrom : ∀ (pos : Nat) (rs : List RawRow) (r : Row), r ∈ decodeFrom pos rs →
    ∃ i, ∃ (h : i < rs.length), r = ⟨pos + i, decode rs[i], rs[i]⟩
  | _, [], r, h => by simp [decodeFrom] at h
  | pos, raw :: rest, r, h => by
    simp only [decodeFrom, List.mem_cons] at h
    rcases h with rfl | h
    · exact ⟨0, by simp, by simp⟩
    · obtain ⟨i, hi, rfl⟩ := mem_decodeFrom (pos + 1) rest r h
      exact ⟨i + 1, by simp; omega, by simp; omega⟩

/-- The rows read are at distinct places (their places in the document). -/
theorem readRows_pos {V : Vocabulary} {rs : List RawRow} {rows : List Row} (h : readRows V rs = .ok rows) :
    rows.map (·.pos) = List.range rs.length ∧ (rows.map (·.pos)).Nodup := by
  obtain ⟨-, rfl⟩ := (readRows_ok_iff V rs rows).1 h
  rw [decodeFrom_pos, List.range_eq_range']
  exact ⟨rfl, List.nodup_range' (s := 0) (n := rs.length)⟩

/-- A row read is its document row decoded at its place, and passed every check. -/
theorem readRows_mem {V : Vocabulary} {rs : List RawRow} {rows : List Row} (h : readRows V rs = .ok rows)
    {r : Row} (hr : r ∈ rows) :
    ∃ i, ∃ (hi : i < rs.length), r.pos = i ∧ r.cells = rs[i] ∧ r.v = decode rs[i] ∧
      Passes V ((rs.take i).map decode) rs[i] := by
  obtain ⟨hall, rfl⟩ := (readRows_ok_iff V rs rows).1 h
  obtain ⟨i, hi, rfl⟩ := mem_decodeFrom 0 rs r hr
  exact ⟨i, hi, by simp, rfl, rfl, hall i hi⟩

/-- A row that passes its checks meets every ROW-SCHEMA.json column constraint and `Row.valid`'s non-placement
clauses. -/
theorem passes_columns {V : Vocabulary} {prev : List Vocab.Row} {raw : RawRow} (h : Passes V prev raw) :
    (∀ col ∈ rowSchema, colOk V raw col = true) ∧ (∀ c ∈ validClauses, c.2 (decode raw) = true) := by
  refine ⟨fun col hcol => ?_, fun c hc => ?_⟩
  · exact h (col.name, colOk V raw col) (List.mem_append_left _ (List.mem_append_left _
      (List.mem_append_right _ (List.mem_map.2 ⟨col, hcol, rfl⟩))))
  · exact h (c.1, c.2 (decode raw)) (List.mem_append_left _
      (List.mem_append_right _ (List.mem_map.2 ⟨c, hc, rfl⟩)))

/-! ## Reading happens before scheduling -/

/-- **A load is the reader, then the scheduler over what it read**: it succeeds exactly when the reader reads and the
scheduler schedules the rows read. -/
theorem load_ok_iff (V : Vocabulary) (rs : List RawRow) (out : List Row) :
    load V rs = .ok out ↔ ∃ rows, readRows V rs = .ok rows ∧ scheduleRows rows = .ok out := by
  unfold load
  cases h : readRows V rs with
  | error e => simp
  | ok rows => simp

/-- A reader refusal is the load's refusal: nothing is scheduled. -/
theorem load_read_error (V : Vocabulary) (rs : List RawRow) (e : Refusal) (h : readRows V rs = .error e) :
    load V rs = .error e := by
  unfold load
  rw [h]

/-- **Every loaded row is valid**: it meets every ROW-SCHEMA.json column constraint and `Assure.Vocab.Row.valid`. -/
theorem load_valid {V : Vocabulary} {rs : List RawRow} {out : List Row} (h : load V rs = .ok out) :
    ∀ r ∈ out, (∀ col ∈ rowSchema, colOk V r.cells col = true) ∧ r.v.valid = true := by
  obtain ⟨rows, hr, hs⟩ := (load_ok_iff V rs out).1 h
  obtain ⟨hpl, hperm, -⟩ := scheduleRows_ok hs
  intro r hro
  have hrr : r ∈ rows := hperm.mem_iff.1 hro
  obtain ⟨i, hi, -, hc, hv, hp⟩ := readRows_mem hr hrr
  obtain ⟨hcols, hcl⟩ := passes_columns hp
  refine ⟨hc ▸ hcols, (valid_iff r.v).2 ⟨hv ▸ hcl, hpl r hrr⟩⟩

/-- **Caps carry unchanged through the load**: a loaded row's cap is the cap column its document row wrote. -/
theorem load_caps {V : Vocabulary} {rs : List RawRow} {out : List Row} (h : load V rs = .ok out) :
    ∀ r ∈ out, ∃ i, ∃ (hi : i < rs.length), r.pos = i ∧ r.cells = rs[i] ∧ r.v.cap = optNat (cell rs[i] "cap") := by
  obtain ⟨rows, hr, hs⟩ := (load_ok_iff V rs out).1 h
  intro r hro
  obtain ⟨i, hi, hpos, hc, hv, -⟩ := readRows_mem hr (schedule_caps hs r hro)
  exact ⟨i, hi, hpos, hc, by rw [hv]; rfl⟩

/-- **Determinism of a load's schedule**: the rows a load read, given to the scheduler in any order, schedule the same
(rows at distinct places by `readRows_pos`; all placed, else both orders refuse at `phase`). -/
theorem load_schedule_perm {V : Vocabulary} {rs : List RawRow} {rows rows' : List Row}
    (h : readRows V rs = .ok rows) (hp : rows.Perm rows') (hpl : ∀ r ∈ rows, placed r.v = true) :
    scheduleRows rows = scheduleRows rows' :=
  schedule_perm_invariant hp (readRows_pos h).2 hpl

end Assure.E1Sched
