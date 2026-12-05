/-! The directory for the grammar: each proposer's schema as data, and later the shared grammar.
Phase 0 lays it out; this module only shows the build reaches it. -/

namespace Assure.Layout

/-- Decided by the kernel: the build of this directory checks at least one proof. -/
theorem grammar_builds : (2 : Nat) + 2 = 4 := by decide

end Assure.Layout
