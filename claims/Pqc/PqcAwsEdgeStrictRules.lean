import claims.OppackSources.PqcAwsEdgeStrictRules

namespace Policy.PqcAwsEdgeStrictRules

open Assure.Ops Assure.RuleSet Assure.PqcAwsEdgeStrictRules
set_option maxRecDepth 32768
set_option maxHeartbeats 2000000

inductive Evidence where
  | evStrict | evTransition | evDisallowed | evUnknown

def Evidence.word : Evidence → String
  | .evStrict => "strict"
  | .evTransition => "transition"
  | .evDisallowed => "disallowed"
  | .evUnknown => "unknown"

def Evidence.expected : Evidence → String
  | .evStrict => "holds"
  | .evTransition | .evDisallowed => "fails"
  | .evUnknown => "not_observed"

def evidenceFact (id site : String) (e : Evidence) : Fact :=
  ⟨id, "pqaws.bundle", .known, none, none, [], "pqc_collector",
    [("site", .str site), ("state", .str e.word)]⟩

def observed (facts : List Fact) : Option String :=
  ((compose rules [] facts).find? (fun f => f.kind == "pqawsa.obligation")).bind
    (fun f => f.getV "word")

theorem classification (e : Evidence) :
    observed [evidenceFact "bundle" "unit" e] = some e.expected := by
  cases e <;> rfl

theorem no_downgrade : observed [evidenceFact "bundle" "unit" .evTransition] = some "fails" := by
  exact classification .evTransition

theorem incomplete : observed [evidenceFact "bundle" "unit" .evUnknown] = some "not_observed" := by
  exact classification .evUnknown

theorem empty : observed [] = none := by
  rfl

end Policy.PqcAwsEdgeStrictRules
