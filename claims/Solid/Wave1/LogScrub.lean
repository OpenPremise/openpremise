-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.LogScrub

def check_ef4426b1417c79f1 (seen : Bool) (i j k : Nat) : Bool := seen && (decide (i < j) && decide (j < k))
theorem sound_ef4426b1417c79f1 (seen : Bool) (i j k : Nat) : check_ef4426b1417c79f1 seen i j k = true ↔ seen = true ∧ (i < j ∧ j < k) := by
  simp [check_ef4426b1417c79f1]

end Solid.Wave1.LogScrub
