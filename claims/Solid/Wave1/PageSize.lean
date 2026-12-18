-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.PageSize

def check_58c5da3635228dd3 (n : Nat) : Bool := decide (n ≤ 100)
theorem sound_58c5da3635228dd3 (n : Nat) : check_58c5da3635228dd3 n = true ↔ n ≤ 100 := by
  simp [check_58c5da3635228dd3]

end Solid.Wave1.PageSize
