import profiles.RuleSetRun
import profiles.PgDeclaredSuperuserRules

/-! What lets Lean's kernel run the served rule set of kernel/profiles/pg-declared/superuser
(profiles/PgDeclaredSuperuserRules.lean) over a document given as a term, for the files that show a statement of
that rule set at given documents. Nothing here is a hypothesis or a conclusion of the profile's statement.

Three rows of the rule set hold `cmp` lines: `rule1`, the release row, and `rule3` and `rule4`, the rows on an empty
name and on a long name. A `cmp` line's bound is read by `String.toInt?` (grammar/Ops.lean, `Predicate.bound?`),
which the kernel's own reduction does not unfold, so the kernel's decision (`decide +kernel`) cannot run a row that
meets such a line. Over a document on which each of those three rows answers as the last line of its table alone
would, the composition of the rows is the composition with the three cut to that line (`compose_cut`), and that one
the kernel can decide. That a row answers so over a given document is shown where the document is given.

Beside it, two steps that turn a hypothesis of the statement into checks the kernel decides from a document:
`condition_of_checks` for the document's condition and `seen_of_check` for the document as the rows see it. -/

namespace Assure.PgDeclaredSuperuserCut

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserRules

/-! ## The composition with three rows cut -/

/-- A row cut to the last line of its table, every other column and parameter as it stands. -/
def lastLine (r : EachRule) : EachRule :=
  { r with table := ⟨r.table.rows.drop (r.table.rows.length - 1)⟩ }

/-- The rule set's rows with the three rows that hold `cmp` lines, the release row and the two rows on a name's
length, each cut to its last line. -/
def cutRules : List EachRule :=
  [rule0, lastLine rule1, rule2, lastLine rule3, lastLine rule4] ++ rules.drop 5

/-- With no kind withheld a row is not covered: its answers join the run's facts. -/
theorem step_none (fs : List Fact) (r : EachRule) : step ⟨fs, []⟩ r = ⟨fs ++ r.answers fs, []⟩ :=
  step_uncovered (List.any_eq_false.2 (fun _ _ h => Bool.false_ne_true h))

/-- A row answers alike over two lists of facts that hold the same facts of its relation's kind. -/
theorem answers_same {r : EachRule} {fs gs : List Fact}
    (h : fs.filter (fun f => f.kind == r.relation) = gs.filter (fun f => f.kind == r.relation)) :
    r.answers fs = r.answers gs := by
  unfold EachRule.answers
  rw [h]

/-- A row's answers do not change where the answers of a row that emits another kind than its relation's are joined
after the facts. -/
theorem answers_append (r q : EachRule) (fs more : List Fact) (h : q.row.emit ≠ r.relation) :
    r.answers (fs ++ q.answers more) = r.answers fs := by
  have hnil : (q.answers more).filter (fun f => f.kind == r.relation) = [] :=
    List.filter_eq_nil_iff.2 (fun a ha hk => h ((answers_kind ha).symm.trans (beq_iff_eq.1 hk)))
  exact answers_same (by rw [List.filter_append, hnil, List.append_nil])

/-- Over a document where each of the three cut rows answers as its last line alone would, the rule set's
composition with no kind withheld is the cut rows'. -/
theorem compose_cut {doc : List Fact} (h1 : rule1.answers doc = (lastLine rule1).answers doc)
    (h3 : rule3.answers doc = (lastLine rule3).answers doc) (h4 : rule4.answers doc = (lastLine rule4).answers doc) :
    compose rules [] doc = compose cutRules [] doc := by
  have e : List.foldl step ⟨doc, []⟩ (rules.take 5) =
      List.foldl step ⟨doc, []⟩ [rule0, lastLine rule1, rule2, lastLine rule3, lastLine rule4] := by
    show List.foldl step ⟨doc, []⟩ [rule0, rule1, rule2, rule3, rule4] = _
    simp only [List.foldl_cons, List.foldl_nil, step_none]
    rw [answers_append rule1 rule0 _ _ (by decide), h1, answers_append (lastLine rule1) rule0 _ _ (by decide),
      answers_append rule3 rule2 _ _ (by decide), answers_append rule3 (lastLine rule1) _ _ (by decide),
      answers_append rule3 rule0 _ _ (by decide), h3, answers_append (lastLine rule3) rule2 _ _ (by decide),
      answers_append (lastLine rule3) (lastLine rule1) _ _ (by decide),
      answers_append (lastLine rule3) rule0 _ _ (by decide),
      answers_append rule4 (lastLine rule3) _ _ (by decide), answers_append rule4 rule2 _ _ (by decide),
      answers_append rule4 (lastLine rule1) _ _ (by decide), answers_append rule4 rule0 _ _ (by decide), h4,
      answers_append (lastLine rule4) (lastLine rule3) _ _ (by decide),
      answers_append (lastLine rule4) rule2 _ _ (by decide),
      answers_append (lastLine rule4) (lastLine rule1) _ _ (by decide),
      answers_append (lastLine rule4) rule0 _ _ (by decide)]
  have hsplit : ∀ rs : List EachRule, compose (rs ++ rules.drop 5) [] doc =
      (List.foldl step (List.foldl step ⟨doc, []⟩ rs) (rules.drop 5)).facts :=
    fun rs => congrArg Progress.facts (List.foldl_append ..)
  exact (hsplit (rules.take 5)).trans ((congrArg (fun p => (List.foldl step p (rules.drop 5)).facts) e).trans
    (hsplit _).symm)

/-! ## Two hypotheses as checks -/

/-- The document's condition holds where two checks decided from the document do: no fact is of a kind a row emits,
and any two facts of one asking kind read different texts on some identity operand. -/
theorem condition_of_checks {doc : List Fact} (hkind : ∀ f ∈ doc, ∀ r ∈ rules, f.kind ≠ r.row.emit)
    (honce : ∀ m ∈ members, (doc.filter (fun f => f.kind == m.asker)).Pairwise
      (fun f g => ∃ o ∈ m.identity, f.getV o ≠ g.getV o)) : DocumentCondition rules members doc where
  no_answer_kind := hkind
  asker_once := fun m hm => (honce m hm).imp (fun ⟨o, ho, hne⟩ hall =>
    let ⟨_, hf, hg⟩ := hall o ho
    hne (hf.trans hg.symm))

/-- A document is a written one as the rows see it where the two are of one length and each fact the rows see is
its written fact with further values after the written fact's own. -/
theorem seen_of_check {written doc : List Fact} (hlen : written.length = doc.length)
    (h : ∀ p ∈ written.zip doc, p.2 = { p.1 with values := p.1.values ++ p.2.values.drop p.1.values.length }) :
    SeenDocument written doc :=
  ⟨hlen, fun p hp => ⟨_, h p hp⟩⟩

end Assure.PgDeclaredSuperuserCut
