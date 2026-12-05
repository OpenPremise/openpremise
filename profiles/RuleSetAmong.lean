import profiles.RuleSetFrame

/-! The obligation form of the frame for a rule set's own rows among others. A list of rows `A` stands inside a
longer list `T`: the rows of `T` that meet a test `own` are exactly the rows of `A`, in `A`'s order. This file says
what a run of `T` then gives of a run of `A` for the answer kind `pda.obligation` read by its stamp under the name
`obligation`, for any lists `A` and `T`, any test and any requirement's id; no rule set of a profile is named here.

Here: the conditions on the other rows of `T`, as one proposition decided from the lists, the id and the test
(`OwnAmong`); and the frame (`obligation_among`): where every row of `A` reads the kind its relation names and the
conditions hold, a run of `T` that is its composition holds a run of `A` alone over the same document, itself its
composition, as a sub-list, and every answer of the run of `T` of the kind `pda.obligation` that reads the id under
`obligation` is an answer of that run of `A`. It is the body of the first profile's `answers_among`
(profiles/PgDeclaredSu1Frame.lean) down to `run_among_stamped` (profiles/RuleSetFrame.lean), with that profile's
rule set read as an arbitrary list `A`.

IF THE MAIN THEOREM WERE FALSE: a row outside a requirement's own rows could, in a longer rule set, write or change
an obligation answer that reads the requirement's id, so that the longer run's answer for that id would not be one
of a run of the requirement's own rows.

NOT ESTABLISHED HERE:
- that any list of a profile meets the conditions, that its own rows are the rows that meet a given test, or that
  its rows read the kinds their relations name: each is to be decided of the lists beside them;
- `RunIs` of any list: it stays taken as given (profiles/RuleSet.lean names the work of it);
- any requirement's statement: this file says what the rows and a run give, not what an answer means. -/

namespace Assure.RuleSet

open Assure.Vocab Assure.Ops

/-- THE CONDITIONS ON THE OTHER ROWS, of a list of own rows `A`, a requirement's id, a test `own` and a longer list
`T`: every row of `T` that does not meet `own` emits no kind a row of `A` reads, and, where it emits the kind
`pda.obligation`, its stamp gives `obligation` a text other than the id, read by the row's answers. That the rows of
`T` that meet `own` are the rows of `A` is no part of it: a statement takes it beside it. -/
structure OwnAmong (A : List EachRule) (id : String) (own : EachRule → Bool) (T : List EachRule) : Prop where
  unread : ∀ b ∈ T, own b = false → ∀ a ∈ A, b.row.emit ∉ a.reads
  other_id : ∀ b ∈ T, own b = false → b.row.emit = "pda.obligation" → b.StampsOther "obligation" id

/-- The conditions on the other rows are decided from the own rows, the id, the test and the longer list. -/
instance OwnAmong.decidable (A : List EachRule) (id : String) (own : EachRule → Bool) (T : List EachRule) :
    Decidable (OwnAmong A id own T) :=
  decidable_of_iff
    ((∀ b ∈ T, own b = false → ∀ a ∈ A, b.row.emit ∉ a.reads) ∧
      (∀ b ∈ T, own b = false → b.row.emit = "pda.obligation" → b.StampsOther "obligation" id))
    ⟨fun h => ⟨h.1, h.2⟩, fun h => ⟨h.unread, h.other_id⟩⟩

/-- THE FRAME FOR AN OBLIGATION AMONG OTHER ROWS: where the rows of `T` that meet `own` are the rows `A`, in `A`'s
order, every row of `A` reads the kind its relation names, and the conditions on the other rows hold, a run of `T`
over a document that is its composition holds, as a sub-list, a run of `A` alone over the same document that is its
composition, and every fact of the run of `T` of the kind `pda.obligation` that reads the id under `obligation` is a
fact of that run of `A`. -/
theorem obligation_among (own : EachRule → Bool) {A T : List EachRule} {id : String} (hrows : T.filter own = A)
    (hrel : ∀ a ∈ A, a.relation ∈ a.reads) (h : OwnAmong A id own T) {doc run : List Fact} (hrun : RunIs T doc run) :
    ∃ run' : List Fact, RunIs A doc run' ∧ run'.Sublist run ∧
      ∀ o ∈ run, o.kind = "pda.obligation" → o.getV "obligation" = some id → o ∈ run' := by
  have hout : ∀ b ∈ T, own b = false →
      ∀ a ∈ T.filter own, b.row.emit ≠ a.relation ∧ b.row.emit ∉ a.reads := by
    intro b hb hk a ha
    rw [hrows] at ha
    refine ⟨fun he => h.unread b hb hk a ha ?_, h.unread b hb hk a ha⟩
    rw [he]
    exact hrel a ha
  obtain ⟨run', hrun', hsub, hback⟩ := run_among_stamped own hout h.other_id hrun
  rw [hrows] at hrun'
  exact ⟨run', hrun', hsub, hback⟩

end Assure.RuleSet
