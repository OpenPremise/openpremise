import grammar.ReaderRecord

/-! THE READER's PROGRAM: three words, two of them over the one read-back function (grammar/ReaderReadBack.lean,
`readBack`), and one over the load alone.

    ReaderMain kind-parse --sentences F... --declaration-rows D --obligation ID --text T --out O
    ReaderMain kind-record --sentences F... --declaration-rows D --items I --out O
    ReaderMain kinds-check --sentences F... --declaration-rows D --out O

`kind-parse` reads the text T's bytes back for the kind ID and writes to O the claim as a JSON object of its members
in the kind's order (a parameter with no place absent), or `null`, with no line feed (K1Json `ordered`).
THE TEXT's BOUND: `kind-parse` holds T to the bound the record word holds an item's text to (grammar/ReaderRecord.lean,
`maxText`, one constant used by both words, 1024 bytes): a text of more bytes is not read; the word writes `null`,
exits 0 and writes one line to standard error saying the text is over the bound. A NAMED DIFFERENCE: the kernel's own
`kind-parse` holds its text to no such bound, so over a text of more than `maxText` bytes the kernel may read a
claim where this word writes `null`.
`kind-record` reads each item of I (an object of exactly `obligation` and `text`; one item an obligation, and no
line named) and writes to O the record of grammar/ReaderRecord.lean, its items in the order handed. It takes no
requirements file, since nothing of the record rests on one: a call that hands `--requirements` is refused as an
unknown flag. `kinds-check` writes to O one JSON list, one object for each kind of the files in the files' order:
`id`, `readable` (true or false), `reason` (the reason word of an unreadable kind, else null) and `clear` (whether
the kind is `Clear`; null where unreadable), with no line feed. `--sentences` may be given more than once, each
other flag exactly once.

AN UNREADABLE KIND (grammar/ReaderLoad.lean, `Unreadable`) refuses nothing: `kind-parse` of it writes `null`, exits 0
and writes one line to standard error naming the kind and its reason word; `kind-record` writes `claim` null for
each of its items; every other kind of the files is read as before. It does not make the call exit 2, and its texts
are never read. A kind that is not `Clear` is read like any other.

EXITS: 0 where every input was read and the output written, whatever the texts read to (and for `kinds-check`, every
kind readable and `Clear`). 1 for `kinds-check` only, where a kind is unreadable or not `Clear`, the list written.
2, with one line to standard error and nothing written, where: the call is malformed (an unknown word or flag, a
flag without its value or given twice, a required flag missing, an `--out` that names one of the call's input
files); the part file of `--out` (O with `.part` added) already stands as a name in its folder, of any type, a link
included; a file cannot be read; a sentences or rows file is not of its form or is refused by the load
(grammar/ReaderLoad.lean, among them an obligation id twice in the files handed); an items file is not of its form
(grammar/ReaderRecord.lean, among them an item whose keys are not exactly `obligation` and `text`, so an item that
holds `line_sha256`); an obligation the sentences files do not hold; an obligation twice in the items file; more
items than the bound or a record over its bound; or the output cannot be written. The output is written under a
second name in the same folder (O with `.part` added), a file the call makes new (opened so that the open fails
where the name stands), and then renamed to O, so a refusal or a failed write leaves no part-written file at O.
A PART FILE THAT STOOD BEFORE THE CALL refuses the call before any input is read: nothing is written and nothing is
removed. A failed write removes the part file only where the call itself made it. So no call removes or replaces a
part file it did not write; a file that stood at O itself is replaced by a call that writes, and by no other.

No theorem is stated about this program's reading and writing of files; that a program built from it computes the
read-back and writes it is evidence, and no theorem. -/

namespace Assure.Reader

/-- A call's flags as pairs of a flag and its value; none where a flag has no value. -/
def pairs : List String → Option (List (String × String))
  | [] => some []
  | [_] => none
  | f :: v :: r => (pairs r).map ((f, v) :: ·)

/-- The values of a flag, in order. -/
def valuesOf (ps : List (String × String)) (f : String) : List String := (ps.filter (·.1 == f)).map (·.2)

/-- The one value of a flag that must be given once. -/
def onceOf (ps : List (String × String)) (f : String) : Except String String :=
  match valuesOf ps f with
  | [v] => .ok v
  | [] => .error s!"{f} is required"
  | _ => .error s!"{f} given twice"

/-- An `Except` lifted to the program: its value, or its line thrown as the program's error. -/
def orFail {α : Type} : Except String α → IO α
  | .ok a => pure a
  | .error w => throw (IO.userError w)

/-- A file's bytes, or the line naming what could not be read. -/
def readFile (what path : String) : IO ByteArray := do
  try IO.FS.readBinFile path catch _ => throw (IO.userError s!"{what}: unreadable")

/-- What a word hands back: the bytes to write, the path to write them to, a line for standard error where one is
due (an unreadable kind), and the exit where written. -/
structure Outcome where
  bytes : ByteArray
  out : String
  note : Option String
  code : UInt32

/-- A kind's line for `kinds-check`: its id, whether it is readable (with its reason word where not), and whether it
is `Clear` (null where unreadable). -/
def checkRow (l : Loaded) : K1Json.Value :=
  match l.read with
  | .ok k => .obj [("id", .str l.id), ("readable", .bool true), ("reason", .null), ("clear", .bool (decide (Clear k)))]
  | .error r => .obj [("id", .str l.id), ("readable", .bool false), ("reason", .str r.word), ("clear", .null)]

/-- Whether a kind is readable and `Clear`. -/
def checkGood (l : Loaded) : Bool :=
  match l.read with
  | .ok k => decide (Clear k)
  | .error _ => false

/-- Whether two paths name one file: the same text, or both standing and resolving to one path. -/
def samePath (a b : String) : IO Bool := do
  if a == b then return true
  try
    let ra ← IO.FS.realPath a
    let rb ← IO.FS.realPath b
    return ra == rb
  catch _ => return false

/-- Whether a path stands as a name in its folder, of any type and a link not followed (so a link that leads
nowhere stands). -/
def partStands (p : String) : IO Bool := do
  try
    let _ ← System.FilePath.symlinkMetadata p
    return true
  catch _ => return false

/-- The word's work: the bytes to write and the path to write them to. -/
def run (word : String) (args : List String) : IO Outcome := do
  let ps ← orFail (match pairs args with
    | some ps => .ok ps
    | none => .error "a flag without its value")
  let allowed := if word == "kind-parse" then ["--sentences", "--declaration-rows", "--obligation", "--text", "--out"]
    else if word == "kind-record" then
      ["--sentences", "--declaration-rows", "--items", "--out"]
    else ["--sentences", "--declaration-rows", "--out"]
  if !(ps.all fun p => allowed.contains p.1) then throw (IO.userError "an unknown flag")
  let files := valuesOf ps "--sentences"
  if files.isEmpty then throw (IO.userError "no --sentences")
  let rowsPath ← orFail (onceOf ps "--declaration-rows")
  let out ← orFail (onceOf ps "--out")
  let inputs := ps.filter (·.1 != "--out") |>.map (·.2)
  for i in inputs do
    if (← samePath out i) || (← samePath (out ++ ".part") i) then
      throw (IO.userError "--out names one of the call's input files")
  if ← partStands (out ++ ".part") then throw (IO.userError "the part file of --out already stands")
  if word == "kind-parse" then
    let ob ← orFail (onceOf ps "--obligation")
    let textPath ← orFail (onceOf ps "--text")
    let fbs ← files.mapM (readFile "sentences file")
    let rb ← readFile "declaration rows" rowsPath
    let tb ← readFile "text" textPath
    let ks ← orFail (loadKinds fbs rb)
    let l ← orFail (findKind ks ob)
    match l.read with
    | .ok k =>
      if tb.size > maxText then
        pure ⟨K1Json.ordered .null, out, some s!"obligation {ob}: the text is over the bound of {maxText} bytes", 0⟩
      else pure ⟨K1Json.ordered (claimJson k (readBack k tb.toList)), out, none, 0⟩
    | .error r => pure ⟨K1Json.ordered .null, out, some s!"obligation {ob}: unreadable: {r.word}", 0⟩
  else if word == "kind-record" then
    let itemsPath ← orFail (onceOf ps "--items")
    let fbs ← files.mapM (readFile "sentences file")
    let rb ← readFile "declaration rows" rowsPath
    let ib ← readFile "items" itemsPath
    let ks ← orFail (loadKinds fbs rb)
    let its ← orFail (loadItems ib)
    let items ← orFail (recordItems ks its)
    let doc := docBytes (record (fbs.map sumOf) (sumOf rb) items)
    if doc.size > maxDoc then throw (IO.userError "the record over the bound")
    pure ⟨doc, out, none, 0⟩
  else
    let fbs ← files.mapM (readFile "sentences file")
    let rb ← readFile "declaration rows" rowsPath
    let ks ← orFail (loadKinds fbs rb)
    pure ⟨K1Json.ordered (.arr (ks.map checkRow)), out, none, if ks.all checkGood then 0 else 1⟩

end Assure.Reader

/-- The program's entry: the word, then its flags; the word's exit where written, 2 refused with one line. -/
def main (args : List String) : IO UInt32 := do
  let usage := "ReaderMain: usage: the word is kind-parse, kind-record or kinds-check"
  match args with
  | word :: rest =>
    if word != "kind-parse" && word != "kind-record" && word != "kinds-check" then
      IO.eprintln usage
      return 2
    try
      let o ← Assure.Reader.run word rest
      let part := o.out ++ ".part"
      let made ← try
          let h ← IO.FS.Handle.mk part .writeNew
          pure (some h)
        catch _ => pure none
      match made with
      | none =>
        IO.eprintln s!"ReaderMain: {word}: the output could not be written"
        return 2
      | some h =>
        try
          h.write o.bytes
          h.flush
          IO.FS.rename part o.out
        catch _ =>
          try IO.FS.removeFile part catch _ => pure ()
          IO.eprintln s!"ReaderMain: {word}: the output could not be written"
          return 2
      if let some n := o.note then IO.eprintln s!"ReaderMain: {word}: {n}"
      return o.code
    catch e =>
      IO.eprintln s!"ReaderMain: {word}: {e}"
      return 2
  | [] =>
    IO.eprintln usage
    return 2
