-- SPDX-License-Identifier: Apache-2.0
namespace Solid.Wave1.PrivateExport

def check_9a35f64fdaed0cce (present : Bool) : Bool := !present
theorem sound_9a35f64fdaed0cce (present : Bool) : check_9a35f64fdaed0cce present = true ↔ present = false := by
  simp [check_9a35f64fdaed0cce]

end Solid.Wave1.PrivateExport
