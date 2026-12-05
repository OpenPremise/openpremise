import grammar.K1JsonFuel

/-! The JSON model's round trip (`grammar.K1Json`): the reader reads back what the writer writes, for every value in
the reader's domain, so `canonical` is injective there. -/

namespace Assure.K1Json

/-- An `int`'s text as json.rs's `Parser::number` returns it: `0`, or an optional `-` then `[1-9][0-9]*`, at most
4300 digits (RFC 8259 §6 `int`, json.rs MAX_INT_DIGITS; `-0` is read as `0`, so it is not a returned text). -/
def IntText (s : String) : Prop :=
  s.toList = ['0'] ∨
  ∃ neg : Bool, ∃ c ds, s.toList = (if neg then ['-'] else []) ++ c :: ds ∧ '1' ≤ c ∧ c ≤ '9' ∧
    (∀ x ∈ ds, isDigit x = true) ∧ ds.length + 1 ≤ maxIntDigits

/-- The values the reader returns, with containers nested at most `k` deep: every object's keys distinct, every
`int` an `IntText`. -/
inductive Readable : Nat → Value → Prop
  | null (k : Nat) : Readable k .null
  | bool (k : Nat) (b : Bool) : Readable k (.bool b)
  | int (k : Nat) (s : String) : IntText s → Readable k (.int s)
  | str (k : Nat) (s : String) : Readable k (.str s)
  | arr (k : Nat) (a : List Value) : (∀ x ∈ a, Readable k x) → Readable (k + 1) (.arr a)
  | obj (k : Nat) (m : List (String × Value)) : (∀ p ∈ m, Readable k p.2) → (m.map Prod.fst).Nodup →
      Readable (k + 1) (.obj m)

/-- Every object's entries in key order, at every level (the values `canonical` writes). -/
inductive KeysSorted : Value → Prop
  | null : KeysSorted .null
  | bool (b : Bool) : KeysSorted (.bool b)
  | int (s : String) : KeysSorted (.int s)
  | str (s : String) : KeysSorted (.str s)
  | arr (a : List Value) : (∀ x ∈ a, KeysSorted x) → KeysSorted (.arr a)
  | obj (m : List (String × Value)) : (∀ p ∈ m, KeysSorted p.2) → m.Pairwise (fun a b => a.1 ≤ b.1) →
      KeysSorted (.obj m)

/-- The domain of `parse_canonical`: a value `parse` can return (nesting within MAX_DEPTH) whose objects are in key
order. -/
def Domain (v : Value) : Prop := Readable maxDepth v ∧ KeysSorted v

/-- What may follow a written value inside a document: nothing, or a separator or closing bracket. -/
def Follow (r : List Char) : Prop := r = [] ∨ ∃ c t, r = c :: t ∧ (c = ',' ∨ c = ']' ∨ c = '}')

theorem insert_fresh (u : Bool) (m : List (String × Value)) (k : String) (v : Value) (h : k ∉ m.map Prod.fst) :
    insert u m k v = some (m ++ [(k, v)]) := by
  induction m with
  | nil => simp [insert]
  | cons q m ih =>
    obtain ⟨k', v'⟩ := q
    simp only [List.map_cons, List.mem_cons, not_or] at h
    unfold insert
    rw [ite_eq_right (fun e => h.1 e.symm), ih h.2]
    simp

theorem digits_split (ds r : List Char) (hds : ∀ x ∈ ds, isDigit x = true)
    (hr : ∀ c, r.head? = some c → isDigit c = false) :
    (ds ++ r).takeWhile isDigit = ds ∧ (ds ++ r).dropWhile isDigit = r := by
  induction ds with
  | nil =>
    cases r with
    | nil => simp
    | cons x t => simp [hr x rfl]
  | cons y ys ih =>
    have := ih (fun x hx => hds x (by simp [hx]))
    rw [List.cons_append, List.takeWhile_cons_of_pos (hds y (by simp)),
      List.dropWhile_cons_of_pos (hds y (by simp)), this.1, this.2]
    simp

theorem number_intText (s : String) (hs : IntText s) (r : List Char) (hr : Follow r) :
    number (s.toList ++ r) = .ok (.int s, r) := by
  have hnd : ∀ c, r.head? = some c → isDigit c = false ∧ c ≠ '.' ∧ c ≠ 'e' ∧ c ≠ 'E' := by
    intro c hc
    rcases hr with rfl | ⟨c', t, rfl, hc'⟩
    · simp at hc
    · simp at hc; subst hc; rcases hc' with rfl | rfl | rfl <;> simp [isDigit, Char.le_def]
  have hflt : ¬(r.head? = some '.' ∨ r.head? = some 'e' ∨ r.head? = some 'E') := by
    intro h; rcases h with h | h | h <;> have := hnd _ h <;> simp_all
  rcases hs with h0 | ⟨neg, c, ds, hl, hc1, hc9, hds, hlen⟩
  · rw [h0]
    simp only [number, List.cons_append, List.head?_cons, Option.some.injEq]
    simp only [numberTail]
    have : (String.ofList ['0']) = s := by rw [← h0, String.ofList_toList]
    simp only [not_or] at hflt
    simp [maxIntDigits, this, hflt]
  · have hcd : isDigit c = true := by
      simp only [isDigit, decide_eq_true_eq]; exact ⟨Char.le_trans (by simp [Char.le_def]) hc1, hc9⟩
    have htw : (c :: (ds ++ r)).takeWhile isDigit = c :: ds := by
      rw [List.takeWhile_cons_of_pos hcd, (digits_split ds r hds (fun c h => (hnd c h).1)).1]
    have hdw : (c :: (ds ++ r)).dropWhile isDigit = r := by
      rw [List.dropWhile_cons_of_pos hcd, (digits_split ds r hds (fun c h => (hnd c h).1)).2]
    have hne : c ≠ '0' := by intro e; subst e; simp [Char.le_def] at hc1
    have hsl : s = String.ofList ((if neg then ['-'] else []) ++ c :: ds) := by rw [← hl, String.ofList_toList]
    cases neg with
    | true =>
      simp only [ite_true, List.singleton_append] at hl hsl
      rw [hl]
      simp only [number, List.cons_append, List.head?_cons, decide_true, ite_true, List.drop_one, List.tail_cons]
      rw [ite_eq_left ⟨hc1, hc9⟩, htw, hdw]
      simp only [not_or] at hflt
      have hl' : ¬ (c :: ds).length > maxIntDigits := by simp; omega
      simp only [numberTail, hflt, or_self, ite_false, hl']
      simp [hsl, hne]
    | false =>
      simp only [Bool.false_eq_true, ite_false, List.nil_append] at hl hsl
      rw [hl]
      have hm : decide ((c :: (ds ++ r)).head? = some '-') = false := by
        simp; intro e; subst e; simp [Char.le_def] at hc1
      simp only [number, List.cons_append, hm, Bool.false_eq_true, ite_false]
      rw [ite_eq_left ⟨hc1, hc9⟩, htw, hdw]
      simp only [not_or] at hflt
      have hl' : ¬ (c :: ds).length > maxIntDigits := by simp; omega
      simp only [numberTail, hflt, or_self, ite_false, hl']
      simp [hsl]

theorem digit_facts (c : Char) (hc1 : '1' ≤ c) (hc9 : c ≤ '9') :
    isWs c = false ∧ c ≠ '{' ∧ c ≠ '[' ∧ c ≠ '"' ∧ c ≠ 't' ∧ c ≠ 'f' ∧ c ≠ 'n' ∧ c ≠ 'N' ∧ c ≠ 'I' ∧ c ≠ '-' ∧
    c ≠ ']' ∧ c ≠ '}' ∧ isDigit c = true := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp only [isWs, Bool.or_eq_false_iff, beq_eq_false_iff_ne, ne_eq]
    refine ⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩ <;> (intro e; subst e; simp [Char.le_def] at hc1)
  all_goals first
    | (intro e; subst e; simp [Char.le_def] at hc1 hc9; done)
    | (simp only [isDigit, decide_eq_true_eq]; exact ⟨Char.le_trans (by simp [Char.le_def]) hc1, hc9⟩)

/-- The first character every readable value is written with: not whitespace and not a closing bracket. -/
theorem write_head (k : Nat) (v : Value) (h : Readable k v) :
    ∃ c t, write v = c :: t ∧ isWs c = false ∧ c ≠ ']' ∧ c ≠ '}' := by
  cases h with
  | null => exact ⟨'n', ['u', 'l', 'l'], by simp [write], by simp [isWs], by simp, by simp⟩
  | bool k b =>
    cases b
    · exact ⟨'f', ['a', 'l', 's', 'e'], by simp [write], by simp [isWs], by simp, by simp⟩
    · exact ⟨'t', ['r', 'u', 'e'], by simp [write], by simp [isWs], by simp, by simp⟩
  | str k s => exact ⟨_, _, rfl, by simp [isWs], by simp, by simp⟩
  | arr k a _ => exact ⟨_, _, rfl, by simp [isWs], by simp, by simp⟩
  | obj k m _ _ => exact ⟨_, _, rfl, by simp [isWs], by simp, by simp⟩
  | int k s hs =>
    simp only [write]
    rcases hs with h0 | ⟨neg, c, ds, hl, hc1, hc9, _, _⟩
    · exact ⟨_, _, h0, by simp [isWs], by simp, by simp⟩
    · cases neg
      · have := digit_facts c hc1 hc9
        exact ⟨c, ds, by simpa using hl, this.1, this.2.2.2.2.2.2.2.2.2.2.1, this.2.2.2.2.2.2.2.2.2.2.2.1⟩
      · exact ⟨'-', c :: ds, by simpa using hl, by simp [isWs], by simp, by simp⟩

theorem ws_head {c : Char} {t : List Char} (h : isWs c = false) : ws (c :: t) = c :: t := by simp [ws, h]

theorem follow_head (r : List Char) (hr : Follow r) : ∀ c, r.head? = some c → c ≠ 'I' := by
  intro c hc; rcases hr with rfl | ⟨c', t, rfl, hc'⟩
  · simp at hc
  · simp at hc; subst hc; rcases hc' with rfl | rfl | rfl <;> simp

/-- An `int`'s text, at any depth within MAX_DEPTH, is read by `number`. -/
theorem value_int (md : Mode) (g d : Nat) (s : String) (hs : IntText s) (r : List Char) (hr : Follow r)
    (hd : d ≤ maxDepth) : value md (g + 1) d (s.toList ++ r) = .ok (.int s, r) := by
  rw [← number_intText s hs r hr, value.eq_2, ite_eq_right (by omega)]
  rcases hs with h0 | ⟨neg, c, ds, hl, hc1, hc9, _, _⟩
  · rw [h0]; simp [ws, isWs, isDigit]
  · cases neg
    · simp only [Bool.false_eq_true, ite_false, List.nil_append] at hl
      rw [hl]
      obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, _, _, h13⟩ := digit_facts c hc1 hc9
      simp only [List.cons_append, ws_head h1]
      simp [h2, h3, h4, h5, h6, h7, h8, h9, h10, h13]
    · simp only [ite_true, List.singleton_append] at hl
      rw [hl]
      obtain ⟨_, _, _, _, _, _, _, _, h9, _, _, _, _⟩ := digit_facts c hc1 hc9
      simp [ws, isWs, h9]

/-- The round trip of one value at depth `d`: written, then followed by anything a document may follow it with, it
is read back as itself with the rest left over, at every fuel past three per character. -/
def ReadsBack (md : Mode) (d : Nat) (v : Value) : Prop :=
  ∀ f r, Follow r → 3 * (write v ++ r).length + 1 ≤ f → value md f d (write v ++ r) = .ok (v, r)

theorem follow_elemsRest (xs : List Value) (r : List Char) : Follow (writeElemsRest xs ++ ']' :: r) := by
  cases xs with
  | nil => exact Or.inr ⟨']', r, by simp [writeElemsRest], by simp⟩
  | cons y ys => exact Or.inr ⟨',', write y ++ (writeElemsRest ys ++ ']' :: r), by simp [writeElemsRest], by simp⟩

theorem follow_entriesRest (m : List (String × Value)) (r : List Char) : Follow (writeEntriesRest m ++ '}' :: r) := by
  cases m with
  | nil => exact Or.inr ⟨'}', r, by simp [writeEntriesRest], by simp⟩
  | cons p m =>
    obtain ⟨k, x⟩ := p
    exact Or.inr ⟨',', writeStr k ++ ':' :: (write x ++ (writeEntriesRest m ++ '}' :: r)), by simp [writeEntriesRest], by simp⟩

theorem elements_loop (md : Mode) (d : Nat) (r : List Char) (xs : List Value) :
    ∀ (x : Value) (acc : List Value) (first : Bool) (g : Nat),
    (∀ y ∈ x :: xs, ReadsBack md (d + 1) y ∧ ∃ c t, write y = c :: t ∧ isWs c = false ∧ c ≠ ']' ∧ c ≠ '}') →
    3 * (write x ++ (writeElemsRest xs ++ ']' :: r)).length + 2 ≤ g →
    elements md g d acc first (write x ++ (writeElemsRest xs ++ ']' :: r)) = .ok (.arr (acc ++ x :: xs), r) := by
  induction xs with
  | nil =>
    intro x acc first g hP hg
    obtain ⟨g, rfl⟩ : ∃ h, g = h + 1 := ⟨g - 1, by omega⟩
    obtain ⟨hx, c, t, hw, hc1, hc2, _⟩ := hP x (by simp)
    have hv := hx g (writeElemsRest [] ++ ']' :: r) (follow_elemsRest _ _) (by omega)
    unfold elements
    rw [hw, List.cons_append, ws_head hc1]
    split
    · rename_i heq; simp at heq; exact absurd heq.1 hc2
    · rw [← List.cons_append, ← hw, hv]
      simp [writeElemsRest, ws, isWs]
  | cons y ys ih =>
    intro x acc first g hP hg
    obtain ⟨g, rfl⟩ : ∃ h, g = h + 1 := ⟨g - 1, by omega⟩
    obtain ⟨hx, c, t, hw, hc1, hc2, _⟩ := hP x (by simp)
    obtain ⟨_, c', t', hw', _, _, _⟩ := hP y (by simp)
    have hv := hx g (writeElemsRest (y :: ys) ++ ']' :: r) (follow_elemsRest _ _) (by omega)
    have hlen : (write x).length ≥ 1 := by rw [hw]; simp
    have hrec := ih y (acc ++ [x]) false g (fun z hz => hP z (by simp at hz ⊢; rcases hz with hz | hz <;> simp [hz])) (by
      simp only [writeElemsRest, List.length_append, List.length_cons] at hg ⊢; omega)
    unfold elements
    rw [hw, List.cons_append, ws_head hc1]
    split
    · rename_i heq; simp at heq; exact absurd heq.1 hc2
    · rw [← List.cons_append, ← hw, hv]
      simp only [writeElemsRest, List.cons_append, List.append_assoc, ws, isWs]
      simp only [List.append_assoc] at hrec
      simp [hrec]

theorem members_loop (md : Mode) (d : Nat) (r : List Char) (m : List (String × Value)) :
    ∀ (k : String) (x : Value) (acc : List (String × Value)) (first : Bool) (g : Nat),
    (∀ p ∈ (k, x) :: m, ReadsBack md (d + 1) p.2) → ((acc ++ (k, x) :: m).map Prod.fst).Nodup →
    3 * (writeStr k ++ ':' :: (write x ++ (writeEntriesRest m ++ '}' :: r))).length + 1 ≤ g →
    members md g d acc first (writeStr k ++ ':' :: (write x ++ (writeEntriesRest m ++ '}' :: r))) =
      .ok (.obj (acc ++ (k, x) :: m), r) := by
  induction m with
  | nil =>
    intro k x acc first g hP hn hg
    obtain ⟨g, rfl⟩ : ∃ h, g = h + 1 := ⟨g - 1, by omega⟩
    have hv := (hP (k, x) (by simp)) g (writeEntriesRest [] ++ '}' :: r) (follow_entriesRest _ _) (by
      simp only [writeStr, List.length_append, List.length_cons] at hg ⊢; omega)
    have hs := strBody_writeStr k (':' :: (write x ++ (writeEntriesRest [] ++ '}' :: r)))
    have hk : k ∉ acc.map Prod.fst := by
      intro hm; rw [List.map_append, List.map_cons, List.nodup_append] at hn; exact hn.2.2 k hm k (by simp) rfl
    unfold members
    simp only [writeStr, List.cons_append, List.tail_cons, List.append_assoc] at hs ⊢
    simp only [writeEntriesRest, List.nil_append] at hv hs ⊢
    simp [ws, isWs, hs, hv, insert_fresh _ _ _ _ hk]
  | cons p ps ih =>
    obtain ⟨k', x'⟩ := p
    intro k x acc first g hP hn hg
    obtain ⟨g, rfl⟩ : ∃ h, g = h + 1 := ⟨g - 1, by omega⟩
    have hv := (hP (k, x) (by simp)) g (writeEntriesRest ((k', x') :: ps) ++ '}' :: r) (follow_entriesRest _ _) (by
      simp only [writeStr, List.length_append, List.length_cons] at hg ⊢; omega)
    have hs := strBody_writeStr k (':' :: (write x ++ (writeEntriesRest ((k', x') :: ps) ++ '}' :: r)))
    have hk : k ∉ acc.map Prod.fst := by
      intro hm; rw [List.map_append, List.map_cons, List.nodup_append] at hn; exact hn.2.2 k hm k (by simp) rfl
    have hrec := ih k' x' (acc ++ [(k, x)]) false g (fun q hq => hP q (by simp at hq ⊢; rcases hq with hq | hq <;> simp [hq]))
      (by simpa using hn) (by simp only [writeStr, writeEntriesRest, List.length_append, List.length_cons] at hg ⊢; omega)
    unfold members
    simp only [writeStr, List.cons_append, List.tail_cons, List.append_assoc] at hs hrec ⊢
    simp only [writeEntriesRest, List.nil_append, List.cons_append, List.append_assoc] at hv hs ⊢
    simp [ws, isWs, hs, hv, insert_fresh _ _ _ _ hk]
    simp only [writeStr, List.nil_append, List.cons_append, List.append_assoc] at hrec ⊢
    simpa using hrec

/-- **Every readable value reads back**: at a depth `d` with `d + k` within MAX_DEPTH and the mode's nesting limit,
a value nesting at most `k` deep is read back from its written form by json.rs's `value`, whatever a document puts
after it, at every fuel past three per character. -/
theorem readable_readsBack (md : Mode) (k : Nat) (v : Value) (h : Readable k v) :
    ∀ d, d + k ≤ maxDepth → d + k ≤ md.nesting → ReadsBack md d v := by
  induction h with
  | null k =>
    intro d hd _ f r _ hf
    obtain ⟨g, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
    rw [value.eq_2, ite_eq_right (by omega)]
    simp [write, ws, isWs, literal]
  | bool k b =>
    intro d hd _ f r _ hf
    obtain ⟨g, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
    rw [value.eq_2, ite_eq_right (by omega)]
    cases b <;> simp [write, ws, isWs, literal]
  | int k s hs =>
    intro d hd _ f r hr hf
    obtain ⟨g, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
    exact value_int md g d s hs r hr (by omega)
  | str k s =>
    intro d hd _ f r _ hf
    obtain ⟨g, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
    exact value_writeStr md g d s r (by omega)
  | arr k a ha ih =>
    intro d hd hn f r hr hf
    obtain ⟨g, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
    have hnn : ¬ d ≥ md.nesting := by omega
    rw [value.eq_2, ite_eq_right (by omega)]
    simp only [write, List.cons_append, List.append_assoc] at hf ⊢
    simp only [ws, isWs]
    simp only [hnn]
    simp
    cases a with
    | nil =>
      obtain ⟨g, rfl⟩ : ∃ h, g = h + 1 := ⟨g - 1, by simp [writeElems] at hf; omega⟩
      simp [writeElems, elements, ws, isWs]
    | cons x xs =>
      simp only [writeElems, List.append_assoc] at hf ⊢
      have := elements_loop md d r xs x [] true g (fun y hy =>
        ⟨ih y hy (d + 1) (by omega) (by omega), write_head k y (ha y hy)⟩) (by
          simp only [List.length_append, List.length_cons] at hf ⊢; omega)
      simpa using this
  | obj k m hm hnd ih =>
    intro d hd hn f r hr hf
    obtain ⟨g, rfl⟩ : ∃ g, f = g + 1 := ⟨f - 1, by omega⟩
    have hnn : ¬ d ≥ md.nesting := by omega
    rw [value.eq_2, ite_eq_right (by omega)]
    simp only [write, List.cons_append, List.append_assoc] at hf ⊢
    simp only [ws, isWs]
    simp only [hnn]
    simp
    cases m with
    | nil =>
      obtain ⟨g, rfl⟩ : ∃ h, g = h + 1 := ⟨g - 1, by simp [writeEntries] at hf; omega⟩
      simp [writeEntries, members, ws, isWs]
    | cons p ps =>
      obtain ⟨k', x⟩ := p
      simp only [writeEntries, List.append_assoc, List.cons_append] at hf ⊢
      have := members_loop md d r ps k' x [] true g (fun q hq => ih q hq (d + 1) (by omega) (by omega))
        (by simpa using hnd) (by simp only [List.length_append, List.length_cons] at hf ⊢; omega)
      simpa using this

theorem fromUTF8?_toBytes (cs : List Char) : String.fromUTF8? (toBytes cs) = some (String.ofList cs) := by
  obtain ⟨s, hs, hs'⟩ := (Utf8.fromUTF8?_spec (toBytes cs)).1 (toBytes_wellFormed cs)
  rw [hs]
  rw [toBytes, String.toUTF8_eq_toByteArray, String.toUTF8_eq_toByteArray] at hs'
  rw [String.toByteArray_inj.mp hs']

/-- **`parse_ordered`**: in either mode, a value nesting at most `k` deep, `k` within MAX_DEPTH and the mode's
nesting limit, with distinct keys and `int` texts json.rs returns, is read back from `ordered`. -/
theorem parseWith_ordered (md : Mode) (k : Nat) (v : Value) (h : Readable k v) (hk : k ≤ maxDepth)
    (hn : k ≤ md.nesting) : parseWith md (ordered v) = .ok v := by
  unfold parseWith ordered
  rw [fromUTF8?_toBytes]
  simp only [String.toList_ofList]
  unfold parseChars
  have := readable_readsBack md k v h 0 (by omega) (by omega) (3 * (write v).length + 3) [] (Or.inl rfl)
    (by simp)
  simp only [List.append_nil] at this
  rw [this]
  simp [ws]

theorem sortList_id (a : List Value) (h : ∀ x ∈ a, sortRec x = x) : sortList a = a := by
  induction a with
  | nil => simp [sortList]
  | cons x xs ih => simp only [sortList, h x (by simp), ih (fun y hy => h y (by simp [hy]))]

theorem sortObj_id (m : List (String × Value)) (h : ∀ p ∈ m, sortRec p.2 = p.2) : sortObj m = m := by
  induction m with
  | nil => simp [sortObj]
  | cons p m ih =>
    obtain ⟨k, x⟩ := p
    simp only [sortObj, h (k, x) (by simp), ih (fun q hq => h q (by simp [hq]))]

/-- A value whose objects are in key order is its own sorted form. -/
theorem sortRec_id (v : Value) (h : KeysSorted v) : sortRec v = v := by
  induction h with
  | null => simp [sortRec]
  | bool b => simp [sortRec]
  | int s => simp [sortRec]
  | str s => simp [sortRec]
  | arr a _ ih => simp only [sortRec, sortList_id a ih]
  | obj m _ hp ih =>
    simp only [sortRec, sortObj_id m ih, sortEntries]
    rw [List.mergeSort_of_pairwise (hp.imp (fun h => by simpa [keyLe] using h))]

theorem maxDepth_le_usizeMax : maxDepth ≤ usizeMax := by
  simp [maxDepth, usizeMax]

/-- **`parse_canonical`: `parse (canonical v) = ok v` for every value in the domain** (`Domain`: nesting within
MAX_DEPTH, distinct keys, `int` texts json.rs returns, objects in key order). -/
theorem parse_canonical (v : Value) (h : Domain v) : parse (canonical v) = .ok v := by
  have hc : canonical v = ordered (sortRec v) := rfl
  rw [hc, sortRec_id v h.2]
  exact parseWith_ordered _ maxDepth v h.1 (Nat.le_refl _) maxDepth_le_usizeMax

/-- **`parse_ordered`** for `parse`: every readable value within MAX_DEPTH, in any key order. -/
theorem parse_ordered (v : Value) (h : Readable maxDepth v) : parse (ordered v) = .ok v :=
  parseWith_ordered _ maxDepth v h (Nat.le_refl _) maxDepth_le_usizeMax

/-- **`canonical_injective`**: on the domain, two values with the same canonical bytes are equal. -/
theorem canonical_injective (v w : Value) (hv : Domain v) (hw : Domain w) (h : canonical v = canonical w) :
    v = w := by
  have h1 := parse_canonical v hv
  rw [h, parse_canonical w hw] at h1
  simp only [Except.ok.injEq] at h1
  exact h1.symm

end Assure.K1Json
