import grammar.G2EnvRecord

/-! The gate entry for grammar/G2/MODES.json and grammar/G2/SCHEDULE.json: run `Assure.G2EnvRecord.recordCheck`
over the two files' bytes.

    lean --run grammar/G2EnvRun.lean <MODES.json> <SCHEDULE.json>

with LEAN_PATH at the build directory holding grammar/G2EnvRecord.olean. It prints `RECORD true` and exits 0 when
the check holds (so `RecordGoal` holds of those bytes, by `recordCheck_sound`), else `RECORD false` and exits 1. No
theorem is stated about a file's bytes here. -/

def main (args : List String) : IO UInt32 := do
  match args with
  | [modesPath, schedPath] =>
    let mb ← IO.FS.readBinFile modesPath
    let sb ← IO.FS.readBinFile schedPath
    let ok := Assure.G2EnvRecord.recordCheck mb sb
    IO.println s!"RECORD {ok}"
    return (if ok then 0 else 1)
  | _ =>
    IO.eprintln "usage: G2EnvRun <MODES.json> <SCHEDULE.json>"
    return 2
