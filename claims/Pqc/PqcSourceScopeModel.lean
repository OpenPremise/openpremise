import profiles.RuleSet

namespace PqcSourceScope

open Assure.Ops Assure.RuleSet

/-- A known summary of one submitted source unit. Identifiers carry no policy meaning. -/
def summary (kind id site producer : String) (prohibited complete nonempty : Bool) : Fact :=
  ⟨id, kind, .known, none, none, [], producer,
    [("site", .str site), ("prohibited", .bool prohibited),
     ("complete", .bool complete), ("nonempty", .bool nonempty)]⟩

/-- The obligation over the three independently valued evidence flags. -/
def meaning (prohibited complete nonempty : Bool) : Value :=
  if prohibited then .str "fails"
  else if complete && nonempty then .str "holds"
  else .str "not_observed"

/-- Read every emitted word. Exact singleton equality also shows the answer exists and is unique. -/
def words (rule : EachRule) (facts : List Fact) : List (Option Value) :=
  (rule.answers facts).map (fun f => f.value? "word")

end PqcSourceScope
