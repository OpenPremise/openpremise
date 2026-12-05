import profiles.PythonFlaskIdentityRules
import grammar.OpsEach

namespace Assure.PythonFlaskBoundedRouteTie

open Assure.Ops Assure.Vocab Assure.PythonFlaskIdentityRules

/-- The route rule in the generated production term, evaluated on its input relation. -/
private def routeResults (r : Relation) : Relation :=
  decideEach rule0.row r rule0.keys rule0.table rule0.stamp rule0.expects rule0.cap

/-- Under the published bound, O14 returns one decision per group. Interpreting
this as a decision per route requires the maker to supply a unique key per route. -/
theorem route_count_below_bound (r : Relation)
    (h : (groupsOf r rule0.keys rule0.expects).length < 4096) :
    (routeResults r).facts.length = (groupsOf r rule0.keys rule0.expects).length := by
  have bound : (groupsOf r rule0.keys rule0.expects).length ≤ rule0.cap := by
    change (groupsOf r rule0.keys rule0.expects).length ≤ 4095
    omega
  simp [routeResults, decideEach, bound]

/-- At the first excluded size the only output is the uncertain bound fact. -/
theorem route_result_at_bound (r : Relation)
    (h : 4096 ≤ (groupsOf r rule0.keys rule0.expects).length) :
    (routeResults r).facts = [overCapFact rule0.row rule0.keys rule0.stamp rule0.expects] := by
  have beyond : ¬ (groupsOf r rule0.keys rule0.expects).length ≤ rule0.cap := by
    change ¬ (groupsOf r rule0.keys rule0.expects).length ≤ 4095
    omega
  simp [routeResults, decideEach, beyond]

end Assure.PythonFlaskBoundedRouteTie
