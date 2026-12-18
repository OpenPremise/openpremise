-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.LeaseClose

def check_932109a64d4baf6f (seen : Bool) (i j : Nat) : Bool := seen && decide (i < j)
theorem sound_932109a64d4baf6f (seen : Bool) (i j : Nat) : check_932109a64d4baf6f seen i j = true ↔ seen = true ∧ i < j := by
  simp [check_932109a64d4baf6f]

end Solid.Wave1.LeaseClose
