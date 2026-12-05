import profiles.HttpObservedFramingCookieRules
import grammar.E1Sched

/-! What the model's own checks say of the printed rule set of kernel/profiles/http-observed/framing-cookie
(profiles/HttpObservedFramingCookieRules.lean): statements over the term alone, each decided by the kernel, in the form
of profiles/HttpObservedCacheStsLoad.lean. It holds four lines: every row passes the row's own checks (`rows_valid`);
every row is of the fourteenth operator and carries its cap (`rows_each`); the rows as the scheduler's model takes them
(`placed`); and the scheduler's model runs the twenty rows in the rule file's order, the places 0 to 19 (`scheduled`).
The term's rows read two kinds, `hoa.admission_part` and `hoa.doc_part`, that no row of this term emits and that rows
of the nosniff group's term emit: the entry that answers this group's ids runs the two groups' rows joined
(profiles/HttpObservedFramingCookieJoined.lean), and this file's `scheduled` is of the term alone.

NOT ESTABLISHED HERE: that the term is what the evaluator's load decodes from the group's files; that an evaluator's
run of the rows is the model's, or that its scheduler is the scheduler's model; that the term alone is a rule set any
run takes; anything of what a word of the group's requirements means. -/

namespace Assure.HttpObservedFramingCookieLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.HttpObservedFramingCookieRules

/-- Every row passes the row's own checks (grammar/Vocab.lean, `Row.valid`). -/
theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide

/-- Every row is of the fourteenth operator, and its cap column is the cap its answers are read with. -/
theorem rows_each : ∀ r ∈ rules, r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by decide

/-- The rows as the scheduler's model takes them: each with its place in the rule file. -/
def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun (i : Nat) => rules[i]?.map (fun (r : EachRule) => ⟨i, r.row, []⟩))

/-- The scheduler's model (grammar/E1Sched.lean, `scheduleRows`) schedules the twenty rows of the term alone in the
order the rule file writes them. -/
theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun (r : E1Sched.Row) => r.pos))
     | .error _ => none) = some (List.range 20) := by decide +kernel

end Assure.HttpObservedFramingCookieLoad
