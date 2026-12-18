-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.RetryLimit

def check_ec8a44f3198e1309 (n : Nat) : Bool := decide (n ≤ 4)
theorem sound_ec8a44f3198e1309 (n : Nat) : check_ec8a44f3198e1309 n = true ↔ n ≤ 4 := by
  simp [check_ec8a44f3198e1309]

end Solid.Wave1.RetryLimit
