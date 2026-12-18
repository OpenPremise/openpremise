-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.AuditLog

def check_a3fab34f92a77cf0 (seen : Bool) (i j : Nat) : Bool := seen && decide (i < j)
theorem sound_a3fab34f92a77cf0 (seen : Bool) (i j : Nat) : check_a3fab34f92a77cf0 seen i j = true ↔ seen = true ∧ i < j := by
  simp [check_a3fab34f92a77cf0]

end Solid.Wave1.AuditLog
