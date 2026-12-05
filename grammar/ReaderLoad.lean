import grammar.ReaderRoundTrip
import grammar.K1Json

/-! THE LOAD of the reader's kinds from the bytes of the sentences files and of the declaration rows file, read by
the tree's JSON reader (grammar/K1Json.lean, `parseUnique`). A refusal is one line of text and refuses the whole call.

WHAT THE LOAD REFUSES (the whole call; `loadFiles`). Of the kernel's load refusals (kernel/src/sentences/mod.rs): a
file that is not one JSON document or not an object; a schema outside v1, v2 and v3; `obligations`, `sentences`,
`parameters` or `parameter_documents` not a list; an obligation, sentence, parameter or entry that is not an object;
an `obligation_id`, `text`, `name`, `type`, `obligation`, `parameter` or `document` that is not a text; a v2 or v3
`many` that is not true or false; a brace that opens or closes no place; a place that names no parameter; an
obligation with no sentence; a parameter's name twice in one obligation; an entry that names no obligation of its
own file, or no parameter of that obligation; two entries for one parameter of one obligation; a parameter that no
entry names. It also refuses an obligation id that stands twice in the files handed, in one file (the kernel refuses
it) or across two files (the kernel takes the same id in two profiles; the reader, which finds a kind by its id,
refuses it), whichever id is asked. Of the rows file: not one JSON document, not an object, `rows` not a list, a row
that is not an object, and a `matches` row whose `at` is not a list led by a document's name.

WHAT MAKES A KIND UNREADABLE (`classify`, the reason words `Unreadable`): a kind the reader cannot hold never
refuses the file's other kinds; it is handed on with its reason word and no text of it is read. A kind is unreadable
where a parameter is not held (not `many`, not of type `string`, or a v1 parameter: `parameter-not-held`); where a
parameter's PATTERN CANNOT BE TAKEN from the rows (its document has a `matches` row, in any letter case, that is not
exactly keyword `matches` with `at` the document and the every-item step and nothing more: `pattern-row-shape`; two
such rows: `pattern-twice`; no such row: `pattern-none`; a `literal` that is no text: `pattern-literal`; a name the
reader does not know: `pattern-unknown`); or where the kind made is not `Loadable` (`not-loadable`).
THE ORDER THE CODE CHECKS IN (`classify`, `patternOf`), which decides the one word a kind is given: first whether
every parameter is held, over all the kind's parameters (`parameter-not-held`); then each parameter's pattern, in
the kind's order of parameters, the FIRST parameter whose pattern cannot be taken giving the word, whatever a later
parameter would give (a first parameter with no row and a second whose row is of another shape: `pattern-none`);
for one parameter's document, a row of another shape first (`pattern-row-shape`, whatever other rows name it), then
no row (`pattern-none`), then two or more rows (`pattern-twice`), then the one row's `literal`: a known name gives
the pattern, an unknown name `pattern-unknown`, a literal that is no text or none `pattern-literal`; last, whether
the kind made is `Loadable` (`not-loadable`). THE LOAD NEVER ASSIGNS THE FALLBACK PATTERN to a parameter (`Clear` of
a kind with no parameter is decided over it all the same: grammar/ReaderPattern.lean).
THE LOAD READS A DOCUMENT's `matches` ROW ALONE: rows of other keywords for the same document are the kernel's to
hold when it checks a declaration, so a value such a row would refuse (longer than a length bound, say, or outside
a list of members) can read here to a claim. A kind that is not `Clear` IS LOADED AND READ: WHOLE, the lemma
between the fixed parts and UNIQUE do not ask `Clear`; `Clear` gives only that a filled sentence always reads back
(ROUND TRIP).

WHAT IT LEAVES TO THE KERNEL (the kernel has loaded the same files, and none of these makes the reader's functions
wrong): the closed key lists (and so a missing `literal`, `profile_id` and the like), the name form, the type list,
the sentences' sha256, a text twice, the scope kinds and stacks, the phrasings rule, `held_to`, the frame, a profile
id twice, and every rule of the declaration rows file but the `matches` rows' `at`. -/

namespace Assure.Reader

open Assure.K1Json

/-- A member of a JSON object by its key. -/
def getKey (m : List (String × Value)) (k : String) : Option Value := m.lookup k

/-- A JSON object's members, where the value is an object. -/
def asObj : Value → Option (List (String × Value))
  | .obj m => some m
  | _ => none

/-- A JSON list's items, where the value is a list. -/
def asArr : Value → Option (List Value)
  | .arr a => some a
  | _ => none

/-- A JSON text, where the value is a text. -/
def asStr : Value → Option String
  | .str s => some s
  | _ => none

/-- An option made a load step: its value, or the refusal `why`. -/
def need {α : Type} (why : String) : Option α → Except String α
  | some a => .ok a
  | none => .error why

/-- A load step with its refusal's line changed by `f`. -/
def mapErr {α : Type} (f : String → String) : Except String α → Except String α
  | .ok a => .ok a
  | .error w => .error (f w)

/-- The member `k` of an object, a text, or the refusal naming the key. -/
def strKey (m : List (String × Value)) (k : String) : Except String String :=
  need s!"key {k}: not a text" ((getKey m k).bind asStr)

/-- The member `k` of an object, a list, or the refusal naming the key. -/
def arrKey (m : List (String × Value)) (k : String) : Except String (List Value) :=
  need s!"key {k}: not a list" ((getKey m k).bind asArr)

/-- A parameter of a sentences file as the load reads it: its name, and whether the reader holds it (a v2 or v3
parameter whose `many` is true and whose type is `string`). -/
def loadParam (v2 : Bool) (v : Value) : Except String (String × Bool) := do
  let m ← need "parameter: not an object" (asObj v)
  let name ← strKey m "name"
  let ty ← strKey m "type"
  if !v2 then return (name, false)
  match getKey m "many" with
  | some (.bool b) => pure (name, b && ty == "string")
  | _ => throw s!"parameter {name}: key many: not true or false"

/-- A sentence's parts from its object: a v2 or v3 text read as a template, a v1 text one fixed part. -/
def loadSentence (v2 : Bool) (ps : List String) (v : Value) : Except String Sentence := do
  let m ← need "sentence: not an object" (asObj v)
  let text ← strKey m "text"
  if v2 then
    match template ps text with
    | .ok parts => pure ⟨parts⟩
    | .error w => throw s!"sentence: {w}"
  else pure ⟨plainParts text⟩

/-- An obligation as the load reads it, before its patterns are taken: its id, each parameter's name and whether
the reader holds it, and its sentences. -/
abbrev RawOb := String × List (String × Bool) × List Sentence

/-- An obligation's id, parameters and sentences; refused where a parameter's name stands twice (as the kernel
refuses it) or the obligation has no sentence. -/
def loadObligation (v2 : Bool) (v : Value) : Except String RawOb := do
  let m ← need "obligation: not an object" (asObj v)
  let id ← strKey m "obligation_id"
  let here := fun (w : String) => s!"obligation {id}: {w}"
  let ps ← mapErr here (do (← arrKey m "parameters").mapM (loadParam v2))
  let names := ps.map (·.1)
  if !names.Nodup then throw (here "a parameter's name twice")
  let ss ← mapErr here (do (← arrKey m "sentences").mapM (loadSentence v2 names))
  if ss.isEmpty then throw (here "no sentence")
  pure (id, ps, ss)

/-- An entry of `parameter_documents`: its obligation, its parameter and its document. -/
def loadEntry (v : Value) : Except String (String × String × String) := do
  let m ← need "parameter_documents: an entry that is not an object" (asObj v)
  pure (← strKey m "obligation", ← strKey m "parameter", ← strKey m "document")

/-- An obligation of a file with each parameter's document: its id, each parameter's name, whether the reader holds
it and its document, and its sentences. -/
abbrev FileOb := String × List (String × Bool × String) × List Sentence

/-- A file's entries held to its obligations as the kernel holds them: each entry names an obligation of ITS file
and a parameter of that obligation, no obligation and parameter twice, and every parameter named by an entry; each
obligation then with each parameter's document. -/
def withDocs (os : List RawOb) (es : List (String × String × String)) : Except String (List FileOb) := do
  for e in es do
    match os.find? (·.1 == e.1) with
    | none => throw s!"parameter_documents: an entry that names no obligation of its file ({e.1})"
    | some (_, ps, _) =>
      if !(ps.any (·.1 == e.2.1)) then
        throw s!"parameter_documents: an entry that names no parameter of its obligation ({e.1}, {e.2.1})"
  if !(es.map fun e => (e.1, e.2.1)).Nodup then
    throw "parameter_documents: two entries for one parameter of one obligation"
  os.mapM fun (id, ps, ss) => do
    let pds ← ps.mapM fun (p, held) =>
      match es.find? fun e => e.1 == id && e.2.1 == p with
      | some e => pure (p, held, e.2.2)
      | none => throw s!"obligation {id}: parameter {p}: no entry of parameter_documents names it"
    pure (id, pds, ss)

/-- One sentences file: its obligations, each parameter with its document. -/
def loadSentencesFile (b : ByteArray) : Except String (List FileOb) := do
  let v ← match parseUnique b with
    | .ok v => pure v
    | .error e => throw s!"not one JSON document: {e.reason}"
  let m ← need "not an object" (asObj v)
  let schema ← strKey m "schema"
  let v2 ← if schema = "assure-core.profile.sentences/v1" then pure false
    else if schema = "assure-core.profile.sentences/v2" ∨ schema = "assure-core.profile.sentences/v3" then pure true
    else throw "key schema: not the form's schema"
  let os ← (← arrKey m "obligations").mapM (loadObligation v2)
  let es ← (← arrKey m "parameter_documents").mapM loadEntry
  withDocs os es

/-- Whether a step list is exactly a document's every item: the document's name, then `{"every": "item"}`. -/
def everyItem : List Value → Bool
  | [.str _, .obj [("every", .str "item")]] => true
  | _ => false

/-- A `matches` row as the load reads it: its literal where the row is exactly of the one shape the reader knows
(keyword `matches`, `at` the document and the every-item step, nothing more), none where it is of another shape. -/
abbrev MatchRow := String × Option (Option Value)

/-- The declaration rows file's rows whose keyword is `matches` in any letter case, each by its document (the
first step of its `at`): `some lit` for a row of the one shape (`lit` its `literal`, none where it has none), `none`
for any other shape. A row that is not an object, or a `matches` row whose `at` is not a list led by a text, is
refused. -/
def loadRows (b : ByteArray) : Except String (List MatchRow) := do
  let v ← match parseUnique b with
    | .ok v => pure v
    | .error e => throw s!"declaration rows: not one JSON document: {e.reason}"
  let m ← need "declaration rows: not an object" (asObj v)
  let rows ← need "declaration rows: key rows: not a list" ((getKey m "rows").bind asArr)
  let one := fun (r : Value) => (do
    let rm ← need "declaration rows: a row that is not an object" (asObj r)
    match getKey rm "keyword" with
    | some (.str kw) =>
      if kw.toLower != "matches" then pure [] else
      match getKey rm "at" with
      | some (.arr (.str d :: steps)) =>
        if kw == "matches" && everyItem (.str d :: steps) then pure [(d, some (getKey rm "literal"))]
        else pure [(d, none)]
      | _ => throw "declaration rows: a matches row whose at is not a list led by a document's name"
    | _ => pure [] : Except String (List MatchRow))
  pure (← rows.mapM one).flatten

/-- THE REASON WORDS, a closed list: why a kind is UNREADABLE (the reader cannot hold it; it reads no text of it,
and the file's other kinds are read as before). -/
inductive Unreadable where
  /-- `not-loadable`: the kind is not `Loadable` (two places of one parameter in one sentence, two places side by
  side, or an empty fixed part). -/
  | notLoadable
  /-- `parameter-not-held`: a parameter is not `many`, or not of type `string`, or is a parameter of a v1 file. -/
  | paramNotHeld
  /-- `pattern-row-shape`: a parameter's document has a `matches` row (in any letter case) that is not exactly of
  the one shape the reader knows. -/
  | rowShape
  /-- `pattern-unknown`: a parameter's document's row names a pattern the reader does not know. -/
  | patUnknown
  /-- `pattern-twice`: two rows name a pattern for a parameter's document. -/
  | patTwice
  /-- `pattern-literal`: a parameter's document's row has a `literal` that is no text (or none). -/
  | patLiteral
  /-- `pattern-none`: a parameter's document is named by no `matches` row. -/
  | patNone
deriving DecidableEq, Repr

/-- A reason's word, as the program writes it. -/
def Unreadable.word : Unreadable → String
  | .notLoadable => "not-loadable"
  | .paramNotHeld => "parameter-not-held"
  | .rowShape => "pattern-row-shape"
  | .patUnknown => "pattern-unknown"
  | .patTwice => "pattern-twice"
  | .patLiteral => "pattern-literal"
  | .patNone => "pattern-none"

/-- The pattern of a parameter whose document is `doc`, from the `matches` rows that name it: a row of another
shape, two rows, no row, a literal that is no text and an unknown name each make the kind unreadable. The load
NEVER gives the fallback pattern. -/
def patternOf (rows : List MatchRow) (doc : String) : Except Unreadable Pat :=
  let mine := (rows.filter (·.1 == doc)).map (·.2)
  if mine.any Option.isNone then .error .rowShape else
  match mine with
  | [] => .error .patNone
  | [some (some (Value.str n))] => match Pat.ofName n with
    | some p => .ok p
    | none => .error .patUnknown
  | [_] => .error .patLiteral
  | _ => .error .patTwice

/-- A kind of the files as the load hands it on: its id, and the kind where readable, else the reason word. -/
structure Loaded where
  id : String
  read : Except Unreadable Kind

/-- An obligation made a kind, or the reason it is unreadable: every parameter held, each parameter's pattern taken
from its document's row, and the kind `Loadable`, checked last on the kind handed on. -/
def classify (rows : List MatchRow) : FileOb → Except Unreadable Kind
  | (id, ps, ss) =>
  if !(ps.all (·.2.1)) then .error .paramNotHeld else
  match ps.mapM (fun p => patternOf rows p.2.2) with
  | .error r => .error r
  | .ok pats =>
    let k : Kind := ⟨id, ps.map (·.1), pats, ss⟩
    if decide (Loadable k) then .ok k else .error .notLoadable

/-- The files' obligations and the rows' `matches` rows, refused at the file level as the kernel's load refuses the
same bytes, and where an obligation id stands twice in the files handed (in one file or across two). -/
def loadFiles (files : List ByteArray) (rowsBytes : ByteArray) : Except String (List MatchRow × List FileOb) := do
  let rows ← loadRows rowsBytes
  let all := (← files.mapM loadSentencesFile).flatten
  match (all.map (·.1)).find? fun id => (all.filter (·.1 == id)).length > 1 with
  | some id => throw s!"obligation {id}: an obligation id twice in the handed files"
  | none => pure (rows, all)

/-- Every kind of the files in the files' order, each readable or unreadable with its reason word. -/
def loadKinds (files : List ByteArray) (rowsBytes : ByteArray) : Except String (List Loaded) := do
  let (rows, all) ← loadFiles files rowsBytes
  pure (all.map fun o => ⟨o.1, classify rows o⟩)

/-- The kind of an id among the loaded kinds; the refusal where the files hold none (`loadKinds` has refused an id
held twice). -/
def findKind (ks : List Loaded) (id : String) : Except String Loaded :=
  match ks.find? (·.id == id) with
  | some k => .ok k
  | none => .error s!"obligation {id}: no obligation of the handed files"

/-- A loaded kind is `Loadable`: every kind `classify` hands on as readable is. -/
theorem classify_loadable (rows : List MatchRow) (o : FileOb) (k : Kind) (h : classify rows o = .ok k) :
    Loadable k := by
  obtain ⟨id, ps, ss⟩ := o
  simp only [classify] at h
  split at h
  · cases h
  · split at h
    · cases h
    · split at h
      · rename_i hl
        cases h
        simpa using hl
      · cases h

/-- A LOADED KIND IS LOADABLE: every kind the load hands on as readable is `Loadable`; were it false, a kind the
program reads could be one ROUND TRIP and the lemma between the fixed parts do not speak of. -/
theorem loaded_loadable (files : List ByteArray) (rowsBytes : ByteArray) (ls : List Loaded)
    (h : loadKinds files rowsBytes = .ok ls) (l : Loaded) (hl : l ∈ ls) (k : Kind) (hk : l.read = .ok k) :
    Loadable k := by
  unfold loadKinds at h
  cases hf : loadFiles files rowsBytes with
  | error e => simp [hf, bind, Except.bind] at h
  | ok ra =>
    obtain ⟨rows, all⟩ := ra
    simp only [hf, bind, Except.bind, pure, Except.pure, Except.ok.injEq] at h
    subst h
    simp only [List.mem_map] at hl
    obtain ⟨o, _, rfl⟩ := hl
    exact classify_loadable rows o k hk

end Assure.Reader
