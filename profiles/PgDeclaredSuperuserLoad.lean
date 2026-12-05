import profiles.PgDeclaredSuperuserRules
import grammar.OpsFoldPart
import grammar.E1Sched

/-! What the model's own checks say of the printed rule set of kernel/profiles/pg-declared/superuser
(profiles/PgDeclaredSuperuserRules.lean): statements over the term alone, each decided by the kernel. They are what
this tree can say in Lean of the term as a rule set the evaluator would load; they are no tie of the term to the
evaluator's decoding of the four files.

THREE THINGS OF A RULE SET ALONE THAT CAN STAND BETWEEN ITS RUNS AND THE COMPOSITION (profiles/RuleSet.lean, `RunIs`)
are decided here of this term: the scheduler's model runs the rows in the rule file's order (`scheduled`); no kind a
row emits asks a member lookup or is looked in by one (`answers_unasked`); no kind declares an `empty`
(`no_empty_kind`); and the member lookups those statements read are the memberships of the term's lookups, in
their order (`members_of_lookups`). The first holds the term to the scheduler's model, not to the evaluator's own
schedule. Beside them, every row is of the fourteenth operator and carries its cap (`rows_each`), as the composition
takes a row.

NOT ESTABLISHED HERE OR BY THE PRINT'S CHECK: that the term is what the evaluator's load decodes from the same four
files. The check holds the Lean file's bytes to the printing program's print; that the print means the evaluator's
decoding (kernel/src/eval/rows.rs for the columns, types.rs for the parameters, kinds.rs and lookup.rs for the kinds
and their lookups, words.rs for the words) is the program's reading, a tool's reading with no footing yet. Work that
would establish it: a row that runs the evaluator's own decoding of the four files and the program's over the same
bytes and holds one to the other, or a proof over the bytes for the part the tree models (the row reader,
grammar/E1Sched.lean `decode`). -/

namespace Assure.PgDeclaredSuperuserLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserRules

/-- Every row passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide

/-- Every row is of the fourteenth operator, and its cap column is the cap its answers are read with. -/
theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

/-- The rows as the scheduler's model takes them: each with its place in the rule file. -/
def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- THE RULE FILE'S ORDER IS THE RUN'S ORDER: the scheduler's model (grammar/E1Sched.lean, `scheduleRows`) schedules
the thirteen rows in the order the rule file writes them. -/
theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some (List.range 13) := by decide +kernel

/-- Each row's relation is of a kind the row reads, and a kind one of the two kinds files declares. -/
theorem relations_declared :
    ∀ r ∈ rules, r.relation ∈ r.reads ∧
      r.relation ∈ (makerKinds ++ answerKinds).map (fun k => k.kind) := by decide

/-- Each row emits a kind the answers' file declares and the makers' file does not. -/
theorem emits_answers :
    ∀ r ∈ rules, r.row.emit ∈ answerKinds.map (fun k => k.kind) ∧
      r.row.emit ∉ makerKinds.map (fun k => k.kind) := by
  decide

/-- Each key field of a row is an operand of the row's relation's kind. -/
theorem keys_declared :
    ∀ r ∈ rules, ∀ ik ∈ r.keys, ∃ k ∈ makerKinds ++ answerKinds, k.kind = r.relation ∧
      ik.field.name ∈ k.operands.map (fun o => o.name) := by decide

/-- No copied key or stamp field of a row is named `word` or `missing` (the form's `AnswerNamesDistinct`). -/
theorem answer_names :
    ∀ r ∈ rules, "word" ∉ answerLeadNames r.keys r.stamp r.expects ∧
      "missing" ∉ answerLeadNames r.keys r.stamp r.expects := by decide

/-- THE FOLD RULE: a row that folds answers (its expected list is not empty) carries the table of the words file's
order, a word's row for each word from rank 1; and, the rank set aside, the model's part table of that order
(grammar/OpsFoldPart.lean, `partTable`), as the load holds a fold to it. -/
theorem fold_tables :
    ∀ r ∈ rules, r.expects ≠ [] →
      r.table.rows = Fold.rowsFrom 1 words.order ∧
      r.table.rows.map (fun l => (l.«when», l.outcome, l.reason_ref)) =
        (Fold.partTable words.noCase words.order).rows.map (fun l => (l.«when», l.outcome, l.reason_ref)) := by
  decide

/-- Each expected entry of a fold names a row of the set that emits the kind the fold reads, with that row's whole
stamp. -/
theorem expects_named :
    ∀ r ∈ rules, ∀ e ∈ r.expects, ∃ r' ∈ rules, r'.row.rule_id = e.rule_id ∧ r'.row.emit = r.relation ∧
      e.stamp = r'.stamp.entries.filterMap (fun en => en.literal.map (fun l => (en.out.name, l))) := by decide

/-- No row reads its own emit kind, and a row reads only the makers' kinds or the emit kind of a row before it. -/
theorem reads_earlier :
    ∀ i < rules.length, ∀ r, rules[i]? = some r → ∀ k ∈ r.reads,
      k ∈ makerKinds.map (fun d => d.kind) ∨ ∃ j < i, (rules[j]?.map (fun r' => r'.row.emit)) = some k := by
  intro i hi r hr k hk
  have key : ∀ i < rules.length, ∀ k ∈ ((rules[i]?.map (fun r => r.reads)).getD []),
      k ∈ makerKinds.map (fun d => d.kind) ∨
        ∃ j < i, (rules[j]?.map (fun r' => r'.row.emit)) = some k := by decide
  exact key i hi k (by simpa [hr] using hk)

/-- The words file's order is one the model admits for a fold (grammar/OpsFold.lean, `OrderAdmits`), and the no-case
word does not read holds. -/
theorem order_admits : Fold.OrderAdmits words ∧ words.readingOf words.noCase ≠ some .holds := by
  refine ⟨⟨by decide, by decide, by decide, ?_, by decide⟩, by decide⟩
  intro w hw
  have : w = "not_evaluated" := by
    have h : words.order.head? = some "not_evaluated" := rfl
    rw [h] at hw
    exact (Option.some.inj hw).symm
  subst this
  decide

/-- No kind of the group's two kinds files declares an `empty`, and every row's relation is of a kind of the two
(`relations_declared`): the run reads no relation whole and empty, so each row's operator is `decideEach`
(grammar/OpsFoldPart.lean, `decideEachE_nil`), as profiles/RuleSet.lean composes it. -/
theorem no_empty_kind : emptyKinds = [] := rfl

/-- Each member lookup is asked by a kind the makers' file declares, every pair of its key on one of the kind's
operands (an operand side, no literal), with the kind's identity operands as printed, and looks in a kind the makers'
file declares, every pair at one of its operands. -/
theorem members_declared :
    ∀ m ∈ members,
      (∃ k ∈ makerKinds, k.kind = m.asker ∧ (∀ p ∈ m.key, p.1 ∈ k.operands.map (fun o => KeySide.operand o.name)) ∧
        m.identity = (k.operands.filter (fun o => o.sort == .identity)).map (fun o => o.name)) ∧
      (∃ k ∈ makerKinds, k.kind = m.inKind ∧ ∀ p ∈ m.key, p.2 ∈ k.operands.map (fun o => o.name)) := by decide

/-- The member lookups of this term are the memberships of its lookups, in their order: the list the
statements read is the list the printer prints among every lookup, and no second copy. -/
theorem members_of_lookups : members = memberships lookups := by decide

/-- NO LOOKUP ON AN ANSWER: no member lookup of this term is asked by, or looks in, a kind a row of the term emits.
The composition of profiles/RuleSet.lean gives an answer no fill and a document's fact one fill before every row; of
this term that leaves out nothing the term declares. The evaluator's own check of the kinds' lookups refuses a list
that fails this (kernel/src/eval/lookup.rs, `check_list`). -/
theorem answers_unasked : ∀ m ∈ members, ∀ r ∈ rules, m.asker ≠ r.row.emit ∧ m.inKind ≠ r.row.emit := by decide

end Assure.PgDeclaredSuperuserLoad
