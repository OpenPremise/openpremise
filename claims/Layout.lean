/-! The directory for the claims: the statements each certificate binds to, one family per file.
Phase 0 lays it out; this module only shows the build reaches it. -/

namespace Assure.Layout

/-- Decided by the kernel: the build of this directory checks at least one proof. -/
theorem claims_builds : (2 : Nat) + 2 = 4 := by decide

end Assure.Layout
