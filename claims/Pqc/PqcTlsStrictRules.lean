import claims.OppackSources.PqcTlsStrictRules
namespace Policy.PqcTlsStrictRules
open Assure.Ops Assure.RuleSet Assure.PqcTlsStrictRules
set_option maxRecDepth 32768
set_option maxHeartbeats 2000000

inductive Evidence where
  | evstrict | evtransition | evdisallowed | evunknown

def Evidence.word : Evidence → String
  | .evstrict => "strict"
  | .evtransition => "transition"
  | .evdisallowed => "disallowed"
  | .evunknown => "unknown"

def observed (e : Evidence) : Option String :=
  let input : Fact := ⟨"bundle", "pqt.bundle", .known, none, none, [], "pqc_collector",
    [("site", .str "unit"), ("state", .str e.word)]⟩
  ((compose rules [] [input]).find? (fun f => f.kind == "pqta.obligation")).bind
    (fun f => f.getV "word")

/-- Full two-row native model, one canonical fact for each admitted evidence class. -/
theorem classification (e : Evidence) : observed e = some (match e with
  | .evstrict => "holds"
  | .evtransition => "fails"
  | .evdisallowed => "fails"
  | .evunknown => "not_observed"
) := by
  cases e <;> rfl

theorem no_downgrade : observed .evtransition = some "fails" := classification .evtransition

theorem incomplete : observed .evunknown = some "not_observed" := classification .evunknown

theorem positive_iff (e : Evidence) : observed e = some "holds" ↔ e = .evstrict := by
  cases e <;> simp [classification]

end Policy.PqcTlsStrictRules
