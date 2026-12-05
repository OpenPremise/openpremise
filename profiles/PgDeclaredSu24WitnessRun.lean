import profiles.PgDeclaredSu24WitnessFacts

/-! A part of the witness for SU-2, SU-3 and SU-4 (profiles/PgDeclaredSu24Witness.lean, whose opening text
says what the witness is and what it does not establish). This part holds the run written out: for each of the
three requirements the answers its obligation row reads, written as the rows' answers over the first group's facts
and over the facts of `pd.su_case` (`su2Form`, `su3Form`, `su4Form`), and the theorem that each fact of such a form
is a fact of the run over a document of this form (`su2_in_run`, `su3_in_run`, `su4_in_run`), so that an answer
can be decided over the form without the joined composition's fold. The way there is general: the facts of one
kind in the run of a list of rows, found without building the run (`kindRun`, `kindRun_reverse`). -/

namespace Assure.PgDeclaredSu24.Witness

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSu24 Assure.PgDeclaredSuperuserJoined
  Assure.PgDeclaredSuperuserCut

/-! ## The facts of one kind in the run, without the run -/

/-- The facts of one kind in the run of a list of rows over a document, the rows taken from the last backwards:
the document's facts of the kind, then, for each row that emits the kind, its answers over the facts of its
relation's kind in the run of the rows before it. -/
def kindRun (doc : List Fact) : List EachRule → String → List Fact
  | [], k => doc.filter (fun f => f.kind == k)
  | r :: before, k =>
    if r.row.emit == k then kindRun doc before k ++ r.answers (kindRun doc before r.relation)
    else kindRun doc before k

/-- Before any row, the facts of a kind are the document's facts of that kind. -/
theorem kindRun_nil (doc : List Fact) (k : String) : kindRun doc [] k = doc.filter (fun f => f.kind == k) :=
  rfl

/-- Where the last row emits the kind, the facts of the kind are those before it, then its answers over the facts of
its relation's kind before it. -/
theorem kindRun_cons_eq (doc : List Fact) (r : EachRule) (before : List EachRule) (k : String)
    (h : r.row.emit = k) :
    kindRun doc (r :: before) k = kindRun doc before k ++ r.answers (kindRun doc before r.relation) := by
  simp only [kindRun, h, beq_self_eq_true, ↓reduceIte]

/-- Where the last row emits another kind, the facts of the kind are those before it. -/
theorem kindRun_cons_ne (doc : List Fact) (r : EachRule) (before : List EachRule) (k : String)
    (h : r.row.emit ≠ k) : kindRun doc (r :: before) k = kindRun doc before k := by
  have hb : (r.row.emit == k) = false := beq_false_of_ne h
  simp only [kindRun, hb, Bool.false_eq_true, ↓reduceIte]

/-- A row answers over the facts of its relation's kind alone as it answers over all the facts. -/
theorem answers_filter (r : EachRule) (fs : List Fact) :
    r.answers (fs.filter (fun f => f.kind == r.relation)) = r.answers fs :=
  answers_same (by rw [List.filter_filter]; simp only [Bool.and_self])

/-- The answers of a row that emits a kind are all of that kind. -/
theorem answers_filter_eq (r : EachRule) (fs : List Fact) (k : String) (h : r.row.emit = k) :
    (r.answers fs).filter (fun f => f.kind == k) = r.answers fs :=
  List.filter_eq_self.2 (fun _ ha => by rw [answers_kind ha, h]; exact beq_self_eq_true k)

/-- None of the answers of a row that emits another kind is of the kind. -/
theorem answers_filter_ne (r : EachRule) (fs : List Fact) (k : String) (h : r.row.emit ≠ k) :
    (r.answers fs).filter (fun f => f.kind == k) = [] :=
  List.filter_eq_nil_iff.2 (fun _ ha hk => h ((answers_kind ha).symm.trans (beq_iff_eq.1 hk)))

/-- The empty list joined before a list of facts leaves the list as it is; proved by rewriting, so that a rewrite
by it leaves its step in the proof and the kernel need not compute rows' answers to see the two sides agree. -/
theorem nil_append_facts (l : List Fact) : [] ++ l = l := by
  rw [List.nil_append]

/-- THE GENERAL THEOREM: the facts of one kind in the composition with no kind withheld of a list of rows over a
document are the facts `kindRun` finds, the rows taken from the last backwards. -/
theorem kindRun_reverse (doc : List Fact) (before : List EachRule) (k : String) :
    (compose before.reverse [] doc).filter (fun f => f.kind == k) = kindRun doc before k := by
  induction before generalizing k with
  | nil => rfl
  | cons r before ih =>
    unfold compose
    rw [List.reverse_cons, List.foldl_append, foldl_none, List.foldl_cons, List.foldl_nil, step_none]
    have hr : r.answers (List.foldl step ⟨doc, []⟩ before.reverse).facts = r.answers (kindRun doc before r.relation) :=
      by rw [← ih r.relation, ← answers_filter r]; rfl
    show List.filter _ (_ ++ _) = _
    rw [List.filter_append, hr]
    by_cases h : r.row.emit = k
    · rw [answers_filter_eq r _ k h, kindRun_cons_eq doc r before k h, ← ih k]
      rfl
    · rw [answers_filter_ne r _ k h, List.append_nil, kindRun_cons_ne doc r before k h, ← ih k]
      rfl

/-- The general theorem with the rows in the run's order: the facts of one kind in the composition with no kind
withheld of a list of rows over a document are the facts `kindRun` finds over the list reversed. -/
theorem kindRun_eq (doc : List Fact) (rs : List EachRule) (k : String) :
    (compose rs [] doc).filter (fun f => f.kind == k) = kindRun doc rs.reverse k := by
  rw [← kindRun_reverse, List.reverse_reverse]

/-! ## An answer of a row at a place of the list is a fact of the run -/

/-- Each answer of a row over the facts of its relation's kind in the run of the rows before it is a fact of the
composition with no kind withheld of those rows, the row and any rows after it. -/
theorem answer_in_compose (doc : List Fact) (before : List EachRule) (r : EachRule) (post : List EachRule) :
    ∀ x ∈ r.answers (kindRun doc before r.relation), x ∈ compose (before.reverse ++ r :: post) [] doc := by
  intro x hx
  rw [← kindRun_reverse, answers_filter] at hx
  have hc : compose (before.reverse ++ r :: post) [] doc =
      compose post [] (compose before.reverse [] doc ++ r.answers (compose before.reverse [] doc)) := by
    unfold compose
    rw [List.foldl_append, foldl_none, List.foldl_cons, step_none]
  rw [hc, compose_writes]
  exact List.mem_append_left _ (List.mem_append_right _ hx)

/-- A fact of the composition with no kind withheld whose kind no fact of the document has is a fact of the run
with any facts as written before it: it stands after the document's facts (`compose_writes`), so it is among the
facts after as many as the document holds. -/
theorem in_run_of_compose (rs : List EachRule) (doc written : List Fact) (x : Fact)
    (hx : x ∈ compose rs [] doc) (hk : ∀ f ∈ doc, f.kind ≠ x.kind) :
    x ∈ written ++ (compose rs [] doc).drop doc.length := by
  rw [compose_writes] at hx ⊢
  rw [List.drop_left]
  rcases List.mem_append.1 hx with hd | hw
  · exact absurd rfl (hk x hd)
  · exact List.mem_append_right _ hw

/-! ## The document's kinds -/

/-- The kinds of the first group's facts. -/
def firstKinds : List String :=
  ["pd.decl_admin", "pd.decl_app", "pd.server_release", "pd.role", "pd.b67p_m7_roster", "pd.b67p_m7_role",
    "pd.b67p_m7_dname", "pd.b67p_m7_decl", "pd.collector"]

/-- Each fact of the first group's makers is of one of the kinds of `firstKinds`. -/
theorem first_kinds : ∀ f ∈ firstSeen, f.kind ∈ firstKinds := by
  decide

/-- A document of this form holds no fact of a kind that is not a kind of the first group and not `pd.su_case`. -/
theorem doc_filter_nil (es : List (String × String)) (k : String) (h1 : k ∉ firstKinds) (h2 : k ≠ "pd.su_case") :
    (firstSeen ++ caseFacts es).filter (fun f => f.kind == k) = [] := by
  refine List.filter_eq_nil_iff.2 (fun f hf hk => ?_)
  rw [beq_iff_eq] at hk
  rcases List.mem_append.1 hf with h | h
  · exact h1 (hk ▸ first_kinds f h)
  · exact h2 (hk ▸ caseFacts_kind es f h)

/-- A row whose relation is `pd.su_case` answers over a document of this form as it answers over the facts of
`pd.su_case` alone. -/
theorem answers_case (r : EachRule) (es : List (String × String)) (hk : r.relation = "pd.su_case") :
    r.answers (firstSeen ++ caseFacts es) = r.answers (caseFacts es) := by
  have hnil : firstSeen.filter (fun f => f.kind == r.relation) = [] :=
    List.filter_eq_nil_iff.2 (fun f hf h => first_kind f hf ((beq_iff_eq.1 h).trans hk))
  exact answers_same (by rw [List.filter_append, hnil, List.nil_append])

/-- An answer of a row over the facts of its relation's kind in the run of the rows before it in the cut joined
rows (the cut joined rows being those rows, the row and any rows after it), where no fact of a document of this
form is of the kind the row emits, is a fact of the run over the document with any facts as written: of `written`
followed by what the joined composition appends to the document. -/
theorem answer_in_run (es : List (String × String)) (written : List Fact) (before : List EachRule) (r : EachRule)
    (post : List EachRule) (hcut : joinedCut = before.reverse ++ r :: post) (h1 : r.row.emit ∉ firstKinds)
    (h2 : r.row.emit ≠ "pd.su_case") :
    ∀ x ∈ r.answers (kindRun (firstSeen ++ caseFacts es) before r.relation),
      x ∈ written ++ (compose joinedRun [] (firstSeen ++ caseFacts es)).drop (firstSeen ++ caseFacts es).length := by
  intro x hx
  have hm := answer_in_compose _ before r post x hx
  rw [← hcut, ← compose_cut_of es] at hm
  refine in_run_of_compose _ _ written x hm (fun f hf he => ?_)
  rw [answers_kind hx] at he
  rcases List.mem_append.1 hf with h | h
  · exact h1 (he ▸ first_kinds f h)
  · exact h2 (he ▸ caseFacts_kind es f h)

/-! ## The written-out form of each requirement -/

open Assure.PgDeclaredSuperuserRules in
/-- The answers of the release row cut to its last line over the first group's facts: over a document of this
form, the facts of `pda.premr_part` of the run. -/
def premr : List Fact :=
  (lastLine rule1).answers firstSeen

open Assure.PgDeclaredSuperuserRules in
/-- The answers of the five rows that emit `pda.b67p_m7` over the first group's facts, in the run's order, the two
rows on a name's length cut to their last line: over a document of this form, the facts of `pda.b67p_m7` of the
run. -/
def b67 : List Fact :=
  rule2.answers firstSeen ++ (lastLine rule3).answers firstSeen ++ (lastLine rule4).answers firstSeen ++
    rule5.answers firstSeen ++ rule6.answers firstSeen

open Assure.PgDeclaredSuperuserRules in
/-- The answers of the row that emits `pda.b67p_m7_k2` over the first group's facts: over a document of this form,
the facts of `pda.b67p_m7_k2` of the run. -/
def k2 : List Fact :=
  rule7.answers firstSeen

/-- SU-2's written-out form over a list of membership rows: the obligation row's answers over the facts of
`pda.fold_part_su2`, each part's row over the facts it reads, the case row's over the facts of `pd.su_case`. -/
def su2Form (es : List (String × String)) : List Fact :=
  PgDeclaredSuperuser24Rules.rule8.answers
    (PgDeclaredSuperuser24Rules.rule4.answers (PgDeclaredSuperuser24Rules.rule0.answers (caseFacts es)) ++
      PgDeclaredSuperuser24Rules.rule5.answers premr ++ PgDeclaredSuperuser24Rules.rule6.answers b67 ++
      PgDeclaredSuperuser24Rules.rule7.answers k2)

/-- SU-3's written-out form over a list of membership rows: the obligation row's answers over the facts of
`pda.fold_part_su3`, each part's row over the facts it reads, the case row's over the facts of `pd.su_case`. -/
def su3Form (es : List (String × String)) : List Fact :=
  PgDeclaredSuperuser24Rules.rule13.answers
    (PgDeclaredSuperuser24Rules.rule9.answers (PgDeclaredSuperuser24Rules.rule1.answers (caseFacts es)) ++
      PgDeclaredSuperuser24Rules.rule10.answers premr ++ PgDeclaredSuperuser24Rules.rule11.answers b67 ++
      PgDeclaredSuperuser24Rules.rule12.answers k2)

/-- SU-4's written-out form over a list of membership rows: the obligation row's answers over the facts of
`pda.fold_part_su4`, each part's row over the facts it reads, the two case rows' over the facts of `pd.su_case`. -/
def su4Form (es : List (String × String)) : List Fact :=
  PgDeclaredSuperuser24Rules.rule19.answers
    (PgDeclaredSuperuser24Rules.rule14.answers (PgDeclaredSuperuser24Rules.rule2.answers (caseFacts es)) ++
      PgDeclaredSuperuser24Rules.rule15.answers (PgDeclaredSuperuser24Rules.rule3.answers (caseFacts es)) ++
      PgDeclaredSuperuser24Rules.rule16.answers premr ++ PgDeclaredSuperuser24Rules.rule17.answers b67 ++
      PgDeclaredSuperuser24Rules.rule18.answers k2)

/-! ## Each form is of the run -/

open Assure.PgDeclaredSuperuserRules in
/-- The first twenty-nine cut joined rows, the rows before SU-2's obligation row, taken from the last backwards. -/
def partRows : List EachRule :=
  [PgDeclaredSuperuser24Rules.rule18, PgDeclaredSuperuser24Rules.rule17, PgDeclaredSuperuser24Rules.rule16,
    PgDeclaredSuperuser24Rules.rule15, PgDeclaredSuperuser24Rules.rule14, PgDeclaredSuperuser24Rules.rule12,
    PgDeclaredSuperuser24Rules.rule11, rule11, PgDeclaredSuperuser24Rules.rule10, rule10,
    PgDeclaredSuperuser24Rules.rule9, rule9, rule8, PgDeclaredSuperuser24Rules.rule7,
    PgDeclaredSuperuser24Rules.rule6, PgDeclaredSuperuser24Rules.rule5, PgDeclaredSuperuser24Rules.rule4, rule7,
    rule6, rule5, lastLine rule4, PgDeclaredSuperuser24Rules.rule3, lastLine rule3, PgDeclaredSuperuser24Rules.rule2,
    rule2, PgDeclaredSuperuser24Rules.rule1, lastLine rule1, PgDeclaredSuperuser24Rules.rule0, rule0]

open Assure.PgDeclaredSuperuserRules in
/-- In the run of the rows before SU-2's obligation row over a document of this form, the facts that row reads are
those its form's obligation row reads. -/
theorem su2_reads (es : List (String × String)) :
    kindRun (firstSeen ++ caseFacts es) partRows PgDeclaredSuperuser24Rules.rule8.relation =
      PgDeclaredSuperuser24Rules.rule4.answers (PgDeclaredSuperuser24Rules.rule0.answers (caseFacts es)) ++
        PgDeclaredSuperuser24Rules.rule5.answers premr ++ PgDeclaredSuperuser24Rules.rule6.answers b67 ++
        PgDeclaredSuperuser24Rules.rule7.answers k2 := by
  simp (disch := decide) only [partRows, kindRun_cons_eq, kindRun_cons_ne, kindRun_nil, doc_filter_nil,
    answers_filter, answers_first, answers_case, premr, b67, k2, nil_append_facts, List.append_assoc]

/-- THE THEOREM FOR SU-2: each fact of SU-2's written-out form over a list of membership rows is a fact of the run
over the document of the first group's facts and those rows' facts of `pd.su_case`, with any facts as written. -/
theorem su2_in_run (es : List (String × String)) (written : List Fact) :
    ∀ x ∈ su2Form es,
      x ∈ written ++ (compose joinedRun [] (firstSeen ++ caseFacts es)).drop (firstSeen ++ caseFacts es).length := by
  unfold su2Form
  rw [← su2_reads]
  exact answer_in_run es written partRows PgDeclaredSuperuser24Rules.rule8
    [Assure.PgDeclaredSuperuserRules.rule12, PgDeclaredSuperuser24Rules.rule13, PgDeclaredSuperuser24Rules.rule19]
    rfl (by decide) (by decide)

open Assure.PgDeclaredSuperuserRules in
/-- In the run of the rows before SU-3's obligation row over a document of this form, the facts that row reads are
those its form's obligation row reads. -/
theorem su3_reads (es : List (String × String)) :
    kindRun (firstSeen ++ caseFacts es) (rule12 :: PgDeclaredSuperuser24Rules.rule8 :: partRows)
        PgDeclaredSuperuser24Rules.rule13.relation =
      PgDeclaredSuperuser24Rules.rule9.answers (PgDeclaredSuperuser24Rules.rule1.answers (caseFacts es)) ++
        PgDeclaredSuperuser24Rules.rule10.answers premr ++ PgDeclaredSuperuser24Rules.rule11.answers b67 ++
        PgDeclaredSuperuser24Rules.rule12.answers k2 := by
  simp (disch := decide) only [partRows, kindRun_cons_eq, kindRun_cons_ne, kindRun_nil, doc_filter_nil,
    answers_filter, answers_first, answers_case, premr, b67, k2, nil_append_facts, List.append_assoc]

/-- THE THEOREM FOR SU-3: each fact of SU-3's written-out form over a list of membership rows is a fact of the run
over the document of the first group's facts and those rows' facts of `pd.su_case`, with any facts as written. -/
theorem su3_in_run (es : List (String × String)) (written : List Fact) :
    ∀ x ∈ su3Form es,
      x ∈ written ++ (compose joinedRun [] (firstSeen ++ caseFacts es)).drop (firstSeen ++ caseFacts es).length := by
  unfold su3Form
  rw [← su3_reads]
  exact answer_in_run es written _ PgDeclaredSuperuser24Rules.rule13 [PgDeclaredSuperuser24Rules.rule19]
    rfl (by decide) (by decide)

open Assure.PgDeclaredSuperuserRules in
/-- In the run of the rows before SU-4's obligation row over a document of this form, the facts that row reads are
those its form's obligation row reads. -/
theorem su4_reads (es : List (String × String)) :
    kindRun (firstSeen ++ caseFacts es)
        (PgDeclaredSuperuser24Rules.rule13 :: rule12 :: PgDeclaredSuperuser24Rules.rule8 :: partRows)
        PgDeclaredSuperuser24Rules.rule19.relation =
      PgDeclaredSuperuser24Rules.rule14.answers (PgDeclaredSuperuser24Rules.rule2.answers (caseFacts es)) ++
        PgDeclaredSuperuser24Rules.rule15.answers (PgDeclaredSuperuser24Rules.rule3.answers (caseFacts es)) ++
        PgDeclaredSuperuser24Rules.rule16.answers premr ++ PgDeclaredSuperuser24Rules.rule17.answers b67 ++
        PgDeclaredSuperuser24Rules.rule18.answers k2 := by
  simp (disch := decide) only [partRows, kindRun_cons_eq, kindRun_cons_ne, kindRun_nil, doc_filter_nil,
    answers_filter, answers_first, answers_case, premr, b67, k2, nil_append_facts, List.append_assoc]

/-- THE THEOREM FOR SU-4: each fact of SU-4's written-out form over a list of membership rows is a fact of the run
over the document of the first group's facts and those rows' facts of `pd.su_case`, with any facts as written. -/
theorem su4_in_run (es : List (String × String)) (written : List Fact) :
    ∀ x ∈ su4Form es,
      x ∈ written ++ (compose joinedRun [] (firstSeen ++ caseFacts es)).drop (firstSeen ++ caseFacts es).length := by
  unfold su4Form
  rw [← su4_reads]
  exact answer_in_run es written _ PgDeclaredSuperuser24Rules.rule19 [] rfl (by decide) (by decide)

end Assure.PgDeclaredSu24.Witness
