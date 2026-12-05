import profiles.HttpObservedFramingCookieJoined

/-! What the model's own checks say of the joined rule set of the observed HTTP profile's `framing-cookie` and
`nosniff` groups, in the run's order (profiles/HttpObservedFramingCookieJoined.lean, `joinedRun`): statements over the
printed terms alone, each decided by the kernel, in the form of profiles/HttpObservedJoinedLoad.lean. It holds two
lines: every joined row passes the row's own checks (`rows_valid`), and every joined row is of the fourteenth operator
and carries its cap (`rows_each`). The rows as the scheduler's model takes them and the model's order of them stand in
profiles/HttpObservedFramingCookieJoined.lean (`placed`, `joined_scheduled`).

NOT ESTABLISHED HERE: that either printed term is what the evaluator's load decodes from its group's files; that the
evaluator joins the two groups' rows, lookups and kind lists as written there; that the evaluator schedules the rows in
the run's order; what any requirement's answer means. -/

namespace Assure.HttpObservedFramingCookieJoinedLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.HttpObservedFramingCookieJoined

/-- Every joined row passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ joinedRun, r.row.valid = true := by decide

/-- Every joined row is of the fourteenth operator, and its cap column is the cap its answers are read with. -/
theorem rows_each : ∀ r ∈ joinedRun, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

end Assure.HttpObservedFramingCookieJoinedLoad
