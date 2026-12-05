/-! The directory for the profiles: each profile's projection of the kernel's facts.
Phase 0 lays it out; this module only shows the build reaches it. -/

namespace Assure.Layout

/-- Decided by the kernel: the build of this directory checks at least one proof. -/
theorem profiles_builds : (2 : Nat) + 2 = 4 := by decide

end Assure.Layout
