import grammar.TsGoal

/-! The generator of kernel/src/jsread/goal_of_table.txt: grammar/TsGoal.lean's `goalOf` at every combination of the
table's finite arguments (the eight suffixes; the walk's eight readings; three module forms; two Annex B values;
the three Detects and three Strips values; four starts: none, a flag, a hook a start file shows, a hook in code at
an offset), one line each, in this file's order. `main` prints the lines; the kernel's unit test t01 reads the
printed file and holds the kernel's table to it at every line. This file runs nothing while it compiles. -/

namespace Assure.TsGoalTable

open Assure.TsIngest Assure.TsGoal

def pathText (p : Path) : String := String.ofList (p.map (fun b => Char.ofNat b.toNat))
def triW : Tri → String | .yes => "yes" | .no => "no" | .unknown => "unknown"
def offW : Option Nat → String | some o => " offset=" ++ toString o | none => ""
def gW : G → String
  | .suffixStrips v => "suffixStrips strips=" ++ triW v
  | .otherType p => "otherType pkg=" ++ pathText p
  | .readingFailed p => "readingFailed pkg=" ++ pathText p
  | .notRegular p => "notRegular pkg=" ++ pathText p
  | .nodeModules => "nodeModules"
  | .noneToRoot => "noneToRoot"
  | .unregisteredSuffix => "unregisteredSuffix"
  | .retryForm k o => "retryForm kind=" ++ String.ofList k ++ " offset=" ++ toString o
  | .sureForm k o d => "sureForm kind=" ++ String.ofList k ++ " offset=" ++ toString o ++ " detects=" ++ triW d
  | .annexB o => "annexB offset=" ++ toString o
  | .tsStrips v => "tsStrips strips=" ++ triW v
  | .tsUntyped => "tsUntyped"
  | .startFlag f => "startFlag file=" ++ pathText f
  | .startHook f o => "startHook file=" ++ pathText f ++ offW o
def outW : GoalOutcome → String
  | .decided .script => "decided script"
  | .decided .module => "decided module"
  | .case (.twoTrees c) => "twoTrees " ++ gW c
  | .case (.outsideText c) => "outsideText " ++ gW c
def bytesOf (s : String) : Path := s.toList.map (fun c => c.toNat.toUInt8)
def pkg : Path := bytesOf "p/package.json"
def sfxs : List (Suffix × String) :=
  [(.ts, ".ts"), (.tsx, ".tsx"), (.mts, ".mts"), (.cts, ".cts"), (.js, ".js"), (.jsx, ".jsx"), (.mjs, ".mjs"),
   (.cjs, ".cjs")]
def reads : List (TypeReading × String) :=
  [(.present pkg moduleText, "present module"), (.present pkg commonjsText, "present commonjs"),
   (.present pkg "esm".toList, "present other"), (.absent pkg, "absent"), (.failed pkg .notObject, "failed"),
   (.notRegular pkg, "notRegular"), (.nodeModules, "nodeModules"), (.noneToRoot, "noneToRoot")]
def forms : List (ModuleForm × String) :=
  [(.none, "none"), (.sure "ExportDeclaration".toList 5, "sure"), (.retry "AwaitExpression".toList 6, "retry")]
def annexes : List (AnnexB × String) := [(.none, "none"), (.at 7, "at")]
def tris : List (Tri × String) := [(.yes, "yes"), (.no, "no"), (.unknown, "unknown")]
def starts : List (StartShows × String) :=
  [(.none, "none"), (.flag (bytesOf "Dockerfile"), "flag"), (.hook (bytesOf "Procfile") none, "hook"),
   (.hook (bytesOf "src/h.js") (some 9), "hookCode")]
def lines : List String := Id.run do
  let mut out : List String := []
  for (s, sw) in sfxs do
    for (r, rw) in reads do
      for (m, mw) in forms do
        for (a, aw) in annexes do
          for (d, dw) in tris do
            for (t, tw) in tris do
              for (st, stw) in starts do
                out := (sw ++ "|" ++ rw ++ "|" ++ mw ++ "|" ++ aw ++ "|" ++ dw ++ "|" ++ tw ++ "|" ++ stw ++ " => " ++
                  outW (goalOf s r m a d t st)) :: out
  return out.reverse

end Assure.TsGoalTable

/-- Prints the table, one line each, a line feed after the last. -/
def main : IO Unit := IO.println (String.intercalate "\n" Assure.TsGoalTable.lines)
