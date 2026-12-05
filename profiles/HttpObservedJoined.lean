import profiles.HttpObservedCacheStsRules
import profiles.HttpObservedNosniffRules
import grammar.E1Sched

/-! The joined rule set of the observed HTTP profile's two groups, `cache-sts` and `nosniff`
(profiles/HttpObservedCacheStsRules.lean and profiles/HttpObservedNosniffRules.lean), and closed facts of it, each
decided by the kernel, in the form of profiles/PgDeclaredSuperuserJoined.lean. The groups' rule lists are joined in
the order of the groups' names (`joined`: `cache-sts`, then `nosniff`); the scheduler's model
(grammar/E1Sched.lean, `scheduleRows`) runs the joined rows in another order, written here as the places of
`joined` it runs (`runPlaces`) and as the rows in that order (`joinedRun`). Beside them: the two groups' member
lookups and kinds' declarations joined in the order of the groups' names, and the lengths of the lists.

WHY THE TWO ARE JOINED: rows of the `cache-sts` term read two kinds, `hoa.admission_part` and `hoa.doc_part`,
that rows of the `nosniff` term emit (its rows `rule0` and `rule1`), so a run of the `cache-sts` rows takes the
`nosniff` rows with them.

THE MAIN THEOREM, IN ONE SENTENCE: were `joined_scheduled` false, the scheduler's model would not run the joined
rows in the order `joinedRun` writes, so any statement read off `joinedRun` would be of an order the model does not
give.

NOT ESTABLISHED HERE: that the evaluator joins the groups in this order and schedules the rows as the scheduler's
model does; that either printed term is what the evaluator decodes from its group's files; how the evaluator treats
a kind or a member lookup both groups declare; what any requirement's answer means. No run of any rule set is
spoken of here, only the rows and the model's order of them. -/

namespace Assure.HttpObservedJoined

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The two groups' rule lists joined in the order of the groups' names: `cache-sts`, then `nosniff`. -/
def joined : List EachRule := Assure.HttpObservedCacheStsRules.rules ++ Assure.HttpObservedNosniffRules.rules

/-- The places of `joined` in the order the scheduler's model runs them (`joined_scheduled`). -/
def runPlaces : List Nat :=
  [12, 13, 0, 14, 1, 2, 15, 16, 3, 17, 4, 5, 6, 7, 8, 9, 18, 10, 11]

/-- The joined rows in the order the scheduler's model runs them. -/
def joinedRun : List EachRule :=
  [Assure.HttpObservedNosniffRules.rule0, Assure.HttpObservedNosniffRules.rule1,
    Assure.HttpObservedCacheStsRules.rule0, Assure.HttpObservedNosniffRules.rule2,
    Assure.HttpObservedCacheStsRules.rule1, Assure.HttpObservedCacheStsRules.rule2,
    Assure.HttpObservedNosniffRules.rule3, Assure.HttpObservedNosniffRules.rule4,
    Assure.HttpObservedCacheStsRules.rule3, Assure.HttpObservedNosniffRules.rule5,
    Assure.HttpObservedCacheStsRules.rule4, Assure.HttpObservedCacheStsRules.rule5,
    Assure.HttpObservedCacheStsRules.rule6, Assure.HttpObservedCacheStsRules.rule7,
    Assure.HttpObservedCacheStsRules.rule8, Assure.HttpObservedCacheStsRules.rule9,
    Assure.HttpObservedNosniffRules.rule6, Assure.HttpObservedCacheStsRules.rule10,
    Assure.HttpObservedCacheStsRules.rule11]

/-- The two groups' member lookups, joined in the order of the groups' names. -/
def joinedMembers : List Member :=
  Assure.HttpObservedCacheStsRules.members ++ Assure.HttpObservedNosniffRules.members

/-- The two groups' makers' kinds, joined in the order of the groups' names. -/
def joinedMakerKinds : List KindDecl :=
  Assure.HttpObservedCacheStsRules.makerKinds ++ Assure.HttpObservedNosniffRules.makerKinds

/-- The two groups' answer kinds, joined in the order of the groups' names. -/
def joinedAnswerKinds : List KindDecl :=
  Assure.HttpObservedCacheStsRules.answerKinds ++ Assure.HttpObservedNosniffRules.answerKinds

/-- The rows of a list as the scheduler's model takes them: each with its place in the list and no cells. -/
def placed (rs : List EachRule) : List E1Sched.Row :=
  (List.range rs.length).filterMap (fun i => rs[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- The places of a list's rows in the order the scheduler's model (grammar/E1Sched.lean, `scheduleRows`) runs
them; none where the model refuses the list. -/
def runOrder (rs : List EachRule) : Option (List Nat) :=
  match E1Sched.scheduleRows (placed rs) with | .ok out => some (out.map (fun r => r.pos)) | .error _ => none

/-- THE RUN'S ORDER: the scheduler's model runs the nineteen joined rows at the places `runPlaces` gives, in that
order. -/
theorem joined_scheduled : runOrder joined = some runPlaces := by
  decide +kernel

/-- `joinedRun` is the rows of `joined` at the places `runPlaces` gives, in that order. -/
theorem joinedRun_places : joinedRun = runPlaces.filterMap (fun i => joined[i]?) := by
  rfl

/-- The scheduler's model runs the nineteen rows of `joinedRun` in the order the list writes them. -/
theorem joinedRun_scheduled : runOrder joinedRun = some (List.range 19) := by
  decide +kernel

/-- The joined rule set holds nineteen rows. -/
theorem joined_length : joined.length = 19 := rfl

/-- The joined rows in the run's order are nineteen. -/
theorem joinedRun_length : joinedRun.length = 19 := rfl

/-- The joined member lookups are eighteen: the fourteen of `cache-sts`, then the four of `nosniff`. -/
theorem joinedMembers_length : joinedMembers.length = 18 := rfl

end Assure.HttpObservedJoined
