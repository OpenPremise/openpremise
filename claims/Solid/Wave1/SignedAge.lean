-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.SignedAge

def check_ed48e19eb896d99c (alg ct : Bool) (age : Nat) : Bool := alg && (ct && decide (age ≤ 300))
theorem sound_ed48e19eb896d99c (alg ct : Bool) (age : Nat) : check_ed48e19eb896d99c alg ct age = true ↔ alg = true ∧ (ct = true ∧ age ≤ 300) := by
  simp [check_ed48e19eb896d99c]

end Solid.Wave1.SignedAge
