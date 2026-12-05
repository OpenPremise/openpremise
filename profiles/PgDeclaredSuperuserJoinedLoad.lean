import profiles.PgDeclaredSuperuserJoined
import grammar.OpsFoldPart

/-! What the model's own checks say of the joined rule set of the declared PostgreSQL profile's two groups, in the
run's order (profiles/PgDeclaredSuperuserJoined.lean, `joinedRun`), with the two groups' member lookups and kind
lists joined in the order of the groups' names: statements over the printed terms alone, each decided by the
kernel. They are the statements profiles/PgDeclaredSuperuserLoad.lean makes of the first group's thirteen rows,
made here of the thirty-three joined rows; beside them, that the two groups' words files print the same term
(`words_same`), so the second group's words are the joined set's words, and that the second group's member lookups
are the memberships of its lookups (`members24_of_lookups`).

THE MAIN THEOREM, IN ONE SENTENCE: were `reads_earlier` false, a row of the joined run would read a kind that no
maker declares and no row before it emits, so the run's order would leave that row's relation unwritten when it runs.

NOT ESTABLISHED HERE: that either printed term is what the evaluator's load decodes from its group's files; that
the evaluator joins the two groups' rows, lookups and kind lists as written here, or how it treats an answer kind
both groups declare; that the evaluator schedules the rows in the run's order (the scheduler's model's order is
decided in profiles/PgDeclaredSuperuserJoined.lean); what any requirement's answer means. -/

namespace Assure.PgDeclaredSuperuserJoinedLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserJoined

/-- Every joined row passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ joinedRun, r.row.valid = true := by decide

/-- Every joined row is of the fourteenth operator, and its cap column is the cap its answers are read with. -/
theorem rows_each : ∀ r ∈ joinedRun, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

/-- Each joined row's relation is of a kind the row reads, and a kind one of the joined kind lists declares. -/
theorem relations_declared :
    ∀ r ∈ joinedRun, r.relation ∈ r.reads ∧
      r.relation ∈ (joinedMakerKinds ++ joinedAnswerKinds).map (fun k => k.kind) := by decide

/-- Each joined row emits a kind the joined answer kinds declare and the joined makers' kinds do not. -/
theorem emits_answers :
    ∀ r ∈ joinedRun, r.row.emit ∈ joinedAnswerKinds.map (fun k => k.kind) ∧
      r.row.emit ∉ joinedMakerKinds.map (fun k => k.kind) := by
  decide

/-- Each key field of a joined row is an operand of the row's relation's kind in the joined kind lists. -/
theorem keys_declared :
    ∀ r ∈ joinedRun, ∀ ik ∈ r.keys, ∃ k ∈ joinedMakerKinds ++ joinedAnswerKinds, k.kind = r.relation ∧
      ik.field.name ∈ k.operands.map (fun o => o.name) := by decide

/-- No copied key or stamp field of a joined row is named `word` or `missing` (the form's `AnswerNamesDistinct`). -/
theorem answer_names :
    ∀ r ∈ joinedRun, "word" ∉ answerLeadNames r.keys r.stamp r.expects ∧
      "missing" ∉ answerLeadNames r.keys r.stamp r.expects := by decide

/-- THE FOLD RULE: a joined row that folds answers (its expected list is not empty) carries the table of the words
file's order, a word's row for each word from rank 1; and, the rank set aside, the model's part table of that order
(grammar/OpsFoldPart.lean, `partTable`), as the load holds a fold to it. -/
theorem fold_tables :
    ∀ r ∈ joinedRun, r.expects ≠ [] →
      r.table.rows = Fold.rowsFrom 1 Assure.PgDeclaredSuperuser24Rules.words.order ∧
      r.table.rows.map (fun l => (l.«when», l.outcome, l.reason_ref)) =
        (Fold.partTable Assure.PgDeclaredSuperuser24Rules.words.noCase
          Assure.PgDeclaredSuperuser24Rules.words.order).rows.map (fun l => (l.«when», l.outcome, l.reason_ref)) := by
  decide

/-- Each expected entry of a joined fold names a joined row that emits the kind the fold reads, with that row's
whole stamp. -/
theorem expects_named :
    ∀ r ∈ joinedRun, ∀ e ∈ r.expects, ∃ r' ∈ joinedRun, r'.row.rule_id = e.rule_id ∧ r'.row.emit = r.relation ∧
      e.stamp = r'.stamp.entries.filterMap (fun en => en.literal.map (fun l => (en.out.name, l))) := by decide

/-- No joined row reads its own emit kind, and a joined row reads only the joined makers' kinds or the emit kind of
a row before it in the run's order. -/
theorem reads_earlier :
    ∀ i < joinedRun.length, ∀ r, joinedRun[i]? = some r → ∀ k ∈ r.reads,
      k ∈ joinedMakerKinds.map (fun d => d.kind) ∨
        ∃ j < i, (joinedRun[j]?.map (fun r' => r'.row.emit)) = some k := by
  intro i hi r hr k hk
  have key : ∀ i < joinedRun.length, ∀ k ∈ ((joinedRun[i]?.map (fun r => r.reads)).getD []),
      k ∈ joinedMakerKinds.map (fun d => d.kind) ∨
        ∃ j < i, (joinedRun[j]?.map (fun r' => r'.row.emit)) = some k := by decide
  exact key i hi k (by simpa [hr] using hk)

/-- The second group's words file's order is one the model admits for a fold (grammar/OpsFold.lean, `OrderAdmits`),
and its no-case word does not read holds. -/
theorem order_admits :
    Fold.OrderAdmits Assure.PgDeclaredSuperuser24Rules.words ∧
      Assure.PgDeclaredSuperuser24Rules.words.readingOf Assure.PgDeclaredSuperuser24Rules.words.noCase
        ≠ some .holds := by
  refine ⟨⟨by decide, by decide, by decide, ?_, by decide⟩, by decide⟩
  intro w hw
  have : w = "not_evaluated" := by
    have h : Assure.PgDeclaredSuperuser24Rules.words.order.head? = some "not_evaluated" := rfl
    rw [h] at hw
    exact (Option.some.inj hw).symm
  subst this
  decide

/-- No kind of either group's kinds files declares an `empty`: the two groups' lists of such kinds, joined in the
order of the groups' names, are empty. -/
theorem no_empty_kind :
    Assure.PgDeclaredSuperuserRules.emptyKinds ++ Assure.PgDeclaredSuperuser24Rules.emptyKinds = [] := rfl

/-- Each joined member lookup is asked by a kind the joined makers' kinds declare, every pair of its key on one of
the kind's operands (an operand side, no literal), with the kind's identity operands as printed, and looks in a kind
the joined makers' kinds declare, every pair at one of its operands. -/
theorem members_declared :
    ∀ m ∈ joinedMembers,
      (∃ k ∈ joinedMakerKinds, k.kind = m.asker ∧
        (∀ p ∈ m.key, p.1 ∈ k.operands.map (fun o => KeySide.operand o.name)) ∧
        m.identity = (k.operands.filter (fun o => o.sort == .identity)).map (fun o => o.name)) ∧
      (∃ k ∈ joinedMakerKinds, k.kind = m.inKind ∧ ∀ p ∈ m.key, p.2 ∈ k.operands.map (fun o => o.name)) := by decide

/-- The member lookups of the second group's term are the memberships of its lookups, in their order: the list the
statements read is the list the printer prints among every lookup, and no second copy. -/
theorem members24_of_lookups :
    Assure.PgDeclaredSuperuser24Rules.members = memberships Assure.PgDeclaredSuperuser24Rules.lookups := by decide

/-- NO LOOKUP ON AN ANSWER: no joined member lookup is asked by, or looks in, a kind a joined row emits. -/
theorem answers_unasked :
    ∀ m ∈ joinedMembers, ∀ r ∈ joinedRun, m.asker ≠ r.row.emit ∧ m.inKind ≠ r.row.emit := by decide

/-- The two groups' words files print one same term. -/
theorem words_same : Assure.PgDeclaredSuperuserRules.words = Assure.PgDeclaredSuperuser24Rules.words := rfl

end Assure.PgDeclaredSuperuserJoinedLoad
