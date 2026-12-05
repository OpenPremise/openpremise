import profiles.PythonStdlibHttpSelectedEntryRules
import grammar.E1Sched

namespace Assure.PythonStdlibHttpSelectedEntryLoad

open Assure.RuleSet Assure.PythonStdlibHttpSelectedEntryRules

theorem rows_valid : ∀ r ∈ rules, r.row.valid = true := by decide

def placed : List E1Sched.Row :=
  (List.range rules.length).filterMap (fun i => rules[i]?.map (fun r => ⟨i, r.row, []⟩))

theorem scheduled :
    (match E1Sched.scheduleRows placed with
     | .ok out => some (out.map (fun r => r.pos))
     | .error _ => none) = some [0] := by decide +kernel

/-- Outcomes of the bounded selected HTTP branch, after the stock server reaches the method. -/
inductive SelectedHttpExit
  | publicReply
  | denied
  | protectedReply

/-- Abstract the exact public-path branch and the caller's handling of a helper result.
The extraction of these branch inputs from Python source is a separate proof obligation. -/
def selectedHttpExit (publicPathMatches helperAccepts stopsOnFalse : Bool) : SelectedHttpExit :=
  if publicPathMatches then .publicReply
  else if !helperAccepts && stopsOnFalse then .denied
  else .protectedReply

theorem inherited_false_denies (publicPathMatches helperAccepts : Bool)
    (protectedPath : publicPathMatches = false) (helperRejects : helperAccepts = false) :
    selectedHttpExit publicPathMatches helperAccepts true = .denied := by
  simp [selectedHttpExit, protectedPath, helperRejects]

theorem inherited_false_falls_through (publicPathMatches helperAccepts : Bool)
    (protectedPath : publicPathMatches = false) (helperRejects : helperAccepts = false) :
    selectedHttpExit publicPathMatches helperAccepts false = .protectedReply := by
  simp [selectedHttpExit, protectedPath, helperRejects]

end Assure.PythonStdlibHttpSelectedEntryLoad
