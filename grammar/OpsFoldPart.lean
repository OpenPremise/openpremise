import grammar.OpsFold

/-! The second form of the one function that makes a fold's table from an order of words: the table of a PART's
fold, beside the first form (grammar/OpsFold.lean) and changing nothing in it. A part is one kind of answer; its
fold reads one word from the answers of that kind, and the obligation's fold reads one word from the parts' words.
The first form, `orderTable`, has no row for the no-case word. The second form, `partTable`, is the first form's rows
and one last row that tests the no-case word and gives it, so that a group whose every member is known at the
no-case word answers known with the no-case word. `partTable` is the one table of a fold, of a part and of an
obligation alike: an obligation every part of which reads the no-case word reads the no-case word, its status known
(`twoSteps_all_noCase`, the fold's last line), and a holds at an obligation rests on a part that reads holds
(`twoSteps_holds_only`). Here: `partTable`, its statements in the operator's own model, the statement that the
no-case word comes out of a fold only from a group whose every member is known, the two steps together, and the form
where the run hands the rows it read whole and empty (`eachCaseE`, `decideEachE`; with no such row, `decideEach`).
The load's refusals that keep a member's word inside the order, and the run's read of which relations are whole and
empty, are not here. -/

namespace Assure.Ops

open Assure.Vocab

namespace Fold

/-! ## `partTable` -/

/-- **`partTable`**: the second form, the table of a part's fold: the rows of `orderTable` and one last row, at the
next rank, that tests `word` against the no-case word and gives the no-case word. -/
def partTable (noCase : String) (order : List String) : PrecedenceTable :=
  ⟨(orderTable noCase order).rows ++ [wordRow (tableWords noCase order).length noCase]⟩

/-! ## How the rows fire -/

/-- The first-match search over two lists of rows in turn is the first list's row, else the second list's. -/
theorem firingRow_append (ms : List Fact) : ∀ (rows extra : List PrecedenceRow),
    firingRow ms (rows ++ extra) = (firingRow ms rows).or (firingRow ms extra)
  | [], extra => by simp [firingRow]
  | r :: rs, extra => by
    simp only [List.cons_append, firingRow]
    cases r.fires ms with
    | no => exact firingRow_append ms rs extra
    | yes => rfl
    | unknown => rfl

/-- Where no row of a list fires, every row of it reads no. -/
theorem firingRow_none (ms : List Fact) : ∀ (rows : List PrecedenceRow), firingRow ms rows = none →
    ∀ r ∈ rows, r.fires ms = .no
  | [], _, r, hr => by simp at hr
  | r0 :: rs, h, r, hr => by
    simp only [firingRow] at h
    cases hf : r0.fires ms with
    | no =>
      rw [hf] at h
      simp only [List.mem_cons] at hr
      rcases hr with hr | hr
      · rw [hr]; exact hf
      · exact firingRow_none ms rs h r hr
    | yes => rw [hf] at h; cases h
    | unknown => rw [hf] at h; cases h

/-- A member that meets a word's row carries that word. -/
theorem meets_wordRow {i : Nat} {w : String} {m : Fact} (h : allHold (wordRow i w).«when» m = .yes) :
    m.getV "word" = some w := by
  rw [allHold_wordRow] at h
  cases hv : m.getV "word" with
  | none => rw [hv] at h; cases h
  | some v =>
    rw [hv] at h
    by_cases hvw : v = w
    · rw [hvw]
    · simp [hvw] at h

/-- Every word of a list has a row among its rows. -/
theorem wordRow_mem_rowsFrom : ∀ (i : Nat) (ws : List String) (w : String), w ∈ ws →
    ∃ j, wordRow j w ∈ rowsFrom i ws
  | _, [], _, h => by simp at h
  | i, x :: xs, w, h => by
    simp only [List.mem_cons] at h
    rcases h with h | h
    · subst h; exact ⟨i, by simp [rowsFrom]⟩
    · obtain ⟨j, hj⟩ := wordRow_mem_rowsFrom (i + 1) xs w h
      exact ⟨j, by simp [rowsFrom, hj]⟩

/-- The row a list of word rows fires is the row of a word of the list; every member reads no on each row before it,
so that no member carries a word before it, and, where a row comes before it, every member carries a word. -/
theorem firingRow_rowsFrom_some (ms : List Fact) : ∀ (i : Nat) (ws : List String) (r : PrecedenceRow),
    firingRow ms (rowsFrom i ws) = some r →
      ∃ pre w post, ws = pre ++ w :: post ∧ r = wordRow (i + pre.length) w ∧
        (∀ v ∈ pre, ∀ m ∈ ms, m.getV "word" ≠ some v) ∧
        (pre ≠ [] → ∀ m ∈ ms, ∃ x, m.getV "word" = some x)
  | _, [], r, h => by simp [rowsFrom, firingRow] at h
  | i, w :: ws, r, h => by
    simp only [rowsFrom, firingRow] at h
    cases hf : (wordRow i w).fires ms with
    | no =>
      rw [hf] at h
      obtain ⟨pre, w', post, hws, hr, hpre, _⟩ := firingRow_rowsFrom_some ms (i + 1) ws r h
      have hno := fires_no hf
      have hcar : ∀ m ∈ ms, ∃ x, m.getV "word" = some x ∧ x ≠ w := by
        intro m hm
        have := hno m hm
        rw [allHold_wordRow] at this
        cases hv : m.getV "word" with
        | none => rw [hv] at this; cases this
        | some x =>
          rw [hv] at this
          by_cases hx : x = w
          · simp [hx] at this
          · exact ⟨x, rfl, hx⟩
      refine ⟨w :: pre, w', post, by simp [hws], ?_, ?_, ?_⟩
      · rw [hr]; simp only [List.length_cons]; congr 1; omega
      · intro v hv m hm
        simp only [List.mem_cons] at hv
        rcases hv with hv | hv
        · obtain ⟨x, hx, hxw⟩ := hcar m hm
          rw [hx, hv]; simpa using hxw
        · exact hpre v hv m hm
      · intro _ m hm
        obtain ⟨x, hx, _⟩ := hcar m hm
        exact ⟨x, hx⟩
    | yes =>
      rw [hf] at h; cases h
      exact ⟨[], w, ws, rfl, by simp, by simp, by simp⟩
    | unknown =>
      rw [hf] at h; cases h
      exact ⟨[], w, ws, rfl, by simp, by simp, by simp⟩

/-- Where a row of `orderTable` fires, the part's fold reads as the first form's: the last row is not reached. -/
theorem partCase_of_order_fires (noCase : String) (order : List String) (expects : List Expected) (g : EachGroup)
    (h : (firingRow g.members (orderTable noCase order).rows).isSome) :
    eachCase (partTable noCase order) expects g = eachCase (orderTable noCase order) expects g := by
  obtain ⟨r, hr⟩ := Option.isSome_iff_exists.mp h
  unfold eachCase
  simp only [partTable]
  rw [firingRow_append, hr]
  rfl

/-- Where no row of `orderTable` fires, past the form's first two cases, the part's fold is decided by its last row
alone. -/
theorem partCase_of_order_none (noCase : String) (order : List String) (expects : List Expected) (g : EachGroup)
    (hkey : g.nullKey = false) (hexp : firstUnmatched expects g = none)
    (h : firingRow g.members (orderTable noCase order).rows = none) :
    eachCase (partTable noCase order) expects g =
      match firingRow g.members [wordRow (tableWords noCase order).length noCase] with
      | some r =>
        match restsOn r g.members with
        | some m => .known r m
        | none => .notKnown
      | none => .notKnown := by
  unfold eachCase
  simp only [hkey, hexp, partTable]
  rw [firingRow_append, h]
  rfl

/-! ## The part's fold, in the ruling's words -/

/-- **`partFold_reads`**: the second form's statement, over the operator's own model, past the form's first two cases
(no null key; every agreeing entry matched), over a group whose members are all known and each carry a word of the
order (the no-case word among them). A part's fold reads the order's highest word present among its known members:
where `combine` gives `w`, the group's case is known with word `w`, resting on a member that carries `w`; else, where
the group has a member, every member reads the no-case word and the case is known with the no-case word; else (a
group with no member) it is the fourth case, not known. -/
theorem partFold_reads (noCase : String) (order : List String) (expects : List Expected) (g : EachGroup)
    (hkey : g.nullKey = false) (hexp : firstUnmatched expects g = none)
    (hcases : ∀ m ∈ g.members, m.status = .known ∧ ∃ v, m.getV "word" = some v ∧ v ∈ order) :
    (∀ w, combine noCase order (g.members.filterMap (·.getV "word")) = some w →
      ∃ r m, eachCase (partTable noCase order) expects g = .known r m ∧ r.reason_ref = some w ∧
        m ∈ g.members ∧ m.getV "word" = some w) ∧
    (combine noCase order (g.members.filterMap (·.getV "word")) = none → g.members ≠ [] →
      (∀ m ∈ g.members, m.getV "word" = some noCase) ∧
      ∃ r m, eachCase (partTable noCase order) expects g = .known r m ∧ r.reason_ref = some noCase ∧
        m ∈ g.members ∧ m.getV "word" = some noCase) ∧
    (g.members = [] → eachCase (partTable noCase order) expects g = .notKnown) := by
  have hall : ∀ m ∈ g.members, ∃ v, m.getV "word" = some v := fun m hm =>
    let ⟨v, hv, _⟩ := (hcases m hm).2; ⟨v, hv⟩
  have hf := firingRow_words g.members hall 0 (tableWords noCase order)
  have hfirst := fold_reads_as_combine noCase order expects g hkey hexp (fun m hm => ⟨(hcases m hm).1, hall m hm⟩)
  refine ⟨?_, ?_, ?_⟩
  · intro w hw
    obtain ⟨r, m, hc, hr, hm, hmw⟩ := hfirst.1 w hw
    obtain ⟨_, _, hfr, _⟩ := (eachCase_known_iff _ _ _ _ _).mp hc
    refine ⟨r, m, ?_, hr, hm, hmw⟩
    rw [partCase_of_order_fires noCase order expects g (by rw [hfr]; rfl), hc]
  · intro hn hne
    have hnone : firingRow g.members (orderTable noCase order).rows = none := hf.2 hn
    -- every member's word is in the order and not a word with a row, so it is the no-case word
    have hnc : ∀ m ∈ g.members, m.getV "word" = some noCase := by
      intro m hm
      obtain ⟨_, v, hv, hvo⟩ := hcases m hm
      by_cases hvn : v = noCase
      · rw [hv, hvn]
      · exfalso
        have hvt : v ∈ tableWords noCase order := by simp [tableWords, hvo, hvn]
        obtain ⟨j, hj⟩ := wordRow_mem_rowsFrom 0 _ v hvt
        have := firingRow_none g.members _ hnone _ hj
        have h2 := fires_no this m hm
        rw [allHold_wordRow, hv] at h2
        simp at h2
    refine ⟨hnc, ?_⟩
    obtain ⟨m0, hm0⟩ := List.exists_mem_of_ne_nil _ hne
    let last := wordRow (tableWords noCase order).length noCase
    have hy : allHold last.«when» m0 = .yes := by
      show allHold (wordRow _ noCase).«when» m0 = .yes
      rw [allHold_wordRow, hnc m0 hm0]; simp
    have hfy : last.fires g.members = .yes := fires_yes_of_mem hm0 hy
    have hlast : firingRow g.members [last] = some last := by simp [firingRow, hfy]
    have hsome : (restsOn last g.members).isSome := by
      rw [restsOn_isSome_iff]; exact ⟨m0, hm0, (hcases m0 hm0).1, hy⟩
    obtain ⟨m, hm⟩ := Option.isSome_iff_exists.mp hsome
    obtain ⟨hmem, _, hmeet, _⟩ := restsOn_spec hm
    refine ⟨last, m, ?_, rfl, hmem, meets_wordRow hmeet⟩
    rw [partCase_of_order_none noCase order expects g hkey hexp hnone]
    show (match firingRow g.members [last] with
      | some r => match restsOn r g.members with
        | some m => EachCase.known r m
        | none => .notKnown
      | none => .notKnown) = _
    rw [hlast]; simp only [hm]
  · intro hemp
    have hnone : firingRow g.members (orderTable noCase order).rows = none := by
      rw [hemp]
      show firingRow [] (rowsFrom 0 (tableWords noCase order)) = none
      generalize (tableWords noCase order) = ws
      generalize 0 = i
      induction ws generalizing i with
      | nil => rfl
      | cons w ws ih =>
        simp only [rowsFrom, firingRow]
        have : (wordRow i w).fires [] = .no := by simp [PrecedenceRow.fires]
        rw [this]; exact ih (i + 1)
    rw [partCase_of_order_none noCase order expects g hkey hexp hnone, hemp]
    have : (wordRow (tableWords noCase order).length noCase).fires [] = .no := by simp [PrecedenceRow.fires]
    simp [firingRow, this]

/-- **`partFold_beside_gap`**: past the form's first two cases, a part whose group holds a member that carries no word
(every answer of the form that is not known carries none) is known only with the table's first row, the first word
of the order that has a row (the no-case word where the order has no other), resting on a known member that carries
it; in every other state it is not known. -/
theorem partFold_beside_gap (noCase : String) (order : List String) (expects : List Expected) (g : EachGroup)
    (b : Fact) (hb : b ∈ g.members) (hbw : b.getV "word" = none) :
    ∀ r m, eachCase (partTable noCase order) expects g = .known r m →
      ∃ w, (tableWords noCase order ++ [noCase]).head? = some w ∧ r.reason_ref = some w ∧
        m.status = .known ∧ m.getV "word" = some w := by
  intro r m h
  obtain ⟨_, _, hfr, hro⟩ := (eachCase_known_iff _ _ _ _ _).mp h
  obtain ⟨_, hk, hmeet, _⟩ := restsOn_spec hro
  have hrows : (partTable noCase order).rows =
      rowsFrom 0 (tableWords noCase order ++ [noCase]) := by
    simp only [partTable, orderTable]
    generalize tableWords noCase order = ws
    suffices ∀ i, rowsFrom i ws ++ [wordRow (i + ws.length) noCase] = rowsFrom i (ws ++ [noCase]) by
      simpa using this 0
    induction ws with
    | nil => intro i; simp [rowsFrom]
    | cons x xs ih =>
      intro i
      simp only [rowsFrom, List.cons_append, List.length_cons]
      have := ih (i + 1)
      rw [show i + (xs.length + 1) = i + 1 + xs.length by omega, this]
  rw [hrows] at hfr
  cases hws : tableWords noCase order ++ [noCase] with
  | nil => simp at hws
  | cons w ws =>
    rw [hws] at hfr
    rw [firingRow_first_of_gap g.members b hb hbw 0 w ws] at hfr
    cases hfr
    exact ⟨w, rfl, rfl, hk, meets_wordRow hmeet⟩

/-! ## The ruling's reason -/

/-- **`partFold_noCase_only_from_known`**: the no-case word comes out of a part's fold only from a group whose every
member is known. In a table made by `partTable` from an order with a word that has a row, over a group whose members
that are not known carry no word (as every answer of the form that is not known), a case known with the no-case word
has a member, every member is known and carries a word that has no row, and the member it rests on carries the no-case
word. -/
theorem partFold_noCase_only_from_known (noCase : String) (order : List String) (expects : List Expected)
    (g : EachGroup) (hrow : tableWords noCase order ≠ [])
    (hgap : ∀ m ∈ g.members, m.status ≠ .known → m.getV "word" = none)
    (r : PrecedenceRow) (m : Fact) (h : eachCase (partTable noCase order) expects g = .known r m)
    (hr : r.reason_ref = some noCase) :
    m ∈ g.members ∧ m.getV "word" = some noCase ∧
      ∀ m' ∈ g.members, m'.status = .known ∧ ∃ v, m'.getV "word" = some v ∧ v ∉ tableWords noCase order := by
  obtain ⟨_, _, hfr, hro⟩ := (eachCase_known_iff _ _ _ _ _).mp h
  obtain ⟨hmem, _, hmeet, _⟩ := restsOn_spec hro
  simp only [partTable] at hfr
  rw [firingRow_append] at hfr
  cases ho : firingRow g.members (orderTable noCase order).rows with
  | some r0 =>
    rw [ho] at hfr
    simp only [Option.some_or] at hfr
    cases hfr
    obtain ⟨i, hi, _⟩ := firingRow_index g.members _ _ ho
    have := (orderTable_names_every_word noCase order).2.2.1 r (row_of_index hi)
    exact absurd hr this
  | none =>
    rw [ho] at hfr
    simp only [Option.none_or] at hfr
    have hlast : r = wordRow (tableWords noCase order).length noCase := by
      simp only [firingRow] at hfr
      split at hfr
      · cases hfr
      · cases hfr; rfl
    have hall := firingRow_none g.members _ ho
    -- each member reads no on every row of `orderTable`
    have hcarry : ∀ m' ∈ g.members, ∃ v, m'.getV "word" = some v ∧ v ∉ tableWords noCase order := by
      intro m' hm'
      cases hv : m'.getV "word" with
      | none =>
        exfalso
        obtain ⟨w0, hw0⟩ := List.exists_mem_of_ne_nil _ hrow
        obtain ⟨j, hj⟩ := wordRow_mem_rowsFrom 0 _ w0 hw0
        have h2 := fires_no (hall _ hj) m' hm'
        rw [allHold_wordRow, hv] at h2
        cases h2
      | some v =>
        refine ⟨v, rfl, fun hvt => ?_⟩
        obtain ⟨j, hj⟩ := wordRow_mem_rowsFrom 0 _ v hvt
        have h2 := fires_no (hall _ hj) m' hm'
        rw [allHold_wordRow, hv] at h2
        simp at h2
    refine ⟨hmem, by rw [hlast] at hmeet; exact meets_wordRow hmeet, ?_⟩
    intro m' hm'
    obtain ⟨v, hv, hvt⟩ := hcarry m' hm'
    refine ⟨?_, v, hv, hvt⟩
    by_cases hk : m'.status = .known
    · exact hk
    · rw [hgap m' hm' hk] at hv
      cases hv

/-! ## The two steps together -/

/-- An answer of the form that is not known carries no word, read by its name, where no copied key or stamp field is
named `word` or `missing`. -/
theorem answer_word_none_unless_known (row : Row) (keys : List IdentityKey) (table : PrecedenceTable)
    (stamp : FieldMap) (expects : List Expected) (g : EachGroup) (hd : AnswerNamesDistinct keys stamp expects)
    (hs : (answerOf row keys table stamp expects g).status ≠ .known) :
    (answerOf row keys table stamp expects g).getV "word" = none := by
  rw [getV_word, answer_word row keys table stamp expects g hd]
  cases hc : eachCase table expects g with
  | known r m => exact absurd ((answer_known_iff row keys table stamp expects g).mpr ⟨r, m, hc⟩) hs
  | nullKey => rfl
  | missing e => rfl
  | notKnown => rfl

/-- A part: an answer of the form whose table is `partTable` of the order, its copied keys and stamp naming neither
`word` nor `missing`. -/
def IsPartAnswer (noCase : String) (order : List String) (f : Fact) : Prop :=
  ∃ (row : Row) (keys : List IdentityKey) (stamp : FieldMap) (expects : List Expected) (g : EachGroup),
    AnswerNamesDistinct keys stamp expects ∧ f = answerOf row keys (partTable noCase order) stamp expects g

/-- **`orderTable_twoSteps_holds_only`**: for an order `OrderAdmits` admits, a fold under `orderTable` (the order's
rows alone) over parts each folded under `partTable` reads a word that reads holds only where every part is known, no
part reads a word above it in the order, and at least one part, known, reads it. -/
theorem orderTable_twoSteps_holds_only (wf : WordsFile) (hadm : OrderAdmits wf) (expects : List Expected) (G : EachGroup)
    (hparts : ∀ p ∈ G.members, IsPartAnswer wf.noCase wf.order p)
    (r : PrecedenceRow) (m : Fact) (h : eachCase (orderTable wf.noCase wf.order) expects G = .known r m)
    (w : String) (hr : r.reason_ref = some w) (hw : wf.readingOf w = some .holds) :
    (∀ p ∈ G.members, p.status = .known) ∧
    (∃ pre post, tableWords wf.noCase wf.order = pre ++ w :: post ∧ pre ≠ [] ∧
      ∀ v ∈ pre, ∀ p ∈ G.members, p.getV "word" ≠ some v) ∧
    (m ∈ G.members ∧ m.status = .known ∧ m.getV "word" = some w) := by
  obtain ⟨_, _, hfr, hro⟩ := (eachCase_known_iff _ _ _ _ _).mp h
  obtain ⟨hmem, hk, hmeet, _⟩ := restsOn_spec hro
  obtain ⟨pre, w', post, hws, hr', hpre, hcar⟩ :=
    firingRow_rowsFrom_some G.members 0 (tableWords wf.noCase wf.order) r hfr
  have hww : w' = w := by
    rw [hr'] at hr; simpa [wordRow] using hr
  subst hww
  have hne : pre ≠ [] := by
    intro hp
    rw [hp] at hws
    have hh := tableWords_head wf.noCase wf.order hadm.2.2.2.2
    rw [hws] at hh
    exact hadm.2.2.2.1 w' hh.symm hw
  refine ⟨?_, ⟨pre, post, hws, hne, hpre⟩, hmem, hk, ?_⟩
  · intro p hp
    by_cases hs : p.status = .known
    · exact hs
    exfalso
    obtain ⟨row, keys, stamp, ex, g, hd, rfl⟩ := hparts p hp
    obtain ⟨x, hx⟩ := hcar hne _ hp
    rw [answer_word_none_unless_known row keys _ stamp ex g hd hs] at hx
    cases hx
  · rw [hr'] at hmeet; exact meets_wordRow hmeet

/-- **`twoSteps_holds_only`**: for an order `OrderAdmits` admits, in a words file that does not read the no-case word
holds, an obligation's fold under the one table the load holds it to (`partTable`) over parts each folded under
`partTable` reads a word that reads holds only where every part is known, no part reads a word above it in the order,
and at least one part, known, reads it: a holds at an obligation rests on a part that reads holds. -/
theorem twoSteps_holds_only (wf : WordsFile) (hadm : OrderAdmits wf) (hncr : wf.readingOf wf.noCase ≠ some .holds)
    (expects : List Expected) (G : EachGroup)
    (hparts : ∀ p ∈ G.members, IsPartAnswer wf.noCase wf.order p)
    (r : PrecedenceRow) (m : Fact) (h : eachCase (partTable wf.noCase wf.order) expects G = .known r m)
    (w : String) (hr : r.reason_ref = some w) (hw : wf.readingOf w = some .holds) :
    (∀ p ∈ G.members, p.status = .known) ∧
    (∃ pre post, tableWords wf.noCase wf.order = pre ++ w :: post ∧ pre ≠ [] ∧
      ∀ v ∈ pre, ∀ p ∈ G.members, p.getV "word" ≠ some v) ∧
    (m ∈ G.members ∧ m.status = .known ∧ m.getV "word" = some w) := by
  cases hf : firingRow G.members (orderTable wf.noCase wf.order).rows with
  | some r0 =>
    have h' : eachCase (orderTable wf.noCase wf.order) expects G = .known r m := by
      rw [← partCase_of_order_fires wf.noCase wf.order expects G (by simp [hf])]; exact h
    exact orderTable_twoSteps_holds_only wf hadm expects G hparts r m h' w hr hw
  | none =>
    exfalso
    obtain ⟨_, _, hfr, _⟩ := (eachCase_known_iff _ _ _ _ _).mp h
    simp only [partTable] at hfr
    rw [firingRow_append, hf] at hfr
    simp only [Option.none_or, firingRow] at hfr
    split at hfr
    · cases hfr
    · cases hfr
      simp only [wordRow, Option.some.injEq] at hr
      rw [← hr] at hw
      exact hncr hw

/-- **`twoSteps_all_noCase`**: THE FOLD's LAST LINE. An obligation's fold, under the one table the load holds it to
(`partTable`), over parts every one known at the no-case word (a word of the order), past the form's first two cases
(no null key; every agreeing entry matched), with one part or more: known with the no-case word, resting on a part
that carries it. The order's rows alone fire no row there (and `fold_all_noCase` gives the fourth case under them). -/
theorem twoSteps_all_noCase (noCase : String) (order : List String) (expects : List Expected) (G : EachGroup)
    (hin : noCase ∈ order) (hkey : G.nullKey = false) (hexp : firstUnmatched expects G = none)
    (hne : G.members ≠ []) (hnc : ∀ p ∈ G.members, p.status = .known ∧ p.getV "word" = some noCase) :
    firingRow G.members (orderTable noCase order).rows = none ∧
      ∃ r m, eachCase (partTable noCase order) expects G = .known r m ∧ r.reason_ref = some noCase ∧
        m ∈ G.members ∧ m.getV "word" = some noCase := by
  have hall : ∀ p ∈ G.members, ∃ v, p.getV "word" = some v := fun p hp => ⟨noCase, (hnc p hp).2⟩
  have hfind : combine noCase order (G.members.filterMap (·.getV "word")) = none := by
    unfold combine
    rw [List.find?_eq_none]
    intro w hw hc
    simp only [tableWords, List.mem_filter, bne_iff_ne, ne_eq] at hw
    have : ∃ p ∈ G.members, p.getV "word" = some w := by
      simpa [List.contains_iff_mem, List.mem_filterMap] using hc
    obtain ⟨p, hp, hpw⟩ := this
    rw [(hnc p hp).2] at hpw
    exact hw.2 (Option.some.inj hpw).symm
  have hnone := (firingRow_words G.members hall 0 (tableWords noCase order)).2 hfind
  obtain ⟨_, r, m, h1, h2, h3, h4⟩ := (partFold_reads noCase order expects G hkey hexp
    (fun p hp => ⟨(hnc p hp).1, noCase, (hnc p hp).2, hin⟩)).2.1 hfind hne
  exact ⟨hnone, r, m, h1, h2, h3, h4⟩

end Fold

/-! ## A relation read whole and empty

The run hands the decision for each group the rule ids of the rows of the operator it read whole and empty (`empty`):
rows whose relation held no fact and whose relation's kind is whole when empty by its own declaration. Which rows those
are (the kind's member and the read's test of whole over the facts document) is the run's, and is not modelled here:
`empty` is a list handed in. An expected entry of such a row is set aside: it is never the first unmatched entry, and a
group with no member every agreeing entry of which is so is known with the no-case word, the form's fifth case. With
no such row the form is the one above (`eachCaseE_nil`, `answerOfE_nil`, `decideEachE_nil`), so every statement of
`eachCase`, `answerOf` and `decideEach` in this model is a statement of the form where the run read no relation whole
and empty. -/

/-- The first entry, in order, that agrees with the group's key, whose row is not one read whole and empty, and that no
member matches. -/
def firstUnmatchedE (expects : List Expected) (empty : List String) (g : EachGroup) : Option Expected :=
  expects.find? (fun e => e.agrees g && !empty.contains e.rule_id && !g.members.any e.matchedBy)

/-- The fifth case's test: no member, some entry agrees with the key, and every agreeing entry's row is one read whole
and empty. -/
def noCaseE (expects : List Expected) (empty : List String) (g : EachGroup) : Bool :=
  g.members.isEmpty && expects.any (·.agrees g) && expects.all (fun e => !e.agrees g || empty.contains e.rule_id)

/-- The form's cases where the run hands the rows read whole and empty: one of the four, or no case. -/
inductive EachCaseE where
  | base (c : EachCase)
  | noCase
  deriving DecidableEq, Repr

/-- The case of a group: a null key value; an agreeing entry of a row not read whole and empty that no member
matches; no case (`noCaseE`); the firing row met by a known member; otherwise. -/
def eachCaseE (table : PrecedenceTable) (expects : List Expected) (empty : List String) (g : EachGroup) : EachCaseE :=
  if g.nullKey then .base .nullKey
  else
    match firstUnmatchedE expects empty g with
    | some e => .base (.missing e)
    | none =>
      if noCaseE expects empty g then .noCase
      else
        match firingRow g.members table.rows with
        | some r =>
          match restsOn r g.members with
          | some m => .base (.known r m)
          | none => .base .notKnown
        | none => .base .notKnown

/-- The answer's word: the four cases' word, and the no-case word for no case. -/
def EachCaseE.word (noCase : String) : EachCaseE → Value
  | .base c => c.word
  | .noCase => .str noCase

/-- The answer's note: the four cases' note, and null for no case. -/
def EachCaseE.note : EachCaseE → Value
  | .base c => c.note
  | .noCase => .null

/-- The answer for one group, every field, where the run hands the rows read whole and empty: no case is known, with
no reason, the no-case word and a null note. -/
def answerOfE (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (noCase : String) (empty : List String) (g : EachGroup) : Fact :=
  let c := eachCaseE table expects empty g
  { id := answerId row.rule_id g, kind := row.emit,
    status := match c with
      | .base (.known _ _) => .known
      | .noCase => .known
      | _ => .uncertain,
    reason := match c with
      | .base (.known _ _) => none
      | .noCase => none
      | .base .nullKey => some .missingInput
      | .base (.missing _) => some .missingInput
      | .base .notKnown => some row.unknown,
    certificate := none, evidence := g.members.map (fun m => ⟨m.id⟩), producer := "evaluator",
    values := (copiedKeys keys expects).map (fun n => (n, (g.outer.bind (·.value? n)).getD .null)) ++
      stampValues stamp ++ [("word", c.word noCase), ("missing", c.note)] }

/-- `decideEach` where the run hands the rows read whole and empty. -/
def decideEachE (row : Row) (relation : Relation) (keys : List IdentityKey) (table : PrecedenceTable)
    (stamp : FieldMap) (expects : List Expected) (noCase : String) (empty : List String) (cap : Nat) : Relation :=
  let gs := groupsOf relation keys expects
  ⟨if gs.length ≤ cap then gs.map (answerOfE row keys table stamp expects noCase empty) else
    [overCapFact row keys stamp expects], relation.order⟩

theorem firstUnmatchedE_nil (expects : List Expected) (g : EachGroup) :
    firstUnmatchedE expects [] g = firstUnmatched expects g := by
  simp [firstUnmatchedE, firstUnmatched]

theorem noCaseE_nil (expects : List Expected) (g : EachGroup) : noCaseE expects [] g = false := by
  unfold noCaseE
  cases h : expects.any (·.agrees g)
  · simp
  · have hall : expects.all (fun e => !e.agrees g || ([] : List String).contains e.rule_id) = false := by
      obtain ⟨e, he, ha⟩ := List.any_eq_true.mp h
      exact List.all_eq_false.mpr ⟨e, he, by simp [ha]⟩
    rw [hall]
    simp

/-- **`eachCaseE_nil`**: where the run read no relation whole and empty, the case is the form's case. -/
theorem eachCaseE_nil (table : PrecedenceTable) (expects : List Expected) (g : EachGroup) :
    eachCaseE table expects [] g = .base (eachCase table expects g) := by
  unfold eachCaseE eachCase
  rw [firstUnmatchedE_nil, noCaseE_nil]
  cases hk : g.nullKey
  · simp only [Bool.false_eq_true, ↓reduceIte]
    cases firstUnmatched expects g with
    | some e => rfl
    | none =>
      cases firingRow g.members table.rows with
      | none => rfl
      | some r =>
        dsimp only
        cases restsOn r g.members <;> rfl
  · rfl

/-- **`answerOfE_nil`**: where the run read no relation whole and empty, the answer is the form's answer. -/
theorem answerOfE_nil (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (noCase : String) (g : EachGroup) :
    answerOfE row keys table stamp expects noCase [] g = answerOf row keys table stamp expects g := by
  unfold answerOfE answerOf
  rw [eachCaseE_nil]
  cases eachCase table expects g <;> rfl

/-- **`decideEachE_nil`**: where the run read no relation whole and empty, the operator is `decideEach`. -/
theorem decideEachE_nil (row : Row) (relation : Relation) (keys : List IdentityKey) (table : PrecedenceTable)
    (stamp : FieldMap) (expects : List Expected) (noCase : String) (cap : Nat) :
    decideEachE row relation keys table stamp expects noCase [] cap = decideEach row relation keys table stamp expects cap := by
  unfold decideEachE decideEach
  have : answerOfE row keys table stamp expects noCase [] = answerOf row keys table stamp expects :=
    funext (answerOfE_nil row keys table stamp expects noCase)
  rw [this]

/-- **`eachCaseE_missing`**: an expected entry with no answer is missing input unless its row read its relation whole
and empty: past a null key, where an agreeing entry of a row not read whole and empty is matched by no member, the
case is missing with the first such entry, which is of the list, agrees, is of no row read whole and empty, and is
matched by no member. -/
theorem eachCaseE_missing (table : PrecedenceTable) (expects : List Expected) (empty : List String) (g : EachGroup)
    (e : Expected) (hnk : g.nullKey = false) (he : firstUnmatchedE expects empty g = some e) :
    eachCaseE table expects empty g = .base (.missing e) ∧ e ∈ expects ∧ e.agrees g = true ∧
      e.rule_id ∉ empty ∧ ∀ m ∈ g.members, e.matchedBy m = false := by
  refine ⟨by unfold eachCaseE; simp [hnk, he], List.mem_of_find?_eq_some he, ?_⟩
  have hp := List.find?_some he
  simp only [Bool.and_eq_true, Bool.not_eq_true', List.any_eq_false, Bool.not_eq_true] at hp
  refine ⟨hp.1.1, ?_, hp.2⟩
  intro hm
  have := hp.1.2
  simp [hm] at this

/-- **`eachCaseE_noCase_iff`**: the fifth case is exactly a group with no null key and no member, some agreeing
entry, and every agreeing entry of a row read whole and empty. -/
theorem eachCaseE_noCase_iff (table : PrecedenceTable) (expects : List Expected) (empty : List String)
    (g : EachGroup) :
    eachCaseE table expects empty g = .noCase ↔
      g.nullKey = false ∧ g.members = [] ∧ (∃ e ∈ expects, e.agrees g = true) ∧
        ∀ e ∈ expects, e.agrees g = true → e.rule_id ∈ empty := by
  constructor
  · intro h
    unfold eachCaseE at h
    split at h
    · cases h
    · rename_i hnk
      split at h
      · cases h
      · split at h
        · rename_i hnc
          unfold noCaseE at hnc
          simp only [Bool.and_eq_true, List.isEmpty_iff, List.any_eq_true, List.all_eq_true,
            Bool.or_eq_true, Bool.not_eq_true', List.contains_iff_mem] at hnc
          obtain ⟨⟨hm, e, he, ha⟩, hall⟩ := hnc
          refine ⟨by simpa using hnk, hm, ⟨e, he, ha⟩, fun e' he' ha' => ?_⟩
          rcases hall e' he' with h' | h'
          · rw [ha'] at h'; cases h'
          · exact h'
        · split at h
          · split at h <;> cases h
          · cases h
  · rintro ⟨hnk, hm, ⟨e, he, ha⟩, hall⟩
    have hfu : firstUnmatchedE expects empty g = none := by
      unfold firstUnmatchedE
      rw [List.find?_eq_none]
      intro e' he'
      by_cases ha' : e'.agrees g = true
      · simp [ha', hall e' he' ha']
      · simp [ha']
    have hnc : noCaseE expects empty g = true := by
      unfold noCaseE
      simp only [Bool.and_eq_true, List.isEmpty_iff, List.any_eq_true, List.all_eq_true,
        Bool.or_eq_true, Bool.not_eq_true', List.contains_iff_mem]
      refine ⟨⟨hm, e, he, ha⟩, fun e' he' => ?_⟩
      by_cases ha' : e'.agrees g = true
      · exact Or.inr (hall e' he' ha')
      · exact Or.inl (by simpa using ha')
    unfold eachCaseE
    simp [hnk, hfu, hnc]

/-- **`answerOfE_noCase`**: in the fifth case the answer is known, with no reason. -/
theorem answerOfE_noCase (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (noCase : String) (empty : List String) (g : EachGroup)
    (h : eachCaseE table expects empty g = .noCase) :
    (answerOfE row keys table stamp expects noCase empty g).status = .known ∧
      (answerOfE row keys table stamp expects noCase empty g).reason = none ∧
      (answerOfE row keys table stamp expects noCase empty g).evidence = [] := by
  have hm := ((eachCaseE_noCase_iff table expects empty g).mp h).2.1
  simp [answerOfE, h, hm]

/-- An example: a fold keyed on no field over two emitting rows, neither of which wrote an answer. Where both read
their relation whole and empty, the group is no case; where one did not, it is missing input naming that row. -/
def exEmptyExpects : List Expected := [⟨"r1", [("area", "m1")]⟩, ⟨"r2", [("area", "m1")]⟩]
def exEmptyGroup : EachGroup := ⟨[], [], none, []⟩

example : eachCaseE ⟨[]⟩ exEmptyExpects ["r1", "r2"] exEmptyGroup = .noCase := by decide
example : eachCaseE ⟨[]⟩ exEmptyExpects ["r1"] exEmptyGroup = .base (.missing ⟨"r2", [("area", "m1")]⟩) := by decide
example : eachCaseE ⟨[]⟩ exEmptyExpects [] exEmptyGroup = .base (.missing ⟨"r1", [("area", "m1")]⟩) := by decide

end Assure.Ops
