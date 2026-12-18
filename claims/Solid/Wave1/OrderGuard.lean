-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.OrderGuard

def check_68e588c6d9912d5d (seen : Bool) (i j : Nat) : Bool := seen && decide (i < j)
theorem sound_68e588c6d9912d5d (seen : Bool) (i j : Nat) : check_68e588c6d9912d5d seen i j = true ↔ seen = true ∧ i < j := by
  simp [check_68e588c6d9912d5d]

end Solid.Wave1.OrderGuard
