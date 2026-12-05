import profiles.RuleSetFill

/-! The check of a run: the three things a statement over profiles/RuleSetFill.lean takes of a written document and
a run, decided as one truth value at a handed list of withheld kinds, and the one theorem that a true check gives
them. Of any rule set and any member lookups; it changes nothing in profiles/RuleSet.lean or
profiles/RuleSetFill.lean. It adds no notion of a run: `modelRun`, the one list it defines, is the right side of
`RunIsFilled`'s equation with the list of withheld kinds named, and `runIsFilled_iff` holds of it by unfolding alone.

A statement over `RunIsFilled` takes, beside what it takes of a customer's system, three things of the written
document and the run: the written document is valid for its kinds (`WrittenValid`), it meets the document's
condition (`DocumentCondition`), and the run is the written document followed by what the composition appends to
the model's fill of it (`RunIsFilled`). The first two are decided from the document and the term. The third says
"for some list of withheld kinds", and Lean has no decision of it as it stands; with the list handed in it is an
equation between two lists of facts, and that is decided.

Here: the two conditions' decision (`instDecidableWrittenValid`, `instDecidableDocumentCondition`, the second by
`documentCondition_iff`); the model's run at three values handed in, a list of gap kinds, a cap and a list of
withheld kinds (`modelRun`, `runIsFilled_iff`); THE CHECK (`checkRunFilled`), the conjunction of the two conditions
and the equation of the run with the model's run; that it reads true exactly where the three hold with the handed
list as the witness (`checkRunFilled_iff`); THE THEOREM (`checkRunFilled_sound`): a true check gives `WrittenValid`,
`DocumentCondition` and `RunIsFilled`; and that, where the written document meets the two conditions and every row
reads a kind of the handed list of withheld kinds, the check reads true of the written document taken as the run
(`checkRunFilled_written_alone`).

THE THREE VALUES HANDED IN ARE HINTS, AND WHO IS TRUSTED FOR THEM IS A PROFILE'S MATTER, NOT THE CHECK'S. The
theorem gives `RunIsFilled` at the gap kinds and the cap handed in, and at no others. A profile's theorem that is
stated for every list of gap kinds and every cap can be taken at a true check whatever the hints: for such a theorem
a hint that is off can make the check read false, or true of a run in which no row wrote
(`checkRunFilled_written_alone`), and cannot make a true check stand under a wrong answer. A profile whose theorem
takes a hypothesis about the gaps or the cap must be handed them by something it trusts.

WHAT A TRUE CHECK SAYS: of this written document and this run, at the values handed in, the document meets the two
conditions and the run is the document as written and then what the model's composition appends to the model's
fill of it. WHAT IT DOES NOT SAY: that the run is what the evaluator wrote, or the document what the makers wrote.
The reading of a run's two files into terms is a program's, held by no gate, and no part of this file. Nor does it
say that the run holds an answer (`checkRunFilled_written_alone`), or anything of another document or of the
evaluator. Where the check reads false, nothing follows: a hint may be off, a condition on the document may fail, or
the run may be one the model does not give (profiles/RuleSet.lean names what of a rule set stands between its runs
and its composition; profiles/RuleSetFill.lean and grammar/OpsLookup.lean name what the model's fill leaves out).

NOT ESTABLISHED HERE: that the check reads true of any run of the evaluator; that Lean's kernel can decide it of a
given document and run within the gate's limits (the kernel's own reduction does not run a row that meets a
comparison line, whose bound is read by `String.toInt?`: grammar/Ops.lean, `Predicate.bound?`); and that a program
made from `checkRunFilled` computes it. The work that would establish the first, of one run: a proof of the check at
that run's terms which the kernel accepts and, for the terms to be the run's, a gate that holds the reading of its
two files. That it reads true, at some hints, of every run the evaluator completes is no less than `RunIsFilled` of
those runs, whose work profiles/RuleSetFill.lean names. The work that would establish the second: such a proof at
given terms, by a tactic and under options the gate allows. No work in this tree would establish the third: it
rests on Lean's compiler or interpreter, and a program's output is evidence and no theorem. No claim's line names
this file and no requirement leans on it. -/

namespace Assure.RuleSet

open Assure.Ops

/-! ## The two conditions, decided -/

/-- `WrittenValid` is decided of a document and declarations given as terms: it is a definition, and the decision is
the one Lean has of its body. -/
instance instDecidableWrittenValid (decls : List KindDecl) (written : List Fact) :
    Decidable (WrittenValid decls written) :=
  inferInstanceAs (Decidable (∀ f ∈ written, ∀ k ∈ decls, kindOf decls f = some k → f.valid k = true))

/-- The document's condition is its two clauses, as profiles/RuleSet.lean writes them. -/
theorem documentCondition_iff (rules : List EachRule) (members : List Member) (doc : List Fact) :
    DocumentCondition rules members doc ↔
      (∀ f ∈ doc, ∀ r ∈ rules, f.kind ≠ r.row.emit) ∧
      (∀ m ∈ members, (doc.filter (fun f => f.kind == m.asker)).Pairwise
        (fun f g => ¬ ∀ o ∈ m.identity, ∃ s : String, f.getV o = some s ∧ g.getV o = some s)) :=
  ⟨fun h => ⟨h.no_answer_kind, h.asker_once⟩, fun h => ⟨h.1, h.2⟩⟩

/-- `DocumentCondition` is decided of a document, a rule set and member lookups given as terms: each clause as it
is written, the second with its "some text" over the value a fact reads under a name. -/
instance instDecidableDocumentCondition (rules : List EachRule) (members : List Member) (doc : List Fact) :
    Decidable (DocumentCondition rules members doc) :=
  decidable_of_iff _ (documentCondition_iff rules members doc).symm

/-! ## The model's run and the check -/

/-- THE MODEL'S RUN AT THE VALUES HANDED IN: the written document, then what the composition of the rows, with the
handed kinds withheld, appends to the model's fill of the written document at the handed gap kinds and cap. It is
the right side of `RunIsFilled`'s equation with the list of withheld kinds named. -/
def modelRun (rules : List EachRule) (gaps : List GapKind) (members : List Member)
    (cap : Nat) (withheld : List String) (written : List Fact) : List Fact :=
  written ++ (compose rules withheld (seenByModel gaps members cap written)).drop
    (seenByModel gaps members cap written).length

/-- `RunIsFilled` says that the run is the model's run for some list of withheld kinds: the two unfold to one
proposition. -/
theorem runIsFilled_iff (rules : List EachRule) (gaps : List GapKind)
    (members : List Member) (cap : Nat) (written run : List Fact) :
    RunIsFilled rules gaps members cap written run ↔
      ∃ withheld : List String, run = modelRun rules gaps members cap withheld written :=
  Iff.rfl

/-- THE CHECK of a written document and a run against a rule set, its member lookups and its kinds' declarations, at
three values handed in: the written document is valid for its kinds, it meets the document's condition, and the run
is the model's run at those values. One truth value, computed from terms alone. -/
def checkRunFilled (rules : List EachRule) (members : List Member) (decls : List KindDecl) (gaps : List GapKind)
    (cap : Nat) (withheld : List String) (written run : List Fact) : Bool :=
  decide (WrittenValid decls written) && decide (DocumentCondition rules members written) &&
    decide (run = modelRun rules gaps members cap withheld written)

/-- The check reads true exactly where the two conditions hold and the run is the model's run at the values handed
in: it is no stronger and no weaker than the three with the list of withheld kinds named. -/
theorem checkRunFilled_iff (rules : List EachRule) (members : List Member) (decls : List KindDecl)
    (gaps : List GapKind) (cap : Nat) (withheld : List String) (written run : List Fact) :
    checkRunFilled rules members decls gaps cap withheld written run = true ↔
      WrittenValid decls written ∧ DocumentCondition rules members written ∧
        run = modelRun rules gaps members cap withheld written := by
  simp only [checkRunFilled, Bool.and_eq_true, decide_eq_true_eq, and_assoc]

/-- THE THEOREM: a true check gives the three things a statement over `RunIsFilled` takes of the written document
and the run, at the gap kinds and the cap handed in. The witness of `RunIsFilled` is the handed list of withheld
kinds. -/
theorem checkRunFilled_sound {rules : List EachRule} {members : List Member} {decls : List KindDecl}
    {gaps : List GapKind} {cap : Nat} {withheld : List String} {written run : List Fact}
    (h : checkRunFilled rules members decls gaps cap withheld written run = true) :
    WrittenValid decls written ∧ DocumentCondition rules members written ∧
      RunIsFilled rules gaps members cap written run :=
  let ⟨hvalid, hdoc, hrun⟩ := (checkRunFilled_iff rules members decls gaps cap withheld written run).mp h
  ⟨hvalid, hdoc, (runIsFilled_iff rules gaps members cap written run).mpr ⟨withheld, hrun⟩⟩

/-! ## A true check of a run in which no row wrote -/

/-- A row that reads a withheld kind still reads one where more kinds are withheld. -/
theorem EachRule.covered_append (r : EachRule) (withheld more : List String) (h : r.covered withheld = true) :
    r.covered (withheld ++ more) = true := by
  unfold EachRule.covered at h ⊢
  rw [List.any_eq_true] at h ⊢
  obtain ⟨k, hk, hc⟩ := h
  exact ⟨k, hk, by simp only [List.contains_append, hc, Bool.true_or]⟩

/-- Where every row reads a kind that is withheld as the run begins, the rows write nothing. -/
theorem foldl_step_covered : ∀ (rules : List EachRule) (p : Progress),
    (∀ r ∈ rules, r.covered p.withheld = true) → (rules.foldl step p).facts = p.facts
  | [], _, _ => rfl
  | r :: rest, p, h => by
    have hr : r.covered p.withheld = true := h r (List.mem_cons_self ..)
    have hstep : step p r = ⟨p.facts, p.withheld ++ [r.row.emit]⟩ := by simp only [step, hr, ite_true]
    rw [List.foldl_cons, hstep]
    exact foldl_step_covered rest ⟨p.facts, p.withheld ++ [r.row.emit]⟩
      (fun q hq => q.covered_append p.withheld [r.row.emit] (h q (List.mem_cons_of_mem _ hq)))

/-- Where every row reads a kind of the handed list, the model's run at that list is the written document alone. -/
theorem modelRun_written_alone (rules : List EachRule) (gaps : List GapKind)
    (members : List Member) (cap : Nat) (withheld : List String) (written : List Fact)
    (hcov : ∀ r ∈ rules, r.covered withheld = true) :
    modelRun rules gaps members cap withheld written = written := by
  unfold modelRun compose
  rw [foldl_step_covered rules ⟨seenByModel gaps members cap written, withheld⟩ hcov, List.drop_length,
    List.append_nil]

/-- A HINT CAN MAKE THE CHECK TRUE OF THE WRITTEN DOCUMENT TAKEN AS THE RUN, in which no row wrote: where the
written document meets the two conditions and every row reads a kind of the handed list of withheld kinds, the
check reads true of the written document taken as the run. Such a list stands only where every row reads a kind.
So a true check does not say that the run holds an answer; a statement that reads an answer reads it from the
run. -/
theorem checkRunFilled_written_alone (rules : List EachRule) (members : List Member) (decls : List KindDecl)
    (gaps : List GapKind) (cap : Nat) (withheld : List String) (written : List Fact)
    (hvalid : WrittenValid decls written) (hdoc : DocumentCondition rules members written)
    (hcov : ∀ r ∈ rules, r.covered withheld = true) :
    checkRunFilled rules members decls gaps cap withheld written written = true :=
  (checkRunFilled_iff rules members decls gaps cap withheld written written).mpr
    ⟨hvalid, hdoc, (modelRun_written_alone rules gaps members cap withheld written hcov).symm⟩

end Assure.RuleSet
