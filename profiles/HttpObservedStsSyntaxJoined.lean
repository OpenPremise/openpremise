import profiles.HttpObservedNosniffRules
import profiles.HttpObservedStsSyntaxRules
import grammar.E1Sched

/-! The joined rule set of the observed HTTP profile's two groups, `nosniff` and `sts-syntax`
(profiles/HttpObservedNosniffRules.lean and profiles/HttpObservedStsSyntaxRules.lean), and closed facts of it, each
decided by the kernel, in the form of profiles/HttpObservedJoined.lean. The groups' rule lists are joined in the order
of the groups' names (`joined`: `nosniff`, then `sts-syntax`); the scheduler's model (grammar/E1Sched.lean,
`scheduleRows`) runs the joined rows in another order, written here as the places of `joined` it runs (`runPlaces`) and
as the rows in that order (`joinedRun`). Beside them: the two groups' member lookups and kinds' declarations joined in
the order of the groups' names, and the lengths of the lists.

WHY THE TWO ARE JOINED: rows of the `sts-syntax` term read two kinds, `hoa.admission_part` and `hoa.doc_part`, that
rows of the `nosniff` term emit (its rows `rule0` and `rule1`), so a run of the `sts-syntax` rows takes the `nosniff`
rows with them.

THE MAIN THEOREM, IN ONE SENTENCE: were `joined_scheduled` false, the scheduler's model would not run the joined rows
in the order `joinedRun` writes, so any statement read off `joinedRun` would be of an order the model does not give.

NOT ESTABLISHED HERE: that the evaluator joins the groups in this order and schedules the rows as the scheduler's model
does; that either printed term is what the evaluator decodes from its group's files; how the evaluator treats a kind
both groups declare; what any requirement's answer means. No run of any rule set is spoken of here, only the rows and
the model's order of them. -/

namespace Assure.HttpObservedStsSyntaxJoined

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The two groups' rule lists joined in the order of the groups' names: `nosniff`, then `sts-syntax`. -/
def joined : List EachRule :=
  Assure.HttpObservedNosniffRules.rules ++ Assure.HttpObservedStsSyntaxRules.rules

/-- The places of `joined` in the order the scheduler's model runs them (`joined_scheduled`). -/
def runPlaces : List Nat :=
  [0, 1, 2, 7, 8, 3, 4, 9, 5, 10, 11, 12, 13, 14, 6, 15, 16]

/-- The joined rows in the order the scheduler's model runs them. -/
def joinedRun : List EachRule :=
  [Assure.HttpObservedNosniffRules.rule0, Assure.HttpObservedNosniffRules.rule1,
    Assure.HttpObservedNosniffRules.rule2, Assure.HttpObservedStsSyntaxRules.rule0,
    Assure.HttpObservedStsSyntaxRules.rule1, Assure.HttpObservedNosniffRules.rule3,
    Assure.HttpObservedNosniffRules.rule4, Assure.HttpObservedStsSyntaxRules.rule2,
    Assure.HttpObservedNosniffRules.rule5, Assure.HttpObservedStsSyntaxRules.rule3,
    Assure.HttpObservedStsSyntaxRules.rule4, Assure.HttpObservedStsSyntaxRules.rule5,
    Assure.HttpObservedStsSyntaxRules.rule6, Assure.HttpObservedStsSyntaxRules.rule7,
    Assure.HttpObservedNosniffRules.rule6, Assure.HttpObservedStsSyntaxRules.rule8,
    Assure.HttpObservedStsSyntaxRules.rule9]

/-- The two groups' member lookups, joined in the order of the groups' names. -/
def joinedMembers : List Member :=
  Assure.HttpObservedNosniffRules.members ++ Assure.HttpObservedStsSyntaxRules.members

/-- The two groups' makers' kinds, joined in the order of the groups' names. -/
def joinedMakerKinds : List KindDecl :=
  Assure.HttpObservedNosniffRules.makerKinds ++ Assure.HttpObservedStsSyntaxRules.makerKinds

/-- The two groups' answer kinds, joined in the order of the groups' names. -/
def joinedAnswerKinds : List KindDecl :=
  Assure.HttpObservedNosniffRules.answerKinds ++ Assure.HttpObservedStsSyntaxRules.answerKinds

/-- The rows of a list as the scheduler's model takes them: each with its place in the list and no cells. -/
def placed (rs : List EachRule) : List E1Sched.Row :=
  (List.range rs.length).filterMap (fun (i : Nat) => rs[i]?.map (fun (r : EachRule) => ⟨i, r.row, []⟩))

/-- The places of a list's rows in the order the scheduler's model (grammar/E1Sched.lean, `scheduleRows`) runs them;
none where the model refuses the list. -/
def runOrder (rs : List EachRule) : Option (List Nat) :=
  match E1Sched.scheduleRows (placed rs) with
  | .ok out => some (out.map (fun (r : E1Sched.Row) => r.pos))
  | .error _ => none

/-- THE RUN'S ORDER: the scheduler's model runs the seventeen joined rows at the places `runPlaces` gives, in that
order. -/
theorem joined_scheduled : runOrder joined = some runPlaces := by
  decide +kernel

/-- `joinedRun` is the rows of `joined` at the places `runPlaces` gives, in that order. -/
theorem joinedRun_places : joinedRun = runPlaces.filterMap (fun (i : Nat) => joined[i]?) := by
  rfl

/-- The scheduler's model runs the seventeen rows of `joinedRun` in the order the list writes them. -/
theorem joinedRun_scheduled : runOrder joinedRun = some (List.range 17) := by
  decide +kernel

/-- The joined rule set holds seventeen rows. -/
theorem joined_length : joined.length = 17 := rfl

/-- The joined rows in the run's order are seventeen. -/
theorem joinedRun_length : joinedRun.length = 17 := rfl

/-- The joined member lookups are six: the four of `nosniff`, then the two of `sts-syntax`. -/
theorem joinedMembers_length : joinedMembers.length = 6 := rfl

end Assure.HttpObservedStsSyntaxJoined
