import profiles.ModelWordScheduled
import profiles.HttpObservedStsSyntaxJoined
import profiles.ModelWordEntryHttpStsSyntax

/-! The line that the sts-syntax entry's `run` (profiles/ModelWordEntryHttpStsSyntax.lean, `httpStsSyntaxEntry`) is
the scheduler model's schedule of its printed terms, in the form of `httpCacheStsEntry_scheduled`
(profiles/ModelWordEntryHttpCacheStsScheduled.lean, using `Scheduled` from profiles/ModelWordScheduled.lean): its terms
are the two printed rule sets of profiles/HttpObservedNosniffRules.lean and profiles/HttpObservedStsSyntaxRules.lean
joined in the order of their groups' names (profiles/HttpObservedStsSyntaxJoined.lean, `joined`), and the places are
that file's `runPlaces`. Its first half is the theorem `joined_scheduled` of that file as that file proves it; its
second half is that file's `joinedRun_places` with the line that the entry's `run` is that file's `joinedRun`
(`httpStsSyntaxEntry_run`). Beside it, the entry's member lookups and kinds' declarations are that file's joined ones.

WHAT AN ENTRY SAYS: only that the table's program's word for its ids is the model's word on the facts; this line says
only that the entry's run is the scheduler model's order of its terms joined.

NOT ESTABLISHED HERE: that an evaluator's scheduler is this model, or that an evaluator's run is the model's; that an
evaluator joins a profile's groups in the order of their names; that either term is what the evaluator's load decodes;
anything of a run or of what a word means. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The sts-syntax entry's run, as written out in its file, is the joined run of
profiles/HttpObservedStsSyntaxJoined.lean, row for row. -/
theorem httpStsSyntaxEntry_run :
    httpStsSyntaxEntry.run = HttpObservedStsSyntaxJoined.joinedRun := by
  rfl

/-- The sts-syntax entry's member lookups are the two groups' member lookups joined in the order of the groups'
names. -/
theorem httpStsSyntaxEntry_members :
    httpStsSyntaxEntry.members = HttpObservedStsSyntaxJoined.joinedMembers := by
  rfl

/-- The sts-syntax entry's kinds' declarations are the two groups' makers' kinds joined, then their answer kinds
joined. -/
theorem httpStsSyntaxEntry_decls :
    httpStsSyntaxEntry.decls =
      HttpObservedStsSyntaxJoined.joinedMakerKinds ++ HttpObservedStsSyntaxJoined.joinedAnswerKinds := by
  rfl

/-- At the observed HTTP sts-syntax joined rule set, the rows as placed by `placedOf` are the rows as
profiles/HttpObservedStsSyntaxJoined.lean places them. -/
theorem placedOf_httpStsSyntaxJoined :
    placedOf HttpObservedStsSyntaxJoined.joined =
      HttpObservedStsSyntaxJoined.placed HttpObservedStsSyntaxJoined.joined := by
  rfl

/-- What the theorem `joined_scheduled` of profiles/HttpObservedStsSyntaxJoined.lean says, with the model's answer
named: the scheduler's model answers the joined rows with rows whose places are `runPlaces` in order. -/
theorem httpStsSyntaxJoined_scheduled_out :
    ∃ out : List E1Sched.Row,
      E1Sched.scheduleRows
          (HttpObservedStsSyntaxJoined.placed HttpObservedStsSyntaxJoined.joined) = .ok out ∧
        out.map (fun (r : E1Sched.Row) => r.pos) = HttpObservedStsSyntaxJoined.runPlaces := by
  cases h : E1Sched.scheduleRows
      (HttpObservedStsSyntaxJoined.placed HttpObservedStsSyntaxJoined.joined) with
  | error e =>
    have hs := HttpObservedStsSyntaxJoined.joined_scheduled
    unfold HttpObservedStsSyntaxJoined.runOrder at hs
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some HttpObservedStsSyntaxJoined.runPlaces := hs
    cases hs'
  | ok out =>
    have hs := HttpObservedStsSyntaxJoined.joined_scheduled
    unfold HttpObservedStsSyntaxJoined.runOrder at hs
    rw [h] at hs
    have hs' : some (out.map (fun (r : E1Sched.Row) => r.pos)) =
        some HttpObservedStsSyntaxJoined.runPlaces := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- THE LINE OF THE STS-SYNTAX ENTRY: its `run` is the scheduler model's schedule of the two printed rule sets joined
in the order of their groups' names, at the places `runPlaces` gives. -/
theorem httpStsSyntaxEntry_scheduled :
    Scheduled HttpObservedStsSyntaxJoined.joined httpStsSyntaxEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := httpStsSyntaxJoined_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf HttpObservedStsSyntaxJoined.joined) = .ok out := by
    rw [placedOf_httpStsSyntaxJoined]
    exact hout
  have hrun : httpStsSyntaxEntry.run =
      HttpObservedStsSyntaxJoined.runPlaces.filterMap
        (fun (i : Nat) => HttpObservedStsSyntaxJoined.joined[i]?) :=
    httpStsSyntaxEntry_run.trans HttpObservedStsSyntaxJoined.joinedRun_places
  unfold Scheduled
  exact ⟨HttpObservedStsSyntaxJoined.runPlaces, out, hout', hplaces, hrun⟩

end Assure.ModelWord
