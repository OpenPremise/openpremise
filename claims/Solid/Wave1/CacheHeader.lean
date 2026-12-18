-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.CacheHeader

def check_dd6f96b9dc29fd51 (a b : Bool) : Bool := a && b
theorem sound_dd6f96b9dc29fd51 (a b : Bool) : check_dd6f96b9dc29fd51 a b = true ↔ a = true ∧ b = true := by
  simp [check_dd6f96b9dc29fd51]

end Solid.Wave1.CacheHeader
