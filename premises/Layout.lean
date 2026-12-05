/-! The directory for the premises: each library model's facts as cited axioms, admitted only through premises/MANIFEST.json.
Phase 0 lays it out; this module only shows the build reaches it. -/

namespace Assure.Layout

/-- Decided by the kernel: the build of this directory checks at least one proof. -/
theorem premises_builds : (2 : Nat) + 2 = 4 := by decide

end Assure.Layout
