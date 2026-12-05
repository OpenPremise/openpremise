import profiles.PythonDjangoPrincipalReadRules
import grammar.E1Sched

namespace Assure.PythonDjangoPrincipalReadLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PythonDjangoPrincipalReadRules

/-- The claim reads the answer kind stamped for IDENT-6. -/
def answerKind : String := "djangoa.principal_read"

theorem emission : rule0.row.emit = answerKind := by decide

theorem answer_stamp : (answerKind, [("obligation", ["IDENT-6"])]) ∈ answerStamps := by decide

theorem row_valid : rule0.row.valid = true := by decide

theorem row_each : rule0.row.operation = .decideEach ∧ rule0.row.cap = some rule0.cap := by decide

theorem assumption_reference :
    ⟨"django.principal_read_assumption", "on", some "on_kind", none, none, none⟩ ∈ operandKeys := by decide

end Assure.PythonDjangoPrincipalReadLoad
