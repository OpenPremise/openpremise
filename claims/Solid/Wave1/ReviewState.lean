-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.ReviewState

def check_ce1d5020ddbd0fda (before after : Nat) : Bool := decide (before = 0) && decide (after = 1)
theorem sound_ce1d5020ddbd0fda (before after : Nat) : check_ce1d5020ddbd0fda before after = true ↔ before = 0 ∧ after = 1 := by
  simp [check_ce1d5020ddbd0fda]

end Solid.Wave1.ReviewState
