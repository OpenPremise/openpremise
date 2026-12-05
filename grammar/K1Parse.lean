import grammar.K1Ingest

/-! A line-cited Lean transcription of the Rust kernel's K1 parse refusal and gap path (kernel/src/k1/parse.rs, with the
mod.rs, json.rs and refusals.rs pieces it calls), and the theorems that the transcription returns exactly on its domain
and that, on it, its refusals are K1Spec's `parseRefusals` and its gaps K1Spec's `parseGaps`. Each definition is one
Rust function on that path, with the same name (in lowerCamelCase), the same branch order, and its Rust lines cited
in its doc comment. A Rust `?` is an `Option`: `none` is the kernel's exit 2, which writes no reading.

What the transcription keeps of a refusal is its rule and its locator (`K1Spec.Refusal`); of a gap, its path and
line. A refusal's texts (`msg`, `line` in `actual`, filled from the table row) and the parse record's hashing and
output (`hashed`'s value, `parser_pins`, the `trees` object, the key order, parse.rs:296-307) are not on the path
K1Spec states. `hashed`'s exit 2 shapes are on it (parse.rs:50-55, :63), so they are transcribed as `hashedOk`.

The correspondence between these definitions and the Rust is a premise (P-K1-PARSE-TRANSCRIPTION in
premises/PREMISES.json), read citation by citation. Every definition is structural recursion or a closed conditional:
nothing is partial. The JSON value type, `get`, `asStr` and `truthy` are grammar/K1Ingest.lean's. -/

namespace Assure.K1Parse

open Assure.K1Refusals Assure.K1Spec Assure.K1Ingest

/-- `Value::get`, kernel/src/json.rs:46-51: the value at `key` of an object, none for a non-object. -/
def valueGet : JVal → String → Option JVal
  | .obj m, key => get m key
  | _, _ => none

/-- `Row`, kernel/src/k1/ingest.rs:34-40: one source_files row as ingest built it. -/
structure Row where
  path : String
  bytes : Nat
  sha256 : String
  inRoot : Bool
  skipped : Bool

/-- `Source`, kernel/src/k1/mod.rs:41-45: a snapshot entry's bytes and, for a UTF-8 `.py` file, its tree or its parse
error (`tree` is kept only when it is a node, `error` only when it is not null, mod.rs:95-96). -/
structure Source where
  data : ByteArray
  tree : Option JVal
  error : Option JVal

/-- `Ingest`, kernel/src/k1/ingest.rs:59-63, the parts parse reads: the rows and the declaration ingest kept. Its
`fields` are the record parse copies into `hashed` (parse.rs:72-77); no decision is made on them. -/
structure Ingest where
  rows : List Row
  decl : List (String × JVal)

/-- `BTreeMap::get`, parse.rs:263: the entry at the path. -/
def filesGet : List (String × Source) → String → Option Source
  | [], _ => none
  | (k, v) :: rest, key => if k == key then some v else filesGet rest key

/-- A row the candidate loop takes, parse.rs:269: in root and whose path ends with some active suffix (the suffixes
collected from the pins, `pins.rs::pin_refusals`, :894). The old constant `.py` suffix is gone; the suffix list is a
call-time value. -/
def isCandidate (suffixes : List String) (row : Row) : Bool :=
  row.inRoot && suffixes.any (fun s => row.path.endsWith s)

/-- `BTreeSet::insert` over strings: the set kept as its sorted, duplicate-free list. -/
def setInsert (s : String) : List String → List String
  | [] => [s]
  | x :: xs => if s == x then x :: xs else if decide (s < x) then s :: x :: xs else x :: setInsert s xs

/-- `candidates.iter().collect::<BTreeSet<&str>>()`, parse.rs:206. -/
def toSet : List String → List String
  | [] => []
  | x :: xs => setInsert x (toSet xs)

/-! ## `hashed`'s exit 2 path (parse.rs:41-79) -/

/-- The body of the `libraries` loop of `hashed` for one element, parse.rs:48-58: an object whose truthy
`lock_locator` is not a string is exit 2 (:54, blocked); anything else is Ok. -/
def lockStep : JVal → Option Unit
  | .obj m =>
    match get m "lock_locator" with
    | some loc => if truthy loc then (match loc with | .str _ => some () | _ => none) else some ()
    | none => some ()
  | _ => some ()

/-- The `libraries` loop of `hashed`, parse.rs:47-59. -/
def lockLoop : List JVal → Option Unit
  | [] => some ()
  | l :: rest => match lockStep l with | none => none | some _ => lockLoop rest

/-- `hashed` succeeds, parse.rs:41-79: an absent or falsy `libraries` (:44-45), an array (:46-60, its loop), an object
or a string (:62) is Ok; a truthy integer or bool cannot be iterated (:63, exit 2). Its value is not on the path. -/
def hashedOk (ing : Ingest) : Option Unit :=
  match get ing.decl "libraries" with
  | none => some ()
  | some v =>
    if !truthy v then some ()
    else match v with
      | .arr items => lockLoop items
      | .obj _ => some ()
      | .str _ => some ()
      | _ => none

/-! ## `declared_paths` (parse.rs:83-219) -/

/-- `py_iter`, parse.rs:83-92: `for v in (x or [])`; a truthy integer or bool is exit 2 (:90). -/
def pyIter : Option JVal → Option (List JVal)
  | none => some []
  | some v =>
    if !truthy v then some []
    else match v with
      | .arr a => some a
      | .obj m => some (m.map (fun kv => .str kv.1))
      | .str s => some (s.toList.map (fun c => .str c.toString))
      | _ => none

/-- `DECLARED_NAME_LISTS`, parse.rs:95-103, in that order. -/
def declaredNameLists : List String :=
  ["registration_helpers", "issuers", "credential_checks", "registration_routes", "revokers", "signout_views",
   "elevation_writers"]

/-- The `add` closure of `declared_names`, parse.rs:108-112: a string is inserted, anything else ignored. -/
def add (names : List String) : JVal → List String
  | .str s => setInsert s names
  | _ => names

/-- `items.iter().for_each(&mut add)` and the `for v in ...` loops: `add` over a list, in order. -/
def addAll (names : List String) : List JVal → List String
  | [] => names
  | v :: vs => addAll (add names v) vs

/-- The name-list loop, parse.rs:114-118: each key's `py_iter` (`?`), its strings added. -/
def nameListLoop (d : List (String × JVal)) (names : List String) : List String → Option (List String)
  | [] => some names
  | key :: rest =>
    match pyIter (get d key) with
    | none => none
    | some vs => nameListLoop d (addAll names vs) rest

/-- The credentials loop, parse.rs:120-131: an object's `verifier`, then its `issuer` (each element of a list, else the
value). -/
def credentialsLoop (names : List String) : List JVal → List String
  | [] => names
  | c :: cs =>
    credentialsLoop
      (match c with
       | .obj m =>
         let n1 := match get m "verifier" with | some v => add names v | none => names
         match get m "issuer" with
         | some (.arr items) => addAll n1 items
         | some v => add n1 v
         | none => n1
       | _ => names) cs

/-- The guards loop, parse.rs:133-139: an object's `definition`. -/
def guardsLoop (names : List String) : List JVal → List String
  | [] => names
  | g :: gs =>
    guardsLoop (match g with
                | .obj m => match get m "definition" with | some v => add names v | none => names
                | _ => names) gs

/-- The app_objects loop, parse.rs:141-147: an object's `module`. -/
def appObjectsLoop (names : List String) : List JVal → List String
  | [] => names
  | o :: os =>
    appObjectsLoop (match o with
                    | .obj m => match get m "module" with | some v => add names v | none => names
                    | _ => names) os

/-- `declared_names`, parse.rs:106-149: the name lists (:114-118), credentials (:120-131), guards (:133-139),
app_objects (:141-147), each list's `py_iter` a `?`. -/
def declaredNames (d : List (String × JVal)) : Option (List String) := do
  let names ← nameListLoop d [] declaredNameLists
  let cs ← pyIter (get d "credentials")
  let names := credentialsLoop names cs
  let gs ← pyIter (get d "guards")
  let names := guardsLoop names gs
  let os ← pyIter (get d "app_objects")
  pure (appObjectsLoop names os)

/-- `s.rfind(':').map(|i| &s[..i]).unwrap_or(s)`, parse.rs:159: the text before the last colon, or the text. -/
def beforeLastColon (s : String) : String :=
  if s.contains ':' then ":".intercalate (s.splitOn ":").dropLast else s

mutual
/-- `declared_locator_paths`, parse.rs:153-168: the file of every non-empty string under a `locator` or
`mount_path_source` key anywhere in the value, into the set `out`. -/
def declaredLocatorPaths (v : JVal) (out : List String) : List String :=
  match v with
  | .obj m => locObj m out
  | .arr a => locArr a out
  | _ => out

/-- The object loop, parse.rs:156-163: the matching string is inserted (:158-159); every other member is walked
(:161; a string that does not match walks to nothing, :166). -/
def locObj : List (String × JVal) → List String → List String
  | [], out => out
  | (k, x) :: rest, out =>
    locObj rest
      (match x with
       | .str s =>
         if (k == "locator" || k == "mount_path_source") && !s.isEmpty then setInsert (beforeLastColon s) out
         else declaredLocatorPaths x out
       | _ => declaredLocatorPaths x out)

/-- The array loop, parse.rs:165. -/
def locArr : List JVal → List String → List String
  | [], out => out
  | x :: xs, out => locArr xs (declaredLocatorPaths x out)
end

/-- `import_root`'s `while` (parse.rs:177-186) over the directory given as its segments, last segment first: while the
directory is not "" and it, or its parent (`parent(d)`, :171-173: the segments but the last), holds an `__init__.py` in
`have` (here `haveSet`, as `have` is a Lean keyword), step to the parent. Structural on the segments, which is the loop's measure. -/
def rootWalk (haveSet : List String) : List String → List String
  | [] => []
  | s :: rest =>
    let d := "/".intercalate (s :: rest).reverse
    if d != "" && (haveSet.contains (d ++ "/__init__.py") || haveSet.contains ("/".intercalate rest.reverse ++ "/__init__.py"))
    then rootWalk haveSet rest else s :: rest

/-- `import_root`, parse.rs:177-186, from `parent(p)` (:178; "" is the clone root). -/
def importRoot (haveSet : List String) (p : String) : String :=
  "/".intercalate (rootWalk haveSet (p.splitOn "/").dropLast.reverse).reverse

/-- `module_of`, parse.rs:189-201: `.py` dropped (:190), the root and its "/" dropped when the root is not "" and the path
is under it (:191-195), a final `__init__` dropped (:197-199), the segments joined by "." (:200). -/
def moduleOf (path root : String) : String :=
  let p := match path.dropSuffix? ".py" with
    | some q => q.toString
    | none => path
  let p := if root == "" then p else match p.dropPrefix? (root ++ "/") with
    | some q => q.toString
    | none => p
  let parts := p.splitOn "/"
  ".".intercalate (if parts.getLast? == some "__init__" then parts.dropLast else parts)

/-- The candidate loop of `declared_paths`, parse.rs:211-217: a candidate a locator names, or whose module (from its
import root among the candidates) is a declared name or a prefix of one at a "." (an empty module names nothing), is
inserted into the set. -/
def declaredLoop (names located haveSet : List String) : List String → List String
  | [] => []
  | p :: ps =>
    let m := moduleOf p (importRoot haveSet p)
    let pre := m ++ "."
    let out := declaredLoop names located haveSet ps
    if located.contains p || (m != "" && names.any (fun n => n == m || n.startsWith pre)) then setInsert p out
    else out

/-- `declared_paths`, parse.rs:205-219: the candidate set (:206), the names (:207, `?`), the locator paths over the
declaration object (:208-209), the loop (:211-217). -/
def declaredPaths (d : List (String × JVal)) (candidates : List String) : Option (List String) :=
  let haveSet := toSet candidates
  match declaredNames d with
  | none => none
  | some names =>
    let located := declaredLocatorPaths (.obj d) []
    some (declaredLoop names located haveSet candidates)

/-! ## The failures (parse.rs:221-249) -/

/-- `i64::MIN ≤ n` and `n ≤ i64::MAX`: what `s.parse::<i64>()` accepts of the reader's validated decimal text. -/
def inI64 (n : Int) : Bool := decide (-(2 ^ 63) ≤ n) && decide (n < 2 ^ 63)

/-- `int_of`, parse.rs:221-227: absent or null is none (:223); an integer is parsed as i64, out of range is exit 2
(:224); anything else is exit 2 (:225). `Value::Int` holds validated decimal text (json.rs:13), so `String.toInt?`
reads it and only the range can refuse. -/
def intOf : Option JVal → Option (Option Int)
  | none => some none
  | some .null => some none
  | some (.int s) =>
    match s.toInt? with
    | some n => if inI64 n then some (some n) else none
    | none => none
  | some _ => none

/-- One parse failure, parse.rs:229: its path, its sort line and its refusal (the table row's rule and `["path",
"{path}"]` locator; K1-REFUSALS.json rows 13-15). -/
structure Failure where
  path : String
  line : Int
  refusal : Refusal

/-- `failure`, parse.rs:230-249: the kind (:231), the msg (:232-235, exit 2 when absent or not a string); a SyntaxError
sorts at `lineno or 1` after `int_of` (:237-243, the `?`), a ValueError or RecursionError at 1 (:245-246); any other
kind is exit 2 (:247). -/
def failure (path : String) (err : JVal) : Option Failure :=
  let kind := (valueGet err "kind").bind asStr
  match (valueGet err "msg").bind asStr with
  | none => none
  | some _ =>
    if kind == some "SyntaxError" then
      match intOf (valueGet err "lineno") with
      | none => none
      | some ln =>
        let lineno := ln.getD 0
        let line := if lineno == 0 then 1 else lineno
        some ⟨path, line, ⟨.syntaxError, path⟩⟩
    else if kind == some "ValueError" then some ⟨path, 1, ⟨.valueError, path⟩⟩
    else if kind == some "RecursionError" then some ⟨path, 1, ⟨.recursionError, path⟩⟩
    else none

/-! ## The parser pins (kernel/src/k1/pins.rs), the refusal and suffix path -/

/-- A value `py_iter` reads (parse.rs:83-92; pins.rs:49-58 `iter_value`): absent, falsy, or an array, object or
string. -/
def iterOk : Option JVal → Bool
  | none => true
  | some v => !truthy v || iterable v

/-- `EMPTY_SHA256`, pins.rs:14: the empty string's sha256, the wanted `grammar_sha256`. -/
def emptySha256 : String := "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"

/-- The object pin's fields match `want` (pins.rs:36-44, :106-109, the `json_eq` of :109): its four `want` keys
(grammar, package, version, grammar_sha256 — not `suffixes`, :35) are present and are the wanted strings. `want`'s
values are all strings, so `actual != want` is exactly a missing or non-matching string field; a non-string value is
simply unequal (:70-72). -/
def wantOk (version : String) (pm : List (String × JVal)) : Bool :=
  ((get pm "grammar").bind asStr == some "none") && ((get pm "package").bind asStr == some "none") &&
  ((get pm "version").bind asStr == some version) && ((get pm "grammar_sha256").bind asStr == some emptySha256)

/-- One pin as K1Spec's `PinIn` reads its shape (pins.rs:103-128): not an object, or an object whose `want` fields do
or do not match. -/
def abstractPin (version : String) : JVal → PinIn
  | .obj pm => .object (wantOk version pm)
  | _ => .notObject

/-- `pin_refusals`'s body for one pin at index `i` (pins.rs:101-129): an object pin whose fields differ gives the
mismatch refusal at "/parser_pins/{i}" (:109-119) and the str suffixes of `(pin.get("suffixes") or [])` (:120-125, the
`?`); a non-object pin gives the "a pin object" refusal there and no suffix (:127-128). Keeps rule and locator only
(the texts are the output premise's). A truthy-int/bool `suffixes` is exit 2 (:121, `py_iter`). -/
def pinStep (version : String) (i : Nat) : JVal → Option (List Refusal × List String)
  | .obj pm =>
    let refs := if wantOk version pm then [] else [⟨.parserPin, "/parser_pins/" ++ toString i⟩]
    match pyIter (get pm "suffixes") with
    | none => none
    | some vs => some (refs, vs.filterMap (fun v => match v with | .str s => some s | _ => none))
  | _ => some ([⟨.parserPin, "/parser_pins/" ++ toString i⟩], [])

/-- The pin loop indexed from `i` (pins.rs:101-130): the refusals and suffixes of each pin, concatenated in order. -/
def pinLoopFrom (version : String) (i : Nat) : List JVal → Option (List Refusal × List String)
  | [] => some ([], [])
  | pin :: rest =>
    match pinStep version i pin with
    | none => none
    | some (r, s) =>
      match pinLoopFrom version (i + 1) rest with
      | none => none
      | some (rs, ss) => some (r ++ rs, s ++ ss)

/-- `pin_refusals`, pins.rs:90-132: an empty pin list gives the one "no pin" refusal at "/parser_pins" (:94-96) and no
suffix (the loop is empty); otherwise the indexed loop (:101-130). Returns the pin refusals (rule and locator) and the
collected suffixes. -/
def pinLoop (version : String) (pins : List JVal) : Option (List Refusal × List String) :=
  if pins.isEmpty then some ([⟨.parserPin, "/parser_pins"⟩], []) else pinLoopFrom version 0 pins

/-- A pin `pin_refusals` reads (pins.rs:120-125): a non-object, or an object whose `suffixes` is a value `py_iter`
reads (absent, falsy, or an array, object or string). The same shape `record_value` (:137-154) reads, so the record's
exit 2 is this one. -/
def pinOk : JVal → Bool
  | .obj pm => iterOk (get pm "suffixes")
  | _ => true

/-- A pin list `pin_refusals` (and `record_value`) read without exit 2. -/
def pinsOk (pins : List JVal) : Bool := pins.all pinOk

/-! ## `parse` (parse.rs:252-329) -/

/-- What one candidate row contributes, parse.rs:267-273: a tree (its row's sha256) or a failure. -/
inductive Outcome where
  | tree (sha : String)
  | failed (f : Failure)

/-- The body of the candidate loop for one row with its entry, parse.rs:267-273: a tree (:267-268), else a failure
from the error (:269-270, the `?`), else exit 2 (:272). -/
def rowOutcome (row : Row) (src : Source) : Option Outcome :=
  if src.tree.isSome then some (.tree row.sha256)
  else match src.error with
    | some err => (failure row.path err).map .failed
    | none => none

/-- The loop's three vectors, parse.rs:254-256. -/
structure Pass where
  trees : List (String × String)
  failures : List Failure
  candidates : List String

/-- The candidate loop, parse.rs:268-295, over the rows in source_files order: a row that is not a candidate is passed
over (:269-271); a skipped candidate is the empty Module, its tree the row's sha (:276-279, before the entry lookup);
a non-skipped candidate without its snapshot entry is exit 2 (:281-284); its outcome is appended to the trees or the
failures (:285-294). -/
def rowLoop (files : List (String × Source)) (suffixes : List String) : List Row → Option Pass
  | [] => some ⟨[], [], []⟩
  | row :: rest =>
    if !isCandidate suffixes row then rowLoop files suffixes rest
    else if row.skipped then
      -- parse.rs:276-279, before :281: a skipped candidate reads b"" and parses to the empty Module, its tree the
      -- row's own sha. No snapshot entry is read (the loop `continue`s before :281), so none is needed.
      match rowLoop files suffixes rest with
      | none => none
      | some p => some ⟨(row.path, row.sha256) :: p.trees, p.failures, row.path :: p.candidates⟩
    else match filesGet files row.path with
      | none => none
      | some src =>
        match rowOutcome row src with
        | none => none
        | some o =>
          match rowLoop files suffixes rest with
          | none => none
          | some p =>
            some (match o with
                  | .tree sha => ⟨(row.path, sha) :: p.trees, p.failures, row.path :: p.candidates⟩
                  | .failed f => ⟨p.trees, f :: p.failures, row.path :: p.candidates⟩)

/-- `(a.0, a.1) <= (b.0, b.1)`: the sort key of parse.rs:281, (path, line) lexicographic. -/
def keyLE (a b : Failure) : Bool :=
  decide (a.path < b.path) || (a.path == b.path && decide (a.line ≤ b.line))

/-- Insert a failure into a list already in key order, after every failure with a smaller or equal key (a stable
sort, as `sort_by` is). -/
def insertByKey (f : Failure) : List Failure → List Failure
  | [] => [f]
  | g :: gs => if keyLE f g then f :: g :: gs else g :: insertByKey f gs

/-- `failures.sort_by(...)`, parse.rs:281: the failures by (path, line), stable. -/
def sortFailures : List Failure → List Failure
  | [] => []
  | f :: fs => insertByKey f (sortFailures fs)

/-- One `parse.gaps` row, parse.rs:287-291: its path and line (its class is the constant "parse_error"). -/
structure Gap where
  path : String
  line : Int

/-- The split loop, parse.rs:282-293: with no tree built, or at a declared path, a failure keeps its refusal; else it
is a gap. -/
def splitLoop (treesEmpty : Bool) (declared : List String) : List Failure → List Refusal × List Gap
  | [] => ([], [])
  | f :: fs =>
    let rest := splitLoop treesEmpty declared fs
    if treesEmpty || declared.contains f.path then (f.refusal :: rest.1, rest.2)
    else (rest.1, ⟨f.path, f.line⟩ :: rest.2)

/-- `parse`, parse.rs:253-329, its refusals and gaps. The pins run first (:255-256, the `?`): with any pin refusal the
`:265` gate is closed, there is no candidate loop and no gap, and parse's refusals are the pin refusals (`record_value`
:257 reads the same shape `pin_refusals` did, so it adds no exit 2 and its value is off the path). With no pin refusal
the candidate loop runs over the collected suffixes (:266-295), then, when a failure was pushed, the declared paths
(:298, the `?`), the sort (:300) and the split (:301-313). Either way `hashed` (:317, the `?`) always runs; the
record's hashing and output (:316-327) are not on the path. -/
def parse (files : List (String × Source)) (ing : Ingest) (pins : List JVal) (version : String) :
    Option (List Refusal × List Gap) :=
  match pinLoop version pins with
  | none => none
  | some (pinRefs, suffixes) =>
    if pinRefs.isEmpty then
      match rowLoop files suffixes ing.rows with
      | none => none
      | some p =>
        let split : Option (List Refusal × List Gap) :=
          if p.failures.isEmpty then some ([], [])
          else match declaredPaths ing.decl p.candidates with
            | none => none
            | some declared => some (splitLoop p.trees.isEmpty declared (sortFailures p.failures))
        match split with
        | none => none
        | some rg =>
          match hashedOk ing with
          | none => none
          | some _ => some rg
    else
      match hashedOk ing with
      | none => none
      | some _ => some (pinRefs, [])

/-! ## The abstraction: what K1Spec's `parseRefusals` and `parseGaps` take, for the kernel's input -/

/-- K1Spec's `cands`: the candidate paths in source_files order (parse.rs:272). -/
def candidates (suffixes : List String) (rows : List Row) : List String :=
  (rows.filter (isCandidate suffixes)).map (·.path)

/-- K1Spec's `treesEmpty`: no candidate built a tree (parse.rs:278, :287) — none is skipped (the empty Module, :278)
nor has a snapshot tree (:285). -/
def treesEmpty (files : List (String × Source)) (suffixes : List String) (rows : List Row) : Bool :=
  !rows.any (fun row => isCandidate suffixes row &&
    (row.skipped || (match filesGet files row.path with
                     | some src => src.tree.isSome
                     | none => false)))

/-- The error's kind as K1Spec's `ParseErrorKind` (tools/py_ast_snapshot.py:91-94; parse.rs:237-247). -/
def abstractKind (err : JVal) : Option ParseErrorKind :=
  let kind := (valueGet err "kind").bind asStr
  if kind == some "SyntaxError" then some .syntaxError
  else if kind == some "ValueError" then some .valueError
  else if kind == some "RecursionError" then some .recursionError
  else none

/-- One row's failure as K1Spec sees it: a candidate that is not skipped (a skipped candidate is a tree, :276-279),
whose entry has no tree and an error of a known kind. -/
def abstractFail (files : List (String × Source)) (suffixes : List String) (row : Row) :
    Option (String × ParseErrorKind) :=
  if !isCandidate suffixes row then none
  else if row.skipped then none
  else match filesGet files row.path with
    | some src =>
      if src.tree.isSome then none
      else match src.error with
        | some err => (abstractKind err).map (fun k => (row.path, k))
        | none => none
    | none => none

/-- K1Spec's `fails`: the failures in source_files order (which, with the rows in path order, is (path, line) order). -/
def fails (files : List (String × Source)) (suffixes : List String) (rows : List Row) :
    List (String × ParseErrorKind) :=
  rows.filterMap (abstractFail files suffixes)

/-- K1Spec's input for the kernel's parse input: `names` and `located` are `declared_names` and
`declared_locator_paths` of the declaration ingest kept (pipeline.py:944-977, which K1Spec takes as given); the ingest
fields are not parse's. When no failure was pushed the names are not read (parse.rs:277-279) and stand as []. -/
def abstractInput (ing : Ingest) : Input where
  decl := .object (abstractDeclaration ing.decl)
  storedDigestOk := true
  files := []
  names := (declaredNames ing.decl).getD []
  located := declaredLocatorPaths (.obj ing.decl) []

/-! ## The domain: the inputs on which the kernel's parse returns (no exit 2 on the path) -/

/-- A `lineno` `int_of` reads (parse.rs:221-227): absent, null, or an integer in i64 range. -/
def linenoOk : Option JVal → Bool
  | none => true
  | some .null => true
  | some (.int s) => match s.toInt? with | some n => inI64 n | none => false
  | some _ => false

/-- An error `failure` reads (parse.rs:230-249): a string msg and a known kind, a SyntaxError's lineno readable. -/
def failureOk (err : JVal) : Bool :=
  let kind := (valueGet err "kind").bind asStr
  ((valueGet err "msg").bind asStr).isSome &&
  (if kind == some "SyntaxError" then linenoOk (valueGet err "lineno")
   else kind == some "ValueError" || kind == some "RecursionError")

/-- An entry the loop reads (parse.rs:267-273): a tree, or an error `failure` reads. -/
def sourceOk (src : Source) : Bool :=
  src.tree.isSome || (match src.error with | some err => failureOk err | none => false)

/-- A row the loop reads (parse.rs:269-294): not a candidate, or a skipped candidate (no entry is read, :276-279), or a
non-skipped candidate with an entry the loop reads. -/
def rowOk (files : List (String × Source)) (suffixes : List String) (row : Row) : Bool :=
  !isCandidate suffixes row || row.skipped ||
    (match filesGet files row.path with | some src => sourceOk src | none => false)

/-- A declaration `declared_names` reads (parse.rs:106-149): every list it iterates is one `py_iter` reads. -/
def namesOk (d : List (String × JVal)) : Bool :=
  declaredNameLists.all (fun k => iterOk (get d k)) && iterOk (get d "credentials") && iterOk (get d "guards") &&
  iterOk (get d "app_objects")

/-- A `libraries` element `hashed` reads (parse.rs:48-58): not an object, or one whose truthy lock_locator is a string. -/
def lockOk : JVal → Bool
  | .obj m => match get m "lock_locator" with | some loc => !truthy loc || isStr loc | none => true
  | _ => true

/-- A declaration `hashed` reads (parse.rs:43-64). -/
def librariesOk (d : List (String × JVal)) : Bool :=
  match get d "libraries" with
  | none => true
  | some v => !truthy v || (match v with | .arr items => items.all lockOk | .obj _ => true | .str _ => true | _ => false)

/-- **The domain**: the negation of every shape on which the kernel's parse exits 2 (writes no reading):
- a pin whose `suffixes` is a truthy integer or bool (`pinsOk`, pins.rs:120-125, and the same in `record_value`),
  carried here as `pinLoop version pins = some ...`;
- behind the `:265` gate (no pin refused), a non-skipped candidate row without its snapshot entry (parse.rs:281-284);
  a candidate's entry with neither tree nor error (:293), an error without a string `msg` (:227-230), of a kind other
  than SyntaxError, ValueError or RecursionError (:247), or a SyntaxError whose `lineno` is neither absent, null nor
  an integer in i64 range (:216-222);
- behind the gate, when a failure was pushed (:296), a declared name list, `credentials`, `guards` or `app_objects`
  that is a truthy integer or bool (:85, py_iter);
- a truthy `libraries` that is a truthy integer or bool (:58), or a list holding an object whose truthy `lock_locator`
  is not a string (:44-50; K1Spec's `Input` doc names this one). `hashed` runs on both sides of the gate (:317).
The shapes read_snapshot and ingest refuse before parse (mod.rs:53-115, ingest.rs) never reach it, so they are outside
its input type here; grammar/K1Ingest.lean's `inDomain` is ingest's. -/
def inParseDomain (files : List (String × Source)) (ing : Ingest) (pins : List JVal) (version : String) : Bool :=
  match pinLoop version pins with
  | none => false
  | some (pinRefs, suffixes) =>
    (!pinRefs.isEmpty ||
      (ing.rows.all (rowOk files suffixes) && ((fails files suffixes ing.rows).isEmpty || namesOk ing.decl)))
    && librariesOk ing.decl

/-! ## The proof -/

theorem mem_setInsert (x s : String) (l : List String) : x ∈ setInsert s l ↔ x = s ∨ x ∈ l := by
  induction l with
  | nil => simp [setInsert]
  | cons y ys ih =>
    simp only [setInsert]
    by_cases h1 : (s == y) = true
    · have h1' : s = y := by simpa using h1
      subst h1'; simp
    · simp only [h1, Bool.false_eq_true, ↓reduceIte]
      split
      · simp
      · simp only [List.mem_cons, ih]
        constructor
        · rintro (h | h | h) <;> simp [h]
        · rintro (h | h | h) <;> simp [h]

theorem contains_setInsert (x s : String) (l : List String) :
    (setInsert s l).contains x = (x == s || l.contains x) := by
  simp only [List.contains_eq_mem, mem_setInsert]
  by_cases h : x = s <;> simp [h]

theorem mem_toSet (x : String) (l : List String) : x ∈ toSet l ↔ x ∈ l := by
  induction l with
  | nil => simp [toSet]
  | cons y ys ih => simp [toSet, mem_setInsert, ih]

theorem contains_toSet (x : String) (l : List String) : (toSet l).contains x = l.contains x := by
  simp only [List.contains_eq_mem, mem_toSet]

/-- `rootWalk` reads its set through `contains` only. -/
theorem rootWalk_congr (c₁ c₂ : List String) (h : ∀ x, c₁.contains x = c₂.contains x) :
    ∀ l, rootWalk c₁ l = K1Spec.rootWalk c₂ l
  | [] => rfl
  | s :: rest => by
    simp only [rootWalk, K1Spec.rootWalk, h]
    split <;> simp_all [rootWalk_congr c₁ c₂ h rest]

theorem importRoot_toSet (cands : List String) (p : String) :
    importRoot (toSet cands) p = K1Spec.importRoot cands p := by
  simp only [importRoot, K1Spec.importRoot, rootWalk_congr (toSet cands) cands (fun x => contains_toSet x cands)]

theorem moduleOf_eq (path root : String) : moduleOf path root = K1Spec.moduleOf path root := rfl

/-- The declared set answers `contains` as K1Spec's `declaredPaths` list does. -/
theorem declaredLoop_contains (names located cands : List String) (x : String) :
    (declaredLoop names located (toSet cands) cands).contains x = (K1Spec.declaredPaths names located cands).contains x := by
  simp only [K1Spec.declaredPaths]
  suffices h : ∀ ps, (declaredLoop names located (toSet cands) ps).contains x =
      (ps.filter fun p => located.contains p ||
        (let m := K1Spec.moduleOf p (K1Spec.importRoot cands p)
         m != "" && names.any (fun n => n == m || n.startsWith (m ++ ".")))).contains x from h cands
  intro ps
  induction ps with
  | nil => rfl
  | cons p ps ih =>
    simp only [declaredLoop, List.filter_cons]
    generalize hm : moduleOf p (importRoot (toSet cands) p) = m
    rw [moduleOf_eq, importRoot_toSet] at hm
    subst hm
    split
    · rename_i hc
      simp only [contains_setInsert, ih, List.contains_cons]
    · rename_i hc
      simp only [ih]

theorem splitLoop_fst (te : Bool) (D : List String) (fs : List Failure) :
    (splitLoop te D fs).1 =
      ((fs.map (fun f => (f.path, f.refusal))).filter (fun x => keepsRefusal te (D.contains x.1))).map (·.2) := by
  induction fs with
  | nil => rfl
  | cons f fs ih =>
    simp only [splitLoop, List.map_cons, List.filter_cons]
    cases te <;> by_cases hc : f.path ∈ D <;> simp_all [keepsRefusal]

theorem splitLoop_snd (te : Bool) (D : List String) (fs : List Failure) :
    (splitLoop te D fs).2.map (·.path) =
      ((fs.map (fun f => (f.path, f.refusal))).filter (fun x => !keepsRefusal te (D.contains x.1))).map (·.1) := by
  induction fs with
  | nil => rfl
  | cons f fs ih =>
    simp only [splitLoop, List.map_cons, List.filter_cons]
    cases te <;> by_cases hc : f.path ∈ D <;> simp_all [keepsRefusal]

/-- A failure's refusal and path are the abstraction's. -/
theorem failure_eq (path : String) (err : JVal) (f : Failure) (h : failure path err = some f) :
    ∃ k, abstractKind err = some k ∧ f.path = path ∧ f.refusal = ⟨parseErrorRule k, path⟩ := by
  unfold failure at h
  unfold abstractKind
  cases hm : (valueGet err "msg").bind asStr <;> simp only [hm] at h
  · exact absurd h (by simp)
  cases hs : ((valueGet err "kind").bind asStr == some "SyntaxError") <;>
  cases hv : ((valueGet err "kind").bind asStr == some "ValueError") <;>
  cases hr : ((valueGet err "kind").bind asStr == some "RecursionError") <;>
  simp only [hs, hv, hr, Bool.false_eq_true, ↓reduceIte] at h ⊢
  all_goals first
    | (obtain rfl := Option.some.inj h; exact ⟨_, rfl, rfl, rfl⟩)
    | (cases hl : intOf (valueGet err "lineno") <;> simp only [hl] at h
       · exact absurd h (by simp)
       · obtain rfl := Option.some.inj h; exact ⟨_, rfl, rfl, rfl⟩)
    | (simp at h)

theorem intOf_isSome (v : Option JVal) : (intOf v).isSome = linenoOk v := by
  cases v with
  | none => rfl
  | some v =>
    cases v with
    | int s =>
      simp only [intOf, linenoOk]
      cases s.toInt? with
      | none => rfl
      | some n => by_cases h : inI64 n = true <;> simp [h]
    | null => rfl
    | bool _ => rfl
    | str _ => rfl
    | arr _ => rfl
    | obj _ => rfl

theorem failure_isSome (path : String) (err : JVal) : (failure path err).isSome = failureOk err := by
  unfold failure failureOk
  have hl := intOf_isSome (valueGet err "lineno")
  cases hm : (valueGet err "msg").bind asStr <;>
  cases hs : ((valueGet err "kind").bind asStr == some "SyntaxError") <;>
  cases hv : ((valueGet err "kind").bind asStr == some "ValueError") <;>
  cases hr : ((valueGet err "kind").bind asStr == some "RecursionError") <;>
  cases hi : intOf (valueGet err "lineno") <;> simp_all

theorem rowOutcome_isSome (row : Row) (src : Source) : (rowOutcome row src).isSome = sourceOk src := by
  unfold rowOutcome sourceOk
  cases src.tree <;> cases he : src.error <;> simp [failure_isSome]

theorem rowLoop_isSome (files : List (String × Source)) (suffixes : List String) (rows : List Row) :
    (rowLoop files suffixes rows).isSome = rows.all (rowOk files suffixes) := by
  induction rows with
  | nil => rfl
  | cons row rest ih =>
    simp only [rowLoop, List.all_cons, rowOk]
    by_cases hc : isCandidate suffixes row = true
    · simp only [hc, Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.false_or]
      by_cases hsk : row.skipped = true
      · simp only [hsk, ↓reduceIte, Bool.true_or, Bool.true_and]
        cases hl : rowLoop files suffixes rest <;> simp_all
      · simp only [hsk, Bool.false_eq_true, ↓reduceIte, Bool.false_or]
        cases hg : filesGet files row.path with
        | none => simp
        | some src =>
          have ho := rowOutcome_isSome row src
          cases hoc : rowOutcome row src <;> cases hl : rowLoop files suffixes rest <;> simp_all
    · simp only [Bool.not_eq_true] at hc
      simp only [hc, Bool.not_false, ↓reduceIte, Bool.true_or, Bool.true_and]
      exact ih

/-- What the candidate loop returns, read off the input: the candidates, whether a tree was built, and the failures'
paths and refusals. -/
theorem rowLoop_eq (files : List (String × Source)) (suffixes : List String) (rows : List Row) (p : Pass)
    (h : rowLoop files suffixes rows = some p) :
    p.candidates = candidates suffixes rows ∧ p.trees.isEmpty = treesEmpty files suffixes rows ∧
      p.failures.map (fun f => (f.path, f.refusal)) =
        (fails files suffixes rows).map (fun x => (x.1, (⟨parseErrorRule x.2, x.1⟩ : Refusal))) := by
  induction rows generalizing p with
  | nil =>
    simp only [rowLoop, Option.some.injEq] at h
    subst h
    simp [candidates, treesEmpty, fails]
  | cons row rest ih =>
    simp only [rowLoop] at h
    by_cases hc : isCandidate suffixes row = true
    · -- a candidate
      simp only [hc, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at h
      simp only [candidates, treesEmpty, fails, List.filter_cons, List.any_cons, List.filterMap_cons, abstractFail,
        hc, Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and] at h ⊢
      by_cases hsk : row.skipped = true
      · -- skipped: the empty Module, a tree with the row's sha
        simp only [hsk, ↓reduceIte, Bool.true_or] at h ⊢
        cases hl : rowLoop files suffixes rest with
        | none => simp [hl] at h
        | some q =>
          simp only [hl, Option.some.injEq] at h
          obtain ⟨h1, h2, h3⟩ := ih q hl
          simp only [candidates, treesEmpty, fails] at h1 h2 h3
          subst h
          simp [h1, h3]
      · simp only [hsk, Bool.false_eq_true, ↓reduceIte, Bool.false_or] at h ⊢
        cases hg : filesGet files row.path with
        | none => simp [hg] at h
        | some src =>
          simp only [hg] at h ⊢
          cases ho : rowOutcome row src with
          | none => simp [ho] at h
          | some o =>
            simp only [ho] at h
            cases hl : rowLoop files suffixes rest with
            | none => simp [hl] at h
            | some q =>
              simp only [hl, Option.some.injEq] at h
              obtain ⟨h1, h2, h3⟩ := ih q hl
              simp only [candidates, treesEmpty, fails] at h1 h2 h3
              unfold rowOutcome at ho
              cases ht : src.tree.isSome with
              | true =>
                simp only [ht, ↓reduceIte, Option.some.injEq] at ho
                subst ho; subst h
                simp [h1, h3]
              | false =>
                simp only [ht, Bool.false_eq_true, ↓reduceIte] at ho
                cases he : src.error with
                | none => simp [he] at ho
                | some err =>
                  simp only [he, Option.map_eq_some_iff] at ho
                  obtain ⟨f, hf, rfl⟩ := ho
                  subst h
                  obtain ⟨k, hk, hp, hr⟩ := failure_eq row.path err f hf
                  simp [h1, h2, h3, hk, hp, hr]
    · -- not a candidate
      simp only [Bool.not_eq_true] at hc
      simp only [hc, Bool.not_false, ↓reduceIte] at h
      simpa [candidates, treesEmpty, fails, List.filter_cons, List.any_cons, List.filterMap_cons, abstractFail, hc]
        using ih p h

/-- The failures' paths are some of the rows' paths, in order. -/
theorem fails_sublist (files : List (String × Source)) (suffixes : List String) (rows : List Row) :
    ((fails files suffixes rows).map (·.1)).Sublist (rows.map (·.path)) := by
  induction rows with
  | nil => exact .slnil
  | cons row rest ih =>
    simp only [fails, List.filterMap_cons, List.map_cons]
    cases ha : abstractFail files suffixes row with
    | none => exact ih.cons _
    | some x =>
      have hx : x.1 = row.path := by
        unfold abstractFail at ha
        split at ha
        · simp at ha
        · split at ha
          · simp at ha
          · split at ha
            · split at ha
              · simp at ha
              · split at ha
                · obtain ⟨k, _, rfl⟩ := Option.map_eq_some_iff.1 ha; rfl
                · simp at ha
            · simp at ha
      simp only [List.map_cons, hx]
      exact ih.cons_cons _

/-- A list already in key order is its own `sortFailures`: with distinct paths ascending, `sort_by` is the identity. -/
theorem sortFailures_of_sorted : ∀ l : List Failure, l.Pairwise (fun a b => a.path < b.path) → sortFailures l = l
  | [], _ => rfl
  | f :: fs, h => by
    rw [List.pairwise_cons] at h
    simp only [sortFailures]
    rw [sortFailures_of_sorted fs h.2]
    cases fs with
    | nil => rfl
    | cons g gs =>
      have hlt := h.1 g (List.mem_cons_self ..)
      simp [insertByKey, keyLE, hlt]

theorem pyIter_isSome (v : Option JVal) : (pyIter v).isSome = iterOk v := by
  unfold pyIter iterOk
  cases v with
  | none => rfl
  | some v => cases v <;> simp [truthy, iterable] <;> first | done | (split <;> simp_all) | (rename_i b; cases b <;> rfl)


theorem nameListLoop_isSome (d : List (String × JVal)) (names : List String) (ks : List String) :
    (nameListLoop d names ks).isSome = ks.all (fun k => iterOk (get d k)) := by
  induction ks generalizing names with
  | nil => rfl
  | cons k ks ih =>
    simp only [nameListLoop, List.all_cons]
    cases hp : pyIter (get d k) with
    | none => have := congrArg Option.isSome hp; rw [pyIter_isSome] at this; simp_all
    | some vs => have := congrArg Option.isSome hp; rw [pyIter_isSome] at this; simp_all
theorem declaredNames_isSome (d : List (String × JVal)) : (declaredNames d).isSome = namesOk d := by
  unfold declaredNames namesOk
  have h1 := nameListLoop_isSome d [] declaredNameLists
  have h2 := pyIter_isSome (get d "credentials")
  have h3 := pyIter_isSome (get d "guards")
  have h4 := pyIter_isSome (get d "app_objects")
  cases hn : nameListLoop d [] declaredNameLists <;> cases hc : pyIter (get d "credentials") <;>
  cases hg : pyIter (get d "guards") <;> cases ho : pyIter (get d "app_objects") <;> simp_all [Option.bind]

theorem declaredPaths_isSome (d : List (String × JVal)) (c : List String) :
    (declaredPaths d c).isSome = namesOk d := by
  unfold declaredPaths
  have := declaredNames_isSome d
  cases hn : declaredNames d <;> simp_all

theorem lockStep_isSome (l : JVal) : (lockStep l).isSome = lockOk l := by
  cases l <;> try (simp [lockStep, lockOk]; done)
  rename_i m
  simp only [lockStep, lockOk]
  cases K1Ingest.get m "lock_locator" with
  | none => rfl
  | some loc => cases loc <;> simp [truthy, isStr] <;> first | done | (split <;> simp_all) | (rename_i b; cases b <;> rfl)

theorem lockLoop_isSome (items : List JVal) : (lockLoop items).isSome = items.all lockOk := by
  induction items with
  | nil => rfl
  | cons l rest ih =>
    have hs := lockStep_isSome l
    simp only [lockLoop, List.all_cons]
    cases hl : lockStep l <;> simp_all

theorem hashedOk_isSome (ing : Ingest) : (hashedOk ing).isSome = librariesOk ing.decl := by
  unfold hashedOk librariesOk
  cases K1Ingest.get ing.decl "libraries" with
  | none => rfl
  | some v =>
    cases v with
    | arr a => cases a <;> simp [truthy, lockLoop_isSome]
    | bool b => cases b <;> simp [truthy]
    | int s => simp only [truthy]; by_cases h : (!s != "0") = true <;> simp [h]
    | null => simp [truthy]
    | str s => simp [truthy]
    | obj m => simp [truthy]

/-- The transcription's failures are empty exactly when the abstraction's are. -/
theorem failures_isEmpty (files : List (String × Source)) (suffixes : List String) (rows : List Row) (p : Pass)
    (h : rowLoop files suffixes rows = some p) : p.failures.isEmpty = (fails files suffixes rows).isEmpty := by
  have h3 := (rowLoop_eq files suffixes rows p h).2.2
  have := congrArg List.length h3
  simp only [List.length_map] at this
  cases hp : p.failures <;> cases hf : fails files suffixes rows <;> simp_all

/-! ## The pin loop: its exit 2, and its refusals against K1Spec.pinRefusals -/

/-- One pin step returns iff the pin's `suffixes` is iterable. -/
theorem pinStep_isSome (version : String) (i : Nat) (pin : JVal) :
    (pinStep version i pin).isSome = pinOk pin := by
  cases pin <;> try rfl
  rename_i pm
  simp only [pinStep, pinOk]
  have := pyIter_isSome (get pm "suffixes")
  cases hp : pyIter (get pm "suffixes") <;> simp_all

/-- The indexed pin loop returns iff every pin is iterable. -/
theorem pinLoopFrom_isSome (version : String) (i : Nat) (pins : List JVal) :
    (pinLoopFrom version i pins).isSome = pins.all pinOk := by
  induction pins generalizing i with
  | nil => rfl
  | cons pin rest ih =>
    simp only [pinLoopFrom, List.all_cons, ← pinStep_isSome version i pin, ← ih (i + 1)]
    cases pinStep version i pin with
    | none => simp
    | some rs =>
      obtain ⟨r, s⟩ := rs
      cases pinLoopFrom version (i + 1) rest with
      | none => simp
      | some rss => obtain ⟨r1, s1⟩ := rss; simp

/-- `pin_refusals` returns iff `pinsOk`. -/
theorem pinLoop_isSome (version : String) (pins : List JVal) :
    (pinLoop version pins).isSome = pinsOk pins := by
  unfold pinLoop pinsOk
  cases pins with
  | nil => rfl
  | cons p ps =>
    simp only [List.isEmpty_cons, Bool.false_eq_true, ↓reduceIte]
    exact pinLoopFrom_isSome version 0 (p :: ps)

/-- One pin step's refusals are its abstraction's row-12 refusal (empty for an object whose fields match). -/
theorem pinStep_refs (version : String) (i : Nat) (pin : JVal) (r : List Refusal) (s : List String)
    (h : pinStep version i pin = some (r, s)) :
    r = (match abstractPin version pin with
         | .object true => []
         | _ => [⟨.parserPin, "/parser_pins/" ++ toString i⟩]) := by
  cases pin with
  | obj pm =>
    simp only [pinStep] at h
    cases hp : pyIter (get pm "suffixes") with
    | none => rw [hp] at h; simp at h
    | some vs =>
      rw [hp] at h
      simp only [Option.some.injEq, Prod.mk.injEq] at h
      rw [← h.1, abstractPin]
      cases wantOk version pm <;> rfl
  | null => simp_all [pinStep, abstractPin]
  | bool b => simp_all [pinStep, abstractPin]
  | int t => simp_all [pinStep, abstractPin]
  | str t => simp_all [pinStep, abstractPin]
  | arr a => simp_all [pinStep, abstractPin]

/-- The indexed pin loop's refusals are `K1Spec.pinRefusalsFrom` of the pins' abstraction. -/
theorem pinLoopFrom_refs (version : String) (i : Nat) (pins : List JVal) (r : List Refusal) (s : List String)
    (h : pinLoopFrom version i pins = some (r, s)) :
    r = K1Spec.pinRefusalsFrom i (pins.map (abstractPin version)) := by
  induction pins generalizing i r s with
  | nil => simp only [pinLoopFrom, Option.some.injEq, Prod.mk.injEq] at h; rw [← h.1]; rfl
  | cons pin rest ih =>
    simp only [pinLoopFrom] at h
    cases hp : pinStep version i pin with
    | none => rw [hp] at h; simp at h
    | some rs =>
      obtain ⟨r0, s0⟩ := rs
      rw [hp] at h
      cases hl : pinLoopFrom version (i + 1) rest with
      | none => rw [hl] at h; simp at h
      | some rss =>
        obtain ⟨r1, s1⟩ := rss
        rw [hl] at h
        simp only [Option.some.injEq, Prod.mk.injEq] at h
        rw [← h.1, pinStep_refs version i pin r0 s0 hp, ih (i + 1) r1 s1 hl, List.map_cons]
        cases abstractPin version pin with
        | notObject => rfl
        | object b => cases b <;> rfl

/-- `pinLoop_eq`: the transcription's pin refusals are `K1Spec.pinRefusals` of the pins' abstraction. -/
theorem pinLoop_eq (version : String) (pins : List JVal) (r : List Refusal) (s : List String)
    (h : pinLoop version pins = some (r, s)) :
    r = K1Spec.pinRefusals (pins.map (abstractPin version)) := by
  unfold pinLoop at h
  unfold K1Spec.pinRefusals
  cases pins with
  | nil => simp only [List.isEmpty_nil, ↓reduceIte, Option.some.injEq, Prod.mk.injEq] at h; rw [← h.1]; rfl
  | cons p ps =>
    simp only [List.isEmpty_cons, Bool.false_eq_true, ↓reduceIte] at h
    simp only [List.map_cons, List.isEmpty_cons, Bool.false_eq_true, ↓reduceIte]
    exact pinLoopFrom_refs version 0 (p :: ps) r s h

/-- **Exit 2 is exactly off the domain**: the transcription returns if and only if the input is in `inParseDomain`. -/
theorem parse_isSome_iff (files : List (String × Source)) (ing : Ingest) (pins : List JVal) (version : String) :
    (parse files ing pins version).isSome = inParseDomain files ing pins version := by
  unfold parse inParseDomain
  cases hpl : pinLoop version pins with
  | none => rfl
  | some ps =>
    obtain ⟨pinRefs, suffixes⟩ := ps
    by_cases hpe : pinRefs.isEmpty = true
    · -- gate open
      simp only [hpe, ↓reduceIte, Bool.not_true, Bool.false_or]
      have hr := rowLoop_isSome files suffixes ing.rows
      have hh := hashedOk_isSome ing
      cases hl : rowLoop files suffixes ing.rows with
      | none =>
        simp only [hl, Option.isSome_none] at hr ⊢
        rw [← hr]; rfl
      | some p =>
        simp only [hl, Option.isSome_some] at hr ⊢
        rw [← hr]
        have he := failures_isEmpty files suffixes ing.rows p hl
        rw [← he]
        have hd := declaredPaths_isSome ing.decl p.candidates
        cases hfe : p.failures.isEmpty <;> simp only [Bool.false_eq_true, ↓reduceIte, Bool.false_or, Bool.true_or]
        · cases hdp : declaredPaths ing.decl p.candidates <;> cases hk : hashedOk ing <;> simp_all
        · cases hk : hashedOk ing <;> simp_all
    · -- gate closed: only `hashed` runs
      simp only [Bool.not_eq_true] at hpe
      simp only [hpe, Bool.false_eq_true, ↓reduceIte, Bool.not_false, Bool.true_or, Bool.true_and]
      rw [← hashedOk_isSome]
      cases hashedOk ing <;> rfl

/-- **The transcription agrees with K1Spec on its whole domain**: for every input in `inParseDomain` (every input on
which the kernel's parse does not exit 2), with the rows in source_files order (the BTreeMap's: distinct paths,
ascending), the transcription returns, its refusals are K1Spec.parseRefusals and its gaps' paths are
K1Spec.parseGaps, each of the input's abstraction. -/
theorem parse_agree_on_domain (files : List (String × Source)) (ing : Ingest) (pins : List JVal) (version : String)
    (pinRefs : List Refusal) (suffixes : List String) (hpl : pinLoop version pins = some (pinRefs, suffixes))
    (hdom : inParseDomain files ing pins version = true) (hsorted : (ing.rows.map (·.path)).Pairwise (· < ·)) :
    (parse files ing pins version).map (fun rg => (rg.1, rg.2.map (·.path))) =
      some (parseRefusalsP (pins.map (abstractPin version)) (abstractInput ing)
              (candidates suffixes ing.rows) (treesEmpty files suffixes ing.rows) (fails files suffixes ing.rows),
            parseGapsP (pins.map (abstractPin version)) (abstractInput ing)
              (candidates suffixes ing.rows) (treesEmpty files suffixes ing.rows) (fails files suffixes ing.rows)) := by
  have hpref := pinLoop_eq version pins pinRefs suffixes hpl
  have hs := parse_isSome_iff files ing pins version
  rw [hdom] at hs
  unfold parse at hs ⊢
  simp only [hpl] at hs ⊢
  by_cases hpe : pinRefs.isEmpty = true
  · -- gate open: no pin refusal, so the P-theorems reduce to the candidate-loop split
    have hpemp : K1Spec.pinRefusals (pins.map (abstractPin version)) = [] := by rw [← hpref]; exact List.isEmpty_iff.1 hpe
    simp only [hpe, ↓reduceIte] at hs ⊢
    simp only [parseRefusalsP, parseGapsP, hpemp, ↓reduceIte, List.nil_append]
    cases hl : rowLoop files suffixes ing.rows with
    | none => simp [hl] at hs
    | some p =>
      simp only [hl] at hs ⊢
      obtain ⟨h1, h2, h3⟩ := rowLoop_eq files suffixes ing.rows p hl
      have hpaths : p.failures.map (·.path) = (fails files suffixes ing.rows).map (·.1) := by
        have := congrArg (List.map Prod.fst) h3
        simpa [List.map_map, Function.comp_def] using this
      have hpw : p.failures.Pairwise (fun a b => a.path < b.path) := by
        have := hsorted.sublist (fails_sublist files suffixes ing.rows)
        rw [← hpaths, List.pairwise_map] at this
        exact this
      rw [sortFailures_of_sorted p.failures hpw]
      cases hfe : p.failures.isEmpty with
      | true =>
        have hfails : fails files suffixes ing.rows = [] := by
          have := failures_isEmpty files suffixes ing.rows p hl
          rw [hfe] at this
          exact List.isEmpty_iff.1 this.symm
        simp only [hfe, ↓reduceIte] at hs ⊢
        cases hk : hashedOk ing with
        | none => simp [hk] at hs
        | some u => simp [hfails, parseRefusals, parseGaps]
      | false =>
        simp only [hfe, Bool.false_eq_true, ↓reduceIte] at hs ⊢
        cases hdp : declaredPaths ing.decl p.candidates with
        | none => simp [hdp] at hs
        | some D =>
          simp only [hdp] at hs ⊢
          cases hk : hashedOk ing with
          | none => simp [hk] at hs
          | some u =>
            simp only [Option.map_some, Option.some.injEq]
            have hD : ∀ x, D.contains x =
                (K1Spec.declaredPaths (abstractInput ing).names (abstractInput ing).located (candidates suffixes ing.rows)).contains x := by
              intro x
              unfold declaredPaths at hdp
              cases hn : declaredNames ing.decl with
              | none => simp [hn] at hdp
              | some names =>
                simp only [hn, Option.some.injEq] at hdp
                subst hdp
                simp only [abstractInput, hn, Option.getD_some, h1]
                exact declaredLoop_contains names _ (candidates suffixes ing.rows) x
            rw [splitLoop_fst, splitLoop_snd, h3, h2]
            simp only [parseRefusals, parseGaps, List.filter_map, List.map_map, Function.comp_def, hD]
  · -- gate closed: parse returns the pin refusals and no gap
    simp only [Bool.not_eq_true] at hpe
    have hne : pinRefs ≠ [] := fun hc => by rw [hc] at hpe; simp at hpe
    have hlib : librariesOk ing.decl = true := by
      have hd := hdom
      simp only [inParseDomain, hpl, Bool.and_eq_true] at hd
      exact hd.2
    have hk := hashedOk_isSome ing
    rw [hlib] at hk
    obtain ⟨u, hu⟩ := Option.isSome_iff_exists.1 hk
    simp only [hpe, Bool.false_eq_true, ↓reduceIte, hu, Option.map_some, Option.some.injEq, Prod.mk.injEq,
      List.map_nil]
    refine ⟨?_, ?_⟩
    · rw [parseRefusalsP, ← hpref]
      split
      · exact absurd ‹pinRefs = []› hne
      · rw [List.append_nil]
    · rw [parseGapsP, ← hpref]
      split
      · exact absurd ‹pinRefs = []› hne
      · rfl

/-- A single `.py` pin that matches `want` at version "3.14" (the shape `default_pins` makes, pins.rs:21-30). -/
def examplePins : List JVal :=
  [.obj [("suffixes", .arr [.str ".py"]), ("grammar", .str "none"), ("package", .str "none"),
         ("version", .str "3.14"), ("grammar_sha256", .str emptySha256)]]

/-- The theorems are not vacuous: the default-shaped pin at version "3.14" with no rows and no declaration keys is in
the domain, and parse returns no refusals and no gaps on it. -/
theorem parse_returns_on_empty :
    inParseDomain [] ⟨[], []⟩ examplePins "3.14" = true ∧ parse [] ⟨[], []⟩ examplePins "3.14" = some ([], []) := by
  refine ⟨by decide, ?_⟩
  rfl

end Assure.K1Parse
