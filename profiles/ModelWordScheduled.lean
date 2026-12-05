import profiles.ModelWordTable
import profiles.PgDeclaredSuperuserLoad
import profiles.PgDeclaredSuperuserJoined

/-! The line that an entry's `run` is the scheduler model's schedule: for each entry of the table
(profiles/ModelWordTable.lean), a closed line that the rule set the model runs for it (`run`) is the rows of its
printed terms in the order in which the scheduler's model (grammar/E1Sched.lean, `scheduleRows`) runs them. So an
entry's `run` is no list a hand may write in an order of its choosing.

WHAT THE LINE IS (`Scheduled terms run`): there is a list of places such that the scheduler's model, handed the
rows of `terms` each at its place in the list (`placedOf`), answers with rows whose places are exactly that list,
in that order; and `run` is the rows of `terms` at those places, in that order. THE LINE OF THE FIRST ENTRY is
`su1Entry_scheduled`: its terms are the printed rule set of profiles/PgDeclaredSuperuserRules.lean, and the places
are the thirteen places in the term's own order. Its first half is the theorem `scheduled` of
profiles/PgDeclaredSuperuserLoad.lean as that file proves it, and nothing of the scheduler's model is decided again
here; its second half is by reduction. THE LINE OF THE SECOND ENTRY is `su24Entry_scheduled`: its terms are the
two printed rule sets of profiles/PgDeclaredSuperuserRules.lean and profiles/PgDeclaredSuperuser24Rules.lean
joined in the order of their groups' names (profiles/PgDeclaredSuperuserJoined.lean, `joined`), and the places are
that file's `runPlaces`. Its first half is the theorem `joined_scheduled` of that file as that file proves it; its
second half is that file's `joinedRun_places` with the line that the second entry's `run`, written out in
profiles/ModelWordTable.lean, is that file's `joinedRun` (`su24Entry_run`). Beside it, the second entry's member
lookups and kinds' declarations are that file's joined ones (`su24Entry_members`, `su24Entry_decls`).

WHY IT STANDS IN A FILE OF ITS OWN: the program built from the run entry (profiles/ModelWordMain.lean) is built
from profiles/ModelWordTable.lean and the files that file imports, none of which is the scheduler's model. So that
program holds nothing of the scheduler.

THE LINES OF THE LATER ENTRIES stand each in a file of its own that imports this one (for `Scheduled`), and THE
LINE THAT EVERY ENTRY OF THE TABLE HAS ITS LINE (`entries_scheduled`, over the list of each entry's terms,
`entryTerms`) stands in profiles/ModelWordScheduledAll.lean, which imports this file and every entry's scheduled
file. It cannot stand here: an entry's scheduled file imports this file, so this file cannot import it back.

IF `su1Entry_scheduled` WERE FALSE, the scheduler's model would refuse the first entry's printed rows, or the first
entry's `run` would not be those rows in the order in which that model runs them: the model's run of the first
entry would then compose its rows in an order the scheduler's model does not give them, or compose other rows.

NOT ESTABLISHED HERE: that an evaluator's scheduler is this model; that an evaluator joins a profile's groups in
the order of their names; and anything of a run. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The rows of a list of printed terms as the scheduler's model takes them: each row with its place in the list
and no cells. It is written as profiles/PgDeclaredSuperuserLoad.lean writes its `placed`, so that at the first
profile's printed term the two are one list by reduction (`placedOf_rules`). -/
def placedOf (terms : List EachRule) : List E1Sched.Row :=
  (List.range terms.length).filterMap (fun i => terms[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- At the first profile's printed term, the rows as placed here are the rows as
profiles/PgDeclaredSuperuserLoad.lean places them. -/
theorem placedOf_rules : placedOf PgDeclaredSuperuserRules.rules = PgDeclaredSuperuserLoad.placed := by
  rfl

/-- A RUN IS THE SCHEDULER MODEL'S SCHEDULE OF A LIST OF PRINTED TERMS: there is a list of places such that the
scheduler's model answers the rows of `terms`, each at its place, with a list of rows whose places are exactly
that list, in that order; and `run` is the rows of `terms` at those places, in that order. -/
def Scheduled (terms run : List EachRule) : Prop :=
  ∃ (places : List Nat) (out : List E1Sched.Row),
    E1Sched.scheduleRows (placedOf terms) = .ok out ∧ out.map (fun r => r.pos) = places ∧
      run = places.filterMap (fun i => terms[i]?)

/-- What the theorem `scheduled` of profiles/PgDeclaredSuperuserLoad.lean says, with the model's answer named: the
scheduler's model answers that file's placed rows with a list of rows whose places are the thirteen places in
order. Nothing is decided again here: it is that theorem, by cases on the model's answer. -/
theorem load_scheduled_out :
    ∃ out : List E1Sched.Row, E1Sched.scheduleRows PgDeclaredSuperuserLoad.placed = .ok out ∧
      out.map (fun r => r.pos) = List.range 13 := by
  cases h : E1Sched.scheduleRows PgDeclaredSuperuserLoad.placed with
  | error e =>
    have hs := PgDeclaredSuperuserLoad.scheduled
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some (List.range 13) := hs
    cases hs'
  | ok out =>
    have hs := PgDeclaredSuperuserLoad.scheduled
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some (List.range 13) := hs
    first
      | exact ⟨out, rfl, Option.some.inj hs'⟩
      | exact ⟨out, h, Option.some.inj hs'⟩

/-- THE LINE OF THE FIRST ENTRY: the first entry's `run` is the scheduler model's schedule of the printed rule set
of profiles/PgDeclaredSuperuserRules.lean. The places are the thirteen places in the term's own order: the
scheduler's model answers the term's rows, each at its place, with rows at those places in that order, and the
first entry's `run` is the term's rows at those places in that order. -/
theorem su1Entry_scheduled : Scheduled PgDeclaredSuperuserRules.rules su1Entry.run := by
  obtain ⟨out, hout, hplaces⟩ := load_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf PgDeclaredSuperuserRules.rules) = .ok out := by
    rw [placedOf_rules]
    exact hout
  have hrun : su1Entry.run = (List.range 13).filterMap (fun i => PgDeclaredSuperuserRules.rules[i]?) := by
    rfl
  unfold Scheduled
  exact ⟨List.range 13, out, hout', hplaces, hrun⟩

/-- Where a run is the scheduler model's schedule of a list of printed terms, every row of the run is a row of the
terms. -/
theorem scheduled_rows_of_terms {terms run : List EachRule} (h : Scheduled terms run) :
    ∀ r ∈ run, r ∈ terms := by
  unfold Scheduled at h
  obtain ⟨places, out, _, _, hrun⟩ := h
  intro r hr
  rw [hrun] at hr
  obtain ⟨i, _, hi⟩ := List.mem_filterMap.mp hr
  exact List.mem_of_getElem? hi

/-- THE SECOND ENTRY'S RUN, AS WRITTEN OUT IN THE TABLE, IS THE JOINED RUN: the thirty-three rows of the second
entry's `run` are the list `joinedRun` of profiles/PgDeclaredSuperuserJoined.lean, row for row. -/
theorem su24Entry_run : su24Entry.run = PgDeclaredSuperuserJoined.joinedRun := by
  rfl

/-- The second entry's member lookups are the two groups' member lookups joined in the order of the groups'
names (profiles/PgDeclaredSuperuserJoined.lean, `joinedMembers`). -/
theorem su24Entry_members : su24Entry.members = PgDeclaredSuperuserJoined.joinedMembers := by
  rfl

/-- The second entry's kinds' declarations are the two groups' makers' kinds joined, then the two groups' answer
kinds joined (profiles/PgDeclaredSuperuserJoined.lean, `joinedMakerKinds` and `joinedAnswerKinds`). -/
theorem su24Entry_decls :
    su24Entry.decls = PgDeclaredSuperuserJoined.joinedMakerKinds ++ PgDeclaredSuperuserJoined.joinedAnswerKinds := by
  rfl

/-- At the joined rule set, the rows as placed here are the rows as profiles/PgDeclaredSuperuserJoined.lean places
them. -/
theorem placedOf_joined :
    placedOf PgDeclaredSuperuserJoined.joined = PgDeclaredSuperuserJoined.placed PgDeclaredSuperuserJoined.joined := by
  rfl

/-- What the theorem `joined_scheduled` of profiles/PgDeclaredSuperuserJoined.lean says, with the model's answer
named: the scheduler's model answers the joined rows, each at its place, with a list of rows whose places are
`runPlaces` in order. Nothing is decided again here: it is that theorem, by cases on the model's answer. -/
theorem joined_scheduled_out :
    ∃ out : List E1Sched.Row,
      E1Sched.scheduleRows (PgDeclaredSuperuserJoined.placed PgDeclaredSuperuserJoined.joined) = .ok out ∧
        out.map (fun r => r.pos) = PgDeclaredSuperuserJoined.runPlaces := by
  cases h : E1Sched.scheduleRows (PgDeclaredSuperuserJoined.placed PgDeclaredSuperuserJoined.joined) with
  | error e =>
    have hs := PgDeclaredSuperuserJoined.joined_scheduled
    unfold PgDeclaredSuperuserJoined.runOrder at hs
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some PgDeclaredSuperuserJoined.runPlaces := hs
    cases hs'
  | ok out =>
    have hs := PgDeclaredSuperuserJoined.joined_scheduled
    unfold PgDeclaredSuperuserJoined.runOrder at hs
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some PgDeclaredSuperuserJoined.runPlaces := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- THE LINE OF THE SECOND ENTRY: the second entry's `run` is the scheduler model's schedule of the two printed
rule sets joined in the order of their groups' names (profiles/PgDeclaredSuperuserJoined.lean, `joined`). The
places are that file's `runPlaces`: the scheduler's model answers the joined rows, each at its place, with rows at
those places in that order, and the second entry's `run` is the joined rows at those places in that order. -/
theorem su24Entry_scheduled : Scheduled PgDeclaredSuperuserJoined.joined su24Entry.run := by
  obtain ⟨out, hout, hplaces⟩ := joined_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf PgDeclaredSuperuserJoined.joined) = .ok out := by
    rw [placedOf_joined]
    exact hout
  have hrun : su24Entry.run =
      PgDeclaredSuperuserJoined.runPlaces.filterMap (fun i => PgDeclaredSuperuserJoined.joined[i]?) :=
    su24Entry_run.trans PgDeclaredSuperuserJoined.joinedRun_places
  unfold Scheduled
  exact ⟨PgDeclaredSuperuserJoined.runPlaces, out, hout', hplaces, hrun⟩

end Assure.ModelWord
