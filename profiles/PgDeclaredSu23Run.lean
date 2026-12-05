import profiles.PgDeclaredSuperuserJoined
import profiles.RuleSetRun
import profiles.RuleSetRunKeys

/-! What a run of the requirement SU-2's own rows and of the requirement SU-3's own rows gives, said of both lists
at once: `own2` and `own3` of profiles/PgDeclaredSuperuserJoined.lean, thirteen rows each in the order the
scheduler's model runs them. An index `Line` names the list; `rows`, `place` (the place of the deciding base row),
`release` (the place of the release row), `row`, `before` and `emits` read the list. Closed facts of the two lists
come first, each decided after a case on the line; then the run: an answered obligation means every row ran
(`all_ran`), the obligation's fold reads the four part folds, each part fold its base rows, so every answer of a base
row is clear of the words before the obligation's word and one base row carries that word (`ran`, `Ran`). Under
`holds` or `fails` that row is the deciding row at `place n` (`deciding_answer`), since no other base row has a line
of either word (`other_lines`).

THE MAIN THEOREM, IN ONE SENTENCE: were `ran` false, an obligation of SU-2 or SU-3 answered with a word that has a
word before it could stand in the run of the own rows while some base row's answer carried an earlier word, or while
no base row's answer carried the obligation's word.

NOT ESTABLISHED HERE: what the deciding row's lines mean of the facts they read, or of any server or declaration;
that the evaluator runs the own rows as the scheduler's model orders them; that the run of the own rows is the run
of the joined rule set; what either requirement's answer means. -/

namespace Assure.PgDeclaredSu23Run

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserJoined

/-- The two own lists this file speaks of: that of the requirement SU-2 and that of the requirement SU-3. -/
inductive Line where
  | su2
  | su3

/-- The own list of a line: `own2` for SU-2, `own3` for SU-3. -/
def rows : Line → List EachRule
  | .su2 => own2
  | .su3 => own3

/-- The place of a line's deciding base row in its own list: 0 for SU-2, 1 for SU-3. -/
def place : Line → Nat
  | .su2 => 0
  | .su3 => 1

/-- The place of the release row in a line's own list: 1 for SU-2, 0 for SU-3. -/
def release : Line → Nat
  | .su2 => 1
  | .su3 => 0

/-- The requirement's id a line's obligation carries: `SU-2` or `SU-3`. -/
def ident : Line → String
  | .su2 => "SU-2"
  | .su3 => "SU-3"

/-- The kind a line's four part folds emit and its obligation's row reads. -/
def partKind : Line → String
  | .su2 => "pda.fold_part_su2"
  | .su3 => "pda.fold_part_su3"

/-- The order of words of the group superuser-2-4. -/
abbrev order : List String := Assure.PgDeclaredSuperuser24Rules.words.order

/-- The row at a place of a line's own list (the list's last row past its end). -/
def row (n : Line) (i : Nat) : EachRule := (rows n).getD i Assure.PgDeclaredSuperuser24Rules.rule8

/-- The run's progress before the row at a place of a line's own list. -/
abbrev before (n : Line) (withheld : List String) (doc : List Fact) (i : Nat) : Progress :=
  ((rows n).take i).foldl step ⟨doc, withheld⟩

/-- The kinds a line's own rows emit, in the rows' order. -/
def emits (n : Line) : List String := (rows n).map (fun r => r.row.emit)

/-! ## Closed facts of the two own lists -/

/-- The kind each of the thirteen rows of a line's own list emits, written out in the rows' order. -/
theorem emits_eq (n : Line) : emits n = match n with
    | .su2 => ["pda.su2", "pda.premr_part", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7",
        "pda.b67p_m7", "pda.b67p_m7_k2", "pda.fold_part_su2", "pda.fold_part_su2", "pda.fold_part_su2",
        "pda.fold_part_su2", "pda.obligation"]
    | .su3 => ["pda.premr_part", "pda.su3", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7",
        "pda.b67p_m7", "pda.b67p_m7_k2", "pda.fold_part_su3", "pda.fold_part_su3", "pda.fold_part_su3",
        "pda.fold_part_su3", "pda.obligation"] := by
  cases n <;> rfl

/-- A line's own list holds thirteen rows. -/
theorem rules_length (n : Line) : (rows n).length = 13 := by
  cases n <;> rfl

/-- The list of a line's emitted kinds holds one kind for each of the thirteen rows. -/
theorem emits_length (n : Line) : (emits n).length = 13 := by
  cases n <;> rfl

/-- At a place below thirteen, a line's own list holds the row `row` names. -/
theorem row_at (n : Line) {i : Nat} (h : i < 13) : (rows n)[i]? = some (row n i) := by
  have hl : i < (rows n).length := by rw [rules_length]; exact h
  unfold row
  rw [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hl]
  rfl

/-- The last row of a line's own list emits the obligation's kind. -/
theorem rule12_emit (n : Line) : (row n 12).row.emit = "pda.obligation" := by
  cases n <;> rfl

/-- The last row is a row of a line's own list. -/
theorem rule12_mem (n : Line) : row n 12 ∈ rows n :=
  List.mem_of_getElem? (row_at n (by decide))

/-- A row at a place of a line's own list emits the kind at that place of `emits`. -/
theorem emits_at (n : Line) {i : Nat} {r : EachRule} (h : (rows n)[i]? = some r) :
    (emits n)[i]? = some r.row.emit := by
  unfold emits
  simp [List.getElem?_map, h]

/-- Among the first thirteen places of a line's `emits`, only place 12 holds the obligation's kind. -/
theorem obligation_place_lt (n : Line) : ∀ i : Nat, i < 13 → (emits n)[i]? = some "pda.obligation" → i = 12 := by
  cases n <;> decide

/-- Only place 12 of a line's `emits` holds the obligation's kind. -/
theorem obligation_place (n : Line) {i : Nat} (h : (emits n)[i]? = some "pda.obligation") : i = 12 := by
  by_cases hlt : i < 13
  · exact obligation_place_lt n i hlt h
  · have hnone : (emits n)[i]? = none := by
      apply List.getElem?_eq_none
      rw [emits_length]
      omega
    rw [hnone] at h
    cases h

/-- A statement of every row of a line's own list at its place holds where it holds of each of the thirteen rows
at its own place. -/
theorem rules_cases (n : Line) {P : Nat → EachRule → Prop} (h0 : P 0 (row n 0)) (h1 : P 1 (row n 1))
    (h2 : P 2 (row n 2)) (h3 : P 3 (row n 3)) (h4 : P 4 (row n 4)) (h5 : P 5 (row n 5)) (h6 : P 6 (row n 6))
    (h7 : P 7 (row n 7)) (h8 : P 8 (row n 8)) (h9 : P 9 (row n 9)) (h10 : P 10 (row n 10))
    (h11 : P 11 (row n 11)) (h12 : P 12 (row n 12)) :
    ∀ (i : Nat) (r : EachRule), (rows n)[i]? = some r → P i r := by
  intro i r hi
  have hlt : i < 13 := by
    apply Nat.lt_of_not_le
    intro hge
    have hnone : (rows n)[i]? = none := by
      apply List.getElem?_eq_none
      rw [rules_length]
      exact hge
    rw [hnone] at hi
    cases hi
  have hr : row n i = r := Option.some.inj ((row_at n hlt).symm.trans hi)
  subst hr
  match i, hlt with
  | 0, _ => exact h0
  | 1, _ => exact h1
  | 2, _ => exact h2
  | 3, _ => exact h3
  | 4, _ => exact h4
  | 5, _ => exact h5
  | 6, _ => exact h6
  | 7, _ => exact h7
  | 8, _ => exact h8
  | 9, _ => exact h9
  | 10, _ => exact h10
  | 11, _ => exact h11
  | 12, _ => exact h12

/-- Each of a line's four part folds emits the kind the last row reads. -/
theorem fold_part_read (n : Line) : (row n 8).row.emit ∈ (row n 12).reads ∧ (row n 9).row.emit ∈ (row n 12).reads ∧
    (row n 10).row.emit ∈ (row n 12).reads ∧ (row n 11).row.emit ∈ (row n 12).reads := by
  cases n <;> decide

/-- The deciding row emits the kind the first part fold reads, and the release row the kind the second reads. -/
theorem base_read_01 (n : Line) : (row n (place n)).row.emit ∈ (row n 8).reads ∧
    (row n (release n)).row.emit ∈ (row n 9).reads := by
  cases n <;> decide

/-- Each of the five rows of the area's checks emits the kind the third part fold reads. -/
theorem base_read_26 (n : Line) : (row n 2).row.emit ∈ (row n 10).reads ∧ (row n 3).row.emit ∈ (row n 10).reads ∧
    (row n 4).row.emit ∈ (row n 10).reads ∧ (row n 5).row.emit ∈ (row n 10).reads ∧
    (row n 6).row.emit ∈ (row n 10).reads := by
  cases n <;> decide

/-- The row of the role list read twice emits the kind the fourth part fold reads. -/
theorem base_read_7 (n : Line) : (row n 7).row.emit ∈ (row n 11).reads := by
  cases n <;> decide

/-- The words of the order are distinct. -/
theorem words_nodup : order.Nodup := by decide

/-- Among the rows before the obligation's, the rows that emit a line's fold parts' kind are those from place 8
on. -/
theorem emits_part (n : Line) : ∀ j, j < 12 → ((emits n)[j]? = some (partKind n) ↔ 8 ≤ j) := by
  cases n <;> decide

/-- Before the release fold, only the release row emits the release fold's relation. -/
theorem emits_premr (n : Line) : ∀ i, i < 9 → (emits n)[i]? = some "pda.premr_part" → i = release n := by
  cases n <;> decide

/-- Before the role list's fold, only the row at place 7 emits that fold's relation. -/
theorem emits_k2 (n : Line) : ∀ i, i < 11 → (emits n)[i]? = some "pda.b67p_m7_k2" → i = 7 := by
  cases n <;> decide

/-- A line's fold parts' kind is a kind a row emits. -/
theorem part_emitted (n : Line) : partKind n ∈ emits n := by
  cases n <;> decide

/-- The obligation's row reads a line's fold parts' kind. -/
theorem rule12_relation (n : Line) : (row n 12).relation = partKind n := by
  cases n <;> rfl

/-- The obligation's table is the rows of the words' order from rank 1. -/
theorem rule12_rows (n : Line) : (row n 12).table.rows = Fold.rowsFrom 1 order := by
  cases n <;> rfl

/-- No copied key or stamp field of the obligation's row is named `word` or `missing`. -/
theorem rule12_distinct (n : Line) :
    AnswerNamesDistinct (row n 12).keys (row n 12).stamp (row n 12).expects := by
  unfold AnswerNamesDistinct
  cases n <;> decide

/-- The obligation's stamp names no field `word`. -/
theorem rule12_noWord (n : Line) : "word" ∉ (stampValues (row n 12).stamp).map (·.1) := by
  cases n <;> decide

/-- The release fold reads the release row's kind. -/
theorem rule9_relation (n : Line) : (row n 9).relation = "pda.premr_part" := by
  cases n <;> rfl

/-- The release fold expects an entry. -/
theorem rule9_expects (n : Line) : (row n 9).expects ≠ [] := by
  cases n <;> decide

/-- The role list's fold reads the kind of the row at place 7. -/
theorem rule11_relation (n : Line) : (row n 11).relation = "pda.b67p_m7_k2" := by
  cases n <;> rfl

/-- The role list's fold expects an entry. -/
theorem rule11_expects (n : Line) : (row n 11).expects ≠ [] := by
  cases n <;> decide

/-- What the proof uses of a line's part fold's row: no key, the table of the words' order, answer names apart, no
stamp field named `word`, the line's fold parts' kind as its emit kind, the line's requirement id as the literal its
stamp carries on `for`, a cap of at least one, and a relation a row emits that is not the fold parts' kind. -/
structure PartFold (n : Line) (r : EachRule) : Prop where
  keys : r.keys = []
  rows : r.table.rows = Fold.rowsFrom 1 order
  distinct : AnswerNamesDistinct r.keys r.stamp r.expects
  noWord : "word" ∉ (stampValues r.stamp).map (·.1)
  emit : r.row.emit = partKind n
  stampFor : (stampValues r.stamp).lookup "for" = some (.str (ident n))
  cap : 1 ≤ r.cap
  relEmitted : r.relation ∈ emits n
  relNotPart : r.relation ≠ partKind n

/-- The row at place 8 of a line's own list is a part fold. -/
theorem part8 (n : Line) : PartFold n (row n 8) := by
  cases n <;> exact ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide,
    by rw [emits_eq]; decide, by decide⟩

/-- The row at place 9 of a line's own list is a part fold. -/
theorem part9 (n : Line) : PartFold n (row n 9) := by
  cases n <;> exact ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide,
    by rw [emits_eq]; decide, by decide⟩

/-- The row at place 10 of a line's own list is a part fold. -/
theorem part10 (n : Line) : PartFold n (row n 10) := by
  cases n <;> exact ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide,
    by rw [emits_eq]; decide, by decide⟩

/-- The row at place 11 of a line's own list is a part fold. -/
theorem part11 (n : Line) : PartFold n (row n 11) := by
  cases n <;> exact ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide,
    by rw [emits_eq]; decide, by decide⟩

/-- A row from place 8 on and before the obligation's is a part fold. -/
theorem part_fold (n : Line) {i : Nat} {r : EachRule} (hr : (rows n)[i]? = some r) (h8 : 8 ≤ i) (h12 : i < 12) :
    PartFold n r := by
  have he : row n i = r := Option.some.inj ((row_at n (by omega)).symm.trans hr)
  subst he
  have h : i = 8 ∨ i = 9 ∨ i = 10 ∨ i = 11 := by omega
  rcases h with rfl | rfl | rfl | rfl
  · exact part8 n
  · exact part9 n
  · exact part10 n
  · exact part11 n

/-- Each of the first eight rows of a line's own list emits the relation of a row from place 8 to 11 after it. -/
theorem base_part_place (n : Line) :
    ∀ i, i < 8 → ∃ k, k < 12 ∧ i < k ∧ 8 ≤ k ∧ (row n i).row.emit = (row n k).relation := by
  cases n <;> decide

/-- Each of the first eight rows of a line's own list emits the relation of a part fold that stands after it. -/
theorem base_part (n : Line) {i : Nat} {r : EachRule} (hr : (rows n)[i]? = some r) (hi : i < 8) :
    ∃ (k : Nat) (rk : EachRule), i < k ∧ k < 12 ∧ (rows n)[k]? = some rk ∧ PartFold n rk ∧
      r.row.emit = rk.relation := by
  have he : row n i = r := Option.some.inj ((row_at n (by omega)).symm.trans hr)
  subst he
  obtain ⟨k, hk12, hik, hk8, hem⟩ := base_part_place n i hi
  exact ⟨k, row n k, hik, hk12, row_at n (by omega), part_fold n (row_at n (by omega)) hk8 hk12, hem⟩

/-! ## The run -/

/-- Where the run of a line's own rows holds a fact of the obligation's kind and the document holds no fact of a
kind a row emits, the fact is an answer of the last row, and no row was covered. -/
theorem all_ran (n : Line) {withheld : List String} {doc : List Fact} {o : Fact}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ rows n, f.kind ≠ r.row.emit) (ho : o ∈ compose (rows n) withheld doc)
    (hk : o.kind = "pda.obligation") :
    o ∈ (row n 12).answers (before n withheld doc 12).facts ∧
      ∀ (i : Nat) (r : EachRule), (rows n)[i]? = some r → r.covered (before n withheld doc i).withheld = false := by
  have hrun : o ∈ ((rows n).foldl step ⟨doc, withheld⟩).facts := ho
  rcases mem_run (rows n) ⟨doc, withheld⟩ o hrun with hd | ⟨i, r, hi, hc, ha⟩
  · exact absurd (hk.trans (rule12_emit n).symm) (hdoc o hd (row n 12) (rule12_mem n))
  · have hkind : o.kind = r.row.emit := answers_kind ha
    have he : (emits n)[i]? = some "pda.obligation" := by
      rw [emits_at n hi, ← hkind, hk]
    have hi12 : i = 12 := obligation_place n he
    subst hi12
    have hr : row n 12 = r := Option.some.inj ((row_at n (by decide)).symm.trans hi)
    subst hr
    have c12 : (row n 12).covered (before n withheld doc 12).withheld = false := hc
    have c8 : (row n 8).covered (before n withheld doc 8).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ 8 12 (row n 8) (row n 12) (by decide) (row_at n (by decide))
        (row_at n (by decide)) (fold_part_read n).1 c12
    have c9 : (row n 9).covered (before n withheld doc 9).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ 9 12 (row n 9) (row n 12) (by decide) (row_at n (by decide))
        (row_at n (by decide)) (fold_part_read n).2.1 c12
    have c10 : (row n 10).covered (before n withheld doc 10).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ 10 12 (row n 10) (row n 12) (by decide) (row_at n (by decide))
        (row_at n (by decide)) (fold_part_read n).2.2.1 c12
    have c11 : (row n 11).covered (before n withheld doc 11).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ 11 12 (row n 11) (row n 12) (by decide) (row_at n (by decide))
        (row_at n (by decide)) (fold_part_read n).2.2.2 c12
    have hpl : place n < 8 := by cases n <;> decide
    have hrl : release n < 9 := by cases n <;> decide
    have cp : (row n (place n)).covered (before n withheld doc (place n)).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ (place n) 8 (row n (place n)) (row n 8) hpl (row_at n (by omega))
        (row_at n (by decide)) (base_read_01 n).1 c8
    have cr : (row n (release n)).covered (before n withheld doc (release n)).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ (release n) 9 (row n (release n)) (row n 9) hrl
        (row_at n (by omega)) (row_at n (by decide)) (base_read_01 n).2 c9
    have c0 : (row n 0).covered (before n withheld doc 0).withheld = false := by
      cases n
      · exact cp
      · exact cr
    have c1 : (row n 1).covered (before n withheld doc 1).withheld = false := by
      cases n
      · exact cr
      · exact cp
    have c2 : (row n 2).covered (before n withheld doc 2).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ 2 10 (row n 2) (row n 10) (by decide) (row_at n (by decide))
        (row_at n (by decide)) (base_read_26 n).1 c10
    have c3 : (row n 3).covered (before n withheld doc 3).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ 3 10 (row n 3) (row n 10) (by decide) (row_at n (by decide))
        (row_at n (by decide)) (base_read_26 n).2.1 c10
    have c4 : (row n 4).covered (before n withheld doc 4).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ 4 10 (row n 4) (row n 10) (by decide) (row_at n (by decide))
        (row_at n (by decide)) (base_read_26 n).2.2.1 c10
    have c5 : (row n 5).covered (before n withheld doc 5).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ 5 10 (row n 5) (row n 10) (by decide) (row_at n (by decide))
        (row_at n (by decide)) (base_read_26 n).2.2.2.1 c10
    have c6 : (row n 6).covered (before n withheld doc 6).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ 6 10 (row n 6) (row n 10) (by decide) (row_at n (by decide))
        (row_at n (by decide)) (base_read_26 n).2.2.2.2 c10
    have c7 : (row n 7).covered (before n withheld doc 7).withheld = false :=
      covered_chain (rows n) ⟨doc, withheld⟩ 7 11 (row n 7) (row n 11) (by decide) (row_at n (by decide))
        (row_at n (by decide)) (base_read_7 n) c11
    exact ⟨ha, rules_cases n (P := fun i r => r.covered (before n withheld doc i).withheld = false)
      c0 c1 c2 c3 c4 c5 c6 c7 c8 c9 c10 c11 c12⟩

/-- The facts before a row of a line's own list are the document's, then facts of kinds the rows emit. -/
theorem prefix_facts (n : Line) (withheld : List String) (doc : List Fact) (i : Nat) :
    ∃ extra : List Fact, (before n withheld doc i).facts = doc ++ extra ∧ ∀ x ∈ extra, x.kind ∈ emits n := by
  refine ⟨writes ((rows n).take i) ⟨doc, withheld⟩, foldl_facts ((rows n).take i) ⟨doc, withheld⟩, ?_⟩
  intro x hx
  obtain ⟨r, hr, hx'⟩ := writes_kind ((rows n).take i) ⟨doc, withheld⟩ x hx
  rw [hx']
  unfold emits
  exact List.mem_map.mpr ⟨r, List.mem_of_mem_take hr, rfl⟩

/-- A fact before a row of a line's own list whose kind a row emits, in a document that holds no fact of such a
kind, is an answer of an earlier row that emits its kind and was not covered. -/
theorem answer_source (n : Line) {withheld : List String} {doc : List Fact}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ rows n, f.kind ≠ r.row.emit) (j : Nat) (x : Fact)
    (hx : x ∈ (before n withheld doc j).facts) (hk : x.kind ∈ emits n) :
    ∃ (i : Nat) (r : EachRule), i < j ∧ (rows n)[i]? = some r ∧ r.row.emit = x.kind ∧
      r.covered (before n withheld doc i).withheld = false ∧ x ∈ r.answers (before n withheld doc i).facts := by
  rcases mem_prefix (rows n) ⟨doc, withheld⟩ j x hx with hd | ⟨i, r, hij, hi, hc, ha⟩
  · exfalso
    unfold emits at hk
    obtain ⟨r', hr', he⟩ := List.mem_map.mp hk
    exact hdoc x hd r' hr' he.symm
  · exact ⟨i, r, hij, hi, (answers_kind ha).symm, hc, ha⟩

/-- A fact before a row of a line's own list whose kind no row emits is a fact of the document. -/
theorem lines_in_doc (n : Line) {withheld : List String} {doc : List Fact} (i : Nat)
    {x : Fact} (hx : x ∈ (before n withheld doc i).facts) (hk : x.kind ∉ emits n) : x ∈ doc := by
  obtain ⟨extra, hfacts, hextra⟩ := prefix_facts n withheld doc i
  rw [hfacts] at hx
  rcases List.mem_append.mp hx with h | h
  · exact h
  · exact absurd (hextra x h) hk

/-! ## The obligation's group -/

/-- The one stamp field the obligation's row keys on is `for`. -/
theorem rule12_stampKeys (n : Line) : stampKeys (row n 12).keys (row n 12).expects = ["for"] := by
  cases n <;> decide

/-- The obligation's row keys on no field that is no stamp field. -/
theorem rule12_valueKeys (n : Line) : valueKeys (row n 12).keys (row n 12).expects = [] := by
  cases n <;> decide

/-- The entries the obligation's row expects take the one value of the line's requirement id on `for`. -/
theorem rule12_tuples (n : Line) :
    firstOccurrences ((row n 12).expects.map (·.tuple ["for"])) = [[ident n]] := by
  cases n <;> decide

/-- The obligation's row of a line has one group over any facts: those of them that read the line's requirement id
on `for`. -/
theorem obligation_group (n : Line) (fs : List Fact) (o : RelOrder) :
    groupsOf ⟨fs, o⟩ (row n 12).keys (row n 12).expects =
      [⟨[⟨⟨"for"⟩, ident n, .present⟩], [("for", ident n)], none,
        fs.filter (fun m => ["for"].map m.getV == [ident n].map some)⟩] := by
  rw [(groupsOf_stamp ⟨fs, o⟩ (row n 12).keys (row n 12).expects ["for"] (rule12_stampKeys n)
    (List.cons_ne_nil "for" [])).1]
  unfold outerGroups
  rw [rule12_valueKeys n]
  simp only [List.flatMap_cons, List.flatMap_nil, List.append_nil, innerGroups, rule12_tuples n, List.map_cons,
    List.map_nil]
  rfl

/-- Where a line's obligation's row answers `w` and a word stands before `w` in the order: every fold part of the
line among the facts that reads the line's requirement id on `for` is clear of the words before `w`, and one of the
fold parts carries `w`. -/
theorem obligation_read (n : Line) {facts : List Fact} {o : Fact} {w : String} (ho : o ∈ (row n 12).answers facts)
    (hw : o.getV "word" = some w) (hne : order.takeWhile (fun y => y != w) ≠ []) :
    (∀ x ∈ facts, x.kind = partKind n → x.getV "for" = some (ident n) → Clear order w x) ∧
    ∃ m ∈ facts, m.kind = partKind n ∧ m.getV "word" = some w := by
  rcases mem_answers ho with ⟨g, hg, rfl⟩ | rfl
  · obtain ⟨-, -, -, i, line, m, -, hr, hfr, hm, -, hy, -⟩ := answer_read (rule12_distinct n) hw
    rw [rule12_rows n] at hfr
    obtain ⟨-, hbefore, hall⟩ := word_table_read words_nodup hfr hr
    have hgm : g.members = (facts.filter (fun f => f.kind == (row n 12).relation)).filter
        (fun m => ["for"].map m.getV == [ident n].map some) := by
      rw [obligation_group n] at hg
      rw [List.mem_singleton.mp hg]
    refine ⟨?_, m, ?_, ?_, word_line_meets hfr hr hy⟩
    · intro x hx hxk hxf
      have hxm : x ∈ g.members := by
        rw [hgm]
        refine List.mem_filter.mpr
          ⟨List.mem_filter.mpr ⟨hx, beq_iff_eq.mpr (hxk.trans (rule12_relation n).symm)⟩, ?_⟩
        simp only [List.map_cons, List.map_nil, hxf, beq_self_eq_true]
      exact ⟨hall hne x hxm, fun v hv => hbefore v hv x hxm⟩
    · rw [hgm] at hm
      exact (List.mem_filter.mp (List.mem_filter.mp hm).1).1
    · rw [hgm] at hm
      exact (beq_iff_eq.mp (List.mem_filter.mp (List.mem_filter.mp hm).1).2).trans (rule12_relation n)
  · rw [Fold.overCap_word_null (row n 12).row (row n 12).keys (row n 12).stamp (row n 12).expects
      (rule12_noWord n)] at hw
    cases hw

/-! ## The part folds -/

/-- The read of `for` is the rendering of the value a fact carries under that name. -/
theorem getV_for (f : Fact) : f.getV "for" = (f.value? "for").bind Value.render := by
  simp [Fact.getV, fixedNames]

/-- An answer of a row with no key reads the text `s` on `for` where the row's stamp carries it there. -/
theorem answer_for {row : Row} {table : PrecedenceTable} {stamp : FieldMap} {expects : List Expected}
    {g : EachGroup} {s : String} (hs : (stampValues stamp).lookup "for" = some (.str s)) :
    (answerOf row [] table stamp expects g).getV "for" = some s := by
  have hv : (answerOf row [] table stamp expects g).value? "for" = some (.str s) := by
    unfold answerOf Fact.value?
    simp only [copiedKeys, valueKeys, List.filter_nil, List.map_nil, List.nil_append, List.lookup_append, hs,
      Option.some_or]
  rw [getV_for, hv]
  rfl

/-- The over-cap fact of a row with no key reads the text `s` on `for` where the row's stamp carries it there. -/
theorem overCap_for {row : Row} {stamp : FieldMap} {expects : List Expected} {s : String}
    (hs : (stampValues stamp).lookup "for" = some (.str s)) :
    (overCapFact row [] stamp expects).getV "for" = some s := by
  have hv : (overCapFact row [] stamp expects).value? "for" = some (.str s) := by
    unfold overCapFact Fact.value?
    simp only [copiedKeys, valueKeys, List.filter_nil, List.map_nil, List.nil_append, List.lookup_append, hs,
      Option.some_or]
  rw [getV_for, hv]
  rfl

/-- Every answer of a line's part fold reads the line's requirement id on `for`. -/
theorem part_answer_for (n : Line) {r : EachRule} (hp : PartFold n r) {facts : List Fact} {a : Fact}
    (ha : a ∈ r.answers facts) : a.getV "for" = some (ident n) := by
  rcases mem_answers ha with ⟨g, -, rfl⟩ | rfl
  · rw [hp.keys]
    exact answer_for hp.stampFor
  · rw [hp.keys]
    exact overCap_for hp.stampFor

/-- A line's part fold has an answer over any facts: its one group's. -/
theorem part_answer (n : Line) {r : EachRule} (hp : PartFold n r) (facts : List Fact) :
    ∃ a : Fact, a ∈ r.answers facts := by
  have hg : (⟨[], [], none, facts.filter (fun f => f.kind == r.relation)⟩ : EachGroup) ∈
      groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects := by
    rw [hp.keys, groupsOf_empty_key]
    exact List.mem_singleton.mpr rfl
  have hcap : (groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys
      r.expects).length ≤ r.cap := by
    rw [hp.keys, groupsOf_empty_key]
    exact hp.cap
  exact ⟨_, answer_of_group hcap hg⟩

/-- Where a line's fold parts before the obligation's row that read the line's requirement id on `for` are clear
of the words before `w`, a word stands before `w`, and no row was covered: the answers of a part fold are clear, and
so is every fact of its relation before it. -/
theorem part_clear (n : Line) {withheld : List String} {doc : List Fact} {w : String}
    (hcov : ∀ (i : Nat) (r : EachRule), (rows n)[i]? = some r → r.covered (before n withheld doc i).withheld = false)
    (hcl : ∀ x ∈ (before n withheld doc 12).facts, x.kind = partKind n → x.getV "for" = some (ident n) →
      Clear order w x)
    (hne : order.takeWhile (fun y => y != w) ≠ [])
    {k : Nat} {r : EachRule} (hr : (rows n)[k]? = some r) (hk : k < 12) (hp : PartFold n r) :
    (∀ a ∈ r.answers (before n withheld doc k).facts, Clear order w a) ∧
    ∀ x ∈ (before n withheld doc k).facts, x.kind = r.relation → Clear order w x := by
  have hans : ∀ a ∈ r.answers (before n withheld doc k).facts, Clear order w a := by
    intro a ha
    exact hcl a (run_prefix_answers (rows n) ⟨doc, withheld⟩ k 12 r hk hr (hcov k r hr) a ha)
      ((answers_kind ha).trans hp.emit) (part_answer_for n hp ha)
  refine ⟨hans, ?_⟩
  obtain ⟨p, hpa⟩ := part_answer n hp (before n withheld doc k).facts
  exact fold_clear hp.keys hp.rows words_nodup hp.distinct hp.noWord hpa hne (hans p hpa)

/-- Where the answers of a line's part fold carry a word, the fold expects an entry, and the document holds no fact
of a kind a row emits: some row before the fold that emits the fold's relation has an answer. -/
theorem part_source (n : Line) {withheld : List String} {doc : List Fact}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ rows n, f.kind ≠ r.row.emit) {k : Nat} {r : EachRule} (hp : PartFold n r)
    (hall : ∀ a ∈ r.answers (before n withheld doc k).facts, ∃ y : String, a.getV "word" = some y)
    (hex : r.expects ≠ []) :
    ∃ (i : Nat) (ri : EachRule) (x : Fact), i < k ∧ (rows n)[i]? = some ri ∧ (emits n)[i]? = some r.relation ∧
      x ∈ ri.answers (before n withheld doc i).facts := by
  obtain ⟨p, hpa⟩ := part_answer n hp (before n withheld doc k).facts
  obtain ⟨y, hy⟩ := hall p hpa
  obtain ⟨e, he⟩ := List.exists_mem_of_ne_nil r.expects hex
  obtain ⟨-, -, -, -, hmatch⟩ := fold_read hp.keys hp.rows words_nodup hp.distinct hp.noWord hpa hy
  obtain ⟨x, hx, hxk, -⟩ := hmatch e he
  obtain ⟨i, ri, hik, hri, hem, -, hxa⟩ :=
    answer_source n hdoc k x hx (by rw [hxk]; exact hp.relEmitted)
  exact ⟨i, ri, x, hik, hri, (emits_at n hri).trans (congrArg some (hem.trans hxk)), hxa⟩

/-! ## What an answered obligation gives -/

/-- WHAT AN ANSWERED OBLIGATION OF A LINE GIVES, for the obligation's word `w`: the facts before each row are the
document's and then facts of kinds the rows emit; every answer of a row at a place below 8 is clear of the words
before `w`; and an answer of such a row carries `w`. -/
structure Ran (n : Line) (withheld : List String) (doc : List Fact) (w : String) : Prop where
  prefix_facts : ∀ i : Nat, ∃ extra : List Fact,
    (before n withheld doc i).facts = doc ++ extra ∧ ∀ x ∈ extra, x.kind ∈ emits n
  clear : ∀ (i : Nat) (r : EachRule), i < 8 → (rows n)[i]? = some r →
    ∀ a ∈ r.answers (before n withheld doc i).facts, Clear order w a
  base : ∃ (i : Nat) (r : EachRule) (a : Fact), i < 8 ∧ (rows n)[i]? = some r ∧
    a ∈ r.answers (before n withheld doc i).facts ∧ a.getV "word" = some w

/-- Where the run of a line's own rows holds a fact of the obligation's kind that carries the word `w`, a word
stands before `w` in the order, and the document holds no fact of a kind a row emits: the run gives what `Ran` says
of `w`. -/
theorem ran (n : Line) {withheld : List String} {doc : List Fact} {o : Fact} {w : String}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ rows n, f.kind ≠ r.row.emit) (ho : o ∈ compose (rows n) withheld doc)
    (hk : o.kind = "pda.obligation") (hw : o.getV "word" = some w)
    (hne : order.takeWhile (fun y => y != w) ≠ []) : Ran n withheld doc w := by
  obtain ⟨ho12, hcov⟩ := all_ran n hdoc ho hk
  obtain ⟨hcl, m, hm, hmk, hmw⟩ := obligation_read n ho12 hw hne
  refine ⟨prefix_facts n withheld doc, ?_, ?_⟩
  · intro i r hi hr a ha
    obtain ⟨k, rk, hik, hk12, hrk, hp, hem⟩ := base_part n hr hi
    exact (part_clear n hcov hcl hne hrk hk12 hp).2 a
      (run_prefix_answers (rows n) ⟨doc, withheld⟩ i k r hik hr (hcov i r hr) a ha) ((answers_kind ha).trans hem)
  · obtain ⟨i, r, hi12, hr, hem, -, hma⟩ := answer_source n hdoc 12 m hm (by rw [hmk]; exact part_emitted n)
    have hi8 : 8 ≤ i := (emits_part n i hi12).mp ((emits_at n hr).trans (congrArg some (hem.trans hmk)))
    have hp := part_fold n hr hi8 hi12
    obtain ⟨-, -, -, ⟨x, hx, hxk, -, hxw⟩, -⟩ :=
      fold_read hp.keys hp.rows words_nodup hp.distinct hp.noWord hma hmw
    obtain ⟨j, rj, hji, hrj, hemj, -, hxa⟩ :=
      answer_source n hdoc i x hx (by rw [hxk]; exact hp.relEmitted)
    have hj8 : j < 8 := by
      apply Nat.lt_of_not_le
      intro h8
      have h1 := (emits_part n j (by omega)).mpr h8
      rw [emits_at n hrj, hemj, hxk] at h1
      exact hp.relNotPart (Option.some.inj h1)
    exact ⟨j, rj, x, hj8, hrj, hxa, hxw⟩

/-- Under the condition on the document and the run being the composition of a line's own rows, where the run
holds a known obligation of the line's requirement id that carries the word `w`, and a word stands before `w` in the
order: for some list of withheld kinds the run gives what `Ran` says of `w`. -/
theorem answered (n : Line) {members : List Member} {doc run : List Fact} {w : String}
    (hdoc : DocumentCondition (rows n) members doc) (hrun : RunIs (rows n) doc run)
    (ha : ∃ o ∈ run, o.kind = "pda.obligation" ∧ o.status = .known ∧ o.getV "obligation" = some (ident n) ∧
      o.getV "word" = some w)
    (hne : order.takeWhile (fun y => y != w) ≠ []) : ∃ withheld : List String, Ran n withheld doc w := by
  obtain ⟨withheld, written, hseen, hrun⟩ := hrun
  obtain ⟨o, ho, hk, -, -, hw⟩ := ha
  rw [hrun] at ho
  rcases List.mem_append.mp ho with hwritten | hrows
  · -- a fact of the document as written is of a kind no row emits, as the fact the rows see in its place is
    exfalso
    obtain ⟨s, hs, hso⟩ := seen_of_written hseen hwritten
    exact hdoc.no_answer_kind s hs (row n 12) (rule12_mem n) ((seen_kind hso).trans (hk.trans (rule12_emit n).symm))
  · exact ⟨withheld, ran n hdoc.no_answer_kind (List.mem_of_mem_drop hrows) hk hw hne⟩

/-! ## The base rows -/

/-- What holds of each of the first eight rows of a line's own list at its own place holds of a row at a place
before the eighth. -/
theorem base_cases (n : Line) {P : Nat → EachRule → Prop} (h0 : P 0 (row n 0)) (h1 : P 1 (row n 1))
    (h2 : P 2 (row n 2)) (h3 : P 3 (row n 3)) (h4 : P 4 (row n 4)) (h5 : P 5 (row n 5)) (h6 : P 6 (row n 6))
    (h7 : P 7 (row n 7)) {i : Nat} {r : EachRule} (h8 : i < 8) (hr : (rows n)[i]? = some r) : P i r := by
  have he : row n i = r := Option.some.inj ((row_at n (by omega)).symm.trans hr)
  subst he
  match i, h8 with
  | 0, _ => exact h0
  | 1, _ => exact h1
  | 2, _ => exact h2
  | 3, _ => exact h3
  | 4, _ => exact h4
  | 5, _ => exact h5
  | 6, _ => exact h6
  | 7, _ => exact h7

/-- Each row of a line's own list at a place below 8 keys on one field or more, has no expected entry, names no
copied key or stamp field `word` or `missing`, and its stamp names no field `word`. -/
theorem base_shape (n : Line) {i : Nat} {r : EachRule} (h8 : i < 8) (hr : (rows n)[i]? = some r) :
    (∃ (ik : IdentityKey) (iks : List IdentityKey), r.keys = ik :: iks) ∧ r.expects = [] ∧
      AnswerNamesDistinct r.keys r.stamp r.expects ∧ "word" ∉ (stampValues r.stamp).map (·.1) := by
  cases n <;>
  · refine base_cases _ (P := fun _ r => (∃ (ik : IdentityKey) (iks : List IdentityKey), r.keys = ik :: iks) ∧
      r.expects = [] ∧ AnswerNamesDistinct r.keys r.stamp r.expects ∧ "word" ∉ (stampValues r.stamp).map (·.1))
      ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ h8 hr
    all_goals exact ⟨⟨_, _, rfl⟩, rfl, by unfold AnswerNamesDistinct; decide, by decide⟩

/-- A row of a line's own list at a place below 8 is the deciding row, or no line of its table carries `holds` or
`fails`. -/
theorem other_lines (n : Line) {i : Nat} {r : EachRule} (h8 : i < 8) (hr : (rows n)[i]? = some r) :
    i = place n ∨ ∀ l ∈ r.table.rows, l.reason_ref ≠ some "holds" ∧ l.reason_ref ≠ some "fails" := by
  cases n <;>
  · refine base_cases _ (P := fun i r => i = place _ ∨ ∀ l ∈ r.table.rows, l.reason_ref ≠ some "holds" ∧
      l.reason_ref ≠ some "fails") ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ h8 hr
    all_goals first
      | exact Or.inl rfl
      | exact Or.inr (by decide)

/-- Under an obligation of a line answered `holds` or `fails`, an answer of the deciding row at `place n`, over the
facts before it, carries that word. -/
theorem deciding_answer (n : Line) {withheld : List String} {doc : List Fact} {w : String}
    (hran : Ran n withheld doc w) (hw : w = "holds" ∨ w = "fails") :
    ∃ a : Fact, a ∈ (row n (place n)).answers (before n withheld doc (place n)).facts ∧ a.getV "word" = some w := by
  obtain ⟨i, r, a, h8, hr, ha, hwa⟩ := hran.base
  obtain ⟨⟨ik, iks, hkeys⟩, hex, hd, hsw⟩ := base_shape n h8 hr
  obtain ⟨g, hg⟩ := base_answer_read_keys hex hd hsw ha hwa
  obtain ⟨j, line, _, hj, hlr, -⟩ := hg.line
  rcases other_lines n h8 hr with hi | hno
  · subst hi
    have hr0 : row n (place n) = r := Option.some.inj ((row_at n (by omega)).symm.trans hr)
    subst hr0
    exact ⟨a, ha, hwa⟩
  · exfalso
    have hl := hno line (List.mem_of_getElem? hj)
    rcases hw with hw | hw
    · subst hw
      exact hl.1 hlr
    · subst hw
      exact hl.2 hlr

end Assure.PgDeclaredSu23Run
