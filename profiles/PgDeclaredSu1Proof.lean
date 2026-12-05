import profiles.RuleSetRun
import profiles.PgDeclaredSu1
import profiles.PgDeclaredSuperuserRules

/-! The first profile's proof: declared PostgreSQL, the requirement SU-1. The statement of
profiles/PgDeclaredSu1.lean holds of the served rule set, the term profiles/PgDeclaredSuperuserRules.lean prints from
kernel/profiles/pg-declared/superuser (`statement_served`), and `su1_reading_true` states it with its six hypotheses
written out: where the run answers the obligation `holds`, the requirement's sentence is true of the role catalog's
own rows (`Su1Stored`), and where it answers `fails`, the sentence is false of them.

The six hypotheses are the statement's own:
- `RoleView`: the roles view's premise, a hypothesis about the server at its release: the roles view and the role
  catalog hold, both ways, the same names with the same stored superuser attribute;
- `Collected`: the collector's step: the snapshot's role list is what the server's roles view gave, both ways. It is
  the snapshot's condition and no premise of the ledger;
- `FactsTrue`: the facts are true of the snapshot and the declaration; no fact says anything of the server;
- `DocumentCondition`: a condition on the document in two clauses, each a refusal of the evaluator's own read;
- `FillWritten`: each word of a member lookup on an asker's fact was written from this document's facts of the kind
  looked in. NOT PROVED: its work stands at the claim kernel/lookup-member;
- `RunIs`: the evaluator's run of the rule set holds the document's facts as written and then what the composition
  of profiles/RuleSet.lean appends to the document as the rows see it. NOT PROVED: its work is a definition of a
  rule set's run in the operator model, and its tie.

No part of the own-row premise is among the six. The in-session reading (`SessionStatement`) follows by
`session_served` under that premise's two halves, each part under exactly the half it uses: `OwnRowOnly`, the half
the premise's run observed, and `OwnRowSuffices`, the half the premise's footing lists as not established.

The proof goes from the obligation's fold down. An answered obligation means every row ran and no gap covered one
(`all_ran`); the obligation's fold reads the four parts' answers, each part's fold the answers of its base rows, so
where the obligation's word is `holds` or `fails` every answer beneath it carries a word and none earlier in the
order of words (`ran`). Then the lines: under `holds` every role's group is decided by line 4 or line 7 of the
deciding row, the release row reads a major that is none of the five words outside the majors, the row on the role
list reads it complete, and the row on declared names reads each as a role; under `fails` a role's group is decided
by line 3, 5 or 6. From the lines to the sentence is `holds_stored` and `fails_stored`. A known fact of `pd.role`
that reads a superuser attribute gives a row of the snapshot's role list, the collector's step gives the same row of
the roles view, and the roles view's premise gives the catalog's own row (`stored_of_role`). Back from the catalog's
own row, the same two hypotheses give a row of the snapshot's role list, and the fact that reads the role list
complete gives a fact of `pd.role` of that name.

The six rows on names and the release row never read `holds`: each part can only keep a `holds` away, and two of them
carry the sentence by their content, the row on the role list (every row of the snapshot's role list stands as a
fact) and the row on declared names (every declared administrator is a role). The lookup `b67p_pinned` and the four
rows that read `pd.b67p_m7_role` are not used.

Beside the statement stands `holds_roles_known`, whose conclusion is of the document's facts alone: where the run
answers `holds`, every fact of `pd.role` of the document is known and reads its superuser attribute as `true` or as
`false`. It takes three of the six hypotheses (`FactsTrue`, `DocumentCondition`, `RunIs`). `holds_roles_read` is what
`DocumentCondition` and `RunIs` give without `FactsTrue`: every such fact is known, and reads its superuser attribute
as `true`, or as `false`, or reads as its major one of the five words outside the majors. The last is line 1 of the
deciding row, whose word stands after `holds` in the order of words; `FactsTrue` excludes it, since the fact's major
and the release fact's major are then both the word of the major in force (the declaration record's `major`).

Nothing is taken here beyond the statement's own six hypotheses. -/

namespace Assure.PgDeclaredSu1

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserRules

/-! ## The served rule set's run -/

/-- The run's progress before the row at a place of the rule file. -/
abbrev before (withheld : List String) (doc : List Fact) (i : Nat) : Progress :=
  (rules.take i).foldl step ⟨doc, withheld⟩

/-- The kinds the rule set's rows emit, in the rows' order. -/
def emits : List String := rules.map (fun r => r.row.emit)

/-! ### Closed facts of the rule file -/

/-- The kind each of the thirteen rows emits, written out in the rows' order. -/
theorem emits_eq : emits =
    ["pda.su1", "pda.premr_part", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7",
      "pda.b67p_m7_k2", "pda.fold_part", "pda.fold_part", "pda.fold_part", "pda.fold_part", "pda.obligation"] :=
  rfl

/-- The rule file holds thirteen rows. -/
theorem rules_length : rules.length = 13 := rfl

/-- The list of emitted kinds holds one kind for each of the thirteen rows. -/
theorem emits_length : emits.length = 13 := rfl

/-- The last row emits the obligation's kind. -/
theorem rule12_emit : rule12.row.emit = "pda.obligation" := rfl

/-- The last row is a row of the rule file. -/
theorem rule12_mem : rule12 ∈ rules :=
  List.mem_of_getElem? (i := 12) rfl

/-- A row at a place of the rule file emits the kind at that place of `emits`. -/
theorem emits_at {i : Nat} {r : EachRule} (h : rules[i]? = some r) : emits[i]? = some r.row.emit := by
  unfold emits
  simp [List.getElem?_map, h]

/-- Among the first thirteen places of `emits`, only place 12 holds the obligation's kind. -/
theorem obligation_place_lt : ∀ i : Nat, i < 13 → emits[i]? = some "pda.obligation" → i = 12 := by
  decide

/-- Only place 12 of `emits` holds the obligation's kind. -/
theorem obligation_place {i : Nat} (h : emits[i]? = some "pda.obligation") : i = 12 := by
  by_cases hlt : i < 13
  · exact obligation_place_lt i hlt h
  · have hnone : emits[i]? = none := by
      apply List.getElem?_eq_none
      rw [emits_length]
      omega
    rw [hnone] at h
    cases h

/-- A statement of every row at its place holds where it holds of each of the thirteen rows at its own place. -/
theorem rules_cases {P : Nat → EachRule → Prop} (h0 : P 0 rule0) (h1 : P 1 rule1) (h2 : P 2 rule2)
    (h3 : P 3 rule3) (h4 : P 4 rule4) (h5 : P 5 rule5) (h6 : P 6 rule6) (h7 : P 7 rule7) (h8 : P 8 rule8)
    (h9 : P 9 rule9) (h10 : P 10 rule10) (h11 : P 11 rule11) (h12 : P 12 rule12) :
    ∀ (i : Nat) (r : EachRule), rules[i]? = some r → P i r := by
  intro i r hi
  match i, hi with
  | 0, hi =>
    have h : some rule0 = some r := hi
    injection h with h
    subst h
    exact h0
  | 1, hi =>
    have h : some rule1 = some r := hi
    injection h with h
    subst h
    exact h1
  | 2, hi =>
    have h : some rule2 = some r := hi
    injection h with h
    subst h
    exact h2
  | 3, hi =>
    have h : some rule3 = some r := hi
    injection h with h
    subst h
    exact h3
  | 4, hi =>
    have h : some rule4 = some r := hi
    injection h with h
    subst h
    exact h4
  | 5, hi =>
    have h : some rule5 = some r := hi
    injection h with h
    subst h
    exact h5
  | 6, hi =>
    have h : some rule6 = some r := hi
    injection h with h
    subst h
    exact h6
  | 7, hi =>
    have h : some rule7 = some r := hi
    injection h with h
    subst h
    exact h7
  | 8, hi =>
    have h : some rule8 = some r := hi
    injection h with h
    subst h
    exact h8
  | 9, hi =>
    have h : some rule9 = some r := hi
    injection h with h
    subst h
    exact h9
  | 10, hi =>
    have h : some rule10 = some r := hi
    injection h with h
    subst h
    exact h10
  | 11, hi =>
    have h : some rule11 = some r := hi
    injection h with h
    subst h
    exact h11
  | 12, hi =>
    have h : some rule12 = some r := hi
    injection h with h
    subst h
    exact h12
  | n + 13, hi =>
    have hnone : rules[n + 13]? = none := by
      apply List.getElem?_eq_none
      rw [rules_length]
      omega
    rw [hnone] at hi
    cases hi

/-- Each of the four part folds emits the kind the last row reads. -/
theorem fold_part_read : rule8.row.emit ∈ rule12.reads ∧ rule9.row.emit ∈ rule12.reads ∧
    rule10.row.emit ∈ rule12.reads ∧ rule11.row.emit ∈ rule12.reads := by
  decide

/-- The deciding row emits the kind the first part fold reads, and the release row the kind the second reads. -/
theorem base_read_01 : rule0.row.emit ∈ rule8.reads ∧ rule1.row.emit ∈ rule9.reads := by
  decide

/-- Each of the five rows of the area's checks emits the kind the third part fold reads. -/
theorem base_read_26 : rule2.row.emit ∈ rule10.reads ∧ rule3.row.emit ∈ rule10.reads ∧
    rule4.row.emit ∈ rule10.reads ∧ rule5.row.emit ∈ rule10.reads ∧ rule6.row.emit ∈ rule10.reads := by
  decide

/-- The row of the role list read twice emits the kind the fourth part fold reads. -/
theorem base_read_7 : rule7.row.emit ∈ rule11.reads := by
  decide

/-! ### The run -/

/-- A run of rows over a progress keeps the progress's facts and adds only facts of kinds its rows emit. -/
theorem run_extra (rs : List EachRule) : ∀ p : Progress, ∃ extra : List Fact,
    (rs.foldl step p).facts = p.facts ++ extra ∧ ∀ x ∈ extra, ∃ r ∈ rs, x.kind = r.row.emit := by
  induction rs with
  | nil =>
    intro p
    refine ⟨[], ?_, ?_⟩
    · rw [List.foldl_nil, List.append_nil]
    · intro x hx
      cases hx
  | cons r rs ih =>
    intro p
    obtain ⟨extra, he, hk⟩ := ih (step p r)
    rw [List.foldl_cons]
    by_cases hc : r.covered p.withheld = true
    · have hs : (step p r).facts = p.facts := by simp [step, hc]
      refine ⟨extra, ?_, ?_⟩
      · rw [he, hs]
      · intro x hx
        obtain ⟨r', hr', hx'⟩ := hk x hx
        exact ⟨r', List.mem_cons_of_mem r hr', hx'⟩
    · have hs : (step p r).facts = p.facts ++ r.answers p.facts := by simp [step, hc]
      refine ⟨r.answers p.facts ++ extra, ?_, ?_⟩
      · rw [he, hs, List.append_assoc]
      · intro x hx
        rcases List.mem_append.mp hx with h | h
        · exact ⟨r, List.mem_cons_self, answers_kind h⟩
        · obtain ⟨r', hr', hx'⟩ := hk x h
          exact ⟨r', List.mem_cons_of_mem r hr', hx'⟩

/-- Where the run holds a fact of the obligation's kind and the document holds no fact of a kind a row emits, the
fact is an answer of the last row, and no row was covered. -/
theorem all_ran {withheld : List String} {doc : List Fact} {o : Fact}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ rules, f.kind ≠ r.row.emit) (ho : o ∈ compose rules withheld doc)
    (hk : o.kind = "pda.obligation") :
    o ∈ rule12.answers (before withheld doc 12).facts ∧
      ∀ (i : Nat) (r : EachRule), rules[i]? = some r → r.covered (before withheld doc i).withheld = false := by
  have hrun : o ∈ (rules.foldl step ⟨doc, withheld⟩).facts := ho
  rcases mem_run rules ⟨doc, withheld⟩ o hrun with hd | ⟨i, r, hi, hc, ha⟩
  · exact absurd (hk.trans rule12_emit.symm) (hdoc o hd rule12 rule12_mem)
  · have hkind : o.kind = r.row.emit := answers_kind ha
    have he : emits[i]? = some "pda.obligation" := by
      rw [emits_at hi, ← hkind, hk]
    have hi12 : i = 12 := obligation_place he
    subst hi12
    have hr : some rule12 = some r := hi
    injection hr with hr
    subst hr
    have c12 : rule12.covered (before withheld doc 12).withheld = false := hc
    have c8 : rule8.covered (before withheld doc 8).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 8 12 rule8 rule12 (by decide) rfl rfl fold_part_read.1 c12
    have c9 : rule9.covered (before withheld doc 9).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 9 12 rule9 rule12 (by decide) rfl rfl fold_part_read.2.1 c12
    have c10 : rule10.covered (before withheld doc 10).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 10 12 rule10 rule12 (by decide) rfl rfl fold_part_read.2.2.1 c12
    have c11 : rule11.covered (before withheld doc 11).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 11 12 rule11 rule12 (by decide) rfl rfl fold_part_read.2.2.2 c12
    have c0 : rule0.covered (before withheld doc 0).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 0 8 rule0 rule8 (by decide) rfl rfl base_read_01.1 c8
    have c1 : rule1.covered (before withheld doc 1).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 1 9 rule1 rule9 (by decide) rfl rfl base_read_01.2 c9
    have c2 : rule2.covered (before withheld doc 2).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 2 10 rule2 rule10 (by decide) rfl rfl base_read_26.1 c10
    have c3 : rule3.covered (before withheld doc 3).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 3 10 rule3 rule10 (by decide) rfl rfl base_read_26.2.1 c10
    have c4 : rule4.covered (before withheld doc 4).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 4 10 rule4 rule10 (by decide) rfl rfl base_read_26.2.2.1 c10
    have c5 : rule5.covered (before withheld doc 5).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 5 10 rule5 rule10 (by decide) rfl rfl base_read_26.2.2.2.1 c10
    have c6 : rule6.covered (before withheld doc 6).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 6 10 rule6 rule10 (by decide) rfl rfl base_read_26.2.2.2.2 c10
    have c7 : rule7.covered (before withheld doc 7).withheld = false :=
      covered_chain rules ⟨doc, withheld⟩ 7 11 rule7 rule11 (by decide) rfl rfl base_read_7 c11
    exact ⟨ha, rules_cases (P := fun i r => r.covered (before withheld doc i).withheld = false)
      c0 c1 c2 c3 c4 c5 c6 c7 c8 c9 c10 c11 c12⟩

/-- The facts before a row are the document's, then facts of kinds the rows emit. -/
theorem prefix_facts (withheld : List String) (doc : List Fact) (i : Nat) :
    ∃ extra : List Fact, (before withheld doc i).facts = doc ++ extra ∧ ∀ x ∈ extra, x.kind ∈ emits := by
  obtain ⟨extra, he, hk⟩ := run_extra (rules.take i) ⟨doc, withheld⟩
  refine ⟨extra, he, ?_⟩
  intro x hx
  obtain ⟨r, hr, hx'⟩ := hk x hx
  rw [hx']
  unfold emits
  exact List.mem_map.mpr ⟨r, List.mem_of_mem_take hr, rfl⟩

/-- A fact before a row whose kind a row emits, in a document that holds no fact of such a kind, is an answer of an
earlier row that emits its kind and was not covered. -/
theorem answer_source {withheld : List String} {doc : List Fact}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ rules, f.kind ≠ r.row.emit) (j : Nat) (x : Fact)
    (hx : x ∈ (before withheld doc j).facts) (hk : x.kind ∈ emits) :
    ∃ (i : Nat) (r : EachRule), i < j ∧ rules[i]? = some r ∧ r.row.emit = x.kind ∧
      r.covered (before withheld doc i).withheld = false ∧ x ∈ r.answers (before withheld doc i).facts := by
  rcases mem_prefix rules ⟨doc, withheld⟩ j x hx with hd | ⟨i, r, hij, hi, hc, ha⟩
  · exfalso
    unfold emits at hk
    obtain ⟨r', hr', he⟩ := List.mem_map.mp hk
    exact hdoc x hd r' hr' he.symm
  · exact ⟨i, r, hij, hi, (answers_kind ha).symm, hc, ha⟩

/-! ## What an answered obligation gives -/

/-- WHAT AN ANSWERED OBLIGATION GIVES, for the obligation's word `w`: the facts before each row are the document's
and then facts of kinds the rows emit; every answer of a row at a place below 8 is clear of the words before `w`;
an answer of such a row carries `w`; and the release row and the row on the role list each have an answer. -/
structure Ran (withheld : List String) (doc : List Fact) (w : String) : Prop where
  prefix_facts : ∀ i : Nat, ∃ extra : List Fact,
    (before withheld doc i).facts = doc ++ extra ∧ ∀ x ∈ extra, x.kind ∈ emits
  clear : ∀ (i : Nat) (r : EachRule), i < 8 → rules[i]? = some r →
    ∀ a ∈ r.answers (before withheld doc i).facts, Clear words.order w a
  base : ∃ (i : Nat) (r : EachRule) (a : Fact), i < 8 ∧ rules[i]? = some r ∧
    a ∈ r.answers (before withheld doc i).facts ∧ a.getV "word" = some w
  release : ∃ a : Fact, a ∈ rule1.answers (before withheld doc 1).facts
  roles : ∃ a : Fact, a ∈ rule7.answers (before withheld doc 7).facts

/-! ## Closed facts of the served rule set -/

/-- The words of the order are distinct. -/
theorem words_nodup : words.order.Nodup := by decide

/-- Among the rows before the obligation's, the rows that emit the fold parts' kind are those from place 8 on. -/
theorem emits_part : ∀ j, j < 12 → (emits[j]? = some "pda.fold_part" ↔ 8 ≤ j) := by
  rw [emits_eq]
  decide

/-- Before the release fold, only the row at place 1 emits the release fold's relation. -/
theorem emits_premr : ∀ i, i < 9 → emits[i]? = some "pda.premr_part" → i = 1 := by
  rw [emits_eq]
  decide

/-- Before the role list's fold, only the row at place 7 emits that fold's relation. -/
theorem emits_k2 : ∀ i, i < 11 → emits[i]? = some "pda.b67p_m7_k2" → i = 7 := by
  rw [emits_eq]
  decide

/-- The fold parts' kind is a kind a row emits. -/
theorem part_emitted : "pda.fold_part" ∈ emits := by
  rw [emits_eq]
  decide

/-- The obligation's row reads the fold parts' kind. -/
theorem rule12_relation : rule12.relation = "pda.fold_part" := rfl

/-- The obligation's table is the rows of the words' order from rank 1. -/
theorem rule12_rows : rule12.table.rows = Fold.rowsFrom 1 words.order := rfl

/-- No copied key or stamp field of the obligation's row is named `word` or `missing`. -/
theorem rule12_distinct : AnswerNamesDistinct rule12.keys rule12.stamp rule12.expects := by
  unfold AnswerNamesDistinct
  decide

/-- The obligation's stamp names no field `word`. -/
theorem rule12_noWord : "word" ∉ (stampValues rule12.stamp).map (·.1) := by decide

/-- The release fold reads the release row's kind. -/
theorem rule9_relation : rule9.relation = "pda.premr_part" := rfl

/-- The release fold expects an entry. -/
theorem rule9_expects : rule9.expects ≠ [] := by decide

/-- The role list's fold reads the kind of the row at place 7. -/
theorem rule11_relation : rule11.relation = "pda.b67p_m7_k2" := rfl

/-- The role list's fold expects an entry. -/
theorem rule11_expects : rule11.expects ≠ [] := by decide

/-- What the proof uses of a part fold's row: no key, the table of the words' order, answer names apart, no stamp
field named `word`, its emit kind, the literal its stamp carries on `for`, a cap of at least one, and a relation a
row emits that is no fold part. -/
structure PartFold (r : EachRule) : Prop where
  keys : r.keys = []
  rows : r.table.rows = Fold.rowsFrom 1 words.order
  distinct : AnswerNamesDistinct r.keys r.stamp r.expects
  noWord : "word" ∉ (stampValues r.stamp).map (·.1)
  emit : r.row.emit = "pda.fold_part"
  stampFor : (stampValues r.stamp).lookup "for" = some (.str "SU-1")
  cap : 1 ≤ r.cap
  relEmitted : r.relation ∈ emits
  relNotPart : r.relation ≠ "pda.fold_part"

/-- The row at place 8 is a part fold. -/
theorem part8 : PartFold rule8 :=
  ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide, by rw [emits_eq]; decide,
    by decide⟩

/-- The row at place 9 is a part fold. -/
theorem part9 : PartFold rule9 :=
  ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide, by rw [emits_eq]; decide,
    by decide⟩

/-- The row at place 10 is a part fold. -/
theorem part10 : PartFold rule10 :=
  ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide, by rw [emits_eq]; decide,
    by decide⟩

/-- The row at place 11 is a part fold. -/
theorem part11 : PartFold rule11 :=
  ⟨rfl, rfl, by unfold AnswerNamesDistinct; decide, by decide, rfl, by decide, by decide, by rw [emits_eq]; decide,
    by decide⟩

/-- A row from place 8 on and before the obligation's is a part fold. -/
theorem part_fold {i : Nat} {r : EachRule} (hr : rules[i]? = some r) (h8 : 8 ≤ i) (h12 : i < 12) : PartFold r := by
  have h : i = 8 ∨ i = 9 ∨ i = 10 ∨ i = 11 := by omega
  rcases h with rfl | rfl | rfl | rfl
  · have h' : some rule8 = some r := hr
    cases h'
    exact part8
  · have h' : some rule9 = some r := hr
    cases h'
    exact part9
  · have h' : some rule10 = some r := hr
    cases h'
    exact part10
  · have h' : some rule11 = some r := hr
    cases h'
    exact part11

/-- Each of the first eight rows emits the relation of a part fold that stands after it. -/
theorem base_part {i : Nat} {r : EachRule} (hr : rules[i]? = some r) (hi : i < 8) :
    ∃ (k : Nat) (rk : EachRule), i < k ∧ k < 12 ∧ rules[k]? = some rk ∧ PartFold rk ∧
      r.row.emit = rk.relation := by
  have h : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 ∨ i = 5 ∨ i = 6 ∨ i = 7 := by omega
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · have h' : some rule0 = some r := hr
    cases h'
    exact ⟨8, rule8, by omega, by omega, rfl, part8, rfl⟩
  · have h' : some rule1 = some r := hr
    cases h'
    exact ⟨9, rule9, by omega, by omega, rfl, part9, rfl⟩
  · have h' : some rule2 = some r := hr
    cases h'
    exact ⟨10, rule10, by omega, by omega, rfl, part10, rfl⟩
  · have h' : some rule3 = some r := hr
    cases h'
    exact ⟨10, rule10, by omega, by omega, rfl, part10, rfl⟩
  · have h' : some rule4 = some r := hr
    cases h'
    exact ⟨10, rule10, by omega, by omega, rfl, part10, rfl⟩
  · have h' : some rule5 = some r := hr
    cases h'
    exact ⟨10, rule10, by omega, by omega, rfl, part10, rfl⟩
  · have h' : some rule6 = some r := hr
    cases h'
    exact ⟨10, rule10, by omega, by omega, rfl, part10, rfl⟩
  · have h' : some rule7 = some r := hr
    cases h'
    exact ⟨11, rule11, by omega, by omega, rfl, part11, rfl⟩

/-! ## The obligation's group -/

/-- The one stamp field the obligation's row keys on is `for`. -/
theorem rule12_stampKeys : stampKeys rule12.keys rule12.expects = ["for"] := by decide

/-- The obligation's row keys on no field that is no stamp field. -/
theorem rule12_valueKeys : valueKeys rule12.keys rule12.expects = [] := by decide

/-- The entries the obligation's row expects take the one value `SU-1` on `for`. -/
theorem rule12_tuples : firstOccurrences (rule12.expects.map (·.tuple ["for"])) = [["SU-1"]] := by decide

/-- The obligation's row has one group over any facts: those of them that read `SU-1` on `for`. -/
theorem obligation_group (fs : List Fact) (o : RelOrder) :
    groupsOf ⟨fs, o⟩ rule12.keys rule12.expects =
      [⟨[⟨⟨"for"⟩, "SU-1", .present⟩], [("for", "SU-1")], none,
        fs.filter (fun m => ["for"].map m.getV == ["SU-1"].map some)⟩] := by
  rw [(groupsOf_stamp ⟨fs, o⟩ rule12.keys rule12.expects ["for"] rule12_stampKeys (List.cons_ne_nil "for" [])).1]
  unfold outerGroups
  rw [rule12_valueKeys]
  simp only [List.flatMap_cons, List.flatMap_nil, List.append_nil, innerGroups, rule12_tuples, List.map_cons,
    List.map_nil]
  rfl

/-- Where the obligation's row answers `w` and a word stands before `w` in the order: every fold part among the
facts that reads `SU-1` on `for` is clear of the words before `w`, and one of the fold parts carries `w`. -/
theorem obligation_read {facts : List Fact} {o : Fact} {w : String} (ho : o ∈ rule12.answers facts)
    (hw : o.getV "word" = some w) (hne : words.order.takeWhile (fun y => y != w) ≠ []) :
    (∀ x ∈ facts, x.kind = "pda.fold_part" → x.getV "for" = some "SU-1" → Clear words.order w x) ∧
    ∃ m ∈ facts, m.kind = "pda.fold_part" ∧ m.getV "word" = some w := by
  rcases mem_answers ho with ⟨g, hg, rfl⟩ | rfl
  · obtain ⟨-, -, -, i, line, m, -, hr, hfr, hm, -, hy, -⟩ := answer_read rule12_distinct hw
    rw [rule12_rows] at hfr
    obtain ⟨-, hbefore, hall⟩ := word_table_read words_nodup hfr hr
    have hgm : g.members = (facts.filter (fun f => f.kind == rule12.relation)).filter
        (fun m => ["for"].map m.getV == ["SU-1"].map some) := by
      rw [obligation_group] at hg
      rw [List.mem_singleton.mp hg]
    refine ⟨?_, m, ?_, ?_, word_line_meets hfr hr hy⟩
    · intro x hx hxk hxf
      have hxm : x ∈ g.members := by
        rw [hgm]
        refine List.mem_filter.mpr
          ⟨List.mem_filter.mpr ⟨hx, beq_iff_eq.mpr (hxk.trans rule12_relation.symm)⟩, ?_⟩
        simp only [List.map_cons, List.map_nil, hxf, beq_self_eq_true]
      exact ⟨hall hne x hxm, fun v hv => hbefore v hv x hxm⟩
    · rw [hgm] at hm
      exact (List.mem_filter.mp (List.mem_filter.mp hm).1).1
    · rw [hgm] at hm
      exact (beq_iff_eq.mp (List.mem_filter.mp (List.mem_filter.mp hm).1).2).trans rule12_relation
  · rw [Fold.overCap_word_null rule12.row rule12.keys rule12.stamp rule12.expects rule12_noWord] at hw
    cases hw

/-! ## The part folds -/

/-- The read of `for` is the rendering of the value a fact carries under that name. -/
theorem getV_for (f : Fact) : f.getV "for" = (f.value? "for").bind Value.render := by
  simp [Fact.getV, fixedNames]

/-- An answer of a row with no key reads `SU-1` on `for` where the row's stamp carries it there. -/
theorem answer_for {row : Row} {table : PrecedenceTable} {stamp : FieldMap} {expects : List Expected}
    {g : EachGroup} (hs : (stampValues stamp).lookup "for" = some (.str "SU-1")) :
    (answerOf row [] table stamp expects g).getV "for" = some "SU-1" := by
  have hv : (answerOf row [] table stamp expects g).value? "for" = some (.str "SU-1") := by
    unfold answerOf Fact.value?
    simp only [copiedKeys, valueKeys, List.filter_nil, List.map_nil, List.nil_append, List.lookup_append, hs,
      Option.some_or]
  rw [getV_for, hv]
  rfl

/-- The over-cap fact of a row with no key reads `SU-1` on `for` where the row's stamp carries it there. -/
theorem overCap_for {row : Row} {stamp : FieldMap} {expects : List Expected}
    (hs : (stampValues stamp).lookup "for" = some (.str "SU-1")) :
    (overCapFact row [] stamp expects).getV "for" = some "SU-1" := by
  have hv : (overCapFact row [] stamp expects).value? "for" = some (.str "SU-1") := by
    unfold overCapFact Fact.value?
    simp only [copiedKeys, valueKeys, List.filter_nil, List.map_nil, List.nil_append, List.lookup_append, hs,
      Option.some_or]
  rw [getV_for, hv]
  rfl

/-- Every answer of a part fold reads `SU-1` on `for`. -/
theorem part_answer_for {r : EachRule} (hp : PartFold r) {facts : List Fact} {a : Fact} (ha : a ∈ r.answers facts) :
    a.getV "for" = some "SU-1" := by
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

/-- Where the fold parts before the obligation's row that read `SU-1` on `for` are clear of the words before `w`,
a word stands before `w`, and no row was covered: the answers of a part fold are clear, and so is every fact of its
relation before it. -/
theorem part_clear {withheld : List String} {doc : List Fact} {w : String}
    (hcov : ∀ (i : Nat) (r : EachRule), rules[i]? = some r → r.covered (before withheld doc i).withheld = false)
    (hcl : ∀ x ∈ (before withheld doc 12).facts, x.kind = "pda.fold_part" → x.getV "for" = some "SU-1" →
      Clear words.order w x)
    (hne : words.order.takeWhile (fun y => y != w) ≠ [])
    {k : Nat} {r : EachRule} (hr : rules[k]? = some r) (hk : k < 12) (hp : PartFold r) :
    (∀ a ∈ r.answers (before withheld doc k).facts, Clear words.order w a) ∧
    ∀ x ∈ (before withheld doc k).facts, x.kind = r.relation → Clear words.order w x := by
  have hans : ∀ a ∈ r.answers (before withheld doc k).facts, Clear words.order w a := by
    intro a ha
    exact hcl a (run_prefix_answers rules ⟨doc, withheld⟩ k 12 r hk hr (hcov k r hr) a ha)
      ((answers_kind ha).trans hp.emit) (part_answer_for hp ha)
  refine ⟨hans, ?_⟩
  obtain ⟨p, hpa⟩ := part_answer hp (before withheld doc k).facts
  exact fold_clear hp.keys hp.rows words_nodup hp.distinct hp.noWord hpa hne (hans p hpa)

/-- Where the answers of a part fold carry a word, the fold expects an entry, and the document holds no fact of a
kind a row emits: some row before the fold that emits the fold's relation has an answer. -/
theorem part_source {withheld : List String} {doc : List Fact}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ rules, f.kind ≠ r.row.emit) {k : Nat} {r : EachRule} (hp : PartFold r)
    (hall : ∀ a ∈ r.answers (before withheld doc k).facts, ∃ y : String, a.getV "word" = some y)
    (hex : r.expects ≠ []) :
    ∃ (i : Nat) (ri : EachRule) (x : Fact), i < k ∧ rules[i]? = some ri ∧ emits[i]? = some r.relation ∧
      x ∈ ri.answers (before withheld doc i).facts := by
  obtain ⟨p, hpa⟩ := part_answer hp (before withheld doc k).facts
  obtain ⟨y, hy⟩ := hall p hpa
  obtain ⟨e, he⟩ := List.exists_mem_of_ne_nil r.expects hex
  obtain ⟨-, -, -, -, hmatch⟩ := fold_read hp.keys hp.rows words_nodup hp.distinct hp.noWord hpa hy
  obtain ⟨x, hx, hxk, -⟩ := hmatch e he
  obtain ⟨i, ri, hik, hri, hem, -, hxa⟩ :=
    answer_source hdoc k x hx (by rw [hxk]; exact hp.relEmitted)
  exact ⟨i, ri, x, hik, hri, (emits_at hri).trans (congrArg some (hem.trans hxk)), hxa⟩

/-! ## The theorem -/

/-- Where the run holds a fact of the obligation's kind that carries the word `w`, a word stands before `w` in the
order, and the document holds no fact of a kind a row emits: the run gives what `Ran` says of `w`. -/
theorem ran {withheld : List String} {doc : List Fact} {o : Fact} {w : String}
    (hdoc : ∀ f ∈ doc, ∀ r ∈ rules, f.kind ≠ r.row.emit) (ho : o ∈ compose rules withheld doc)
    (hk : o.kind = "pda.obligation") (hw : o.getV "word" = some w)
    (hne : words.order.takeWhile (fun y => y != w) ≠ []) : Ran withheld doc w := by
  obtain ⟨ho12, hcov⟩ := all_ran hdoc ho hk
  obtain ⟨hcl, m, hm, hmk, hmw⟩ := obligation_read ho12 hw hne
  refine ⟨prefix_facts withheld doc, ?_, ?_, ?_, ?_⟩
  · intro i r hi hr a ha
    obtain ⟨k, rk, hik, hk12, hrk, hp, hem⟩ := base_part hr hi
    exact (part_clear hcov hcl hne hrk hk12 hp).2 a
      (run_prefix_answers rules ⟨doc, withheld⟩ i k r hik hr (hcov i r hr) a ha) ((answers_kind ha).trans hem)
  · obtain ⟨i, r, hi12, hr, hem, -, hma⟩ := answer_source hdoc 12 m hm (by rw [hmk]; exact part_emitted)
    have hi8 : 8 ≤ i := (emits_part i hi12).mp ((emits_at hr).trans (congrArg some (hem.trans hmk)))
    have hp := part_fold hr hi8 hi12
    obtain ⟨-, -, -, ⟨x, hx, hxk, -, hxw⟩, -⟩ :=
      fold_read hp.keys hp.rows words_nodup hp.distinct hp.noWord hma hmw
    obtain ⟨j, rj, hji, hrj, hemj, -, hxa⟩ :=
      answer_source hdoc i x hx (by rw [hxk]; exact hp.relEmitted)
    have hj8 : j < 8 := by
      apply Nat.lt_of_not_le
      intro h8
      have h1 := (emits_part j (by omega)).mpr h8
      rw [emits_at hrj, hemj, hxk] at h1
      exact hp.relNotPart (Option.some.inj h1)
    exact ⟨j, rj, x, hj8, hrj, hxa, hxw⟩
  · obtain ⟨i, ri, x, hi9, hri, hem, hxa⟩ := part_source hdoc part9
      (fun a ha => ((part_clear hcov hcl hne (k := 9) rfl (by omega) part9).1 a ha).1) rule9_expects
    have hi1 : i = 1 := emits_premr i hi9 (hem.trans (congrArg some rule9_relation))
    subst hi1
    have h' : some rule1 = some ri := hri
    cases h'
    exact ⟨x, hxa⟩
  · obtain ⟨i, ri, x, hi11, hri, hem, hxa⟩ := part_source hdoc part11
      (fun a ha => ((part_clear hcov hcl hne (k := 11) rfl (by omega) part11).1 a ha).1) rule11_expects
    have hi7 : i = 7 := emits_k2 i hi11 (hem.trans (congrArg some rule11_relation))
    subst hi7
    have h' : some rule7 = some ri := hri
    cases h'
    exact ⟨x, hxa⟩

/-! ## What the rows' lines give -/

/-! ### Closed facts of the served rule set -/

/-- The deciding row keys on the one field `name`. -/
theorem rule0_keys : rule0.keys = [⟨⟨"name"⟩, .string⟩] := rfl

/-- The deciding row has no expected entry. -/
theorem rule0_expects : rule0.expects = [] := rfl

/-- No copied key or stamp field of the deciding row is named `word` or `missing`. -/
theorem rule0_distinct : AnswerNamesDistinct rule0.keys rule0.stamp rule0.expects := by
  unfold AnswerNamesDistinct
  decide

/-- The deciding row's stamp names no field `word`. -/
theorem rule0_stamp : "word" ∉ (stampValues rule0.stamp).map (·.1) := by decide

/-- Each line of the deciding row carries a word the order lists before `holds`, or it is the first, the fourth or
the seventh line, with that line's tests. -/
theorem holds_lines : ∀ line ∈ rule0.table.rows,
    (∃ v ∈ words.order.takeWhile (fun y => y != "holds"), line.reason_ref = some v) ∨
    line.«when» =
      [⟨.member, ⟨"su1_major"⟩, "", ["outside", "not_a_major", "not_integer", "absent", "unread"], none⟩] ∨
    line.«when» = [⟨.literal, ⟨"superuser"⟩, "false", [], none⟩,
      ⟨.literal, ⟨"is_admin"⟩, "unlisted", [], none⟩,
      ⟨.literal, ⟨"admins_declared"⟩, "declared", [], none⟩] ∨
    line.«when» = [⟨.literal, ⟨"superuser"⟩, "true", [], none⟩,
      ⟨.literal, ⟨"is_admin"⟩, "listed", [], none⟩, ⟨.literal, ⟨"is_app"⟩, "unlisted", [], none⟩,
      ⟨.literal, ⟨"apps_declared"⟩, "declared", [], none⟩] := by
  decide

/-- A line of the deciding row that carries `fails` is the third, the fifth or the sixth line, with that line's
tests. -/
theorem fails_lines : ∀ line ∈ rule0.table.rows, line.reason_ref = some "fails" →
    line.«when» = [⟨.literal, ⟨"superuser"⟩, "false", [], none⟩,
      ⟨.literal, ⟨"is_admin"⟩, "listed", [], none⟩] ∨
    line.«when» = [⟨.literal, ⟨"superuser"⟩, "true", [], none⟩,
      ⟨.literal, ⟨"is_admin"⟩, "unlisted", [], none⟩,
      ⟨.literal, ⟨"admins_declared"⟩, "declared", [], none⟩] ∨
    line.«when» = [⟨.literal, ⟨"superuser"⟩, "true", [], none⟩,
      ⟨.literal, ⟨"is_app"⟩, "listed", [], none⟩] := by
  decide

/-- What holds of each of the first eight rows at its own place holds of a row at a place before the eighth. -/
theorem base_cases {P : Nat → EachRule → Prop} (h0 : P 0 rule0) (h1 : P 1 rule1) (h2 : P 2 rule2)
    (h3 : P 3 rule3) (h4 : P 4 rule4) (h5 : P 5 rule5) (h6 : P 6 rule6) (h7 : P 7 rule7) {i : Nat}
    {r : EachRule} (h8 : i < 8) (hr : rules[i]? = some r) : P i r := by
  match i, h8, hr with
  | 0, _, hr =>
    have h : rule0 = r := Option.some.inj hr
    subst h
    exact h0
  | 1, _, hr =>
    have h : rule1 = r := Option.some.inj hr
    subst h
    exact h1
  | 2, _, hr =>
    have h : rule2 = r := Option.some.inj hr
    subst h
    exact h2
  | 3, _, hr =>
    have h : rule3 = r := Option.some.inj hr
    subst h
    exact h3
  | 4, _, hr =>
    have h : rule4 = r := Option.some.inj hr
    subst h
    exact h4
  | 5, _, hr =>
    have h : rule5 = r := Option.some.inj hr
    subst h
    exact h5
  | 6, _, hr =>
    have h : rule6 = r := Option.some.inj hr
    subst h
    exact h6
  | 7, _, hr =>
    have h : rule7 = r := Option.some.inj hr
    subst h
    exact h7
  | n + 8, h, _ => exact absurd h (by omega)

/-- Each row at a place below 8 keys on one field, has no expected entry, names no copied key or stamp field `word`
or `missing`, and its stamp names no field `word`. -/
theorem base_shape {i : Nat} {r : EachRule} (h8 : i < 8) (hr : rules[i]? = some r) :
    (∃ ik : IdentityKey, r.keys = [ik]) ∧ r.expects = [] ∧ AnswerNamesDistinct r.keys r.stamp r.expects ∧
      "word" ∉ (stampValues r.stamp).map (·.1) := by
  refine base_cases (P := fun _ r => (∃ ik : IdentityKey, r.keys = [ik]) ∧ r.expects = [] ∧
    AnswerNamesDistinct r.keys r.stamp r.expects ∧ "word" ∉ (stampValues r.stamp).map (·.1))
    ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ h8 hr
  all_goals exact ⟨⟨_, rfl⟩, rfl, by unfold AnswerNamesDistinct; decide, by decide⟩

/-- A row at a place below 8 is the first row, or no line of its table carries `holds` or `fails`. -/
theorem base_lines {i : Nat} {r : EachRule} (h8 : i < 8) (hr : rules[i]? = some r) :
    i = 0 ∨ ∀ l ∈ r.table.rows, l.reason_ref ≠ some "holds" ∧ l.reason_ref ≠ some "fails" := by
  refine base_cases (P := fun i r => i = 0 ∨ ∀ l ∈ r.table.rows, l.reason_ref ≠ some "holds" ∧
    l.reason_ref ≠ some "fails") (Or.inl rfl) ?_ ?_ ?_ ?_ ?_ ?_ ?_ h8 hr
  all_goals exact Or.inr (by decide)

/-! ### The deciding row's reading -/

/-- A fact that meets a list of tests reads, under the name of each literal test of the list, that test's value. -/
theorem meets_literal {tests : List Predicate} {m : Fact} (hy : allHold tests m = .yes) {n v : String}
    (hp : (⟨.literal, ⟨n⟩, v, [], none⟩ : Predicate) ∈ tests) : m.getV n = some v :=
  literal_yes (allHold_yes hy _ hp)

/-- Under an obligation answered `holds` or `fails`, an answer of the deciding row over the document carries that
word. -/
theorem deciding_answer {withheld : List String} {doc : List Fact} {w : String} (hran : Ran withheld doc w)
    (hw : w = "holds" ∨ w = "fails") : ∃ a : Fact, a ∈ rule0.answers doc ∧ a.getV "word" = some w := by
  obtain ⟨i, r, a, h8, hr, ha, hwa⟩ := hran.base
  obtain ⟨⟨ik, hkeys⟩, hex, hd, hsw⟩ := base_shape h8 hr
  obtain ⟨g, hg⟩ := base_answer_read hkeys hex hd hsw ha hwa
  obtain ⟨j, line, _, hj, hlr, -⟩ := hg.line
  rcases base_lines h8 hr with hi | hno
  · subst hi
    have hr0 : rule0 = r := Option.some.inj hr
    subst hr0
    exact ⟨a, ha, hwa⟩
  · exfalso
    have hl := hno line (row_of_index hj)
    rcases hw with hw | hw
    · subst hw
      exact hl.1 hlr
    · subst hw
      exact hl.2 hlr

/-- Under an obligation answered `holds` or `fails`, a group of the deciding row over the document reads that word:
its members are facts of `pd.role` of one name, and a known one meets a line that carries the word. -/
theorem deciding_group {withheld : List String} {doc : List Fact} {w : String} (hran : Ran withheld doc w)
    (hw : w = "holds" ∨ w = "fails") : ∃ g : EachGroup, GroupRead rule0 doc ⟨⟨"name"⟩, .string⟩ g w := by
  obtain ⟨a, ha, hwa⟩ := deciding_answer hran hw
  exact base_answer_read rule0_keys rule0_expects rule0_distinct rule0_stamp ha hwa

/-- Under an obligation answered `holds`: every fact of `pd.role` of the document shares its name with a known one,
and the known one meets line 4 or line 7 of the deciding row or reads as its major one of the five words outside the
majors. -/
theorem role_read {withheld : List String} {doc : List Fact} (hran : Ran withheld doc "holds") {x : Fact}
    (hx : x ∈ doc) (hk : x.kind = "pd.role") :
    ∃ (s : String) (m : Fact), x.getV "name" = some s ∧ m ∈ doc ∧ m.kind = "pd.role" ∧ m.status = .known ∧
      m.getV "name" = some s ∧
      ((m.getV "superuser" = some "false" ∧ m.getV "is_admin" = some "unlisted" ∧
          m.getV "admins_declared" = some "declared") ∨
       (m.getV "superuser" = some "true" ∧ m.getV "is_admin" = some "listed" ∧
          m.getV "is_app" = some "unlisted" ∧ m.getV "apps_declared" = some "declared") ∨
       (∃ v : String, m.getV "su1_major" = some v ∧
          v ∈ ["outside", "not_a_major", "not_integer", "absent", "unread"])) := by
  have hclear : ∀ a ∈ rule0.answers doc, Clear words.order "holds" a := hran.clear 0 rule0 (by decide) rfl
  obtain ⟨g, a, w, hxg, ha, hwa, hg⟩ := base_read rule0_keys rule0_expects rule0_distinct rule0_stamp
    (fun a ha => (hclear a ha).1) hx hk
  obtain ⟨s, hs⟩ := hg.key
  obtain ⟨j, line, m, hj, hlr, hm, hmk, hy, -⟩ := hg.line
  refine ⟨s, m, hs x hxg, (hg.members m hm).1, (hg.members m hm).2, hmk, hs m hm, ?_⟩
  rcases holds_lines line (row_of_index hj) with ⟨v, hv, hlv⟩ | h0 | h3 | h6
  · exfalso
    have hwv : w = v := Option.some.inj (hlr.symm.trans hlv)
    rw [hwv] at hwa
    exact (hclear a ha).2 v hv hwa
  · rw [h0] at hy
    exact Or.inr (Or.inr (member_yes (allHold_yes hy _ (.head _))))
  · rw [h3] at hy
    exact Or.inl ⟨meets_literal hy (by decide), meets_literal hy (by decide), meets_literal hy (by decide)⟩
  · rw [h6] at hy
    exact Or.inr (Or.inl ⟨meets_literal hy (by decide), meets_literal hy (by decide),
      meets_literal hy (by decide), meets_literal hy (by decide)⟩)

/-- Under an obligation answered `holds`, the document holds a fact of `pd.role`. -/
theorem role_exists {withheld : List String} {doc : List Fact} (hran : Ran withheld doc "holds") :
    ∃ x ∈ doc, x.kind = "pd.role" := by
  obtain ⟨g, hg⟩ := deciding_group hran (Or.inl rfl)
  obtain ⟨_, _, m, -, -, hm, -⟩ := hg.line
  exact ⟨m, (hg.members m hm).1, (hg.members m hm).2⟩

/-- Under an obligation answered `fails`: a known fact of `pd.role` meets line 3, 5 or 6 of the deciding row. -/
theorem fails_read {withheld : List String} {doc : List Fact} (hran : Ran withheld doc "fails") :
    ∃ (s : String) (m : Fact), m ∈ doc ∧ m.kind = "pd.role" ∧ m.status = .known ∧ m.getV "name" = some s ∧
      ((m.getV "superuser" = some "false" ∧ m.getV "is_admin" = some "listed") ∨
       (m.getV "superuser" = some "true" ∧ m.getV "is_admin" = some "unlisted" ∧
          m.getV "admins_declared" = some "declared") ∨
       (m.getV "superuser" = some "true" ∧ m.getV "is_app" = some "listed")) := by
  obtain ⟨g, hg⟩ := deciding_group hran (Or.inr rfl)
  obtain ⟨s, hs⟩ := hg.key
  obtain ⟨j, line, m, hj, hlr, hm, hmk, hy, -⟩ := hg.line
  refine ⟨s, m, (hg.members m hm).1, (hg.members m hm).2, hmk, hs m hm, ?_⟩
  rcases fails_lines line (row_of_index hj) hlr with h2 | h4 | h5
  · rw [h2] at hy
    exact Or.inl ⟨meets_literal hy (by decide), meets_literal hy (by decide)⟩
  · rw [h4] at hy
    exact Or.inr (Or.inl ⟨meets_literal hy (by decide), meets_literal hy (by decide),
      meets_literal hy (by decide)⟩)
  · rw [h5] at hy
    exact Or.inr (Or.inr ⟨meets_literal hy (by decide), meets_literal hy (by decide)⟩)

/-! ## What the other rows' lines give -/

/-! ### Closed facts of the kinds the rows emit -/

/-- No row emits the kind `pd.server_release`. -/
theorem release_kind_not_emitted : "pd.server_release" ∉ emits := by
  decide

/-- No row emits the kind `pd.b67p_m7_decl`. -/
theorem roles_kind_not_emitted : "pd.b67p_m7_decl" ∉ emits := by
  decide

/-- No row emits the kind `pd.b67p_m7_dname`. -/
theorem dname_kind_not_emitted : "pd.b67p_m7_dname" ∉ emits := by
  decide

/-! ### Generic steps -/

/-- A fact clear of the words before `holds` carries a word that is none of them. -/
theorem lines_clear_word {a : Fact} (h : Clear words.order "holds" a) :
    ∃ w : String, a.getV "word" = some w ∧ w ∉ words.order.takeWhile (fun y => y != "holds") := by
  obtain ⟨⟨w, hw⟩, hnot⟩ := h
  exact ⟨w, hw, fun hmem => hnot w hmem hw⟩

/-- A line at a place of a table whose word is none of a list of words: the place is not one where the table gives a
word of the list. -/
theorem lines_not_listed {rows : List PrecedenceRow} {ws : List String} {i : Nat} {line : PrecedenceRow}
    {w : String} (hi : rows[i]? = some line) (hr : line.reason_ref = some w) (hnot : w ∉ ws) :
    (rows[i]?).bind (fun l => l.reason_ref) ∉ ws.map some := by
  intro hmem
  rw [hi] at hmem
  obtain ⟨v, hv, hsome⟩ := List.mem_map.mp hmem
  have hvw : some v = some w := hsome.trans hr
  injection hvw with hvw
  subst hvw
  exact hnot hv

/-- A fact before a row whose kind no row emits is a fact of the document. -/
theorem lines_in_doc {withheld : List String} {doc : List Fact} {w : String} (hran : Ran withheld doc w) (i : Nat)
    {x : Fact} (hx : x ∈ (before withheld doc i).facts) (hk : x.kind ∉ emits) : x ∈ doc := by
  obtain ⟨extra, hfacts, hextra⟩ := hran.prefix_facts i
  rw [hfacts] at hx
  rcases List.mem_append.mp hx with h | h
  · exact h
  · exact absurd (hextra x h) hk

/-- A line of one literal test that reads no on a fact: the fact reads the test's field as another text. -/
theorem lines_single_no {n v : String} {m : Fact}
    (h : allHold [(⟨.literal, ⟨n⟩, v, [], none⟩ : Predicate)] m = .no) :
    ∃ x, m.getV n = some x ∧ x ≠ v := by
  obtain ⟨p, hp, hno⟩ := allHold_no h
  rw [List.mem_singleton] at hp
  subst hp
  exact literal_no hno

/-- Two members of a list of at most one fact are one fact. -/
theorem lines_same_member {l : List Fact} {a b : Fact} (hl : l.length ≤ 1) (ha : a ∈ l) (hb : b ∈ l) : a = b := by
  cases l with
  | nil => cases ha
  | cons x t =>
    cases t with
    | nil =>
      rw [List.mem_singleton] at ha hb
      rw [ha, hb]
    | cons y t' =>
      simp only [List.length_cons] at hl
      omega

/-- Two facts of one kind of a document that read one same text under a name are one fact, where no two facts of
the kind in the document read one same text under that name. -/
theorem lines_same_named {doc : List Fact} {k n s : String} {a b : Fact}
    (hpw : (doc.filter (fun f => f.kind == k)).Pairwise
      (fun f g => ¬ ∀ o ∈ [n], ∃ t : String, f.getV o = some t ∧ g.getV o = some t))
    (ha : a ∈ doc) (hak : a.kind = k) (has : a.getV n = some s)
    (hb : b ∈ doc) (hbk : b.kind = k) (hbs : b.getV n = some s) : a = b := by
  have hlen : ((doc.filter (fun f => f.kind == k)).filter (fun f => f.getV n == some s)).length ≤ 1 := by
    apply length_le_one_of_pairwise (hpw.sublist List.filter_sublist)
    intro x hx y hy hR
    apply hR
    intro o ho
    rw [List.mem_singleton] at ho
    subst ho
    exact ⟨s, beq_iff_eq.mp (List.mem_filter.mp hx).2, beq_iff_eq.mp (List.mem_filter.mp hy).2⟩
  exact lines_same_member hlen
    (List.mem_filter.mpr ⟨List.mem_filter.mpr ⟨ha, beq_iff_eq.mpr hak⟩, beq_iff_eq.mpr has⟩)
    (List.mem_filter.mpr ⟨List.mem_filter.mpr ⟨hb, beq_iff_eq.mpr hbk⟩, beq_iff_eq.mpr hbs⟩)

/-! ### The release row -/

/-- The release row is the row at place 1 of the rule set. -/
theorem release_at : rules[1]? = some rule1 :=
  rfl

/-- The release row is keyed on `doc` alone. -/
theorem release_keys : rule1.keys = [⟨⟨"doc"⟩, .string⟩] :=
  rfl

/-- The release row has no expected entry. -/
theorem release_expects : rule1.expects = [] :=
  rfl

/-- The release row is over the kind `pd.server_release`. -/
theorem release_relation : rule1.relation = "pd.server_release" :=
  rfl

/-- The release row's answer names are distinct from `word` and `missing`. -/
theorem release_names : AnswerNamesDistinct rule1.keys rule1.stamp rule1.expects :=
  ⟨by decide, by decide⟩

/-- The release row's stamp names no `word`. -/
theorem release_stamp : "word" ∉ (stampValues rule1.stamp).map (·.1) := by
  decide

/-- The release row's table has forty-two lines. -/
theorem release_length : rule1.table.rows.length = 42 :=
  rfl

/-- Every line of the release row before its last gives a word before `holds`. -/
theorem release_lines_before : ∀ i, i < 41 →
    (rule1.table.rows[i]?).bind (fun l => l.reason_ref) ∈
      (words.order.takeWhile (fun y => y != "holds")).map some := by
  decide

/-- The release row's line at place 0 tests `major` against `unread` alone. -/
theorem release_line0 : rule1.table.rows[0]? =
    some ⟨1, [⟨.literal, ⟨"major"⟩, "unread", [], none⟩], .selection, some "representation"⟩ :=
  rfl

/-- The release row's line at place 1 tests `major` against `absent` alone. -/
theorem release_line1 : rule1.table.rows[1]? =
    some ⟨2, [⟨.literal, ⟨"major"⟩, "absent", [], none⟩], .selection, some "representation"⟩ :=
  rfl

/-- The release row's line at place 2 tests `major` against `not_integer` alone. -/
theorem release_line2 : rule1.table.rows[2]? =
    some ⟨3, [⟨.literal, ⟨"major"⟩, "not_integer", [], none⟩], .selection, some "representation"⟩ :=
  rfl

/-- The release row's line at place 3 tests `major` against `not_a_major` alone. -/
theorem release_line3 : rule1.table.rows[3]? =
    some ⟨4, [⟨.literal, ⟨"major"⟩, "not_a_major", [], none⟩], .selection, some "representation"⟩ :=
  rfl

/-- The release row's line at place 4 tests `major` against `outside` alone. -/
theorem release_line4 : rule1.table.rows[4]? =
    some ⟨5, [⟨.literal, ⟨"major"⟩, "outside", [], none⟩], .selection, some "our_limit"⟩ :=
  rfl

/-- A line of the release row that gives a word that is none of those before `holds` is the row's last line. -/
theorem release_last {i : Nat} {line : PrecedenceRow} {w : String} (hi : rule1.table.rows[i]? = some line)
    (hr : line.reason_ref = some w) (hnot : w ∉ words.order.takeWhile (fun y => y != "holds")) : i = 41 := by
  obtain ⟨hlt, -⟩ := List.getElem?_eq_some_iff.mp hi
  rw [release_length] at hlt
  by_cases h40 : i < 41
  · exact absurd (release_lines_before i h40) (lines_not_listed hi hr hnot)
  · omega

/-- Under an obligation answered `holds`: a known fact of `pd.server_release` reads a major that is none of the five
words outside the majors. -/
theorem release_read {withheld : List String} {doc : List Fact} (hran : Ran withheld doc "holds") :
    ∃ m ∈ doc, m.kind = "pd.server_release" ∧ m.status = .known ∧
      ∃ v : String, m.getV "major" = some v ∧
        v ∉ ["outside", "not_a_major", "not_integer", "absent", "unread"] := by
  obtain ⟨a, ha⟩ := hran.release
  obtain ⟨w, hw, hnot⟩ := lines_clear_word (hran.clear 1 rule1 (by omega) release_at a ha)
  obtain ⟨g, hg⟩ := base_answer_read release_keys release_expects release_names release_stamp ha hw
  obtain ⟨i, line, m, hi, hr, hm, hknown, -, hbefore⟩ := hg.line
  have h40 : i = 41 := release_last hi hr hnot
  subst h40
  obtain ⟨hmf, hmk⟩ := hg.members m hm
  rw [release_relation] at hmk
  obtain ⟨x0, hx0, hn0⟩ := lines_single_no (hbefore 0 (by omega) _ release_line0 m hm)
  obtain ⟨x1, hx1, hn1⟩ := lines_single_no (hbefore 1 (by omega) _ release_line1 m hm)
  obtain ⟨x2, hx2, hn2⟩ := lines_single_no (hbefore 2 (by omega) _ release_line2 m hm)
  obtain ⟨x3, hx3, hn3⟩ := lines_single_no (hbefore 3 (by omega) _ release_line3 m hm)
  obtain ⟨x4, hx4, hn4⟩ := lines_single_no (hbefore 4 (by omega) _ release_line4 m hm)
  rw [hx0] at hx1 hx2 hx3 hx4
  injection hx1 with e1
  injection hx2 with e2
  injection hx3 with e3
  injection hx4 with e4
  subst e1 e2 e3 e4
  refine ⟨m, lines_in_doc hran 1 hmf (by rw [hmk]; exact release_kind_not_emitted), hmk, hknown, x0, hx0, ?_⟩
  simp only [List.mem_cons, List.not_mem_nil, or_false, not_or]
  exact ⟨hn4, hn3, hn2, hn1, hn0⟩

/-! ### The row of the role list read twice -/

/-- The roles row is the row at place 7 of the rule set. -/
theorem roles_at : rules[7]? = some rule7 :=
  rfl

/-- The roles row is keyed on `b67p_at` alone. -/
theorem roles_keys : rule7.keys = [⟨⟨"b67p_at"⟩, .string⟩] :=
  rfl

/-- The roles row has no expected entry. -/
theorem roles_expects : rule7.expects = [] :=
  rfl

/-- The roles row is over the kind `pd.b67p_m7_decl`. -/
theorem roles_relation : rule7.relation = "pd.b67p_m7_decl" :=
  rfl

/-- The roles row's answer names are distinct from `word` and `missing`. -/
theorem roles_names : AnswerNamesDistinct rule7.keys rule7.stamp rule7.expects :=
  ⟨by decide, by decide⟩

/-- The roles row's stamp names no `word`. -/
theorem roles_stamp : "word" ∉ (stampValues rule7.stamp).map (·.1) := by
  decide

/-- The roles row's table has three lines. -/
theorem roles_length : rule7.table.rows.length = 3 :=
  rfl

/-- Every line of the roles row but the one at place 1 gives a word before `holds`. -/
theorem roles_lines_other : ∀ i, i < 3 → i ≠ 1 →
    (rule7.table.rows[i]?).bind (fun l => l.reason_ref) ∈
      (words.order.takeWhile (fun y => y != "holds")).map some := by
  decide

/-- The roles row's line at place 1 tests `b67p_roles_read` against `complete` alone. -/
theorem roles_line1 : rule7.table.rows[1]? =
    some ⟨2, [⟨.literal, ⟨"b67p_roles_read"⟩, "complete", [], none⟩], .selection, some "no_case"⟩ :=
  rfl

/-- A line of the roles row that gives a word that is none of those before `holds` is the line at place 1. -/
theorem roles_second {i : Nat} {line : PrecedenceRow} {w : String} (hi : rule7.table.rows[i]? = some line)
    (hr : line.reason_ref = some w) (hnot : w ∉ words.order.takeWhile (fun y => y != "holds")) : i = 1 := by
  obtain ⟨hlt, -⟩ := List.getElem?_eq_some_iff.mp hi
  rw [roles_length] at hlt
  by_cases h1 : i = 1
  · exact h1
  · exact absurd (roles_lines_other i hlt h1) (lines_not_listed hi hr hnot)

/-- Under an obligation answered `holds`: a known fact of `pd.b67p_m7_decl` reads the role list `complete`. -/
theorem roles_read {withheld : List String} {doc : List Fact} (hran : Ran withheld doc "holds") :
    ∃ c ∈ doc, c.kind = "pd.b67p_m7_decl" ∧ c.status = .known ∧
      c.getV "b67p_roles_read" = some "complete" := by
  obtain ⟨a, ha⟩ := hran.roles
  obtain ⟨w, hw, hnot⟩ := lines_clear_word (hran.clear 7 rule7 (by omega) roles_at a ha)
  obtain ⟨g, hg⟩ := base_answer_read roles_keys roles_expects roles_names roles_stamp ha hw
  obtain ⟨i, line, c, hi, hr, hc, hknown, hyes, -⟩ := hg.line
  have h1 : i = 1 := roles_second hi hr hnot
  subst h1
  obtain ⟨hcf, hck⟩ := hg.members c hc
  rw [roles_relation] at hck
  rw [roles_line1] at hi
  injection hi with hline
  subst hline
  refine ⟨c, lines_in_doc hran 7 hcf (by rw [hck]; exact roles_kind_not_emitted), hck, hknown, ?_⟩
  exact literal_yes (allHold_yes hyes _ (List.mem_singleton.mpr rfl))

/-! ### The row of the declared names -/

/-- The declared-name row is the row at place 6 of the rule set. -/
theorem dname_at : rules[6]? = some rule6 :=
  rfl

/-- The declared-name row is keyed on `b67p_at` alone. -/
theorem dname_keys : rule6.keys = [⟨⟨"b67p_at"⟩, .string⟩] :=
  rfl

/-- The declared-name row has no expected entry. -/
theorem dname_expects : rule6.expects = [] :=
  rfl

/-- The declared-name row is over the kind `pd.b67p_m7_dname`. -/
theorem dname_relation : rule6.relation = "pd.b67p_m7_dname" :=
  rfl

/-- The declared-name row's answer names are distinct from `word` and `missing`. -/
theorem dname_names : AnswerNamesDistinct rule6.keys rule6.stamp rule6.expects :=
  ⟨by decide, by decide⟩

/-- The declared-name row's stamp names no `word`. -/
theorem dname_stamp : "word" ∉ (stampValues rule6.stamp).map (·.1) := by
  decide

/-- The declared-name row's table has four lines. -/
theorem dname_length : rule6.table.rows.length = 4 :=
  rfl

/-- Every line of the declared-name row but the one at place 1 gives a word before `holds`. -/
theorem dname_lines_other : ∀ i, i < 4 → i ≠ 1 →
    (rule6.table.rows[i]?).bind (fun l => l.reason_ref) ∈
      (words.order.takeWhile (fun y => y != "holds")).map some := by
  decide

/-- The declared-name row's line at place 1 has three tests, the third of `b67p_dname_role` against `role`. -/
theorem dname_line1 : rule6.table.rows[1]? =
    some ⟨2, [⟨.literal, ⟨"b67p_held"⟩, "true", [], none⟩,
      ⟨.member, ⟨"b67p_list"⟩, "", ["administrators", "applications"], none⟩,
      ⟨.literal, ⟨"b67p_dname_role"⟩, "role", [], none⟩], .selection, some "no_case"⟩ :=
  rfl

/-- A line of the declared-name row that gives a word that is none of those before `holds` is the line at
place 1. -/
theorem dname_second {i : Nat} {line : PrecedenceRow} {w : String} (hi : rule6.table.rows[i]? = some line)
    (hr : line.reason_ref = some w) (hnot : w ∉ words.order.takeWhile (fun y => y != "holds")) : i = 1 := by
  obtain ⟨hlt, -⟩ := List.getElem?_eq_some_iff.mp hi
  rw [dname_length] at hlt
  by_cases h1 : i = 1
  · exact h1
  · exact absurd (dname_lines_other i hlt h1) (lines_not_listed hi hr hnot)

/-- The facts of `pd.b67p_m7_dname` before the declared-name row are the document's, so no two of them read the same
`b67p_at` where no two of the document's do. -/
theorem dname_once {withheld : List String} {doc : List Fact} (hran : Ran withheld doc "holds")
    (hpw : (doc.filter (fun f => f.kind == "pd.b67p_m7_dname")).Pairwise
      (fun f g => ¬ ∀ o ∈ ["b67p_at"], ∃ s : String, f.getV o = some s ∧ g.getV o = some s)) :
    ((before withheld doc 6).facts.filter (fun f => f.kind == rule6.relation)).Pairwise
      (fun f f' => ¬ ∃ s : String, f.getV "b67p_at" = some s ∧ f'.getV "b67p_at" = some s) := by
  obtain ⟨extra, hfacts, hextra⟩ := hran.prefix_facts 6
  have hnil : extra.filter (fun f => f.kind == "pd.b67p_m7_dname") = [] := by
    rw [List.filter_eq_nil_iff]
    intro x hx hkx
    have hin := hextra x hx
    rw [eq_of_beq hkx] at hin
    exact dname_kind_not_emitted hin
  rw [hfacts, dname_relation, List.filter_append, hnil, List.append_nil]
  refine hpw.imp (fun h hex => h (fun o ho => ?_))
  rw [List.mem_singleton] at ho
  subst ho
  exact hex

/-- Under an obligation answered `holds`, in a document no two facts of `pd.b67p_m7_dname` of which read the same
`b67p_at`: every fact of the kind is known and reads its name as a role. -/
theorem dname_read {withheld : List String} {doc : List Fact} (hran : Ran withheld doc "holds")
    (hpw : (doc.filter (fun f => f.kind == "pd.b67p_m7_dname")).Pairwise
      (fun f g => ¬ ∀ o ∈ ["b67p_at"], ∃ s : String, f.getV o = some s ∧ g.getV o = some s))
    {d : Fact} (hd : d ∈ doc) (hk : d.kind = "pd.b67p_m7_dname") :
    d.status = .known ∧ d.getV "b67p_dname_role" = some "role" := by
  obtain ⟨extra, hfacts, -⟩ := hran.prefix_facts 6
  have hdf : d ∈ (before withheld doc 6).facts := by
    rw [hfacts]
    exact List.mem_append_left extra hd
  have hall : ∀ a ∈ rule6.answers (before withheld doc 6).facts, ∃ y : String, a.getV "word" = some y :=
    fun a ha => (hran.clear 6 rule6 (by omega) dname_at a ha).1
  obtain ⟨g, a, w, hdg, ha, hw, hg⟩ :=
    base_read dname_keys dname_expects dname_names dname_stamp hall hdf (hk.trans dname_relation.symm)
  obtain ⟨w', hw', hnot⟩ := lines_clear_word (hran.clear 6 rule6 (by omega) dname_at a ha)
  rw [hw] at hw'
  injection hw' with hww
  subst hww
  obtain ⟨i, line, m, hi, hr, hm, hknown, hyes, -⟩ := hg.line
  have h1 : i = 1 := dname_second hi hr hnot
  subst h1
  rw [dname_line1] at hi
  injection hi with hline
  subst hline
  have hrole : m.getV "b67p_dname_role" = some "role" :=
    literal_yes (allHold_yes hyes _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl))))
  have hdm : d = m := lines_same_member (group_read_single hg (dname_once hran hpw)) hdg hm
  subst hdm
  exact ⟨hknown, hrole⟩

/-! ## From the lines to the sentence -/

/-- The fill of `is_admin`, read off the served rule set's lookups. -/
theorem fill_admin {doc : List Fact} (hfill : FillWritten members doc) :
    (⟨"pd.role", ["name"], "is_admin", "pd.decl_admin", [(.operand "name", "name")], "listed", "unlisted",
      .at "admins_declared" "declared"⟩ : Member).Written doc :=
  hfill _ (by decide)

/-- The fill of `is_app`, read off the served rule set's lookups. -/
theorem fill_app {doc : List Fact} (hfill : FillWritten members doc) :
    (⟨"pd.role", ["name"], "is_app", "pd.decl_app", [(.operand "name", "name")], "listed", "unlisted",
      .at "apps_declared" "declared"⟩ : Member).Written doc :=
  hfill _ (by decide)

/-- The fill of `b67p_dname_role`, read off the served rule set's lookups. -/
theorem fill_dname {doc : List Fact} (hfill : FillWritten members doc) :
    (⟨"pd.b67p_m7_dname", ["b67p_at"], "b67p_dname_role", "pd.role", [(.operand "b67p_name", "name")], "role",
      "not_role", .at "b67p_roles_read" "complete"⟩ : Member).Written doc :=
  hfill _ (by decide)

/-- A role's fact that reads `listed` names a declared administrator, and the declared administrators stand. -/
theorem admin_listed {snap : Snapshot} {decl : Declaration} {doc : List Fact}
    (htrue : FactsTrue snap decl doc) (hfill : FillWritten members doc) {m : Fact} {n : String} (hm : m ∈ doc)
    (hk : m.kind = "pd.role") (hn : m.getV "name" = some n) (hl : m.getV "is_admin" = some "listed") :
    n ∈ decl.administrators ∧ AdminsStand decl doc := by
  obtain ⟨g, hg, hgk, hgs, hgn⟩ := ((Member.written_single _ _ _ _ _ _ _ _ _ _).mp (fill_admin hfill) m hm hk n hn).1 hl
  exact (htrue g hg hgs).2.1 hgk n hgn

/-- A known role's fact that reads `unlisted` beside a declared list names no declared administrator. -/
theorem admin_unlisted {snap : Snapshot} {decl : Declaration} {doc : List Fact}
    (htrue : FactsTrue snap decl doc) (hfill : FillWritten members doc) {m : Fact} {n : String} (hm : m ∈ doc)
    (hk : m.kind = "pd.role") (hs : m.status = .known) (hn : m.getV "name" = some n)
    (hu : m.getV "is_admin" = some "unlisted") (hd : m.getV "admins_declared" = some "declared") :
    n ∉ decl.administrators := by
  intro hin
  obtain ⟨g, hg, hgk, hgn⟩ := ((htrue m hm hs).1 hk).2.2.1 hd n hin |>.1
  exact ((Member.written_single _ _ _ _ _ _ _ _ _ _).mp (fill_admin hfill) m hm hk n hn).2 hu g hg hgk hgn

/-- A role's fact that reads `listed` among the applications names a declared application. -/
theorem app_listed {snap : Snapshot} {decl : Declaration} {doc : List Fact}
    (htrue : FactsTrue snap decl doc) (hfill : FillWritten members doc) {m : Fact} {n : String} (hm : m ∈ doc)
    (hk : m.kind = "pd.role") (hn : m.getV "name" = some n) (hl : m.getV "is_app" = some "listed") :
    n ∈ decl.applications := by
  obtain ⟨g, hg, hgk, hgs, hgn⟩ := ((Member.written_single _ _ _ _ _ _ _ _ _ _).mp (fill_app hfill) m hm hk n hn).1 hl
  exact (htrue g hg hgs).2.2.1 hgk n hgn

/-- A known role's fact that reads `unlisted` beside a declared list of applications names no declared
application. -/
theorem app_unlisted {snap : Snapshot} {decl : Declaration} {doc : List Fact}
    (htrue : FactsTrue snap decl doc) (hfill : FillWritten members doc) {m : Fact} {n : String} (hm : m ∈ doc)
    (hk : m.kind = "pd.role") (hs : m.status = .known) (hn : m.getV "name" = some n)
    (hu : m.getV "is_app" = some "unlisted") (hd : m.getV "apps_declared" = some "declared") :
    n ∉ decl.applications := by
  intro hin
  obtain ⟨g, hg, hgk, hgn⟩ := ((htrue m hm hs).1 hk).2.2.2 hd n hin
  exact ((Member.written_single _ _ _ _ _ _ _ _ _ _).mp (fill_app hfill) m hm hk n hn).2 hu g hg hgk hgn

/-- A known role's fact that reads a superuser attribute gives the role catalog's own row of its name with that
attribute: the fact gives a row of the snapshot's role list, the collector's step gives the same row of the roles
view, and the roles view's premise gives the catalog's row. -/
theorem stored_of_role {srv : Server} {snap : Snapshot} {decl : Declaration} {doc : List Fact}
    (hview : RoleView srv) (hcol : Collected srv snap) (htrue : FactsTrue snap decl doc) {m : Fact} {n : String}
    (hm : m ∈ doc) (hk : m.kind = "pd.role") (hs : m.status = .known) (hn : m.getV "name" = some n) :
    (m.getV "superuser" = some "true" → srv.stored n = some true) ∧
    (m.getV "superuser" = some "false" → srv.stored n = some false) := by
  have h := ((htrue m hm hs).1 hk).1 n hn
  exact ⟨fun ht => (hview n true).mp ((hcol n true).mp (h.1 ht)),
    fun hf => (hview n false).mp ((hcol n false).mp (h.2 hf))⟩

/-- Under an obligation answered `holds`, every fact of `pd.role` of the document shares its name with a known one
that meets line 4 or line 7 of the deciding row: the major in force (the declaration record's `major`) is none of the
five words outside the majors, by the release row, so the known fact does not read one of them as its major. -/
theorem role_decided {snap : Snapshot} {decl : Declaration} {doc : List Fact} {withheld : List String}
    (htrue : FactsTrue snap decl doc) (hran : Ran withheld doc "holds") {x : Fact} (hx : x ∈ doc)
    (hk : x.kind = "pd.role") :
    ∃ (s : String) (m : Fact), x.getV "name" = some s ∧ m ∈ doc ∧ m.kind = "pd.role" ∧ m.status = .known ∧
      m.getV "name" = some s ∧
      ((m.getV "superuser" = some "false" ∧ m.getV "is_admin" = some "unlisted" ∧
          m.getV "admins_declared" = some "declared") ∨
       (m.getV "superuser" = some "true" ∧ m.getV "is_admin" = some "listed" ∧
          m.getV "is_app" = some "unlisted" ∧ m.getV "apps_declared" = some "declared")) := by
  obtain ⟨s, m, hxs, hm, hmk, hms, hmn, hcase⟩ := role_read hran hx hk
  refine ⟨s, m, hxs, hm, hmk, hms, hmn, ?_⟩
  rcases hcase with h | h | ⟨v, hv, hin⟩
  · exact Or.inl h
  · exact Or.inr h
  · exfalso
    obtain ⟨mr, hmr, hmrk, hmrs, v', hv', hnot⟩ := release_read hran
    have h1 : decl.major = v := ((htrue m hm hms).1 hmk).2.1 v hv
    have h2 : decl.major = v' := (htrue mr hmr hmrs).2.2.2.1 hmrk v' hv'
    exact hnot (h2 ▸ h1 ▸ hin)

/-- Under an obligation answered `holds`, the declared administrators stand in the document. -/
theorem admins_stand {snap : Snapshot} {decl : Declaration} {doc : List Fact} {withheld : List String}
    (htrue : FactsTrue snap decl doc) (hfill : FillWritten members doc) (hran : Ran withheld doc "holds") :
    AdminsStand decl doc := by
  obtain ⟨x, hx, hk⟩ := role_exists hran
  obtain ⟨s, m, -, hm, hmk, hms, hmn, hcase⟩ := role_decided htrue hran hx hk
  rcases hcase with ⟨-, -, hd⟩ | ⟨-, hl, -, -⟩
  · exact ((htrue m hm hms).1 hmk).2.2.1 hd
  · exact (admin_listed htrue hfill hm hmk hmn hl).2

/-- HOLDS, OF THE CATALOG'S OWN ROWS: under an obligation answered `holds`, the names whose own row stores the
superuser attribute as true are exactly the declared administrators, and no declared application is one. The roles
view's premise and the collector's step are each used both ways: from a fact's row of the snapshot's role list to
the catalog's own row, and from the catalog's own row to a row of the snapshot's role list. -/
theorem holds_stored {srv : Server} {snap : Snapshot} {decl : Declaration} {doc : List Fact}
    {withheld : List String} (hview : RoleView srv) (hcol : Collected srv snap) (htrue : FactsTrue snap decl doc)
    (hfill : FillWritten members doc) (hdoc : DocumentCondition rules members doc)
    (hran : Ran withheld doc "holds") : Su1Stored srv decl := by
  -- every row of the snapshot's role list stands as a fact of pd.role
  have hall : ∀ (n : String) (b : Bool), (n, b) ∈ snap.roles →
      ∃ g ∈ doc, g.kind = "pd.role" ∧ g.getV "name" = some n := by
    obtain ⟨c, hc, hck, hcs, hcr⟩ := roles_read hran
    obtain ⟨x, hx, hxk⟩ := role_exists hran
    exact (htrue c hc hcs).2.2.2.2 hck hcr ⟨x, hx, hxk⟩
  -- a name whose own row stores true is a declared administrator and no declared application
  have hsuper : ∀ n : String, srv.stored n = some true → n ∈ decl.administrators ∧ n ∉ decl.applications := by
    intro n hst
    obtain ⟨x, hx, hxk, hxn⟩ := hall n true ((hcol n true).mpr ((hview n true).mpr hst))
    obtain ⟨s, m, hxs, hm, hmk, hms, hmn, hcase⟩ := role_decided htrue hran hx hxk
    have hsn : s = n := Option.some.inj (hxs.symm.trans hxn)
    subst hsn
    rcases hcase with ⟨hf, -, -⟩ | ⟨-, hl, hu, hd⟩
    · have := (stored_of_role hview hcol htrue hm hmk hms hmn).2 hf
      rw [hst] at this
      cases this
    · exact ⟨(admin_listed htrue hfill hm hmk hmn hl).1, app_unlisted htrue hfill hm hmk hms hmn hu hd⟩
  refine ⟨fun n => ⟨fun hst => (hsuper n hst).1, fun hin => ?_⟩, fun n hin hst => (hsuper n hst).2 hin⟩
  -- a declared administrator is a role, by the row on declared names, and its fact meets line 7
  obtain ⟨d, hd, hdk, hdn⟩ := (admins_stand htrue hfill hran n hin).2
  have hpw := hdoc.asker_once
    ⟨"pd.b67p_m7_dname", ["b67p_at"], "b67p_dname_role", "pd.role", [(.operand "b67p_name", "name")], "role",
      "not_role", .at "b67p_roles_read" "complete"⟩ (by decide)
  obtain ⟨-, hrole⟩ := dname_read hran hpw hd hdk
  obtain ⟨g, hg, hgk, -, hgn⟩ :=
    ((Member.written_single _ _ _ _ _ _ _ _ _ _).mp (fill_dname hfill) d hd hdk n hdn).1 hrole
  obtain ⟨s, m, hgs, hm, hmk, hms, hmn, hcase⟩ := role_decided htrue hran hg hgk
  have hsn : s = n := Option.some.inj (hgs.symm.trans hgn)
  subst hsn
  rcases hcase with ⟨-, hu, hdecl⟩ | ⟨ht, -, -, -⟩
  · exact absurd hin (admin_unlisted htrue hfill hm hmk hms hmn hu hdecl)
  · exact (stored_of_role hview hcol htrue hm hmk hms hmn).1 ht

/-- FAILS, OF THE CATALOG'S OWN ROWS: under an obligation answered `fails`, the sentence of the catalog's own rows
is false: a role's own row and the declaration's lists disagree. The roles view's premise and the collector's step
are each used one way, from a fact's row of the snapshot's role list to the catalog's own row. -/
theorem fails_stored {srv : Server} {snap : Snapshot} {decl : Declaration} {doc : List Fact}
    {withheld : List String} (hview : RoleView srv) (hcol : Collected srv snap) (htrue : FactsTrue snap decl doc)
    (hfill : FillWritten members doc) (hran : Ran withheld doc "fails") : ¬ Su1Stored srv decl := by
  rintro ⟨h1, h2⟩
  obtain ⟨s, m, hm, hmk, hms, hmn, hcase⟩ := fails_read hran
  have hst := stored_of_role hview hcol htrue hm hmk hms hmn
  rcases hcase with ⟨hf, hl⟩ | ⟨ht, hu, hd⟩ | ⟨ht, hl⟩
  · have hin := (admin_listed htrue hfill hm hmk hmn hl).1
    have := (h1 s).mpr hin
    rw [hst.2 hf] at this
    cases this
  · exact admin_unlisted htrue hfill hm hmk hms hmn hu hd ((h1 s).mp (hst.1 ht))
  · exact h2 s (app_listed htrue hfill hm hmk hmn hl) (hst.1 ht)

/-- An obligation answered with a word that another word stands before gives `Ran`, for some list of withheld
kinds: the answer is no fact of the document as written, so it is one the rows wrote, and the composition holds
it. -/
theorem answered {doc run : List Fact} {w : String} (hdoc : DocumentCondition rules members doc)
    (hrun : RunIs rules doc run) (ha : Answers run w)
    (hne : words.order.takeWhile (fun y => y != w) ≠ []) : ∃ withheld : List String, Ran withheld doc w := by
  obtain ⟨withheld, written, hseen, hrun⟩ := hrun
  obtain ⟨o, ho, hk, -, -, hw⟩ := ha
  rw [hrun] at ho
  rcases List.mem_append.mp ho with hwritten | hrows
  · -- a fact of the document as written is of a kind no row emits, as the fact the rows see in its place is
    exfalso
    obtain ⟨s, hs, hso⟩ := seen_of_written hseen hwritten
    exact hdoc.no_answer_kind s hs rule12 rule12_mem ((seen_kind hso).trans hk)
  · exact ⟨withheld, ran hdoc.no_answer_kind (List.mem_of_mem_drop hrows) hk hw hne⟩

/-- THE FIRST PROFILE'S THEOREM (declared PostgreSQL, SU-1), of the served rule set: for every server, snapshot,
declaration and document of facts as the rows see it, under the roles view's premise, the collector's step, the
facts true of the snapshot and the declaration, the fill written from the document, the condition on the document,
and the run being the composition of profiles/RuleSet.lean: where the run answers the obligation `holds`, the names
whose own row of the role catalog stores the superuser attribute as true are exactly the declared administrators and
no declared application is one; and where it answers `fails`, that sentence is false of the catalog's own rows. -/
theorem su1_reading_true (srv : Server) (snap : Snapshot) (decl : Declaration) (doc run : List Fact)
    (hview : RoleView srv) (hcol : Collected srv snap) (htrue : FactsTrue snap decl doc)
    (hfill : FillWritten members doc) (hdoc : DocumentCondition rules members doc) (hrun : RunIs rules doc run) :
    (Answers run "holds" → Su1Stored srv decl) ∧ (Answers run "fails" → ¬ Su1Stored srv decl) := by
  constructor
  · intro ha
    obtain ⟨withheld, hran⟩ := answered hdoc hrun ha (by decide)
    exact holds_stored hview hcol htrue hfill hdoc hran
  · intro ha
    obtain ⟨withheld, hran⟩ := answered hdoc hrun ha (by decide)
    exact fails_stored hview hcol htrue hfill hran

/-- The statement of profiles/PgDeclaredSu1.lean holds of the served rule set and its lookups. -/
theorem statement_served : Statement rules members :=
  fun srv snap decl doc run hview hcol htrue hfill hdoc hrun =>
    su1_reading_true srv snap decl doc run hview hcol htrue hfill hdoc hrun

/-- The in-session reading of profiles/PgDeclaredSu1.lean holds of the served rule set and its lookups, each part
under the half of the own-row premise that file's `SessionStatement` names for it: it follows from the statement,
and nothing of the rows is read again. -/
theorem session_served : SessionStatement rules members :=
  session_of_statement statement_served

/-! ## The facts of `pd.role` under an answered `holds` -/

/-- Two facts of `pd.role` of a document that meets the condition, that read one same name, are one fact: `pd.role`
asks the lookup `is_admin`, and its one identity operand is `name`. -/
theorem role_same {doc : List Fact} (hdoc : DocumentCondition rules members doc) {a b : Fact} {s : String}
    (ha : a ∈ doc) (hak : a.kind = "pd.role") (has : a.getV "name" = some s)
    (hb : b ∈ doc) (hbk : b.kind = "pd.role") (hbs : b.getV "name" = some s) : a = b := by
  have hpw : (doc.filter (fun f => f.kind == "pd.role")).Pairwise
      (fun f g => ¬ ∀ o ∈ ["name"], ∃ t : String, f.getV o = some t ∧ g.getV o = some t) :=
    hdoc.asker_once
      ⟨"pd.role", ["name"], "is_admin", "pd.decl_admin", [(.operand "name", "name")], "listed", "unlisted",
        .at "admins_declared" "declared"⟩ (by decide)
  exact lines_same_named hpw ha hak has hb hbk hbs

/-- WHAT THE ROWS GIVE OF THE FACTS OF `pd.role`, WITHOUT THE FACTS BEING TRUE: for every document of facts as the
rows see it, under the condition on the document and the run being the composition of profiles/RuleSet.lean: where
the run answers the obligation `holds`, every fact of `pd.role` of the document is known and reads its superuser
attribute as `true`, or as `false`, or reads as its major one of the five words outside the majors. -/
theorem holds_roles_read (doc run : List Fact) (hdoc : DocumentCondition rules members doc)
    (hrun : RunIs rules doc run) :
    Answers run "holds" → ∀ f ∈ doc, f.kind = "pd.role" →
      f.status = .known ∧ (f.getV "superuser" = some "true" ∨ f.getV "superuser" = some "false" ∨
        ∃ v : String, f.getV "su1_major" = some v ∧
          v ∈ ["outside", "not_a_major", "not_integer", "absent", "unread"]) := by
  intro ha f hf hk
  obtain ⟨withheld, hran⟩ := answered hdoc hrun ha (by decide)
  obtain ⟨s, m, hfs, hm, hmk, hms, hmn, hcase⟩ := role_read hran hf hk
  have hfm : f = m := role_same hdoc hf hk hfs hm hmk hmn
  subst hfm
  refine ⟨hms, ?_⟩
  rcases hcase with ⟨h, -, -⟩ | ⟨h, -, -, -⟩ | h
  · exact Or.inr (Or.inl h)
  · exact Or.inl h
  · exact Or.inr (Or.inr h)

/-- THE FACTS OF `pd.role` UNDER AN ANSWERED `holds`: for every snapshot, declaration and document of facts as the
rows see it, under the facts true of the snapshot and the declaration, the condition on the document, and the run
being the composition of profiles/RuleSet.lean: where the run answers the obligation `holds`, every fact of
`pd.role` of the document is known and reads its superuser attribute as `true` or as `false`. Neither the fill nor
anything of the server is taken. -/
theorem holds_roles_known (snap : Snapshot) (decl : Declaration) (doc run : List Fact)
    (htrue : FactsTrue snap decl doc) (hdoc : DocumentCondition rules members doc) (hrun : RunIs rules doc run) :
    Answers run "holds" → ∀ f ∈ doc, f.kind = "pd.role" →
      f.status = .known ∧ (f.getV "superuser" = some "true" ∨ f.getV "superuser" = some "false") := by
  intro ha f hf hk
  obtain ⟨withheld, hran⟩ := answered hdoc hrun ha (by decide)
  obtain ⟨s, m, hfs, hm, hmk, hms, hmn, hcase⟩ := role_decided htrue hran hf hk
  have hfm : f = m := role_same hdoc hf hk hfs hm hmk hmn
  subst hfm
  refine ⟨hms, ?_⟩
  rcases hcase with ⟨h, -, -⟩ | ⟨h, -, -, -⟩
  · exact Or.inr h
  · exact Or.inl h

end Assure.PgDeclaredSu1
