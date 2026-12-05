import profiles.PythonDjangoWithheldRules

namespace Assure.PythonDjangoWithheldLoad

open Assure.Vocab Assure.PythonDjangoWithheldRules

/-- The code premise refers to the entry fact through its kind operand. -/
theorem assumption_reference :
    ⟨"django.withheld_assumption", "on", some "on_kind", none, none, none⟩ ∈ operandKeys := by decide

end Assure.PythonDjangoWithheldLoad
