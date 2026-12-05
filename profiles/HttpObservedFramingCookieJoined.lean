import profiles.HttpObservedFramingCookieRules
import profiles.HttpObservedNosniffRules
import grammar.E1Sched

/-! The joined rule set of the observed HTTP profile's two groups, `framing-cookie` and `nosniff`
(profiles/HttpObservedFramingCookieRules.lean and profiles/HttpObservedNosniffRules.lean), and closed facts of it,
each decided by the kernel, in the form of profiles/HttpObservedJoined.lean. The groups' rule lists are joined in the
order of the groups' names (`joined`: `framing-cookie`, then `nosniff`); the scheduler's model (grammar/E1Sched.lean,
`scheduleRows`) runs the joined rows in another order, written here as the places of `joined` it runs (`runPlaces`) and
as the rows in that order (`joinedRun`). Beside them: the two groups' member lookups and kinds' declarations joined in
the order of the groups' names, and the lengths of the lists.

WHY THE TWO ARE JOINED: rows of the `framing-cookie` term read two kinds, `hoa.admission_part` and `hoa.doc_part`, that
rows of the `nosniff` term emit (its rows `rule0` and `rule1`), so a run of the `framing-cookie` rows takes the
`nosniff` rows with them.

THE MAIN THEOREM, IN ONE SENTENCE: were `joined_scheduled` false, the scheduler's model would not run the joined rows
in the order `joinedRun` writes, so any statement read off `joinedRun` would be of an order the model does not give.

NOT ESTABLISHED HERE: that the evaluator joins the groups in this order and schedules the rows as the scheduler's model
does; that either printed term is what the evaluator decodes from its group's files; how the evaluator treats a kind
both groups declare; what any requirement's answer means. No run of any rule set is spoken of here, only the rows and
the model's order of them. -/

namespace Assure.HttpObservedFramingCookieJoined

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The two groups' rule lists joined in the order of the groups' names: `framing-cookie`, then `nosniff`. -/
def joined : List EachRule :=
  Assure.HttpObservedFramingCookieRules.rules ++ Assure.HttpObservedNosniffRules.rules

/-- The places of `joined` in the order the scheduler's model runs them (`joined_scheduled`). -/
def runPlaces : List Nat :=
  [20, 21, 0, 22, 1, 2, 3, 23, 24, 25, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 26, 16, 17, 18, 19]

/-- The joined rows in the order the scheduler's model runs them. -/
def joinedRun : List EachRule :=
  [Assure.HttpObservedNosniffRules.rule0, Assure.HttpObservedNosniffRules.rule1,
    Assure.HttpObservedFramingCookieRules.rule0, Assure.HttpObservedNosniffRules.rule2,
    Assure.HttpObservedFramingCookieRules.rule1, Assure.HttpObservedFramingCookieRules.rule2,
    Assure.HttpObservedFramingCookieRules.rule3, Assure.HttpObservedNosniffRules.rule3,
    Assure.HttpObservedNosniffRules.rule4, Assure.HttpObservedNosniffRules.rule5,
    Assure.HttpObservedFramingCookieRules.rule4, Assure.HttpObservedFramingCookieRules.rule5,
    Assure.HttpObservedFramingCookieRules.rule6, Assure.HttpObservedFramingCookieRules.rule7,
    Assure.HttpObservedFramingCookieRules.rule8, Assure.HttpObservedFramingCookieRules.rule9,
    Assure.HttpObservedFramingCookieRules.rule10, Assure.HttpObservedFramingCookieRules.rule11,
    Assure.HttpObservedFramingCookieRules.rule12, Assure.HttpObservedFramingCookieRules.rule13,
    Assure.HttpObservedFramingCookieRules.rule14, Assure.HttpObservedFramingCookieRules.rule15,
    Assure.HttpObservedNosniffRules.rule6, Assure.HttpObservedFramingCookieRules.rule16,
    Assure.HttpObservedFramingCookieRules.rule17, Assure.HttpObservedFramingCookieRules.rule18,
    Assure.HttpObservedFramingCookieRules.rule19]

/-- The two groups' member lookups, joined in the order of the groups' names. -/
def joinedMembers : List Member :=
  Assure.HttpObservedFramingCookieRules.members ++ Assure.HttpObservedNosniffRules.members

/-- The two groups' makers' kinds, joined in the order of the groups' names. -/
def joinedMakerKinds : List KindDecl :=
  Assure.HttpObservedFramingCookieRules.makerKinds ++ Assure.HttpObservedNosniffRules.makerKinds

/-- The two groups' answer kinds, joined in the order of the groups' names. -/
def joinedAnswerKinds : List KindDecl :=
  Assure.HttpObservedFramingCookieRules.answerKinds ++ Assure.HttpObservedNosniffRules.answerKinds

/-- The rows of a list as the scheduler's model takes them: each with its place in the list and no cells. -/
def placed (rs : List EachRule) : List E1Sched.Row :=
  (List.range rs.length).filterMap (fun (i : Nat) => rs[i]?.map (fun (r : EachRule) => ⟨i, r.row, []⟩))

/-- The places of a list's rows in the order the scheduler's model (grammar/E1Sched.lean, `scheduleRows`) runs them;
none where the model refuses the list. -/
def runOrder (rs : List EachRule) : Option (List Nat) :=
  match E1Sched.scheduleRows (placed rs) with
  | .ok out => some (out.map (fun (r : E1Sched.Row) => r.pos))
  | .error _ => none

/-- THE RUN'S ORDER: the scheduler's model runs the twenty-seven joined rows at the places `runPlaces` gives, in that
order. -/
theorem joined_scheduled : runOrder joined = some runPlaces := by
  decide +kernel

/-- `joinedRun` is the rows of `joined` at the places `runPlaces` gives, in that order. -/
theorem joinedRun_places : joinedRun = runPlaces.filterMap (fun (i : Nat) => joined[i]?) := by
  rfl

/-- The scheduler's model runs the twenty-seven rows of `joinedRun` in the order the list writes them. -/
theorem joinedRun_scheduled : runOrder joinedRun = some (List.range 27) := by
  decide +kernel

/-- The joined rule set holds twenty-seven rows. -/
theorem joined_length : joined.length = 27 := rfl

/-- The joined rows in the run's order are twenty-seven. -/
theorem joinedRun_length : joinedRun.length = 27 := rfl

/-- The joined member lookups are nine: the five of `framing-cookie`, then the four of `nosniff`. -/
theorem joinedMembers_length : joinedMembers.length = 9 := rfl

end Assure.HttpObservedFramingCookieJoined
