import profiles.PgDeclaredSuperuserJoined
import profiles.RuleSetRunKeys

/-! What a run of the requirement SU-4's own rows gives, in the order the scheduler's model runs them: the list
`own4` of profiles/PgDeclaredSuperuserJoined.lean, fifteen rows. Nine base rows stand at places 0 to 8, among them
the two deciding rows, the class row `su4` at place 2 and the owner row `su4o` at place 4; five part folds stand at
places 9 to 13 (`su4`, `su4_owner`, `premr`, `b67p_m7`, `b67p_m7_k2`); the obligation's fold stands at place 14.

The file holds, in order: closed facts of the list (the kinds its rows emit, the places of the obligation and of the
part folds, what each part fold reads); the run (an answered obligation means every row ran, `all_ran`; the facts
before a row are the document's and then answers of kinds the rows emit); the obligation's group and the part folds'
answers; and what an answered obligation gives (`Ran`, `ran`, `answered`), down to an answer of one of the two
deciding rows that carries the obligation's word (`deciding_answer`).

THE MAIN THEOREM, IN ONE SENTENCE: were `ran` false, a run of these fifteen rows could answer the obligation with a
word that some word stands before while a base row's answer carried an earlier word or no base row's answer carried
the obligation's word.

NOT ESTABLISHED HERE: that the evaluator's run is this composition (`RunIs` is taken as given); that the scheduler's
model is the evaluator's schedule; that a run of the joined rule set gives what a run of `own4` gives; what the two
deciding rows' lines read of the facts; what the requirement's sentence says, or that an answer means it. -/

namespace Assure.PgDeclaredSu4Run

open Assure.Vocab Assure.Ops Assure.RuleSet
open Assure.PgDeclaredSuperuserJoined (own4 own4_length)

/-! ## The own list's run -/

/-- The run's progress before the row at a place of the own list. -/
abbrev before (withheld : List String) (doc : List Fact) (i : Nat) : Progress :=
  (own4.take i).foldl step ⟨doc, withheld⟩

/-- The kinds the own list's rows emit, in the list's order. -/
def emits : List String := own4.map (fun r => r.row.emit)

/-! ### Closed facts of the own list -/

/-- The kind each of the fifteen rows emits, written out in the list's order. -/
theorem emits_eq : emits =
    ["pda.premr_part", "pda.b67p_m7", "pda.su4", "pda.b67p_m7", "pda.su4_owner", "pda.b67p_m7", "pda.b67p_m7",
      "pda.b67p_m7", "pda.b67p_m7_k2", "pda.fold_part_su4", "pda.fold_part_su4", "pda.fold_part_su4",
      "pda.fold_part_su4", "pda.fold_part_su4", "pda.obligation"] :=
  rfl

/-- The list of emitted kinds holds one kind for each of the fifteen rows. -/
theorem emits_length : emits.length = 15 := rfl

/-- The last row emits the obligation's kind. -/
theorem rule19_emit : Assure.PgDeclaredSuperuser24Rules.rule19.row.emit = "pda.obligation" := rfl

/-- The last row is a row of the own list. -/
theorem rule19_mem : Assure.PgDeclaredSuperuser24Rules.rule19 ∈ own4 :=
  List.mem_of_getElem? (i := 14) rfl

/-- A row at a place of the own list emits the kind at that place of `emits`. -/
theorem emits_at {i : Nat} {r : EachRule} (h : own4[i]? = some r) : emits[i]? = some r.row.emit := by
  unfold emits
  simp [List.getElem?_map, h]

/-- Among the first fifteen places of `emits`, only place 14 holds the obligation's kind. -/
theorem obligation_place_lt : ∀ i : Nat, i < 15 → emits[i]? = some "pda.obligation" → i = 14 := by
  decide

/-- Only place 14 of `emits` holds the obligation's kind. -/
theorem obligation_place {i : Nat} (h : emits[i]? = some "pda.obligation") : i = 14 := by
  by_cases hlt : i < 15
  · exact obligation_place_lt i hlt h
  · have hnone : emits[i]? = none := by
      apply List.getElem?_eq_none
      rw [emits_length]
      omega
    rw [hnone] at h
    cases h

/-- A statement of every row at its place holds where it holds of each of the fifteen rows at its own place. -/
theorem rules_cases {P : Nat → EachRule → Prop}
    (h0 : P 0 Assure.PgDeclaredSuperuserRules.rule1) (h1 : P 1 Assure.PgDeclaredSuperuserRules.rule2)
    (h2 : P 2 Assure.PgDeclaredSuperuser24Rules.rule2) (h3 : P 3 Assure.PgDeclaredSuperuserRules.rule3)
    (h4 : P 4 Assure.PgDeclaredSuperuser24Rules.rule3) (h5 : P 5 Assure.PgDeclaredSuperuserRules.rule4)
    (h6 : P 6 Assure.PgDeclaredSuperuserRules.rule5) (h7 : P 7 Assure.PgDeclaredSuperuserRules.rule6)
    (h8 : P 8 Assure.PgDeclaredSuperuserRules.rule7) (h9 : P 9 Assure.PgDeclaredSuperuser24Rules.rule14)
    (h10 : P 10 Assure.PgDeclaredSuperuser24Rules.rule15) (h11 : P 11 Assure.PgDeclaredSuperuser24Rules.rule16)
    (h12 : P 12 Assure.PgDeclaredSuperuser24Rules.rule17) (h13 : P 13 Assure.PgDeclaredSuperuser24Rules.rule18)
    (h14 : P 14 Assure.PgDeclaredSuperuser24Rules.rule19) :
    ∀ (i : Nat) (r : EachRule), own4[i]? = some r → P i r := by
  intro i r hi
  match i, hi with
  | 0, hi =>
    have h : some Assure.PgDeclaredSuperuserRules.rule1 = some r := hi
    injection h with h
    subst h
    exact h0
  | 1, hi =>
    have h : some Assure.PgDeclaredSuperuserRules.rule2 = some r := hi
    injection h with h
    subst h
    exact h1
  | 2, hi =>
    have h : some Assure.PgDeclaredSuperuser24Rules.rule2 = some r := hi
    injection h with h
    subst h
    exact h2
  | 3, hi =>
    have h : some Assure.PgDeclaredSuperuserRules.rule3 = some r := hi
    injection h with h
    subst h
    exact h3
  | 4, hi =>
    have h : some Assure.PgDeclaredSuperuser24Rules.rule3 = some r := hi
    injection h with h
    subst h
    exact h4
  | 5, hi =>
    have h : some Assure.PgDeclaredSuperuserRules.rule4 = some r := hi
    injection h with h
    subst h
    exact h5
  | 6, hi =>
    have h : some Assure.PgDeclaredSuperuserRules.rule5 = some r := hi
    injection h with h
    subst h
    exact h6
  | 7, hi =>
    have h : some Assure.PgDeclaredSuperuserRules.rule6 = some r := hi
    injection h with h
    subst h
    exact h7
  | 8, hi =>
    have h : some Assure.PgDeclaredSuperuserRules.rule7 = some r := hi
    injection h with h
    subst h
    exact h8
  | 9, hi =>
    have h : some Assure.PgDeclaredSuperuser24Rules.rule14 = some r := hi
    injection h with h
    subst h
    exact h9
  | 10, hi =>
    have h : some Assure.PgDeclaredSuperuser24Rules.rule15 = some r := hi
    injection h with h
    subst h
    exact h10
  | 11, hi =>
    have h : some Assure.PgDeclaredSuperuser24Rules.rule16 = some r := hi
    injection h with h
    subst h
    exact h11
  | 12, hi =>
    have h : some Assure.PgDeclaredSuperuser24Rules.rule17 = some r := hi
    injection h with h
    subst h
    exact h12
  | 13, hi =>
    have h : some Assure.PgDeclaredSuperuser24Rules.rule18 = some r := hi
    injection h with h
    subst h
    exact h13
  | 14, hi =>
    have h : some Assure.PgDeclaredSuperuser24Rules.rule19 = some r := hi
    injection h with h
    subst h
    exact h14
  | n + 15, hi =>
    have hnone : own4[n + 15]? = none := by
      apply List.getElem?_eq_none
      rw [own4_length]
      omega
    rw [hnone] at hi
    cases hi

/-- Each of the five part folds emits the kind the last row reads. -/
theorem fold_part_read :
    Assure.PgDeclaredSuperuser24Rules.rule14.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule19.reads ∧
    Assure.PgDeclaredSuperuser24Rules.rule15.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule19.reads ∧
    Assure.PgDeclaredSuperuser24Rules.rule16.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule19.reads ∧
    Assure.PgDeclaredSuperuser24Rules.rule17.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule19.reads ∧
    Assure.PgDeclaredSuperuser24Rules.rule18.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule19.reads := by
  decide

/-- The class row emits the kind the first part fold reads, and the owner row the kind the second reads. -/
theorem base_read_24 :
    Assure.PgDeclaredSuperuser24Rules.rule2.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule14.reads ∧
    Assure.PgDeclaredSuperuser24Rules.rule3.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule15.reads := by
  decide

/-- The release row emits the kind the third part fold reads. -/
theorem base_read_0 :
    Assure.PgDeclaredSuperuserRules.rule1.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule16.reads := by
  decide

/-- Each of the five rows of the area's checks emits the kind the fourth part fold reads. -/
theorem base_read_m7 :
    Assure.PgDeclaredSuperuserRules.rule2.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule17.reads ∧
    Assure.PgDeclaredSuperuserRules.rule3.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule17.reads ∧
    Assure.PgDeclaredSuperuserRules.rule4.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule17.reads ∧
    Assure.PgDeclaredSuperuserRules.rule5.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule17.reads ∧
    Assure.PgDeclaredSuperuserRules.rule6.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule17.reads := by
  decide

/-- The row of the role list read twice emits the kind the fifth part fold reads. -/
theorem base_read_8 :
    Assure.PgDeclaredSuperuserRules.rule7.row.emit ∈ Assure.PgDeclaredSuperuser24Rules.rule18.reads := by
  decide

/-! ### Closed facts of the folds -/

/-- The words of the order are distinct. -/
theorem words_nodup : Assure.PgDeclaredSuperuser24Rules.words.order.Nodup := by decide

/-- Among the rows before the obligation's, the rows that emit the fold parts' kind are those from place 9 on. -/
theorem emits_part : ∀ j, j < 14 → (emits[j]? = some "pda.fold_part_su4" ↔ 9 ≤ j) := by
  rw [emits_eq]
  decide

/-- Before the release fold, only the row at place 0 emits the release fold's relation. -/
theorem emits_premr : ∀ i, i < 11 → emits[i]? = some "pda.premr_part" → i = 0 := by
  rw [emits_eq]
  decide

/-- Before the role list's fold, only the row at place 8 emits that fold's relation. -/
theorem emits_k2 : ∀ i, i < 13 → emits[i]? = some "pda.b67p_m7_k2" → i = 8 := by
  rw [emits_eq]
  decide

/-- The fold parts' kind is a kind a row emits. -/
theorem part_emitted : "pda.fold_part_su4" ∈ emits := by
  rw [emits_eq]
  decide

/-- The obligation's row reads the fold parts' kind. -/
theorem rule19_relation : Assure.PgDeclaredSuperuser24Rules.rule19.relation = "pda.fold_part_su4" := rfl

/-- The obligation's table is the rows of the words' order from rank 1. -/
theorem rule19_rows : Assure.PgDeclaredSuperuser24Rules.rule19.table.rows =
    Fold.rowsFrom 1 Assure.PgDeclaredSuperuser24Rules.words.order := rfl

/-- No copied key or stamp field of the obligation's row is named `word` or `missing`. -/
theorem rule19_distinct : AnswerNamesDistinct Assure.PgDeclaredSuperuser24Rules.rule19.keys
    Assure.PgDeclaredSuperuser24Rules.rule19.stamp Assure.PgDeclaredSuperuser24Rules.rule19.expects := by
  unfold AnswerNamesDistinct
  decide

/-- The obligation's stamp names no field `word`. -/
theorem rule19_noWord : "word" ∉ (stampValues Assure.PgDeclaredSuperuser24Rules.rule19.stamp).map (·.1) := by
  decide

/-- What the proof uses of a part fold's row: no key, the table of the words' order, answer names apart, no stamp
field named `word`, its emit kind, the literal its stamp carries on `for`, a cap of at least one, and a relation a
row emits that is no fold part. -/
structure PartFold (r : EachRule) : Prop where
  keys : r.keys = []
  rows : r.table.rows = Fold.rowsFrom 1 Assure.PgDeclaredSuperuser24Rules.words.order
  distinct : AnswerNamesDistinct r.keys r.stamp r.expects
  noWord : "word" ∉ (stampValues r.stamp).map (·.1)
  emit : r.row.emit = "pda.fold_part_su4"
  stampFor : (stampValues r.stamp).lookup "for" = some (.str "SU-4")
  cap : 1 ≤ r.cap
  relEmitted : r.relation ∈ emits
  relNotPart : r.relation ≠ "pda.fold_part_su4"

/-- The row at place 9 is a part fold. -/
theorem part9 : PartFold Assure.PgDeclaredSuperuser24Rules.rule14 :=
  ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide, by rw [emits_eq]; decide,
    by decide⟩

/-- The row at place 10 is a part fold. -/
theorem part10 : PartFold Assure.PgDeclaredSuperuser24Rules.rule15 :=
  ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide, by rw [emits_eq]; decide,
    by decide⟩

/-- The row at place 11 is a part fold. -/
theorem part11 : PartFold Assure.PgDeclaredSuperuser24Rules.rule16 :=
  ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide, by rw [emits_eq]; decide,
    by decide⟩

/-- The row at place 12 is a part fold. -/
theorem part12 : PartFold Assure.PgDeclaredSuperuser24Rules.rule17 :=
  ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide, by rw [emits_eq]; decide,
    by decide⟩

/-- The row at place 13 is a part fold. -/
theorem part13 : PartFold Assure.PgDeclaredSuperuser24Rules.rule18 :=
  ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide, by rw [emits_eq]; decide,
    by decide⟩

/-- A row from place 9 on and before the obligation's is a part fold. -/
theorem part_fold {i : Nat} {r : EachRule} (hr : own4[i]? = some r) (h9 : 9 ≤ i) (h14 : i < 14) : PartFold r := by
  have h : i = 9 ∨ i = 10 ∨ i = 11 ∨ i = 12 ∨ i = 13 := by omega
  rcases h with rfl | rfl | rfl | rfl | rfl
  · have h' : some Assure.PgDeclaredSuperuser24Rules.rule14 = some r := hr
    cases h'
    exact part9
  · have h' : some Assure.PgDeclaredSuperuser24Rules.rule15 = some r := hr
    cases h'
    exact part10
  · have h' : some Assure.PgDeclaredSuperuser24Rules.rule16 = some r := hr
    cases h'
    exact part11
  · have h' : some Assure.PgDeclaredSuperuser24Rules.rule17 = some r := hr
    cases h'
    exact part12
  · have h' : some Assure.PgDeclaredSuperuser24Rules.rule18 = some r := hr
    cases h'
    exact part13

/-- Each of the first nine rows emits the relation of a part fold that stands after it. -/
theorem base_part {i : Nat} {r : EachRule} (hr : own4[i]? = some r) (hi : i < 9) :
    ∃ (k : Nat) (rk : EachRule), i < k ∧ k < 14 ∧ own4[k]? = some rk ∧ PartFold rk ∧
      r.row.emit = rk.relation := by
  have h : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 ∨ i = 5 ∨ i = 6 ∨ i = 7 ∨ i = 8 := by omega
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · have h' : some Assure.PgDeclaredSuperuserRules.rule1 = some r := hr
    cases h'
    exact ⟨11, Assure.PgDeclaredSuperuser24Rules.rule16, by omega, by omega, rfl, part11, rfl⟩
  · have h' : some Assure.PgDeclaredSuperuserRules.rule2 = some r := hr
    cases h'
    exact ⟨12, Assure.PgDeclaredSuperuser24Rules.rule17, by omega, by omega, rfl, part12, rfl⟩
  · have h' : some Assure.PgDeclaredSuperuser24Rules.rule2 = some r := hr
    cases h'
    exact ⟨9, Assure.PgDeclaredSuperuser24Rules.rule14, by omega, by omega, rfl, part9, rfl⟩
  · have h' : some Assure.PgDeclaredSuperuserRules.rule3 = some r := hr
    cases h'
    exact ⟨12, Assure.PgDeclaredSuperuser24Rules.rule17, by omega, by omega, rfl, part12, rfl⟩
  · have h' : some Assure.PgDeclaredSuperuser24Rules.rule3 = some r := hr
    cases h'
    exact ⟨10, Assure.PgDeclaredSuperuser24Rules.rule15, by omega, by omega, rfl, part10, rfl⟩
  · have h' : some Assure.PgDeclaredSuperuserRules.rule4 = some r := hr
    cases h'
    exact ⟨12, Assure.PgDeclaredSuperuser24Rules.rule17, by omega, by omega, rfl, part12, rfl⟩
  · have h' : some Assure.PgDeclaredSuperuserRules.rule5 = some r := hr
    cases h'
    exact ⟨12, Assure.PgDeclaredSuperuser24Rules.rule17, by omega, by omega, rfl, part12, rfl⟩
  · have h' : some Assure.PgDeclaredSuperuserRules.rule6 = some r := hr
    cases h'
    exact ⟨12, Assure.PgDeclaredSuperuser24Rules.rule17, by omega, by omega, rfl, part12, rfl⟩
  · have h' : some Assure.PgDeclaredSuperuserRules.rule7 = some r := hr
    cases h'
    exact ⟨13, Assure.PgDeclaredSuperuser24Rules.rule18, by omega, by omega, rfl, part13, rfl⟩

/-! ## The run -/

/-- Where the run holds a fact of the obligation's kind and the document holds no fact of a kind a row emits, the
fact is an answer of the last row, and no row was covered. -/
theorem all_ran {withheld : List String} {doc : List Fact} {o : Fact}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ own4, f.kind ≠ r.row.emit) (ho : o ∈ compose own4 withheld doc)
    (hk : o.kind = "pda.obligation") :
    o ∈ Assure.PgDeclaredSuperuser24Rules.rule19.answers (before withheld doc 14).facts ∧
      ∀ (i : Nat) (r : EachRule), own4[i]? = some r → r.covered (before withheld doc i).withheld = false := by
  have hrun : o ∈ (own4.foldl step ⟨doc, withheld⟩).facts := ho
  rcases mem_run own4 ⟨doc, withheld⟩ o hrun with hd | ⟨i, r, hi, hc, ha⟩
  · exact absurd (hk.trans rule19_emit.symm) (hdoc o hd Assure.PgDeclaredSuperuser24Rules.rule19 rule19_mem)
  · have hkind : o.kind = r.row.emit := answers_kind ha
    have he : emits[i]? = some "pda.obligation" := by
      rw [emits_at hi, ← hkind, hk]
    have hi14 : i = 14 := obligation_place he
    subst hi14
    have hr : some Assure.PgDeclaredSuperuser24Rules.rule19 = some r := hi
    injection hr with hr
    subst hr
    have c14 : Assure.PgDeclaredSuperuser24Rules.rule19.covered (before withheld doc 14).withheld = false := hc
    have c9 := covered_chain own4 ⟨doc, withheld⟩ 9 14 _ _ (by decide) rfl rfl fold_part_read.1 c14
    have c10 := covered_chain own4 ⟨doc, withheld⟩ 10 14 _ _ (by decide) rfl rfl fold_part_read.2.1 c14
    have c11 := covered_chain own4 ⟨doc, withheld⟩ 11 14 _ _ (by decide) rfl rfl fold_part_read.2.2.1 c14
    have c12 := covered_chain own4 ⟨doc, withheld⟩ 12 14 _ _ (by decide) rfl rfl fold_part_read.2.2.2.1 c14
    have c13 := covered_chain own4 ⟨doc, withheld⟩ 13 14 _ _ (by decide) rfl rfl fold_part_read.2.2.2.2 c14
    have c2 := covered_chain own4 ⟨doc, withheld⟩ 2 9 _ _ (by decide) rfl rfl base_read_24.1 c9
    have c4 := covered_chain own4 ⟨doc, withheld⟩ 4 10 _ _ (by decide) rfl rfl base_read_24.2 c10
    have c0 := covered_chain own4 ⟨doc, withheld⟩ 0 11 _ _ (by decide) rfl rfl base_read_0 c11
    have c1 := covered_chain own4 ⟨doc, withheld⟩ 1 12 _ _ (by decide) rfl rfl base_read_m7.1 c12
    have c3 := covered_chain own4 ⟨doc, withheld⟩ 3 12 _ _ (by decide) rfl rfl base_read_m7.2.1 c12
    have c5 := covered_chain own4 ⟨doc, withheld⟩ 5 12 _ _ (by decide) rfl rfl base_read_m7.2.2.1 c12
    have c6 := covered_chain own4 ⟨doc, withheld⟩ 6 12 _ _ (by decide) rfl rfl base_read_m7.2.2.2.1 c12
    have c7 := covered_chain own4 ⟨doc, withheld⟩ 7 12 _ _ (by decide) rfl rfl base_read_m7.2.2.2.2 c12
    have c8 := covered_chain own4 ⟨doc, withheld⟩ 8 13 _ _ (by decide) rfl rfl base_read_8 c13
    exact ⟨ha, rules_cases (P := fun i r => r.covered (before withheld doc i).withheld = false)
      c0 c1 c2 c3 c4 c5 c6 c7 c8 c9 c10 c11 c12 c13 c14⟩

/-- The facts before a row are the document's, then facts of kinds the rows emit. -/
theorem prefix_facts (withheld : List String) (doc : List Fact) (i : Nat) :
    ∃ extra : List Fact, (before withheld doc i).facts = doc ++ extra ∧ ∀ x ∈ extra, x.kind ∈ emits := by
  refine ⟨writes (own4.take i) ⟨doc, withheld⟩, foldl_facts (own4.take i) ⟨doc, withheld⟩, ?_⟩
  intro x hx
  obtain ⟨r, hr, hx'⟩ := writes_kind (own4.take i) ⟨doc, withheld⟩ x hx
  rw [hx']
  unfold emits
  exact List.mem_map.mpr ⟨r, List.mem_of_mem_take hr, rfl⟩

/-- A fact before a row whose kind a row emits, in a document that holds no fact of such a kind, is an answer of an
earlier row that emits its kind and was not covered. -/
theorem answer_source {withheld : List String} {doc : List Fact}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ own4, f.kind ≠ r.row.emit) (j : Nat) (x : Fact)
    (hx : x ∈ (before withheld doc j).facts) (hk : x.kind ∈ emits) :
    ∃ (i : Nat) (r : EachRule), i < j ∧ own4[i]? = some r ∧ r.row.emit = x.kind ∧
      r.covered (before withheld doc i).withheld = false ∧ x ∈ r.answers (before withheld doc i).facts := by
  rcases mem_prefix own4 ⟨doc, withheld⟩ j x hx with hd | ⟨i, r, hij, hi, hc, ha⟩
  · exfalso
    unfold emits at hk
    obtain ⟨r', hr', he⟩ := List.mem_map.mp hk
    exact hdoc x hd r' hr' he.symm
  · exact ⟨i, r, hij, hi, (answers_kind ha).symm, hc, ha⟩

/-! ## The obligation's group -/

/-- The one stamp field the obligation's row keys on is `for`. -/
theorem rule19_stampKeys : stampKeys Assure.PgDeclaredSuperuser24Rules.rule19.keys
    Assure.PgDeclaredSuperuser24Rules.rule19.expects = ["for"] := by decide

/-- The obligation's row keys on no field that is no stamp field. -/
theorem rule19_valueKeys : valueKeys Assure.PgDeclaredSuperuser24Rules.rule19.keys
    Assure.PgDeclaredSuperuser24Rules.rule19.expects = [] := by decide

/-- The entries the obligation's row expects take the one value `SU-4` on `for`. -/
theorem rule19_tuples :
    firstOccurrences (Assure.PgDeclaredSuperuser24Rules.rule19.expects.map (·.tuple ["for"])) = [["SU-4"]] := by
  decide

/-- The obligation's row has one group over any facts: those of them that read `SU-4` on `for`. -/
theorem obligation_group (fs : List Fact) (o : RelOrder) :
    groupsOf ⟨fs, o⟩ Assure.PgDeclaredSuperuser24Rules.rule19.keys Assure.PgDeclaredSuperuser24Rules.rule19.expects =
      [⟨[⟨⟨"for"⟩, "SU-4", .present⟩], [("for", "SU-4")], none,
        fs.filter (fun m => ["for"].map m.getV == ["SU-4"].map some)⟩] := by
  rw [(groupsOf_stamp ⟨fs, o⟩ Assure.PgDeclaredSuperuser24Rules.rule19.keys
    Assure.PgDeclaredSuperuser24Rules.rule19.expects ["for"] rule19_stampKeys (List.cons_ne_nil "for" [])).1]
  unfold outerGroups
  rw [rule19_valueKeys]
  simp only [List.flatMap_cons, List.flatMap_nil, List.append_nil, innerGroups, rule19_tuples, List.map_cons,
    List.map_nil]
  rfl

/-- Where the obligation's row answers `w` and a word stands before `w` in the order: every fold part among the
facts that reads `SU-4` on `for` is clear of the words before `w`, and one of the fold parts carries `w`. -/
theorem obligation_read {facts : List Fact} {o : Fact} {w : String}
    (ho : o ∈ Assure.PgDeclaredSuperuser24Rules.rule19.answers facts)
    (hw : o.getV "word" = some w)
    (hne : Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != w) ≠ []) :
    (∀ x ∈ facts, x.kind = "pda.fold_part_su4" → x.getV "for" = some "SU-4" →
      Clear Assure.PgDeclaredSuperuser24Rules.words.order w x) ∧
    ∃ m ∈ facts, m.kind = "pda.fold_part_su4" ∧ m.getV "word" = some w := by
  rcases mem_answers ho with ⟨g, hg, rfl⟩ | rfl
  · obtain ⟨-, -, -, i, line, m, -, hr, hfr, hm, -, hy, -⟩ := answer_read rule19_distinct hw
    rw [rule19_rows] at hfr
    obtain ⟨-, hbefore, hall⟩ := word_table_read words_nodup hfr hr
    have hgm : g.members = (facts.filter (fun f => f.kind == Assure.PgDeclaredSuperuser24Rules.rule19.relation)).filter
        (fun m => ["for"].map m.getV == ["SU-4"].map some) := by
      rw [obligation_group] at hg
      rw [List.mem_singleton.mp hg]
    refine ⟨?_, m, ?_, ?_, word_line_meets hfr hr hy⟩
    · intro x hx hxk hxf
      have hxm : x ∈ g.members := by
        rw [hgm]
        refine List.mem_filter.mpr
          ⟨List.mem_filter.mpr ⟨hx, beq_iff_eq.mpr (hxk.trans rule19_relation.symm)⟩, ?_⟩
        simp only [List.map_cons, List.map_nil, hxf, beq_self_eq_true]
      exact ⟨hall hne x hxm, fun v hv => hbefore v hv x hxm⟩
    · rw [hgm] at hm
      exact (List.mem_filter.mp (List.mem_filter.mp hm).1).1
    · rw [hgm] at hm
      exact (beq_iff_eq.mp (List.mem_filter.mp (List.mem_filter.mp hm).1).2).trans rule19_relation
  · rw [Fold.overCap_word_null Assure.PgDeclaredSuperuser24Rules.rule19.row
      Assure.PgDeclaredSuperuser24Rules.rule19.keys Assure.PgDeclaredSuperuser24Rules.rule19.stamp
      Assure.PgDeclaredSuperuser24Rules.rule19.expects rule19_noWord] at hw
    cases hw

/-! ## The part folds -/

/-- The read of `for` is the rendering of the value a fact carries under that name. -/
theorem getV_for (f : Fact) : f.getV "for" = (f.value? "for").bind Value.render := by
  simp [Fact.getV, fixedNames]

/-- An answer of a row with no key reads `SU-4` on `for` where the row's stamp carries it there. -/
theorem answer_for {row : Row} {table : PrecedenceTable} {stamp : FieldMap} {expects : List Expected}
    {g : EachGroup} (hs : (stampValues stamp).lookup "for" = some (.str "SU-4")) :
    (answerOf row [] table stamp expects g).getV "for" = some "SU-4" := by
  have hv : (answerOf row [] table stamp expects g).value? "for" = some (.str "SU-4") := by
    unfold answerOf Fact.value?
    simp only [copiedKeys, valueKeys, List.filter_nil, List.map_nil, List.nil_append, List.lookup_append, hs,
      Option.some_or]
  rw [getV_for, hv]
  rfl

/-- The over-cap fact of a row with no key reads `SU-4` on `for` where the row's stamp carries it there. -/
theorem overCap_for {row : Row} {stamp : FieldMap} {expects : List Expected}
    (hs : (stampValues stamp).lookup "for" = some (.str "SU-4")) :
    (overCapFact row [] stamp expects).getV "for" = some "SU-4" := by
  have hv : (overCapFact row [] stamp expects).value? "for" = some (.str "SU-4") := by
    unfold overCapFact Fact.value?
    simp only [copiedKeys, valueKeys, List.filter_nil, List.map_nil, List.nil_append, List.lookup_append, hs,
      Option.some_or]
  rw [getV_for, hv]
  rfl

/-- Every answer of a part fold reads `SU-4` on `for`. -/
theorem part_answer_for {r : EachRule} (hp : PartFold r) {facts : List Fact} {a : Fact} (ha : a ∈ r.answers facts) :
    a.getV "for" = some "SU-4" := by
  rcases mem_answers ha with ⟨g, -, rfl⟩ | rfl
  · rw [hp.keys]
    exact answer_for hp.stampFor
  · rw [hp.keys]
    exact overCap_for hp.stampFor

/-- A part fold has an answer over any facts: its one group's. -/
theorem part_answer {r : EachRule} (hp : PartFold r) (facts : List Fact) : ∃ a : Fact, a ∈ r.answers facts := by
  have hg : (⟨[], [], none, facts.filter (fun f => f.kind == r.relation)⟩ : EachGroup) ∈
      groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects := by
    rw [hp.keys, groupsOf_empty_key]
    exact List.mem_singleton.mpr rfl
  have hcap : (groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys
      r.expects).length ≤ r.cap := by
    rw [hp.keys, groupsOf_empty_key]
    exact hp.cap
  exact ⟨_, answer_of_group hcap hg⟩

/-- Where the fold parts before the obligation's row that read `SU-4` on `for` are clear of the words before `w`,
a word stands before `w`, and no row was covered: the answers of a part fold are clear, and so is every fact of its
relation before it. -/
theorem part_clear {withheld : List String} {doc : List Fact} {w : String}
    (hcov : ∀ (i : Nat) (r : EachRule), own4[i]? = some r → r.covered (before withheld doc i).withheld = false)
    (hcl : ∀ x ∈ (before withheld doc 14).facts, x.kind = "pda.fold_part_su4" → x.getV "for" = some "SU-4" →
      Clear Assure.PgDeclaredSuperuser24Rules.words.order w x)
    (hne : Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != w) ≠ [])
    {k : Nat} {r : EachRule} (hr : own4[k]? = some r) (hk : k < 14) (hp : PartFold r) :
    (∀ a ∈ r.answers (before withheld doc k).facts, Clear Assure.PgDeclaredSuperuser24Rules.words.order w a) ∧
    ∀ x ∈ (before withheld doc k).facts, x.kind = r.relation →
      Clear Assure.PgDeclaredSuperuser24Rules.words.order w x := by
  have hans : ∀ a ∈ r.answers (before withheld doc k).facts,
      Clear Assure.PgDeclaredSuperuser24Rules.words.order w a := by
    intro a ha
    exact hcl a (run_prefix_answers own4 ⟨doc, withheld⟩ k 14 r hk hr (hcov k r hr) a ha)
      ((answers_kind ha).trans hp.emit) (part_answer_for hp ha)
  refine ⟨hans, ?_⟩
  obtain ⟨p, hpa⟩ := part_answer hp (before withheld doc k).facts
  exact fold_clear hp.keys hp.rows words_nodup hp.distinct hp.noWord hpa hne (hans p hpa)

/-- Where the answers of a part fold carry a word, the fold expects an entry, and the document holds no fact of a
kind a row emits: some row before the fold that emits the fold's relation has an answer. -/
theorem part_source {withheld : List String} {doc : List Fact}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ own4, f.kind ≠ r.row.emit) {k : Nat} {r : EachRule} (hp : PartFold r)
    (hall : ∀ a ∈ r.answers (before withheld doc k).facts, ∃ y : String, a.getV "word" = some y)
    (hex : r.expects ≠ []) :
    ∃ (i : Nat) (ri : EachRule) (x : Fact), i < k ∧ own4[i]? = some ri ∧ emits[i]? = some r.relation ∧
      x ∈ ri.answers (before withheld doc i).facts := by
  obtain ⟨p, hpa⟩ := part_answer hp (before withheld doc k).facts
  obtain ⟨y, hy⟩ := hall p hpa
  obtain ⟨e, he⟩ := List.exists_mem_of_ne_nil r.expects hex
  obtain ⟨-, -, -, -, hmatch⟩ := fold_read hp.keys hp.rows words_nodup hp.distinct hp.noWord hpa hy
  obtain ⟨x, hx, hxk, -⟩ := hmatch e he
  obtain ⟨i, ri, hik, hri, hem, -, hxa⟩ :=
    answer_source hdoc k x hx (by rw [hxk]; exact hp.relEmitted)
  exact ⟨i, ri, x, hik, hri, (emits_at hri).trans (congrArg some (hem.trans hxk)), hxa⟩

/-! ## What an answered obligation gives -/

/-- WHAT AN ANSWERED OBLIGATION GIVES, for the obligation's word `w`: the facts before each row are the document's
and then facts of kinds the rows emit; every answer of a row at a place below 9 is clear of the words before `w`;
and an answer of such a row carries `w`. -/
structure Ran (withheld : List String) (doc : List Fact) (w : String) : Prop where
  prefix_facts : ∀ i : Nat, ∃ extra : List Fact,
    (before withheld doc i).facts = doc ++ extra ∧ ∀ x ∈ extra, x.kind ∈ emits
  clear : ∀ (i : Nat) (r : EachRule), i < 9 → own4[i]? = some r →
    ∀ a ∈ r.answers (before withheld doc i).facts, Clear Assure.PgDeclaredSuperuser24Rules.words.order w a
  base : ∃ (i : Nat) (r : EachRule) (a : Fact), i < 9 ∧ own4[i]? = some r ∧
    a ∈ r.answers (before withheld doc i).facts ∧ a.getV "word" = some w

/-- Where the run holds a fact of the obligation's kind that carries the word `w`, a word stands before `w` in the
order, and the document holds no fact of a kind a row emits: the run gives what `Ran` says of `w`. -/
theorem ran {withheld : List String} {doc : List Fact} {o : Fact} {w : String}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ own4, f.kind ≠ r.row.emit) (ho : o ∈ compose own4 withheld doc)
    (hk : o.kind = "pda.obligation") (hw : o.getV "word" = some w)
    (hne : Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != w) ≠ []) : Ran withheld doc w := by
  obtain ⟨ho14, hcov⟩ := all_ran hdoc ho hk
  obtain ⟨hcl, m, hm, hmk, hmw⟩ := obligation_read ho14 hw hne
  refine ⟨prefix_facts withheld doc, ?_, ?_⟩
  · intro i r hi hr a ha
    obtain ⟨k, rk, hik, hk14, hrk, hp, hem⟩ := base_part hr hi
    exact (part_clear hcov hcl hne hrk hk14 hp).2 a
      (run_prefix_answers own4 ⟨doc, withheld⟩ i k r hik hr (hcov i r hr) a ha) ((answers_kind ha).trans hem)
  · obtain ⟨i, r, hi14, hr, hem, -, hma⟩ := answer_source hdoc 14 m hm (by rw [hmk]; exact part_emitted)
    have hi9 : 9 ≤ i := (emits_part i hi14).mp ((emits_at hr).trans (congrArg some (hem.trans hmk)))
    have hp := part_fold hr hi9 hi14
    obtain ⟨-, -, -, ⟨x, hx, hxk, -, hxw⟩, -⟩ :=
      fold_read hp.keys hp.rows words_nodup hp.distinct hp.noWord hma hmw
    obtain ⟨j, rj, hji, hrj, hemj, -, hxa⟩ :=
      answer_source hdoc i x hx (by rw [hxk]; exact hp.relEmitted)
    have hj9 : j < 9 := by
      apply Nat.lt_of_not_le
      intro h9
      have h1 := (emits_part j (by omega)).mpr h9
      rw [emits_at hrj, hemj, hxk] at h1
      exact hp.relNotPart (Option.some.inj h1)
    exact ⟨j, rj, x, hj9, hrj, hxa, hxw⟩

/-- A fact before a row whose kind no row emits is a fact of the document. -/
theorem lines_in_doc {withheld : List String} {doc : List Fact} {w : String} (hran : Ran withheld doc w) (i : Nat)
    {x : Fact} (hx : x ∈ (before withheld doc i).facts) (hk : x.kind ∉ emits) : x ∈ doc := by
  obtain ⟨extra, hfacts, hextra⟩ := hran.prefix_facts i
  rw [hfacts] at hx
  rcases List.mem_append.mp hx with h | h
  · exact h
  · exact absurd (hextra x h) hk

/-- What holds of each of the first nine rows at its own place holds of a row at a place before the ninth. -/
theorem base_cases {P : Nat → EachRule → Prop}
    (h0 : P 0 Assure.PgDeclaredSuperuserRules.rule1) (h1 : P 1 Assure.PgDeclaredSuperuserRules.rule2)
    (h2 : P 2 Assure.PgDeclaredSuperuser24Rules.rule2) (h3 : P 3 Assure.PgDeclaredSuperuserRules.rule3)
    (h4 : P 4 Assure.PgDeclaredSuperuser24Rules.rule3) (h5 : P 5 Assure.PgDeclaredSuperuserRules.rule4)
    (h6 : P 6 Assure.PgDeclaredSuperuserRules.rule5) (h7 : P 7 Assure.PgDeclaredSuperuserRules.rule6)
    (h8 : P 8 Assure.PgDeclaredSuperuserRules.rule7) {i : Nat}
    {r : EachRule} (h9 : i < 9) (hr : own4[i]? = some r) : P i r := by
  match i, h9, hr with
  | 0, _, hr =>
    have h : Assure.PgDeclaredSuperuserRules.rule1 = r := Option.some.inj hr
    subst h
    exact h0
  | 1, _, hr =>
    have h : Assure.PgDeclaredSuperuserRules.rule2 = r := Option.some.inj hr
    subst h
    exact h1
  | 2, _, hr =>
    have h : Assure.PgDeclaredSuperuser24Rules.rule2 = r := Option.some.inj hr
    subst h
    exact h2
  | 3, _, hr =>
    have h : Assure.PgDeclaredSuperuserRules.rule3 = r := Option.some.inj hr
    subst h
    exact h3
  | 4, _, hr =>
    have h : Assure.PgDeclaredSuperuser24Rules.rule3 = r := Option.some.inj hr
    subst h
    exact h4
  | 5, _, hr =>
    have h : Assure.PgDeclaredSuperuserRules.rule4 = r := Option.some.inj hr
    subst h
    exact h5
  | 6, _, hr =>
    have h : Assure.PgDeclaredSuperuserRules.rule5 = r := Option.some.inj hr
    subst h
    exact h6
  | 7, _, hr =>
    have h : Assure.PgDeclaredSuperuserRules.rule6 = r := Option.some.inj hr
    subst h
    exact h7
  | 8, _, hr =>
    have h : Assure.PgDeclaredSuperuserRules.rule7 = r := Option.some.inj hr
    subst h
    exact h8
  | n + 9, h, _ => exact absurd h (by omega)

/-- Each row at a place below 9 keys on one field or more, has no expected entry, names no copied key or stamp field
`word` or `missing`, and its stamp names no field `word`. -/
theorem base_shape {i : Nat} {r : EachRule} (h9 : i < 9) (hr : own4[i]? = some r) :
    (∃ (ik : IdentityKey) (iks : List IdentityKey), r.keys = ik :: iks) ∧ r.expects = [] ∧
      AnswerNamesDistinct r.keys r.stamp r.expects ∧ "word" ∉ (stampValues r.stamp).map (·.1) := by
  refine base_cases (P := fun _ r => (∃ (ik : IdentityKey) (iks : List IdentityKey), r.keys = ik :: iks) ∧
    r.expects = [] ∧ AnswerNamesDistinct r.keys r.stamp r.expects ∧ "word" ∉ (stampValues r.stamp).map (·.1))
    ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ h9 hr
  all_goals exact ⟨⟨_, _, rfl⟩, rfl, by unfold AnswerNamesDistinct; decide, by decide⟩

/-- A row at a place below 9 is the class row at place 2 or the owner row at place 4, or no line of its table
carries `holds` or `fails`. -/
theorem other_lines {i : Nat} {r : EachRule} (h9 : i < 9) (hr : own4[i]? = some r) :
    i = 2 ∨ i = 4 ∨ ∀ l ∈ r.table.rows, l.reason_ref ≠ some "holds" ∧ l.reason_ref ≠ some "fails" := by
  refine base_cases (P := fun i r => i = 2 ∨ i = 4 ∨ ∀ l ∈ r.table.rows, l.reason_ref ≠ some "holds" ∧
    l.reason_ref ≠ some "fails") ?_ ?_ (Or.inl rfl) ?_ (Or.inr (Or.inl rfl)) ?_ ?_ ?_ ?_ h9 hr
  all_goals exact Or.inr (Or.inr (by decide))

/-- Under an obligation answered `holds` or `fails`, an answer of the class row before it, or of the owner row
before it, carries that word. -/
theorem deciding_answer {withheld : List String} {doc : List Fact} {w : String} (hran : Ran withheld doc w)
    (hw : w = "holds" ∨ w = "fails") :
    (∃ a : Fact, a ∈ Assure.PgDeclaredSuperuser24Rules.rule2.answers (before withheld doc 2).facts ∧
      a.getV "word" = some w) ∨
    (∃ a : Fact, a ∈ Assure.PgDeclaredSuperuser24Rules.rule3.answers (before withheld doc 4).facts ∧
      a.getV "word" = some w) := by
  obtain ⟨i, r, a, h9, hr, ha, hwa⟩ := hran.base
  obtain ⟨-, hex, hd, hsw⟩ := base_shape h9 hr
  obtain ⟨g, hg⟩ := base_answer_read_keys hex hd hsw ha hwa
  obtain ⟨j, line, _, hj, hlr, -⟩ := hg.line
  rcases other_lines h9 hr with hi | hi | hno
  · subst hi
    have hr2 : Assure.PgDeclaredSuperuser24Rules.rule2 = r := Option.some.inj hr
    subst hr2
    exact Or.inl ⟨a, ha, hwa⟩
  · subst hi
    have hr3 : Assure.PgDeclaredSuperuser24Rules.rule3 = r := Option.some.inj hr
    subst hr3
    exact Or.inr ⟨a, ha, hwa⟩
  · exfalso
    have hl := hno line (row_of_index hj)
    rcases hw with hw | hw
    · subst hw
      exact hl.1 hlr
    · subst hw
      exact hl.2 hlr

/-- An obligation of SU-4 answered with a word that another word stands before gives `Ran`, for some list of
withheld kinds: the answer is no fact of the document as written, so it is one the rows wrote, and the composition
holds it. -/
theorem answered {members : List Member} {doc run : List Fact} {w : String}
    (hdoc : DocumentCondition own4 members doc) (hrun : RunIs own4 doc run)
    (ha : ∃ o ∈ run, o.kind = "pda.obligation" ∧ o.status = .known ∧ o.getV "obligation" = some "SU-4" ∧
      o.getV "word" = some w)
    (hne : Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != w) ≠ []) :
    ∃ withheld : List String, Ran withheld doc w := by
  obtain ⟨withheld, written, hseen, hrun⟩ := hrun
  obtain ⟨o, ho, hk, -, -, hw⟩ := ha
  rw [hrun] at ho
  rcases List.mem_append.mp ho with hwritten | hrows
  · exfalso
    obtain ⟨s, hs, hso⟩ := seen_of_written hseen hwritten
    exact hdoc.no_answer_kind s hs Assure.PgDeclaredSuperuser24Rules.rule19 rule19_mem ((seen_kind hso).trans hk)
  · exact ⟨withheld, ran hdoc.no_answer_kind (List.mem_of_mem_drop hrows) hk hw hne⟩

end Assure.PgDeclaredSu4Run
