import profiles.PgDeclaredSu1Filled
import profiles.RuleSetCheck

/-! The first profile's theorem at a true check: declared PostgreSQL, the requirement SU-1. The corollary of
profiles/PgDeclaredSu1Filled.lean (`su1_reading_true_filled`) takes, beside its three hypotheses about a customer's
system, three things of the written document and the run: that the document is valid for its kinds, that it meets
the document's condition, and that the run is the model's run. The check of profiles/RuleSetCheck.lean
(`checkRunFilled`) decides the three as one truth value, at three values handed in. Here the corollary is taken at a
true check: `su1_reading_true_at_check`, whose hypotheses are the check's truth and the three about a customer's
server and the makers' facts, and none about the evaluator. The check's truth is a proposition and a hypothesis to
be proved: a program that prints true does not prove it.

THE RULE SET IS THE PRINTED TERM. `rules`, `members`, `makerKinds` and `answerKinds` are the terms of
profiles/PgDeclaredSuperuserRules.lean, and the statement is of them: a check made at another rule set gives
nothing here. The theorem beneath the corollary reads that term row by row (profiles/PgDeclaredSu1Proof.lean);
what the corollary's own steps take of it is decided where the corollary stands (`members_declared_once`,
`identity_unfilled`, `reads_unfilled`).

NOBODY IS TRUSTED FOR THE THREE VALUES HANDED TO THE CHECK, IN THIS STATEMENT. The corollary is stated for every
list of gap kinds and every cap, and its hypothesis on the run asks only that some list of withheld kinds make the
run the model's. So the statement here binds all three universally. A value that is off can make the check read
false, or true of a run that holds no answer: with every kind the rows read handed as withheld, the check reads true
of the written document taken as the run, which answers nothing (`check_true_of_no_answer`). It cannot make a true
check stand under a wrong answer, since the answer is read from the run and the statement holds at every value. This
is the corollary's property, and so this statement's, and no property of the check.

WHAT THE STATEMENT LEAVES UNPROVED: the check's truth, its first hypothesis, which is proved here of no run that
answers; the roles view's premise (`RoleView`), the collector's step (`Collected`) and the makers' facts being true
of the snapshot and the declaration (`FactsTrue`), its three other hypotheses; and, outside Lean, that the two terms
handed as the written document and the run are the run's two files, which is a program's reading, held by no gate,
and that the word a claim carries is the word the run answers.

NOT ESTABLISHED HERE: that the check reads true of any run of the evaluator; that Lean's kernel can decide it of a
document and a run within the gate's limits; and that a program made from the check computes it. The work that
would establish each is named in profiles/RuleSetCheck.lean. No claim's line names this file and no requirement
leans on it. -/

namespace Assure.PgDeclaredSu1

open Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserRules

/-- THE FIRST PROFILE'S THEOREM AT A TRUE CHECK: for every server, snapshot, declaration, written document and run,
and every list of gap kinds, cap and list of withheld kinds, where the check of the written document and the run
against the printed rule set, its member lookups and the kinds of the group's two kinds files reads true at those
three, under the roles view's premise, the collector's step and the written document's facts true of the snapshot
and the declaration: where the run answers `holds`, the role catalog's own rows store the superuser attribute as
true for exactly the declared administrators and for no declared application; and where it answers `fails`, that
sentence is false of the catalog's own rows. It is `su1_reading_true_filled` with `WrittenValid`,
`DocumentCondition` and `RunIsFilled` given by the check (`checkRunFilled_sound`). -/
theorem su1_reading_true_at_check (srv : Server) (snap : Snapshot) (decl : Declaration) (written run : List Fact)
    (gaps : List GapKind) (cap : Nat) (withheld : List String)
    (hcheck : checkRunFilled rules members (makerKinds ++ answerKinds) gaps cap withheld written run = true)
    (hview : RoleView srv) (hcol : Collected srv snap) (htrue : FactsTrue snap decl written) :
    (Answers run "holds" → Su1Stored srv decl) ∧ (Answers run "fails" → ¬ Su1Stored srv decl) :=
  let ⟨hvalid, hdoc, hrun⟩ := checkRunFilled_sound hcheck
  su1_reading_true_filled srv snap decl written run gaps cap hview hcol htrue hvalid hdoc hrun

/-! ## A true check of a run that holds no answer -/

/-- A row of the printed rule set emits the kind an answer to the obligation is of. -/
theorem obligation_emitted : ∃ r ∈ rules, r.row.emit = "pda.obligation" := by
  decide

/-- A written document that meets the document's condition answers the obligation with no word: the condition
refuses a fact of a kind a row emits, and a row emits the kind an answer is of. -/
theorem written_answers_nothing {written : List Fact} (hdoc : DocumentCondition rules members written)
    (w : String) : ¬ Answers written w :=
  fun ⟨o, ho, hk, _⟩ =>
    let ⟨r, hr, he⟩ := obligation_emitted
    hdoc.no_answer_kind o ho r hr (hk.trans he.symm)

/-- Every row of the printed rule set reads a kind of the list of all the kinds its rows read. -/
theorem rows_covered : ∀ r ∈ rules, r.covered (rules.flatMap (fun r => r.reads)) = true := by
  decide

/-- A HINT CAN MAKE THE CHECK TRUE OF A RUN THAT HOLDS NO ANSWER: for every written document that is valid for the
kinds of the group's two kinds files and meets the document's condition, and every list of gap kinds and cap, with
every kind the rows read handed as withheld the check reads true of the written document taken as the run, and that
run answers the obligation with no word. So the check's truth alone decides nothing of the sentence;
`su1_reading_true_at_check` reads the answer from the run. -/
theorem check_true_of_no_answer (written : List Fact) (gaps : List GapKind) (cap : Nat)
    (hvalid : WrittenValid (makerKinds ++ answerKinds) written)
    (hdoc : DocumentCondition rules members written) :
    checkRunFilled rules members (makerKinds ++ answerKinds) gaps cap (rules.flatMap (fun r => r.reads))
        written written = true ∧
      ∀ w : String, ¬ Answers written w :=
  ⟨checkRunFilled_written_alone rules members (makerKinds ++ answerKinds) gaps cap _ written hvalid hdoc
      rows_covered,
    written_answers_nothing hdoc⟩

end Assure.PgDeclaredSu1
