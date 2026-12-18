-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.CookieSecure

def check_512645a442fd6f1b (a b : Bool) : Bool := a && b
theorem sound_512645a442fd6f1b (a b : Bool) : check_512645a442fd6f1b a b = true ↔ a = true ∧ b = true := by
  simp [check_512645a442fd6f1b]

end Solid.Wave1.CookieSecure
