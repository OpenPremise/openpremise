import profiles.ModelWordScheduled
import profiles.HttpObservedFramingCookieJoined
import profiles.ModelWordEntryHttpFramingCookie

/-! The line that the framing-cookie entry's `run` (profiles/ModelWordEntryHttpFramingCookie.lean,
`httpFramingCookieEntry`) is the scheduler model's schedule of its printed terms, in the form of
`httpCacheStsEntry_scheduled` (profiles/ModelWordEntryHttpCacheStsScheduled.lean, using `Scheduled` from
profiles/ModelWordScheduled.lean): its terms are the two printed rule sets of
profiles/HttpObservedFramingCookieRules.lean and profiles/HttpObservedNosniffRules.lean joined in the order of their
groups' names (profiles/HttpObservedFramingCookieJoined.lean, `joined`), and the places are that file's `runPlaces`.
Its first half is the theorem `joined_scheduled` of that file as that file proves it; its second half is that file's
`joinedRun_places` with the line that the entry's `run` is that file's `joinedRun` (`httpFramingCookieEntry_run`).
Beside it, the entry's member lookups and kinds' declarations are that file's joined ones.

WHAT AN ENTRY SAYS: only that the table's program's word for its ids is the model's word on the facts; this line says
only that the entry's run is the scheduler model's order of its terms joined.

NOT ESTABLISHED HERE: that an evaluator's scheduler is this model, or that an evaluator's run is the model's; that an
evaluator joins a profile's groups in the order of their names; that either term is what the evaluator's load decodes;
anything of a run or of what a word means. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The framing-cookie entry's run, as written out in its file, is the joined run of
profiles/HttpObservedFramingCookieJoined.lean, row for row. -/
theorem httpFramingCookieEntry_run :
    httpFramingCookieEntry.run = HttpObservedFramingCookieJoined.joinedRun := by
  rfl

/-- The framing-cookie entry's member lookups are the two groups' member lookups joined in the order of the groups'
names. -/
theorem httpFramingCookieEntry_members :
    httpFramingCookieEntry.members = HttpObservedFramingCookieJoined.joinedMembers := by
  rfl

/-- The framing-cookie entry's kinds' declarations are the two groups' makers' kinds joined, then their answer kinds
joined. -/
theorem httpFramingCookieEntry_decls :
    httpFramingCookieEntry.decls =
      HttpObservedFramingCookieJoined.joinedMakerKinds ++ HttpObservedFramingCookieJoined.joinedAnswerKinds := by
  rfl

/-- At the observed HTTP framing-cookie joined rule set, the rows as placed by `placedOf` are the rows as
profiles/HttpObservedFramingCookieJoined.lean places them. -/
theorem placedOf_httpFramingCookieJoined :
    placedOf HttpObservedFramingCookieJoined.joined =
      HttpObservedFramingCookieJoined.placed HttpObservedFramingCookieJoined.joined := by
  rfl

/-- What the theorem `joined_scheduled` of profiles/HttpObservedFramingCookieJoined.lean says, with the model's answer
named: the scheduler's model answers the joined rows with rows whose places are `runPlaces` in order. -/
theorem httpFramingCookieJoined_scheduled_out :
    ∃ out : List E1Sched.Row,
      E1Sched.scheduleRows
          (HttpObservedFramingCookieJoined.placed HttpObservedFramingCookieJoined.joined) = .ok out ∧
        out.map (fun (r : E1Sched.Row) => r.pos) = HttpObservedFramingCookieJoined.runPlaces := by
  cases h : E1Sched.scheduleRows
      (HttpObservedFramingCookieJoined.placed HttpObservedFramingCookieJoined.joined) with
  | error e =>
    have hs := HttpObservedFramingCookieJoined.joined_scheduled
    unfold HttpObservedFramingCookieJoined.runOrder at hs
    rw [h] at hs
    have hs' : (none : Option (List Nat)) = some HttpObservedFramingCookieJoined.runPlaces := hs
    cases hs'
  | ok out =>
    have hs := HttpObservedFramingCookieJoined.joined_scheduled
    unfold HttpObservedFramingCookieJoined.runOrder at hs
    rw [h] at hs
    have hs' : some (out.map (fun (r : E1Sched.Row) => r.pos)) =
        some HttpObservedFramingCookieJoined.runPlaces := hs
    exact ⟨out, rfl, Option.some.inj hs'⟩

/-- THE LINE OF THE FRAMING-COOKIE ENTRY: its `run` is the scheduler model's schedule of the two printed rule sets
joined in the order of their groups' names, at the places `runPlaces` gives. -/
theorem httpFramingCookieEntry_scheduled :
    Scheduled HttpObservedFramingCookieJoined.joined httpFramingCookieEntry.run := by
  obtain ⟨out, hout, hplaces⟩ := httpFramingCookieJoined_scheduled_out
  have hout' : E1Sched.scheduleRows (placedOf HttpObservedFramingCookieJoined.joined) = .ok out := by
    rw [placedOf_httpFramingCookieJoined]
    exact hout
  have hrun : httpFramingCookieEntry.run =
      HttpObservedFramingCookieJoined.runPlaces.filterMap
        (fun (i : Nat) => HttpObservedFramingCookieJoined.joined[i]?) :=
    httpFramingCookieEntry_run.trans HttpObservedFramingCookieJoined.joinedRun_places
  unfold Scheduled
  exact ⟨HttpObservedFramingCookieJoined.runPlaces, out, hout', hplaces, hrun⟩

end Assure.ModelWord
