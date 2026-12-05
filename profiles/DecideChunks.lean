/-! A list cut into chunks of a fixed length, and the two lemmas that lift a line decided chunk by chunk to the whole
list: a property of every member (`forall_mem_of_chunks`) and the list's having no repeat (`nodup_of_chunks`).

WHY: a line decided over a long list by `decide` sets the whole list at once before Lean's kernel; a line decided
over each chunk sets one chunk at a time. An entry whose term has many rows decides its per-row lines chunk by chunk
and lifts them here, so that no one declaration holds the whole term's decision. Nothing here names an entry, a row
or a term: the lemmas are of any list.

NOT ESTABLISHED HERE: that a chunked line costs less memory than the whole line; that is measured, not proved. -/

namespace Assure.Chunks

/-- THE `k`-th CHUNK of length `n` of a list: its members from place `k * n` on, at most `n` of them. -/
def chunk {α : Type} (n k : Nat) (l : List α) : List α :=
  (l.drop (k * n)).take n

/-- A member of a list stands in one of its first `m` chunks of length `n`, where the list is no longer than
`m * n`; if this were false, a member past the chunks could be missed by a line decided over them. -/
theorem mem_some_chunk {α : Type} (n m : Nat) (l : List α) (hlen : l.length ≤ m * n) (r : α) (hr : r ∈ l) :
    ∃ k, k < m ∧ r ∈ chunk n k l := by
  obtain ⟨i, hi, rfl⟩ := List.getElem_of_mem hr
  have hn : 0 < n := by
    rcases Nat.eq_zero_or_pos n with h | h
    · subst h
      rw [Nat.mul_zero] at hlen
      omega
    · exact h
  refine ⟨i / n, ?_, ?_⟩
  · have h1 : i < m * n := Nat.lt_of_lt_of_le hi hlen
    exact (Nat.div_lt_iff_lt_mul hn).mpr h1
  · unfold chunk
    have hmod : i % n < n := Nat.mod_lt i hn
    have hsplit : i / n * n + i % n = i := by
      have := Nat.div_add_mod i n
      rw [Nat.mul_comm] at this
      exact this
    have hlt : i % n < ((l.drop (i / n * n)).take n).length := by
      simp only [List.length_take, List.length_drop]
      omega
    have hget : ((l.drop (i / n * n)).take n)[i % n] = l[i] := by
      simp only [List.getElem_take, List.getElem_drop]
      congr 1
    rw [← hget]
    exact List.getElem_mem hlt

/-- A LINE DECIDED BY CHUNKS HOLDS OF THE WHOLE LIST: where the list is no longer than `m * n` and a property holds
of every member of each of the first `m` chunks of length `n`, it holds of every member; if this were false, a line
decided by chunks would pass for the whole list while a row past the chunks fails it. -/
theorem forall_mem_of_chunks {α : Type} (P : α → Prop) (n m : Nat) (l : List α) (hlen : l.length ≤ m * n)
    (h : ∀ k, k < m → ∀ r ∈ chunk n k l, P r) : ∀ r ∈ l, P r := by
  intro r hr
  obtain ⟨k, hk, hrk⟩ := mem_some_chunk n m l hlen r hr
  exact h k hk r hrk

/-- The first `k + 1` chunks' members are the members taken before the `k`-th chunk and the `k`-th chunk's own. -/
theorem take_succ_chunk {α : Type} (n k : Nat) (l : List α) :
    l.take ((k + 1) * n) = l.take (k * n) ++ chunk n k l := by
  unfold chunk
  rw [Nat.succ_mul, ← List.take_add]

/-- A LIST DECIDED BY CHUNKS HAS NO REPEAT: where the list is no longer than `m * n`, each of its first `m` chunks of
length `n` has no repeat, and no member of a chunk is a member taken before that chunk, the list has no repeat; if
this were false, a line decided by chunks would pass while two equal members stand in two chunks. -/
theorem nodup_of_chunks {α : Type} (n m : Nat) (l : List α) (hlen : l.length ≤ m * n)
    (h : ∀ k, k < m → (chunk n k l).Nodup ∧ ∀ x ∈ l.take (k * n), ∀ y ∈ chunk n k l, x ≠ y) : l.Nodup := by
  have hall : ∀ j, j ≤ m → (l.take (j * n)).Nodup := by
    intro j
    induction j with
    | zero => intro _; simp
    | succ j ih =>
      intro hj
      rw [take_succ_chunk]
      obtain ⟨hc, hapart⟩ := h j (by omega)
      exact List.nodup_append.mpr ⟨ih (by omega), hc, fun x hx y hy => hapart x hx y hy⟩
  have hm := hall m (Nat.le_refl m)
  rwa [List.take_of_length_le hlen] at hm

end Assure.Chunks
