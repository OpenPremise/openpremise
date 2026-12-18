-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.InvoiceScope

def check_f708c9fb3acb00c0 (seen : Bool) (i j : Nat) : Bool := seen && decide (i < j)
theorem sound_f708c9fb3acb00c0 (seen : Bool) (i j : Nat) : check_f708c9fb3acb00c0 seen i j = true ↔ seen = true ∧ i < j := by
  simp [check_f708c9fb3acb00c0]

end Solid.Wave1.InvoiceScope
