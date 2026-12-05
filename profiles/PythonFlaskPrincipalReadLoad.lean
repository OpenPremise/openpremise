import profiles.PythonFlaskPrincipalReadRules
import profiles.PythonFlaskIdentityRules
import grammar.E1Sched

namespace Assure.PythonFlaskPrincipalReadLoad

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PythonFlaskPrincipalReadRules

/-- The claim reads the answer kind stamped for IDENT-6. -/
def answerKind : String := "flaska.principal_read"

theorem emission : rule0.row.emit = answerKind := by decide

def identityAnswerKind : String := "flaska.obligation"

theorem identity_emission : PythonFlaskIdentityRules.rule2.row.emit = identityAnswerKind := by decide

theorem answer_stamp : (answerKind, [("obligation", ["IDENT-6"])]) ∈ answerStamps := by decide

theorem row_valid : rule0.row.valid = true := by decide

theorem row_each : rule0.row.operation = .decideEach ∧ rule0.row.cap = some rule0.cap := by decide

theorem assumption_reference :
    ⟨"flask.principal_read_assumption", "on", some "on_kind", none, none, none⟩ ∈ operandKeys := by decide

end Assure.PythonFlaskPrincipalReadLoad
