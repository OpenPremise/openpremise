import grammar.ReaderComplete

/-! THE SEPARATED LISTS ARE READ ONE WAY (`render_inj`): a filled sentence seen as SEGMENTS, each a fixed text or one
place's values, where texts and places alternate, a text before a place ends and a text after a place begins with a
byte no value holds, a text between two places is not the join text, every word of a text is a fixed word and no
value is one; then two such lists with the same bytes are the same list. The argument: a value is a maximal run of
the bytes its pattern allows, so where a fixed text of one list stood where a value of the other stands, that value
would be a word of the fixed text (`no_value_in_text`); and two places' values that start one text are cut alike
at the join text (`vals_vals`).

What this file does NOT establish: anything of a kind or of its load; grammar/ReaderRoundTrip.lean carries this
argument to the kinds. -/

namespace Assure.Reader

/-- A text whose first byte is one the run predicate refuses. -/
def HeadOff (P : UInt8 → Bool) (x : Bytes) : Prop := ∃ b r, x = b :: r ∧ P b = false

/-- A text whose last byte is one the run predicate refuses. -/
def LastOff (P : UInt8 → Bool) (x : Bytes) : Prop := ∃ a b, x = a ++ [b] ∧ P b = false

/-- A text every byte of which the run predicate takes. -/
def AllP (P : UInt8 → Bool) (v : Bytes) : Prop := ∀ b ∈ v, P b = true

/-- A byte the predicate refuses ends a word and starts the next search afresh. -/
theorem wordsGo_off (P : UInt8 → Bool) (acc : Bytes) (x : UInt8) (r : Bytes) (hx : P x = false) :
    wordsGo P acc (x :: r) = (if acc.isEmpty then [] else [acc.reverse]) ++ wordsGo P [] r := by
  cases h : acc.isEmpty <;> simp [wordsGo, hx, h]

/-- A run of taken bytes is carried into the word so far. -/
theorem wordsGo_run (P : UInt8 → Bool) (acc v r : Bytes) (hv : AllP P v) :
    wordsGo P acc (v ++ r) = wordsGo P (v.reverse ++ acc) r := by
  induction v generalizing acc with
  | nil => simp
  | cons b v ih =>
    have hb : P b = true := hv b (by simp)
    simp only [List.cons_append, wordsGo, hb, ite_true, List.reverse_cons, List.append_assoc]
    exact ih (b :: acc) (fun x hx => hv x (by simp [hx]))

/-- After a text ending in a refused byte, the words of what follows are found afresh. -/
theorem wordsGo_after (P : UInt8 → Bool) (a : Bytes) (x : UInt8) (r : Bytes) (hx : P x = false) :
    ∀ acc, ∃ pre, wordsGo P acc (a ++ x :: r) = pre ++ wordsGo P [] r := by
  induction a with
  | nil => intro acc; exact ⟨_, wordsGo_off P acc x r hx⟩
  | cons y a ih =>
    intro acc
    by_cases hy : P y = true
    · obtain ⟨pre, h⟩ := ih (y :: acc)
      exact ⟨pre, by simp [wordsGo, hy, h]⟩
    · have hy' : P y = false := by simpa using hy
      obtain ⟨pre, h⟩ := ih []
      refine ⟨(if acc.isEmpty then [] else [acc.reverse]) ++ pre, ?_⟩
      rw [List.cons_append, wordsGo_off P acc y _ hy', h, List.append_assoc]

/-- A maximal run, between a refused byte (or the start) and a refused byte (or the end), is a word. -/
theorem mem_words (P : UInt8 → Bool) (a v b : Bytes) (ha : a = [] ∨ LastOff P a) (hv : v ≠ []) (hp : AllP P v)
    (hb : b = [] ∨ HeadOff P b) : v ∈ words P (a ++ v ++ b) := by
  have hvb : v ∈ wordsGo P [] (v ++ b) := by
    rw [wordsGo_run P [] v b hp]
    rcases hb with rfl | ⟨x, r, rfl, hx⟩
    · have : v.reverse.isEmpty = false := by simpa using hv
      simp [wordsGo, this]
    · rw [wordsGo_off P _ x r hx]
      have : v.reverse.isEmpty = false := by simpa using hv
      simp [this]
  rcases ha with rfl | ⟨a', x, rfl, hx⟩
  · simpa [words] using hvb
  · obtain ⟨pre, h⟩ := wordsGo_after P a' x (v ++ b) hx []
    unfold words
    rw [List.append_assoc, List.append_assoc, List.singleton_append, h]
    exact List.mem_append_right _ hvb

/-- Two runs of taken bytes, each followed by a refused byte or the end, that start one text are the same. -/
theorem run_eq (P : UInt8 → Bool) (v w x y : Bytes) (hv : AllP P v) (hw : AllP P w)
    (hx : x = [] ∨ HeadOff P x) (hy : y = [] ∨ HeadOff P y) (h : v ++ x = w ++ y) : v = w ∧ x = y := by
  induction v generalizing w with
  | nil =>
    cases w with
    | nil => simpa using h
    | cons b w' =>
      exfalso
      rcases hx with rfl | ⟨c, r, rfl, hc⟩
      · simp at h
      · simp only [List.nil_append, List.cons_append, List.cons.injEq] at h
        rw [h.1] at hc
        have := hw b (by simp)
        simp [hc] at this
  | cons a v' ih =>
    cases w with
    | nil =>
      exfalso
      rcases hy with rfl | ⟨c, r, rfl, hc⟩
      · simp at h
      · simp only [List.nil_append, List.cons_append, List.cons.injEq] at h
        rw [← h.1] at hc
        have := hv a (by simp)
        simp [hc] at this
    | cons b w' =>
      simp only [List.cons_append, List.cons.injEq] at h
      obtain ⟨hab, h'⟩ := h
      subst hab
      have := ih w' (fun z hz => hv z (by simp [hz])) (fun z hz => hw z (by simp [hz])) h'
      exact ⟨by rw [this.1], this.2⟩

/-- A text that ends in a refused byte does not end in a non-empty run of taken bytes. -/
theorem lastOff_append (P : UInt8 → Bool) (x y : Bytes) (hy : y ≠ []) (hp : AllP P y) (h : LastOff P (x ++ y)) :
    False := by
  obtain ⟨a, b, hab, hb⟩ := h
  obtain ⟨y0, yl, rfl⟩ := List.eq_nil_or_concat y |>.resolve_left hy
  have : yl = b := by
    have := congrArg List.getLast? hab
    simpa using this
  subst this
  have := hp yl (by simp)
  simp [hb] at this

/-- THE WORKHORSE: a fixed text `g` (followed by nothing, or ending in a refused byte) that reaches past `a` cannot
start a text `a ++ v ++ y` in which `v` is a value standing as a maximal run: `v` would be a word of `g`. -/
theorem no_value_in_text (P : UInt8 → Bool) (W : Bytes → Prop) (g rest a v y : Bytes)
    (hg : ∀ w ∈ words P g, W w) (hrest : rest = [] ∨ LastOff P g) (h : g ++ rest = a ++ (v ++ y))
    (hlen : a.length < g.length) (ha : a = [] ∨ LastOff P a) (hv : v ≠ []) (hp : AllP P v) (hW : ¬ W v)
    (hy : y = [] ∨ HeadOff P y) : False := by
  rcases List.append_eq_append_iff.1 h with ⟨c, hga, hvc⟩ | ⟨c, hag, hrc⟩
  · -- a = g ++ c: a reaches g's end, against the length
    have := congrArg List.length hga
    simp at this
    omega
  · -- g = a ++ c, and v ++ y = c ++ rest
    have hc : c ≠ [] := by
      rintro rfl
      simp at hag
      subst hag
      omega
    rcases List.append_eq_append_iff.1 hrc.symm with ⟨d, hvc, hrd⟩ | ⟨d, hcv, hyd⟩
    · -- v = c ++ d: c is a run of taken bytes at g's end
      rcases hrest with rfl | hl
      · have hdy : d = [] ∧ y = [] := by simpa [eq_comm] using hrd
        obtain ⟨rfl, rfl⟩ := hdy
        simp only [List.append_nil] at hvc
        subst hvc
        apply hW
        apply hg
        rw [hag]
        simpa using mem_words P a v [] ha hv hp (Or.inl rfl)
      · rw [hag] at hl
        exact lastOff_append P a c hc (fun b hb => hp b (by rw [hvc]; simp [hb])) hl
    · -- c = v ++ d and y = d ++ rest
      by_cases hd : d = []
      · subst hd
        simp only [List.append_nil] at hcv
        subst hcv
        rcases hrest with rfl | hl
        · apply hW
          apply hg
          rw [hag]
          simpa using mem_words P a c [] ha hv hp (Or.inl rfl)
        · rw [hag] at hl
          exact lastOff_append P a c hv hp hl
      · have hdy : HeadOff P d := by
          obtain ⟨d0, ds, rfl⟩ := List.exists_cons_of_ne_nil hd
          rcases hy with hy0 | ⟨b, r, hbr, hb⟩
          · rw [hy0] at hyd
            simp at hyd
          · rw [hyd] at hbr
            simp only [List.cons_append, List.cons.injEq] at hbr
            exact ⟨d0, ds, rfl, hbr.1 ▸ hb⟩
        apply hW
        apply hg
        rw [hag, hcv, ← List.append_assoc]
        exact mem_words P a v d ha hv hp (Or.inr hdy)

/-- A segment of a filled sentence: a fixed text, or one place's values. -/
inductive Seg where
  | txt (f : Bytes)
  | vals (vs : List Bytes)

/-- A segment's bytes: the fixed text, or the values joined by the join text. -/
def Seg.render : Seg → Bytes
  | .txt f => f
  | .vals vs => joinVals vs

/-- A list of segments' bytes, one after another. -/
def render (L : List Seg) : Bytes := L.flatMap Seg.render

/-- A value as the uniqueness argument needs it: not empty, every byte taken, and not a fixed word. -/
def Val (P : UInt8 → Bool) (W : Bytes → Prop) (v : Bytes) : Prop := v ≠ [] ∧ AllP P v ∧ ¬ W v

/-- A fixed text as the argument needs it: not empty, and each of its words a fixed word. -/
def TxtOK (P : UInt8 → Bool) (W : Bytes → Prop) (f : Bytes) : Prop := f ≠ [] ∧ ∀ w ∈ words P f, W w

/-- A place's values as the argument needs them: one or more, each a value. -/
def ValsOK (P : UInt8 → Bool) (W : Bytes → Prop) (vs : List Bytes) : Prop := vs ≠ [] ∧ ∀ v ∈ vs, Val P W v

/-- A SEPARATED list of segments: fixed texts and places alternate; a text before a place ends in a refused byte; a
text after a place begins with one; a text between two places is not the join text. -/
inductive Good (P : UInt8 → Bool) (W : Bytes → Prop) : List Seg → Prop
  | nil : Good P W []
  | txtLast (f : Bytes) : TxtOK P W f → Good P W [.txt f]
  | txtVals (f : Bytes) (vs : List Bytes) (L : List Seg) : TxtOK P W f → LastOff P f →
      Good P W (.vals vs :: L) → Good P W (.txt f :: .vals vs :: L)
  | valsLast (vs : List Bytes) : ValsOK P W vs → Good P W [.vals vs]
  | valsTxt (vs : List Bytes) (f : Bytes) (L : List Seg) : ValsOK P W vs → HeadOff P f →
      (L = [] ∨ f ≠ joinText) → Good P W (.txt f :: L) → Good P W (.vals vs :: .txt f :: L)

/-- The join text and what follows a place's first value. -/
def tailJ : List Bytes → Bytes
  | [] => []
  | w :: r => joinText ++ joinVals (w :: r)

/-- A place's joined values are its first value, then the rest after the join text. -/
theorem joinVals_cons (v : Bytes) (r : List Bytes) : joinVals (v :: r) = v ++ tailJ r := by
  cases r <;> simp [joinVals, tailJ]

/-- What follows a place's first value starts with a refused byte, or is nothing. -/
theorem vals_head (P : UInt8 → Bool) (W : Bytes → Prop) (h44 : P 44 = false) (v : Bytes) (r : List Bytes)
    (L : List Seg) (h : Good P W (.vals (v :: r) :: L)) :
    Val P W v ∧ (tailJ r ++ render L = [] ∨ HeadOff P (tailJ r ++ render L)) := by
  have hv : ValsOK P W (v :: r) := by cases h <;> assumption
  refine ⟨hv.2 v (by simp), ?_⟩
  cases r with
  | cons w r' => exact Or.inr ⟨44, 32 :: (joinVals (w :: r') ++ render L), by simp [tailJ, joinText], h44⟩
  | nil =>
    cases h with
    | valsLast => exact Or.inl (by simp [tailJ, render])
    | valsTxt _ f L' _ hf _ _ =>
      obtain ⟨b, q, rfl, hb⟩ := hf
      exact Or.inr ⟨b, q ++ render L', by simp [tailJ, render, Seg.render], hb⟩

/-- A place's segment with what follows is its first value, then a text that starts with a refused byte or nothing. -/
theorem vals_split (P : UInt8 → Bool) (W : Bytes → Prop) (h44 : P 44 = false) (vs : List Bytes) (L : List Seg)
    (h : Good P W (.vals vs :: L)) :
    ∃ v y, render (.vals vs :: L) = v ++ y ∧ Val P W v ∧ (y = [] ∨ HeadOff P y) := by
  cases vs with
  | nil =>
    exfalso
    have hv : ValsOK P W [] := by cases h <;> assumption
    exact hv.1 rfl
  | cons v r =>
    obtain ⟨hv, hy⟩ := vals_head P W h44 v r L h
    exact ⟨v, tailJ r ++ render L, by simp [render, Seg.render, joinVals_cons], hv, hy⟩

/-- The tail of a separated list is separated. -/
theorem good_tail (P : UInt8 → Bool) (W : Bytes → Prop) (s : Seg) (L : List Seg) (h : Good P W (s :: L)) :
    Good P W L := by
  cases h with
  | txtLast => exact .nil
  | txtVals _ _ _ _ _ h' => exact h'
  | valsLast => exact .nil
  | valsTxt _ _ _ _ _ _ h' => exact h'

/-- A separated list that is not empty has bytes. -/
theorem render_ne_nil (P : UInt8 → Bool) (W : Bytes → Prop) (h44 : P 44 = false) (s : Seg) (L : List Seg)
    (h : Good P W (s :: L)) : render (s :: L) ≠ [] := by
  cases s with
  | txt f =>
    have hf : TxtOK P W f := by cases h <;> assumption
    simp [render, Seg.render, hf.1]
  | vals vs =>
    obtain ⟨v, y, hr, hv, _⟩ := vals_split P W h44 vs L h
    rw [hr]
    simp [hv.1]

/-- A fixed text cannot start where a place's first value starts. -/
theorem txt_vals (P : UInt8 → Bool) (W : Bytes → Prop) (h44 : P 44 = false) (f : Bytes) (A : List Seg)
    (vs : List Bytes) (B : List Seg) (hA : Good P W (.txt f :: A)) (hB : Good P W (.vals vs :: B))
    (h : render (.txt f :: A) = render (.vals vs :: B)) : False := by
  obtain ⟨v, y, hr, hv, hy⟩ := vals_split P W h44 vs B hB
  have hf : TxtOK P W f := by cases hA <;> assumption
  have hrest : render A = [] ∨ LastOff P f := by
    cases hA with
    | txtLast => exact Or.inl rfl
    | txtVals _ _ _ _ hl _ => exact Or.inr hl
  rw [hr] at h
  have h' : f ++ render A = [] ++ (v ++ y) := by simpa [render, Seg.render] using h
  exact no_value_in_text P W f (render A) [] v y hf.2 hrest h' (by simp; exact List.length_pos_iff.2 hf.1)
    (Or.inl rfl) hv.1 hv.2.1 hv.2.2 hy

/-- Two fixed texts that start one text, where the first is the shorter, are the same. -/
theorem txt_txt_one (P : UInt8 → Bool) (W : Bytes → Prop) (h44 : P 44 = false) (f g a : Bytes) (A B : List Seg)
    (hA : Good P W (.txt f :: A)) (hB : Good P W (.txt g :: B)) (hg : g = f ++ a) (ha : a ≠ [])
    (hr : render A = a ++ render B) : False := by
  cases hA with
  | txtLast =>
    have : a ++ render B = [] := by rw [← hr]; rfl
    simp at this
    exact ha this.1
  | txtVals _ vs L hf hl hgood =>
    obtain ⟨v, y, hrv, hv, hy⟩ := vals_split P W h44 vs L hgood
    have hgT : TxtOK P W g := by cases hB <;> assumption
    have hrest : render B = [] ∨ LastOff P g := by
      cases hB with
      | txtLast => exact Or.inl rfl
      | txtVals _ _ _ _ hl' _ => exact Or.inr hl'
    have heq : g ++ render B = f ++ (v ++ y) := by
      rw [hg, ← hrv, List.append_assoc, ← hr]
    have hlen : f.length < g.length := by
      rw [hg, List.length_append]
      have := List.length_pos_iff.2 ha
      omega
    exact no_value_in_text P W g (render B) f v y hgT.2 hrest heq hlen (Or.inr hl) hv.1 hv.2.1 hv.2.2 hy

/-- Two fixed texts that start one text are the same, and so is what follows them. -/
theorem txt_txt (P : UInt8 → Bool) (W : Bytes → Prop) (h44 : P 44 = false) (f g : Bytes) (A B : List Seg)
    (hA : Good P W (.txt f :: A)) (hB : Good P W (.txt g :: B))
    (h : f ++ render A = g ++ render B) : f = g ∧ render A = render B := by
  rcases List.append_eq_append_iff.1 h with ⟨a, hga, hra⟩ | ⟨c, hfc, hrc⟩
  · by_cases ha : a = []
    · subst ha
      simp at hga
      subst hga
      simpa using hra
    · exact (txt_txt_one P W h44 f g a A B hA hB hga ha hra).elim
  · by_cases hc : c = []
    · subst hc
      simp at hfc
      subst hfc
      simpa using hrc.symm
    · exact (txt_txt_one P W h44 g f c B A hB hA hfc hc hrc).elim

/-- A separated list that starts with a place starts with a taken byte. -/
theorem vals_first (P : UInt8 → Bool) (W : Bytes → Prop) (h44 : P 44 = false) (vs : List Bytes) (L : List Seg)
    (h : Good P W (.vals vs :: L)) : ∃ b r, render (.vals vs :: L) = b :: r ∧ P b = true := by
  obtain ⟨v, y, hr, hv, _⟩ := vals_split P W h44 vs L h
  obtain ⟨b, q, rfl⟩ := List.exists_cons_of_ne_nil hv.1
  exact ⟨b, q ++ y, by rw [hr]; rfl, hv.2.1 b (by simp)⟩

/-- A place whose values end cannot stand where another place's values go on past the join text. -/
theorem join_vs_txt (P : UInt8 → Bool) (W : Bytes → Prop) (h44 : P 44 = false) (h32 : P 32 = false)
    (us : List Bytes) (A : List Seg) (g : Bytes) (B : List Seg)
    (hA : Good P W (.vals us :: A)) (hB : Good P W (.txt g :: B)) (hg : B = [] ∨ g ≠ joinText)
    (h : joinText ++ render (.vals us :: A) = g ++ render B) : False := by
  obtain ⟨v, y, hr, hv, hy⟩ := vals_split P W h44 us A hA
  rw [hr] at h
  have hgT : TxtOK P W g := by cases hB <;> assumption
  have hjoin : LastOff P joinText := ⟨[44], 32, rfl, h32⟩
  cases hB with
  | txtLast =>
    have h' : g ++ [] = joinText ++ (v ++ y) := by simpa [render] using h.symm
    have hlen : joinText.length < g.length := by
      have := congrArg List.length h'
      have := List.length_pos_iff.2 hv.1
      simp [joinText] at *
      omega
    exact no_value_in_text P W g [] joinText v y hgT.2 (Or.inl rfl) h' hlen (Or.inr hjoin) hv.1 hv.2.1 hv.2.2 hy
  | txtVals _ ws L hf hl hgood =>
    have hne : g ≠ joinText := by
      rcases hg with h0 | h0
      · simp at h0
      · exact h0
    rcases List.append_eq_append_iff.1 h with ⟨c, hgc, hrc⟩ | ⟨c, hjc, hrc⟩
    · -- g = joinText ++ c
      have hc : c ≠ [] := by
        rintro rfl
        simp at hgc
        exact hne hgc
      have hlen : joinText.length < g.length := by
        rw [hgc, List.length_append]
        have := List.length_pos_iff.2 hc
        omega
      have h' : g ++ render (.vals ws :: L) = joinText ++ (v ++ y) := h.symm
      exact no_value_in_text P W g _ joinText v y hgT.2 (Or.inr hl) h' hlen (Or.inr hjoin) hv.1 hv.2.1 hv.2.2 hy
    · -- joinText = g ++ c: g is the comma alone, and a place's value would start with the space
      obtain ⟨b, q, hbq, hb⟩ := vals_first P W h44 ws L hgood
      obtain ⟨g0, gs, rfl⟩ := List.exists_cons_of_ne_nil hgT.1
      simp only [joinText, List.cons_append, List.cons.injEq] at hjc
      obtain ⟨rfl, hjc⟩ := hjc
      cases gs with
      | nil =>
        simp only [List.nil_append] at hjc
        subst hjc
        rw [hbq] at hrc
        simp only [List.cons_append, List.cons.injEq] at hrc
        rw [hrc.1] at hb
        simp [h32] at hb
      | cons g1 gs' =>
        simp only [List.cons_append, List.cons.injEq] at hjc
        obtain ⟨rfl, hjc⟩ := hjc
        have : gs' = [] ∧ c = [] := by simpa using hjc.symm
        obtain ⟨rfl, rfl⟩ := this
        exact hne rfl

/-- The tail of a place's values, past its first value, is still separated. -/
theorem good_vals_tail (P : UInt8 → Bool) (W : Bytes → Prop) (v w : Bytes) (r : List Bytes) (L : List Seg)
    (h : Good P W (.vals (v :: w :: r) :: L)) : Good P W (.vals (w :: r) :: L) := by
  have sub : ValsOK P W (v :: w :: r) → ValsOK P W (w :: r) := fun hv =>
    ⟨by simp, fun x hx => hv.2 x (List.mem_cons_of_mem _ hx)⟩
  cases h with
  | valsLast _ hv => exact .valsLast _ (sub hv)
  | valsTxt _ f L' hv hf hj hg => exact .valsTxt _ f L' (sub hv) hf hj hg

/-- Two places' values that start one text are the same values, and what follows them is the same. -/
theorem vals_vals (P : UInt8 → Bool) (W : Bytes → Prop) (h44 : P 44 = false) (h32 : P 32 = false) :
    ∀ (vs ws : List Bytes) (A B : List Seg), Good P W (.vals vs :: A) → Good P W (.vals ws :: B) →
      render (.vals vs :: A) = render (.vals ws :: B) → vs = ws ∧ render A = render B := by
  intro vs
  induction vs with
  | nil =>
    intro ws A B hA _ _
    have hv : ValsOK P W [] := by cases hA <;> assumption
    exact (hv.1 rfl).elim
  | cons v vs' ih =>
    intro ws A B hA hB h
    cases ws with
    | nil =>
      have hv : ValsOK P W [] := by cases hB <;> assumption
      exact (hv.1 rfl).elim
    | cons w ws' =>
      obtain ⟨hv, hx⟩ := vals_head P W h44 v vs' A hA
      obtain ⟨hw, hy⟩ := vals_head P W h44 w ws' B hB
      have h' : v ++ (tailJ vs' ++ render A) = w ++ (tailJ ws' ++ render B) := by
        simpa [render, Seg.render, joinVals_cons] using h
      obtain ⟨rfl, hxy⟩ := run_eq P v w _ _ hv.2.1 hw.2.1 hx hy h'
      cases vs' with
      | nil =>
        cases ws' with
        | nil => exact ⟨rfl, by simpa [tailJ] using hxy⟩
        | cons w2 r2 =>
          exfalso
          cases hA with
          | valsLast => simp [tailJ, render, joinText] at hxy
          | valsTxt _ g L hvs hg hj hgood =>
            have hB' := good_vals_tail P W v w2 r2 B hB
            have e : joinText ++ render (.vals (w2 :: r2) :: B) = g ++ render L := by
              simpa [tailJ, render, Seg.render, List.append_assoc] using hxy.symm
            exact join_vs_txt P W h44 h32 (w2 :: r2) B g L hB' hgood hj e
      | cons v2 r1 =>
        cases ws' with
        | nil =>
          exfalso
          cases hB with
          | valsLast => simp [tailJ, render, joinText] at hxy
          | valsTxt _ g L hws hg hj hgood =>
            have hA' := good_vals_tail P W v v2 r1 A hA
            have e : joinText ++ render (.vals (v2 :: r1) :: A) = g ++ render L := by
              simpa [tailJ, render, Seg.render, List.append_assoc] using hxy
            exact join_vs_txt P W h44 h32 (v2 :: r1) A g L hA' hgood hj e
        | cons w2 r2 =>
          have hA' := good_vals_tail P W v v2 r1 A hA
          have hB' := good_vals_tail P W v w2 r2 B hB
          have e : render (.vals (v2 :: r1) :: A) = render (.vals (w2 :: r2) :: B) := by
            simpa [tailJ, render, Seg.render, joinText, List.append_assoc] using hxy
          obtain ⟨h1, h2⟩ := ih (w2 :: r2) A B hA' hB' e
          exact ⟨by rw [h1], h2⟩

/-- THE SEPARATED LISTS ARE READ ONE WAY: two separated lists of segments with the same bytes are the same list. -/
theorem render_inj (P : UInt8 → Bool) (W : Bytes → Prop) (h44 : P 44 = false) (h32 : P 32 = false) :
    ∀ (L1 L2 : List Seg), Good P W L1 → Good P W L2 → render L1 = render L2 → L1 = L2 := by
  intro L1
  induction L1 with
  | nil =>
    intro L2 _ h2 h
    cases L2 with
    | nil => rfl
    | cons s L => exact (render_ne_nil P W h44 s L h2 (by rw [← h]; rfl)).elim
  | cons s A ih =>
    intro L2 h1 h2 h
    cases L2 with
    | nil => exact (render_ne_nil P W h44 s A h1 h).elim
    | cons s' B =>
      cases s with
      | txt f =>
        cases s' with
        | txt g =>
          have e : f ++ render A = g ++ render B := by simpa [render, Seg.render] using h
          obtain ⟨rfl, hr⟩ := txt_txt P W h44 f g A B h1 h2 e
          rw [ih B (good_tail P W _ A h1) (good_tail P W _ B h2) hr]
        | vals ws => exact (txt_vals P W h44 f A ws B h1 h2 h).elim
      | vals vs =>
        cases s' with
        | txt g => exact (txt_vals P W h44 g B vs A h2 h1 h.symm).elim
        | vals ws =>
          obtain ⟨rfl, hr⟩ := vals_vals P W h44 h32 vs ws A B h1 h2 h
          rw [ih B (good_tail P W _ A h1) (good_tail P W _ B h2) hr]

end Assure.Reader
