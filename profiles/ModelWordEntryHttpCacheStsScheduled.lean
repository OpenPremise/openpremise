import profiles.ModelWordScheduled
import profiles.HttpObservedJoined
import profiles.ModelWordEntryHttpCacheSts

/-! The line that the cache-sts entry's `run` (profiles/ModelWordEntryHttpCacheSts.lean, `httpCacheStsEntry`) is
the scheduler model's schedule of its printed terms, in the form of `su24Entry_scheduled`
(profiles/ModelWordScheduled.lean, whose definition `Scheduled` it uses): its terms are the two printed rule sets
of profiles/HttpObservedCacheStsRules.lean and profiles/HttpObservedNosniffRules.lean joined in the order of their
groups' names (profiles/HttpObservedJoined.lean, `joined`), and the places are that file's `runPlaces`. Its first
half is the theorem `joined_scheduled` of that file as that file proves it; its second half is that file's
`joinedRun_places` with the line that the entry's `run` is that file's `joinedRun` (`httpCacheStsEntry_run`).
Beside it, the entry's member lookups and kinds' declarations are that file's joined ones.

WHAT AN ENTRY SAYS: only that the table's program's word for its ids is the model's word on the facts; this line
says only that the entry's run is the scheduler model's order of its terms joined.

NOT ESTABLISHED HERE: that an evaluator's scheduler is this model, or that an evaluator's run is the model's; that
an evaluator joins a profile's groups in the order of their names; that either term is what the evaluator's load
decodes; anything of a run or of what a word means. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The cache-sts entry's run, as written out in its file, is the joined run of profiles/HttpObservedJoined.lean,
row for row. -/
theorem httpCacheStsEntry_run : httpCacheStsEntry.run = HttpObservedJoined.joinedRun := by
  rfl

/-- The cache-sts entry's member lookups are the two groups' member lookups joined in the order of the groups'
names. -/
theorem httpCacheStsEntry_members : httpCacheStsEntry.members = HttpObservedJoined.joinedMembers := by
  rfl

/-- The cache-sts entry's kinds' declarations are the two groups' makers' kinds joined, then their answer kinds
joined. -/
theorem httpCacheStsEntry_decls :
    httpCacheStsEntry.decls = HttpObservedJoined.joinedMakerKinds ++ HttpObservedJoined.joinedAnswerKinds := by
  rfl

/-- At the observed HTTP joined rule set, the rows as placed by `placedOf` are the rows as
profiles/HttpObservedJoined.lean places them. -/
theorem placedOf_httpJoined :
    placedOf HttpObservedJoined.joined = HttpObservedJoined.placed HttpObservedJoined.joined := by
  rfl

/-- What the theorem `joined_scheduled` of profiles/HttpObservedJoined.lean says, with the model's answer named: the
scheduler's model answers the joined rows with rows whose places are `runPlaces` in order. -/
theorem httpJoined_scheduled_out :
    ∃ out : List E1Sched.Row,
      E1Sched.scheduleRows (HttpObservedJoined.placed HttpObservedJoined.joined) = .ok out ∧
        out.map (fun r => r.pos) = HttpObservedJoined.runPlaces := by
  cases h : E1Sched.scheduleRows (HttpObservedJoined.placed HttpObservedJoined.joined) with
  | error e =>
    have hs := HttpObservedJoined.joined_scheduled
    unfold HttpObservedJoined.runOrder at hs
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some HttpObservedJoined.runPlaces := hs
    cases hs'
  | ok out =>
    have hs := HttpObservedJoined.joined_scheduled
    unfold HttpObservedJoined.runOrder at hs
    rw [h] at hs
    have hs' : some (out.map (fun r => r.pos)) = some HttpObservedJoined.runPlaces := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- THE LINE OF THE CACHE-STS ENTRY: its `run` is the scheduler model's schedule of the two printed rule sets joined
in the order of their groups' names, at the places `runPlaces` gives. -/
theorem httpCacheStsEntry_scheduled : Scheduled HttpObservedJoined.joined httpCacheStsEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := httpJoined_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf HttpObservedJoined.joined) = .ok out := by
    rw [placedOf_httpJoined]
    exact hout
  have hrun : httpCacheStsEntry.run =
      HttpObservedJoined.runPlaces.filterMap (fun i => HttpObservedJoined.joined[i]?) :=
    httpCacheStsEntry_run.trans HttpObservedJoined.joinedRun_places
  unfold Scheduled
  exact ⟨HttpObservedJoined.runPlaces, out, hout', hplaces, hrun⟩

end Assure.ModelWord
