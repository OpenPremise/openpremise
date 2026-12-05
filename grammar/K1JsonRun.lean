import grammar.K1Json

/-! The gate entry for pinned data files: run the proved reader `Assure.K1Json` over a file's bytes.

    lean --run grammar/K1JsonRun.lean (parse|unique) <file>

with LEAN_PATH at the build directory holding grammar/K1Json.olean. It prints the `ordered` bytes of the value and
exits 0, or prints `REFUSED <reason>` (`ParseError.reason`) and exits 2 (json.rs's ParseError → exit 2). A gate
compares the output with the Lean constant's own rendering; no theorem is stated about a file's bytes here. -/

namespace Assure.K1JsonRun

open Assure.K1Json

def run (mode : String) (d : ByteArray) : Except ParseError Value :=
  if mode = "unique" then parseUnique d else parse d

end Assure.K1JsonRun

def main (args : List String) : IO UInt32 := do
  match args with
  | [mode, path] =>
    if mode ≠ "parse" ∧ mode ≠ "unique" then
      IO.eprintln "usage: K1JsonRun (parse|unique) <file>"
      return 1
    let d ← IO.FS.readBinFile path
    match Assure.K1JsonRun.run mode d with
    | .ok v =>
      (← IO.getStdout).write (Assure.K1Json.ordered v)
      return 0
    | .error e =>
      IO.println s!"REFUSED {e.reason}"
      return 2
  | _ =>
    IO.eprintln "usage: K1JsonRun (parse|unique) <file>"
    return 1
