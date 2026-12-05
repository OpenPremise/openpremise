import profiles.RuleSetRun

/-! The frame of a joined rule set: a list of rows answers inside a longer list as it answers alone, where the rows
joined to it emit no kind it reads. Proved over the composition of profiles/RuleSet.lean (`compose`, `step`) and the
steps of profiles/RuleSetRun.lean, of any lists of rows, and changing nothing in either file.

TWO LAYOUTS ARE STATED. In the first the rows `A` stand in one piece, in `P ++ A ++ S`: the rows before them are
asked to emit no kind a relation of a row of `A` names, and the rows after them are asked nothing, since no row
changes what a row before it wrote. In the second the rows stand anywhere among others, in a list `T` the rows of
which that meet a test are the own rows (`T.filter own`): every other row of `T` is asked to emit no kind a relation
of an own row names and no kind an own row reads. The second is here because the scheduler's model
(grammar/E1Sched.lean, `keyLt`) orders rows by stratum, then priority, then source order, so the rows of one group
need not run one after the other in a joined rule set.

Here: what a run of rows writes over a progress (`writes`), so that the composition is the document's facts and then
what the rows write (`compose_writes`); two progresses a list of rows reads alike (`ReadAlike`), over which the list
writes the same (`alike_writes`); for the first layout, the frame row by row (`frame_turn`) and as one equation
(`compose_frame`), each with the withheld kinds as they stand when the first row of `A` runs, and the equation with
the document's own withheld kinds where, besides, no row of `P` emits a kind a row of `A` reads
(`compose_frame_unread`); the text a row's answers carry under a name by the row's stamp (`EachRule.stamped`,
`answers_stamped`); what the frame gives of a run (`run_frame`, `run_frame_stamped`); for the second layout, what
the own rows write among others and what that gives of a run (`writes_among`, `run_among`, `run_among_stamped`); and
the two conditions a statement puts on a document, each passed from longer lists to shorter ones (`fillWritten_sub`,
`documentCondition_sub`).

WHAT THE FRAME READS OF A ROW. A row's answers are a function of the facts of the kind its `relation` names
(`EachRule.answers`), and a row is covered by the kinds of its `reads` (`EachRule.covered`). The structure `EachRule`
does not say that the first kind is one of the second, so the frame is stated on the relation, and `apart_of_unread`
gives that form from the form on `reads` for rows that read the kind their relation names.

NOT ESTABLISHED HERE:
- that the evaluator's run of a joined rule set is its composition: `RunIs` is taken as given of the joined list, as
  profiles/RuleSet.lean takes it of any list, and of the three things that file names between a rule set's runs and
  its composition (the schedule's order, a lookup on an emitted kind, a declared `empty`) each is to be held of the
  joined list by a statement beside its term. The work that would prove `RunIs` is a definition of a rule set's run
  in the operator model, and its tie;
- in which order the scheduler's model runs a joined list, and so which of the two layouts a joined term has: that
  is a statement of the term and of grammar/E1Sched.lean, decided beside the term;
- that a joined term meets the frame's conditions: they are decided beside the term, by a file that holds it;
- anything of what the other rows answer: the frame is of the rows of `A`, or of the own rows, alone;
- for the second layout, an equation: the own rows' facts are shown to stand in the joined run in their order, and
  every other fact to be an answer of another row, and no function is given that picks them out of the joined run;
- `FillWritten` and `DocumentCondition` themselves: they are passed from the joined lists to the shorter ones, and
  stay where profiles/RuleSet.lean leaves them (the claim kernel/lookup-member; the read's two refusals). -/

namespace Assure.RuleSet

open Assure.Vocab Assure.Ops

/-! ## What a run of rows writes -/

/-- What a run of rows writes over a progress: the facts the run holds after as many facts as the progress holds. -/
def writes (rules : List EachRule) (p : Progress) : List Fact :=
  (rules.foldl step p).facts.drop p.facts.length

/-- A run of rows holds the facts held before it, then what it writes. -/
theorem foldl_facts (rules : List EachRule) (p : Progress) :
    (rules.foldl step p).facts = p.facts ++ writes rules p := by
  have h : ∃ extra : List Fact, (rules.foldl step p).facts = p.facts ++ extra := by
    induction rules generalizing p with
    | nil => exact ⟨[], (List.append_nil _).symm⟩
    | cons r rest ih =>
      obtain ⟨extra, he⟩ := ih (step p r)
      rw [List.foldl_cons, he]
      cases hc : r.covered p.withheld with
      | true =>
        rw [step_covered hc]
        exact ⟨extra, rfl⟩
      | false =>
        rw [step_uncovered hc]
        exact ⟨r.answers p.facts ++ extra, List.append_assoc _ _ _⟩
  obtain ⟨extra, he⟩ := h
  unfold writes
  rw [he, List.drop_left]

/-- The composition holds the document's facts, then what the rows write over the document. -/
theorem compose_writes (rules : List EachRule) (withheld : List String) (doc : List Fact) :
    compose rules withheld doc = doc ++ writes rules ⟨doc, withheld⟩ :=
  foldl_facts rules ⟨doc, withheld⟩

/-- What the rows write over the document is the composition's facts after as many as the document holds: the list
`RunIs` puts after the document's facts as written. -/
theorem writes_compose (rules : List EachRule) (withheld : List String) (doc : List Fact) :
    writes rules ⟨doc, withheld⟩ = (compose rules withheld doc).drop doc.length :=
  rfl

/-- A run of no rows writes nothing. -/
theorem writes_nil (p : Progress) : writes [] p = [] := by
  unfold writes
  rw [List.foldl_nil, List.drop_length]

/-- A run of two lists of rows, one after the other, writes what the first list writes and then what the second
writes over the progress the first leaves. -/
theorem writes_append (rs ss : List EachRule) (p : Progress) :
    writes (rs ++ ss) p = writes rs p ++ writes ss (rs.foldl step p) := by
  apply List.append_cancel_left (as := p.facts)
  rw [← foldl_facts, List.foldl_append, foldl_facts ss, foldl_facts rs, List.append_assoc]

/-- A covered row writes nothing. -/
theorem writes_one_covered {r : EachRule} {p : Progress} (h : r.covered p.withheld = true) : writes [r] p = [] := by
  unfold writes
  rw [List.foldl_cons, List.foldl_nil, step_covered h]
  exact List.drop_length

/-- A row that is not covered writes its answers over the facts held. -/
theorem writes_one_uncovered {r : EachRule} {p : Progress} (h : r.covered p.withheld = false) :
    writes [r] p = r.answers p.facts := by
  unfold writes
  rw [List.foldl_cons, List.foldl_nil, step_uncovered h]
  exact List.drop_left

/-- A run of rows writes what its first row writes, then what the rows after it write over the progress the first
row's step leaves. -/
theorem writes_cons (r : EachRule) (rest : List EachRule) (p : Progress) :
    writes (r :: rest) p = writes [r] p ++ writes rest (step p r) :=
  writes_append [r] rest p

/-- A fact a run of rows writes is an answer of one of the rows, over some facts. -/
theorem writes_answers (rules : List EachRule) (p : Progress) :
    ∀ x ∈ writes rules p, ∃ r ∈ rules, ∃ facts : List Fact, x ∈ r.answers facts := by
  induction rules generalizing p with
  | nil =>
    intro x hx
    rw [writes_nil] at hx
    cases hx
  | cons r rest ih =>
    intro x hx
    rw [writes_cons] at hx
    rcases List.mem_append.mp hx with h | h
    · cases hc : r.covered p.withheld with
      | true =>
        rw [writes_one_covered hc] at h
        cases h
      | false =>
        rw [writes_one_uncovered hc] at h
        exact ⟨r, List.mem_cons_self, p.facts, h⟩
    · obtain ⟨r', hr', fs, hfs⟩ := ih (step p r) x h
      exact ⟨r', List.mem_cons_of_mem r hr', fs, hfs⟩

/-- A fact a run of rows writes is of the kind one of the rows emits. -/
theorem writes_kind (rules : List EachRule) (p : Progress) :
    ∀ x ∈ writes rules p, ∃ r ∈ rules, x.kind = r.row.emit := by
  intro x hx
  obtain ⟨r, hr, fs, hfs⟩ := writes_answers rules p x hx
  exact ⟨r, hr, answers_kind hfs⟩

/-- A kind withheld after a run of rows was withheld before it, or is the kind one of the rows emits. -/
theorem foldl_withheld_source (rules : List EachRule) (p : Progress) :
    ∀ k ∈ (rules.foldl step p).withheld, k ∈ p.withheld ∨ ∃ r ∈ rules, k = r.row.emit := by
  induction rules generalizing p with
  | nil =>
    intro k hk
    exact Or.inl hk
  | cons r rest ih =>
    intro k hk
    rcases ih (step p r) k hk with h | ⟨r', hr', he⟩
    · cases hc : r.covered p.withheld with
      | true =>
        rw [step_covered hc] at h
        rcases List.mem_append.mp h with h1 | h1
        · exact Or.inl h1
        · exact Or.inr ⟨r, List.mem_cons_self, List.mem_singleton.mp h1⟩
      | false =>
        rw [step_uncovered hc] at h
        exact Or.inl h
    · exact Or.inr ⟨r', List.mem_cons_of_mem r hr', he⟩

/-! ## Two progresses a list of rows reads alike -/

/-- Two progresses read alike by a list of rows: for each row of the list, the facts of the kind the row's relation
names are the same in both, in the same order, and each kind the row reads is withheld in both or in neither. -/
def ReadAlike (rules : List EachRule) (p q : Progress) : Prop :=
  ∀ a ∈ rules, p.facts.filter (fun f => f.kind == a.relation) = q.facts.filter (fun f => f.kind == a.relation) ∧
    ∀ k ∈ a.reads, k ∈ p.withheld ↔ k ∈ q.withheld

/-- A list of rows reads a progress alike with itself. -/
theorem alike_refl (rs : List EachRule) (p : Progress) : ReadAlike rs p p :=
  fun _ _ => ⟨rfl, fun _ _ => Iff.rfl⟩

/-- Two progresses a list of rows reads alike are read alike by any rows of that list. -/
theorem alike_sub {rs ss : List EachRule} {p q : Progress} (h : ReadAlike rs p q) (hsub : ∀ a ∈ ss, a ∈ rs) :
    ReadAlike ss p q :=
  fun a ha => h a (hsub a ha)

/-- A row of the list is covered over both progresses or over neither. -/
theorem alike_covered {rs : List EachRule} {p q : Progress} (h : ReadAlike rs p q) {a : EachRule} (ha : a ∈ rs) :
    a.covered p.withheld = a.covered q.withheld := by
  unfold EachRule.covered
  apply Bool.eq_iff_iff.mpr
  constructor
  · intro hp
    obtain ⟨k, hk, hw⟩ := List.any_eq_true.mp hp
    exact List.any_eq_true.mpr
      ⟨k, hk, List.contains_iff_mem.mpr (((h a ha).2 k hk).mp (List.contains_iff_mem.mp hw))⟩
  · intro hq
    obtain ⟨k, hk, hw⟩ := List.any_eq_true.mp hq
    exact List.any_eq_true.mpr
      ⟨k, hk, List.contains_iff_mem.mpr (((h a ha).2 k hk).mpr (List.contains_iff_mem.mp hw))⟩

/-- A row of the list has the same answers over the facts of both progresses. -/
theorem alike_answers {rs : List EachRule} {p q : Progress} (h : ReadAlike rs p q) {a : EachRule} (ha : a ∈ rs) :
    a.answers p.facts = a.answers q.facts := by
  unfold EachRule.answers
  rw [(h a ha).1]

/-- The step of a row of the list keeps two progresses read alike by the list. -/
theorem alike_step {rs : List EachRule} {p q : Progress} (h : ReadAlike rs p q) {b : EachRule} (hb : b ∈ rs) :
    ReadAlike rs (step p b) (step q b) := by
  cases hc : b.covered p.withheld with
  | true =>
    have hq : b.covered q.withheld = true := (alike_covered h hb).symm.trans hc
    rw [step_covered hc, step_covered hq]
    intro a ha
    refine ⟨(h a ha).1, fun k hk => ?_⟩
    show k ∈ p.withheld ++ [b.row.emit] ↔ k ∈ q.withheld ++ [b.row.emit]
    rw [List.mem_append, List.mem_append, (h a ha).2 k hk]
  | false =>
    have hq : b.covered q.withheld = false := (alike_covered h hb).symm.trans hc
    rw [step_uncovered hc, step_uncovered hq]
    intro a ha
    refine ⟨?_, (h a ha).2⟩
    show (p.facts ++ b.answers p.facts).filter _ = (q.facts ++ b.answers q.facts).filter _
    rw [List.filter_append, List.filter_append, (h a ha).1, alike_answers h hb]

/-- A run of rows of the list keeps two progresses read alike by the list. -/
theorem alike_foldl {rs ss : List EachRule} (hsub : ∀ b ∈ ss, b ∈ rs) {p q : Progress} (h : ReadAlike rs p q) :
    ReadAlike rs (ss.foldl step p) (ss.foldl step q) := by
  induction ss generalizing p q with
  | nil => exact h
  | cons b rest ih =>
    exact ih (fun x hx => hsub x (List.mem_cons_of_mem b hx)) (alike_step h (hsub b List.mem_cons_self))

/-- Where a list of rows reads two progresses alike, it reads alike the first after the step of a row that emits no
kind a relation of a row of the list names and no kind a row of the list reads, and the second as it stands. -/
theorem alike_step_other {rs : List EachRule} {p q : Progress} (h : ReadAlike rs p q) {b : EachRule}
    (hb : ∀ a ∈ rs, b.row.emit ≠ a.relation ∧ b.row.emit ∉ a.reads) : ReadAlike rs (step p b) q := by
  intro a ha
  cases hc : b.covered p.withheld with
  | true =>
    rw [step_covered hc]
    refine ⟨(h a ha).1, fun k hk => ?_⟩
    show k ∈ p.withheld ++ [b.row.emit] ↔ k ∈ q.withheld
    constructor
    · intro hw
      rcases List.mem_append.mp hw with h1 | h1
      · exact ((h a ha).2 k hk).mp h1
      · rw [List.mem_singleton.mp h1] at hk
        exact absurd hk (hb a ha).2
    · intro hw
      exact List.mem_append_left _ (((h a ha).2 k hk).mpr hw)
  | false =>
    rw [step_uncovered hc]
    refine ⟨?_, (h a ha).2⟩
    have hnone : (b.answers p.facts).filter (fun f => f.kind == a.relation) = [] := by
      apply List.filter_eq_nil_iff.mpr
      intro x hx
      rw [answers_kind hx]
      simpa using (hb a ha).1
    show (p.facts ++ b.answers p.facts).filter _ = q.facts.filter _
    rw [List.filter_append, hnone, List.append_nil, (h a ha).1]

/-- A row of the list writes the same over two progresses the list reads alike. -/
theorem alike_writes_one {rs : List EachRule} {p q : Progress} (h : ReadAlike rs p q) {b : EachRule}
    (hb : b ∈ rs) : writes [b] p = writes [b] q := by
  cases hc : b.covered p.withheld with
  | true =>
    have hq : b.covered q.withheld = true := (alike_covered h hb).symm.trans hc
    rw [writes_one_covered hc, writes_one_covered hq]
  | false =>
    have hq : b.covered q.withheld = false := (alike_covered h hb).symm.trans hc
    rw [writes_one_uncovered hc, writes_one_uncovered hq, alike_answers h hb]

/-- A list of rows writes the same over two progresses it reads alike. -/
theorem alike_writes {rs : List EachRule} {p q : Progress} (h : ReadAlike rs p q) : writes rs p = writes rs q := by
  induction rs generalizing p q with
  | nil => rw [writes_nil, writes_nil]
  | cons b rest ih =>
    rw [writes_cons b rest p, writes_cons b rest q, alike_writes_one h List.mem_cons_self,
      ih (alike_sub (alike_step h List.mem_cons_self) (fun a ha => List.mem_cons_of_mem b ha))]

/-! ## The frame -/

/-- Rows that emit no kind a row of `A` reads emit no kind a relation of a row of `A` names, where every row of `A`
reads the kind its relation names. -/
theorem apart_of_unread {P A : List EachRule} (hown : ∀ a ∈ A, a.relation ∈ a.reads)
    (hread : ∀ b ∈ P, ∀ a ∈ A, b.row.emit ∉ a.reads) : ∀ b ∈ P, ∀ a ∈ A, b.row.emit ≠ a.relation := by
  intro b hb a ha he
  apply hread b hb a ha
  rw [he]
  exact hown a ha

/-- Where no row of `P` emits the kind a relation of a row of `A` names, the rows of `A` read alike the progress a
run of `P` leaves and the facts held before that run with the withheld kinds the run leaves. -/
theorem alike_after {P A : List EachRule} (hrel : ∀ b ∈ P, ∀ a ∈ A, b.row.emit ≠ a.relation) (p : Progress) :
    ReadAlike A (P.foldl step p) ⟨p.facts, (P.foldl step p).withheld⟩ := by
  intro a ha
  refine ⟨?_, fun k _ => Iff.rfl⟩
  have hnone : (writes P p).filter (fun f => f.kind == a.relation) = [] := by
    apply List.filter_eq_nil_iff.mpr
    intro x hx
    obtain ⟨b, hb, hk⟩ := writes_kind P p x hx
    rw [hk]
    simpa using hrel b hb a ha
  show (P.foldl step p).facts.filter _ = p.facts.filter _
  rw [foldl_facts, List.filter_append, hnone, List.append_nil]

/-- Where, besides, no row of `P` emits a kind a row of `A` reads, the rows of `A` read alike the progress a run of
`P` leaves and the progress before that run. -/
theorem alike_after_unread {P A : List EachRule} (hrel : ∀ b ∈ P, ∀ a ∈ A, b.row.emit ≠ a.relation)
    (hread : ∀ b ∈ P, ∀ a ∈ A, b.row.emit ∉ a.reads) (p : Progress) : ReadAlike A (P.foldl step p) p := by
  intro a ha
  refine ⟨(alike_after hrel p a ha).1, fun k hk => ⟨fun hw => ?_, foldl_withheld_mono P p k⟩⟩
  rcases foldl_withheld_source P p k hw with h | ⟨b, hb, he⟩
  · exact h
  · rw [he] at hk
    exact absurd hk (hread b hb a ha)

/-- THE FRAME, ROW BY ROW: where no row of `P` emits the kind a relation of a row of `A` names, the row at a place of
`A` is covered at its turn in the run of `P ++ A ++ S` exactly where it is covered at its turn in the run of `A`
alone, and has the same answers at both turns; the run of `A` alone is over the same document, with the withheld
kinds as they stand when the first row of `A` runs in the joined run. -/
theorem frame_turn {P A : List EachRule} (S : List EachRule) (hrel : ∀ b ∈ P, ∀ a ∈ A, b.row.emit ≠ a.relation)
    (withheld : List String) (doc : List Fact) (i : Nat) (a : EachRule) (hi : A[i]? = some a) :
    a.covered (((P ++ A ++ S).take (P.length + i)).foldl step ⟨doc, withheld⟩).withheld =
        a.covered ((A.take i).foldl step ⟨doc, (P.foldl step ⟨doc, withheld⟩).withheld⟩).withheld ∧
      a.answers (((P ++ A ++ S).take (P.length + i)).foldl step ⟨doc, withheld⟩).facts =
        a.answers ((A.take i).foldl step ⟨doc, (P.foldl step ⟨doc, withheld⟩).withheld⟩).facts := by
  obtain ⟨hlt, -⟩ := List.getElem?_eq_some_iff.mp hi
  have htake : (P ++ A ++ S).take (P.length + i) = P ++ A.take i := by
    rw [List.append_assoc, List.take_length_add_append, List.take_append_of_le_length (Nat.le_of_lt hlt)]
  have hmem : a ∈ A := List.mem_of_getElem? hi
  have hal : ReadAlike A ((A.take i).foldl step (P.foldl step ⟨doc, withheld⟩))
      ((A.take i).foldl step ⟨doc, (P.foldl step ⟨doc, withheld⟩).withheld⟩) :=
    alike_foldl (fun b hb => List.mem_of_mem_take hb) (alike_after hrel ⟨doc, withheld⟩)
  rw [htake, List.foldl_append]
  exact ⟨alike_covered hal hmem, alike_answers hal hmem⟩

/-- THE FRAME, AS ONE EQUATION: where no row of `P` emits the kind a relation of a row of `A` names, the composition
of `P ++ A ++ S` holds the document's facts, then what `P` writes over the document, then what `A` alone writes over
the same document with the withheld kinds as they stand after `P`, then what `S` writes after both. What `A` alone
writes there is what `compose A` appends to the document (`compose_writes`, `writes_compose`). -/
theorem compose_frame {P A : List EachRule} (S : List EachRule) (hrel : ∀ b ∈ P, ∀ a ∈ A, b.row.emit ≠ a.relation)
    (withheld : List String) (doc : List Fact) :
    compose (P ++ A ++ S) withheld doc =
      doc ++ (writes P ⟨doc, withheld⟩ ++ writes A ⟨doc, (P.foldl step ⟨doc, withheld⟩).withheld⟩ ++
        writes S ((P ++ A).foldl step ⟨doc, withheld⟩)) := by
  have hA : writes A (P.foldl step ⟨doc, withheld⟩) = writes A ⟨doc, (P.foldl step ⟨doc, withheld⟩).withheld⟩ :=
    alike_writes (alike_after hrel ⟨doc, withheld⟩)
  rw [compose_writes, writes_append, writes_append, hA]

/-- THE FRAME WITH THE DOCUMENT'S OWN WITHHELD KINDS: where, besides, no row of `P` emits a kind a row of `A` reads,
what `A` writes inside the composition of `P ++ A ++ S` is what `A` alone writes over the same document with the
same withheld kinds. -/
theorem compose_frame_unread {P A : List EachRule} (S : List EachRule)
    (hrel : ∀ b ∈ P, ∀ a ∈ A, b.row.emit ≠ a.relation) (hread : ∀ b ∈ P, ∀ a ∈ A, b.row.emit ∉ a.reads)
    (withheld : List String) (doc : List Fact) :
    compose (P ++ A ++ S) withheld doc =
      doc ++ (writes P ⟨doc, withheld⟩ ++ writes A ⟨doc, withheld⟩ ++
        writes S ((P ++ A).foldl step ⟨doc, withheld⟩)) := by
  have hA : writes A (P.foldl step ⟨doc, withheld⟩) = writes A ⟨doc, withheld⟩ :=
    alike_writes (alike_after_unread hrel hread ⟨doc, withheld⟩)
  rw [compose_writes, writes_append, writes_append, hA]

/-! ## The text a row's answers carry by the row's stamp -/

/-- The read of a name that is none of the six fixed names is the rendering of the value the fact carries under
it. -/
theorem getV_unfixed {f : Fact} {n : String} (h : fixedNames.contains n = false) :
    f.getV n = (f.values.lookup n).bind Value.render := by
  unfold Fact.getV Fact.value?
  rw [ite_eq_right (by rw [h]; decide)]

/-- A lookup of a name in a list of values that starts with one value for each of some names, none of them the
name looked up, and goes on with a list that holds the name, finds what that second list holds. -/
theorem lookup_past_keys (ck : List String) (g : String → Value) (sv rest : List (String × Value)) {n : String}
    (hn : ck.contains n = false) {v : Value} (hs : sv.lookup n = some v) :
    (ck.map (fun k => (k, g k)) ++ sv ++ rest).lookup n = some v := by
  have hnot : n ∉ (ck.map (fun k => (k, g k))).map (·.1) := by
    intro hin
    obtain ⟨x, hx, hxn⟩ := List.mem_map.mp hin
    obtain ⟨k, hk, rfl⟩ := List.mem_map.mp hx
    have hkn : k = n := hxn
    rw [hkn] at hk
    have hc := List.contains_iff_mem.mpr hk
    rw [hn] at hc
    cases hc
  rw [List.append_assoc, lookup_append_right _ _ n hnot, List.lookup_append, hs, Option.some_or]

/-- The text a row's answers carry under a name by the row's stamp: none where the name is one of the six fixed
names or a key the row's answers copy, since an answer then reads the name elsewhere; else the rendering of the
stamp's first literal entry of that name, and none where the stamp has no such entry. -/
def EachRule.stamped (r : EachRule) (n : String) : Option String :=
  if fixedNames.contains n || (copiedKeys r.keys r.expects).contains n then none
  else ((stampValues r.stamp).lookup n).bind Value.render

/-- THE STAMP'S TEXT ON EVERY ANSWER: where a row's stamp gives a name a text (`EachRule.stamped`), every answer of
the row reads that text under the name, over any facts. The row's over-cap fact needs nothing more than a group's
answer does: it carries the copied keys' names, each with a null, and then the same stamp. -/
theorem answers_stamped {r : EachRule} {n l : String} (hs : r.stamped n = some l) {facts : List Fact} {a : Fact}
    (ha : a ∈ r.answers facts) : a.getV n = some l := by
  unfold EachRule.stamped at hs
  split at hs
  · cases hs
  · rename_i hc
    obtain ⟨hfix, hck⟩ := Bool.or_eq_false_iff.mp (Bool.eq_false_iff.mpr hc)
    obtain ⟨v, hv, hl⟩ := Option.bind_eq_some_iff.mp hs
    rw [getV_unfixed hfix]
    rcases mem_answers ha with ⟨g, -, rfl⟩ | rfl
    · have hlook : (answerOf r.row r.keys r.table r.stamp r.expects g).values.lookup n = some v :=
        lookup_past_keys (copiedKeys r.keys r.expects) (fun k => (g.outer.bind (·.value? k)).getD .null)
          (stampValues r.stamp) _ hck hv
      rw [hlook]
      exact hl
    · have hlook : (overCapFact r.row r.keys r.stamp r.expects).values.lookup n = some v :=
        lookup_past_keys (copiedKeys r.keys r.expects) (fun _ => .null) (stampValues r.stamp) _ hck hv
      rw [hlook]
      exact hl

/-- A row's stamp gives a name a text its answers read, and the text is not `l`. -/
def EachRule.StampsOther (r : EachRule) (n l : String) : Prop :=
  (r.stamped n).isSome = true ∧ r.stamped n ≠ some l

/-- Whether a row's stamp gives a name a text other than `l` is decided from the row. -/
instance EachRule.decStampsOther (r : EachRule) (n l : String) : Decidable (r.StampsOther n l) :=
  inferInstanceAs (Decidable ((r.stamped n).isSome = true ∧ r.stamped n ≠ some l))

/-- No answer of a row whose stamp gives a name a text other than `l` reads `l` under the name. -/
theorem answers_other {r : EachRule} {n l : String} (h : r.StampsOther n l) {facts : List Fact} {a : Fact}
    (ha : a ∈ r.answers facts) : a.getV n ≠ some l := by
  obtain ⟨hsome, hne⟩ := h
  obtain ⟨l', hl'⟩ := Option.isSome_iff_exists.mp hsome
  rw [answers_stamped hl' ha, ← hl']
  exact hne

/-! ## The frame of a run -/

/-- THE FRAME OF A RUN: where no row of `P` emits the kind a relation of a row of `A` names and the run of
`P ++ A ++ S` over a document is its composition, there is a run of `A` alone over the same document that is its
composition (`RunIs`, for the withheld kinds as they stand when the first row of `A` runs), whose facts stand in the
joined run in the same order, and every fact of the joined run is a fact of it or an answer of a row of `P` or of
`S`. -/
theorem run_frame {P A S : List EachRule} (hrel : ∀ b ∈ P, ∀ a ∈ A, b.row.emit ≠ a.relation)
    {doc run : List Fact} (hrun : RunIs (P ++ A ++ S) doc run) :
    ∃ run' : List Fact, RunIs A doc run' ∧ run'.Sublist run ∧
      ∀ o ∈ run, o ∈ run' ∨ ∃ b ∈ P ++ S, ∃ facts : List Fact, o ∈ b.answers facts := by
  obtain ⟨withheld, written, hseen, hrun⟩ := hrun
  rw [compose_frame S hrel, List.drop_left] at hrun
  refine ⟨written ++ writes A ⟨doc, (P.foldl step ⟨doc, withheld⟩).withheld⟩,
    ⟨(P.foldl step ⟨doc, withheld⟩).withheld, written, hseen, rfl⟩, ?_, ?_⟩
  · rw [hrun]
    exact (List.Sublist.refl written).append
      ((List.sublist_append_right _ _).trans (List.sublist_append_left _ _))
  · intro o ho
    rw [hrun] at ho
    rcases List.mem_append.mp ho with h | h
    · exact Or.inl (List.mem_append_left _ h)
    · rcases List.mem_append.mp h with h | h
      · rcases List.mem_append.mp h with h | h
        · obtain ⟨b, hb, fs, hfs⟩ := writes_answers P _ o h
          exact Or.inr ⟨b, List.mem_append_left _ hb, fs, hfs⟩
        · exact Or.inl (List.mem_append_right _ h)
      · obtain ⟨b, hb, fs, hfs⟩ := writes_answers S _ o h
        exact Or.inr ⟨b, List.mem_append_right _ hb, fs, hfs⟩

/-- THE FRAME OF A RUN, FOR AN ANSWER READ BY ITS STAMP: where, besides, the stamp of every row of `P` and of `S`
that emits the kind `k` gives the name `n` a text other than `l`, every fact of the joined run that is of the kind
`k` and reads `l` under `n` is a fact of the run of `A` alone. -/
theorem run_frame_stamped {P A S : List EachRule} (hrel : ∀ b ∈ P, ∀ a ∈ A, b.row.emit ≠ a.relation)
    {k n l : String} (hother : ∀ b ∈ P ++ S, b.row.emit = k → b.StampsOther n l)
    {doc run : List Fact} (hrun : RunIs (P ++ A ++ S) doc run) :
    ∃ run' : List Fact, RunIs A doc run' ∧ run'.Sublist run ∧
      ∀ o ∈ run, o.kind = k → o.getV n = some l → o ∈ run' := by
  obtain ⟨run', hrun', hsub, hback⟩ := run_frame hrel hrun
  refine ⟨run', hrun', hsub, fun o ho hk hn => ?_⟩
  rcases hback o ho with h | ⟨b, hb, fs, hfs⟩
  · exact h
  · exact absurd hn (answers_other (hother b hb ((answers_kind hfs).symm.trans hk)) hfs)

/-! ## The frame of rows among others

The scheduler's model (grammar/E1Sched.lean, `keyLt`) orders rows by stratum, then priority, then source order, so
the rows of one group need not run one after the other in a joined rule set. The statements below are of a list `T`
in any order, the rows of which that meet a test `own` are the list `T.filter own`. They ask of every other row of
`T`, wherever it stands, that it emit no kind a relation of an own row names and no kind an own row reads. -/

/-- WHAT OWN ROWS WRITE AMONG OTHERS: where the rows of `T` that meet `own` are rows of `A`, every other row of `T`
emits no kind a relation of a row of `A` names and no kind a row of `A` reads, and `A` reads two progresses alike:
what the own rows alone write over the second stands, in the same order, in what `T` writes over the first, and
every fact `T` writes over the first is one of those or an answer of another row of `T`. -/
theorem writes_among (own : EachRule → Bool) {A : List EachRule} (T : List EachRule)
    (hin : ∀ a ∈ T, own a = true → a ∈ A)
    (hout : ∀ b ∈ T, own b = false → ∀ a ∈ A, b.row.emit ≠ a.relation ∧ b.row.emit ∉ a.reads)
    {p q : Progress} (h : ReadAlike A p q) :
    (writes (T.filter own) q).Sublist (writes T p) ∧
      ∀ x ∈ writes T p, x ∈ writes (T.filter own) q ∨
        ∃ b ∈ T, own b = false ∧ ∃ facts : List Fact, x ∈ b.answers facts := by
  induction T generalizing p q with
  | nil =>
    rw [List.filter_nil, writes_nil, writes_nil]
    exact ⟨List.Sublist.refl _, fun x hx => by cases hx⟩
  | cons b rest ih =>
    have hin' : ∀ a ∈ rest, own a = true → a ∈ A := fun a ha => hin a (List.mem_cons_of_mem b ha)
    have hout' : ∀ c ∈ rest, own c = false → ∀ a ∈ A, c.row.emit ≠ a.relation ∧ c.row.emit ∉ a.reads :=
      fun c hc => hout c (List.mem_cons_of_mem b hc)
    cases hk : own b with
    | true =>
      have hb : b ∈ A := hin b List.mem_cons_self hk
      obtain ⟨hs, hback⟩ := ih hin' hout' (alike_step h hb)
      rw [List.filter_cons_of_pos hk, writes_cons b rest p, writes_cons b (rest.filter own) q,
        alike_writes_one h hb]
      refine ⟨(List.Sublist.refl _).append hs, fun x hx => ?_⟩
      rcases List.mem_append.mp hx with h1 | h1
      · exact Or.inl (List.mem_append_left _ h1)
      · rcases hback x h1 with h2 | ⟨c, hc, hkc, fs, hfs⟩
        · exact Or.inl (List.mem_append_right _ h2)
        · exact Or.inr ⟨c, List.mem_cons_of_mem b hc, hkc, fs, hfs⟩
    | false =>
      obtain ⟨hs, hback⟩ := ih hin' hout' (alike_step_other h (hout b List.mem_cons_self hk))
      rw [List.filter_cons_of_neg (by rw [hk]; decide), writes_cons b rest p]
      refine ⟨hs.trans (List.sublist_append_right _ _), fun x hx => ?_⟩
      rcases List.mem_append.mp hx with h1 | h1
      · cases hc : b.covered p.withheld with
        | true =>
          rw [writes_one_covered hc] at h1
          cases h1
        | false =>
          rw [writes_one_uncovered hc] at h1
          exact Or.inr ⟨b, List.mem_cons_self, hk, p.facts, h1⟩
      · rcases hback x h1 with h2 | ⟨c, hc, hkc, fs, hfs⟩
        · exact Or.inl h2
        · exact Or.inr ⟨c, List.mem_cons_of_mem b hc, hkc, fs, hfs⟩

/-- THE FRAME OF A RUN, FOR ROWS AMONG OTHERS: where every row of `T` that does not meet `own` emits no kind a
relation of an own row names and no kind an own row reads, and the run of `T` over a document is its composition,
there is a run of the own rows alone over the same document that is its composition (`RunIs`, for the same withheld
kinds), whose facts stand in the run of `T` in the same order, and every fact of the run of `T` is a fact of it or
an answer of another row of `T`. -/
theorem run_among (own : EachRule → Bool) {T : List EachRule}
    (hout : ∀ b ∈ T, own b = false → ∀ a ∈ T.filter own, b.row.emit ≠ a.relation ∧ b.row.emit ∉ a.reads)
    {doc run : List Fact} (hrun : RunIs T doc run) :
    ∃ run' : List Fact, RunIs (T.filter own) doc run' ∧ run'.Sublist run ∧
      ∀ o ∈ run, o ∈ run' ∨ ∃ b ∈ T, own b = false ∧ ∃ facts : List Fact, o ∈ b.answers facts := by
  obtain ⟨withheld, written, hseen, hrun⟩ := hrun
  obtain ⟨hs, hback⟩ := writes_among own T (fun a ha hk => List.mem_filter.mpr ⟨ha, hk⟩) hout
    (alike_refl (T.filter own) ⟨doc, withheld⟩)
  refine ⟨written ++ writes (T.filter own) ⟨doc, withheld⟩, ⟨withheld, written, hseen, rfl⟩, ?_, ?_⟩
  · rw [hrun]
    exact (List.Sublist.refl written).append hs
  · intro o ho
    rw [hrun] at ho
    rcases List.mem_append.mp ho with h | h
    · exact Or.inl (List.mem_append_left _ h)
    · rcases hback o h with h1 | h1
      · exact Or.inl (List.mem_append_right _ h1)
      · exact Or.inr h1

/-- THE FRAME OF A RUN, FOR ROWS AMONG OTHERS AND AN ANSWER READ BY ITS STAMP: where, besides, the stamp of every
other row of `T` that emits the kind `k` gives the name `n` a text other than `l`, every fact of the run of `T` that
is of the kind `k` and reads `l` under `n` is a fact of the run of the own rows alone. -/
theorem run_among_stamped (own : EachRule → Bool) {T : List EachRule}
    (hout : ∀ b ∈ T, own b = false → ∀ a ∈ T.filter own, b.row.emit ≠ a.relation ∧ b.row.emit ∉ a.reads)
    {k n l : String} (hother : ∀ b ∈ T, own b = false → b.row.emit = k → b.StampsOther n l)
    {doc run : List Fact} (hrun : RunIs T doc run) :
    ∃ run' : List Fact, RunIs (T.filter own) doc run' ∧ run'.Sublist run ∧
      ∀ o ∈ run, o.kind = k → o.getV n = some l → o ∈ run' := by
  obtain ⟨run', hrun', hsub, hback⟩ := run_among own hout hrun
  refine ⟨run', hrun', hsub, fun o ho hk hn => ?_⟩
  rcases hback o ho with h | ⟨b, hb, hkb, fs, hfs⟩
  · exact h
  · exact absurd hn (answers_other (hother b hb hkb ((answers_kind hfs).symm.trans hk)) hfs)

/-! ## The conditions on a document, from longer lists to shorter ones -/

/-- Every row of `A` is a row of `P ++ A ++ S`. -/
theorem mem_joined (P : List EachRule) {A : List EachRule} (S : List EachRule) : ∀ a ∈ A, a ∈ P ++ A ++ S :=
  fun _ ha => List.mem_append_left S (List.mem_append_right P ha)

/-- The fill written of a list of member lookups is written of any lookups of that list. -/
theorem fillWritten_sub {ms ms' : List Member} {doc : List Fact} (hsub : ∀ m ∈ ms, m ∈ ms')
    (h : FillWritten ms' doc) : FillWritten ms doc :=
  fun m hm => h m (hsub m hm)

/-- The condition on a document under a list of rows and a list of member lookups holds under any rows of the first
list and any lookups of the second. -/
theorem documentCondition_sub {rs rs' : List EachRule} {ms ms' : List Member} {doc : List Fact}
    (hr : ∀ r ∈ rs, r ∈ rs') (hm : ∀ m ∈ ms, m ∈ ms') (h : DocumentCondition rs' ms' doc) :
    DocumentCondition rs ms doc :=
  ⟨fun f hf r hrr => h.no_answer_kind f hf r (hr r hrr), fun m hmm => h.asker_once m (hm m hmm)⟩

end Assure.RuleSet
