import grammar.K1Spec

/-! A line-cited Lean transcription of the Rust kernel's K1 ingest refusal path (kernel/src/k1/ingest.rs, with the
json.rs, pyrepr.rs and refusals.rs pieces it calls), and the theorem that the transcription's refusals are
K1Spec's `ingestRefusals`. Each definition is one Rust function on the refusal path, with the same name (in
lowerCamelCase), the same branch order, and its Rust lines cited in its doc comment.

What the transcription keeps of a refusal is its rule and its locator (`K1Spec.Refusal`). A refusal's texts
(`expected`, `actual`, filled from repr and the table row) are not on the path K1Spec states. A Rust `?` is an
`Option`: `none` is the kernel's exit 2, which writes no reading.

The correspondence between these definitions and the Rust is a premise (P-K1-INGEST-TRANSCRIPTION in
premises/PREMISES.json), read citation by citation. The theorem `refusals_eq_spec` is the proof that what the
transcription computes is the spec. Every definition is structural recursion or a closed conditional: nothing is
partial. -/

namespace Assure.K1Ingest

open Assure.K1Refusals Assure.K1Spec

/-- `Value`, kernel/src/json.rs:13-20: the values the reader makes (an integer is kept as its digits). -/
inductive JVal where
  | null
  | bool (b : Bool)
  | int (s : String)
  | str (s : String)
  | arr (a : List JVal)
  | obj (m : List (String × JVal))

/-- `get`, kernel/src/json.rs:83-85: the first entry with the key. -/
def get : List (String × JVal) → String → Option JVal
  | [], _ => none
  | (k, v) :: rest, key => if k == key then some v else get rest key

/-- `Value::as_str`, kernel/src/json.rs:57-62. -/
def asStr : JVal → Option String
  | .str s => some s
  | _ => none

/-- `Value::truthy`, kernel/src/json.rs:65-73: Python truthiness of what json.loads makes. -/
def truthy : JVal → Bool
  | .null => false
  | .bool b => b
  | .int s => s != "0"
  | .str s => !s.isEmpty
  | .arr a => !a.isEmpty
  | .obj m => !m.isEmpty

/-- `matches!(v, Value::Arr(_))`, kernel/src/k1/ingest.rs:91. -/
def isArr : JVal → Bool
  | .arr _ => true
  | _ => false

/-- `matches!(v, Value::Bool(b) if *b == want)`, kernel/src/k1/ingest.rs:104. -/
def isBool (want : Bool) : JVal → Bool
  | .bool b => b == want
  | _ => false

/-- `s.is_ascii()`, kernel/src/k1/pyrepr.rs:27: every character below U+0080. -/
def isAscii (s : String) : Bool := s.toList.all (fun (c : Char) => decide (c.toNat < 128))

/-- `str_repr` succeeds, kernel/src/k1/pyrepr.rs:26-29: it is exit 2 on a non-ASCII string, Ok otherwise. -/
def strReprOk (s : String) : Option Unit := if isAscii s then some () else none

mutual
/-- `repr_value` succeeds, kernel/src/k1/pyrepr.rs:61-82: Ok unless a string anywhere in the value, an object key
included, is not ASCII. -/
def reprValueOk : JVal → Option Unit
  | .null => some ()
  | .bool _ => some ()
  | .int _ => some ()
  | .str s => strReprOk s
  | .arr a => reprListOk a
  | .obj m => reprObjOk m

/-- The array loop of `repr_value`, kernel/src/k1/pyrepr.rs:67-71. -/
def reprListOk : List JVal → Option Unit
  | [] => some ()
  | x :: xs => do reprValueOk x; reprListOk xs

/-- The object loop of `repr_value`, kernel/src/k1/pyrepr.rs:74-78. -/
def reprObjOk : List (String × JVal) → Option Unit
  | [] => some ()
  | (k, x) :: rest => do strReprOk k; reprValueOk x; reprObjOk rest
end

/-- `repr` succeeds, kernel/src/k1/pyrepr.rs:53-58: an absent key is "None". -/
def reprOk : Option JVal → Option Unit
  | none => some ()
  | some v => reprValueOk v

/-- `DECLARATION_SCHEMA`, kernel/src/k1/ingest.rs:14. -/
def declarationSchema : String := "assure.identity.declaration/v1"

/-- `STACK`, kernel/src/k1/ingest.rs:12. -/
def stack : String := "python/fastapi"

/-- `LIST_KEYS`, kernel/src/k1/ingest.rs:18-19, in that order. -/
def listKeys : List String :=
  ["app_roots", "app_objects", "credentials", "guards", "libraries", "public_routes", "config_surfaces"]

/-- `REQUIRED_KEYS`, kernel/src/k1/ingest.rs:21. -/
def requiredKeys : List String := ["app_roots", "credentials"]

/-- `FLAGS`, kernel/src/k1/ingest.rs:23-31, in its order. -/
def flags : List (String × Bool) :=
  [("execution_authorized", false), ("hardware_authorized", false), ("industrial_release_authorized", false),
   ("release_allowed", false), ("physical_validation", false), ("simulation", true), ("self_approved", false)]

/-- The list-key loop of `declaration_problems`, kernel/src/k1/ingest.rs:89-95: a present key whose value is not an
array is refused at "/{key}" (K1-REFUSALS.json row 3, locator `["pointer", "/{key}"]`). -/
def listKeyLoop (d : List (String × JVal)) : List String → List Refusal
  | [] => []
  | key :: rest =>
    (match get d key with
     | some v => if isArr v then [] else [⟨.declarationListType, "/" ++ key⟩]
     | none => []) ++ listKeyLoop d rest

/-- The required-key loop, kernel/src/k1/ingest.rs:96-100: an absent key is refused at "/{key}" (row 4). -/
def requiredLoop (d : List (String × JVal)) : List String → List Refusal
  | [] => []
  | key :: rest =>
    (match get d key with
     | none => [⟨.declarationRequired, "/" ++ key⟩]
     | some _ => []) ++ requiredLoop d rest

/-- The flag loop, kernel/src/k1/ingest.rs:101-110: a present flag that is not the JSON bool `want` is refused at
"/{flag}" (row 5), after its repr (:106, the `?`). -/
def flagLoop (d : List (String × JVal)) : List (String × Bool) → Option (List Refusal)
  | [] => some []
  | (flag, want) :: rest => do
    let here ← match get d flag with
      | some v => if isBool want v then some [] else do reprOk (some v); pure [⟨.declarationFlag, "/" ++ flag⟩]
      | none => some []
    let tail ← flagLoop d rest
    pure (here ++ tail)

/-- `declaration_problems`, kernel/src/k1/ingest.rs:77-112: schema (:79-83, row 1 at "/schema"), stack (:84-88, row 2
at "/stack"), each after its repr (`?`), then the three loops. -/
def declarationProblems (d : List (String × JVal)) : Option (List Refusal) := do
  let schema ← if (get d "schema").bind asStr == some declarationSchema then some []
    else do reprOk (get d "schema"); pure [⟨.declarationSchema, "/schema"⟩]
  let stk ← if (get d "stack").bind asStr == some stack then some []
    else do reprOk (get d "stack"); pure [⟨.declarationStack, "/stack"⟩]
  let flagged ← flagLoop d flags
  pure (schema ++ stk ++ listKeyLoop d listKeys ++ requiredLoop d requiredKeys ++ flagged)

/-- `is_digest`, kernel/src/k1/ingest.rs:71-73: 64 lowercase hex. -/
def isDigest (s : String) : Bool :=
  s.length == 64 && s.toList.all (fun (c : Char) => c.isDigit || (decide ('a' ≤ c) && decide (c ≤ 'f')))

/-- `roots` succeeds, kernel/src/k1/ingest.rs:117-127: an absent or falsy app_roots, an array, an object or a string
is Ok; a truthy integer or bool cannot be iterated (:124, exit 2). Its value is not on the refusal path. -/
def rootsOk (d : List (String × JVal)) : Option Unit :=
  match get d "app_roots" with
  | none => some ()
  | some v =>
    if !truthy v then some ()
    else match v with
      | .arr _ => some ()
      | .obj _ => some ()
      | .str _ => some ()
      | _ => none

/-- The requirements-file lookup succeeds, kernel/src/k1/ingest.rs:196-202: a truthy value that is not a string is
exit 2 (blocked). -/
def requirementsNameOk (d : List (String × JVal)) : Option Unit :=
  match get d "requirements_file" with
  | some v => if truthy v then (match v with | .str _ => some () | _ => none) else some ()
  | none => some ()

/-- `mode_string`, kernel/src/k1/ingest.rs:166-174: `str(mode or "100644")`. An absent or falsy mode reads "100644";
a string is itself; an integer is its decimal digits; any other truthy value is exit 2 (D2, blocked). -/
def modeStr : Option JVal → Option String
  | none => some "100644"
  | some v =>
    if !truthy v then some "100644"
    else match v with
      | .str s => some s
      | .int s => some s
      | _ => none

/-- The entry loop of `modes`, kernel/src/k1/ingest.rs:149-155: an object entry with a string `path` inserts
`(path, mode_string(entry.mode))` (later wins, kept as insertion order here); every other entry is skipped. A blocked
mode (:172) is exit 2. -/
def modesEntryLoop : List JVal → Option (List (String × String))
  | [] => some []
  | e :: es =>
    match e with
    | .obj em =>
      match get em "path" with
      | some (.str path) =>
        match modeStr (get em "mode") with
        | none => none
        | some m => (modesEntryLoop es).map (fun rest => (path, m) :: rest)
      | _ => modesEntryLoop es
    | _ => modesEntryLoop es

/-- `modes`, kernel/src/k1/ingest.rs:135-161: a falsy or absent `R` has no modes (:138-139); a truthy non-object `R` is
exit 2 (:141); of `R.files`, a falsy value or an object or string has no entry (:146-147, :157), an array runs the
entry loop (:148-156), a truthy integer or bool is exit 2 (:158). The map is kept as its insertion-order list; `modeOf`
reads the last entry per path (BTreeMap last-wins). -/
def modesReader : Option JVal → Option (List (String × String))
  | none => some []
  | some r =>
    if !truthy r then some []
    else match r with
      | .obj m =>
        (match get m "files" with
         | none => some []
         | some fv =>
           if !truthy fv then some []
           else match fv with
             | .arr a => modesEntryLoop a
             | .obj _ => some []
             | .str _ => some []
             | _ => none)
      | _ => none

/-- `modes.get(path).cloned().unwrap_or("100644")`, kernel/src/k1/ingest.rs:220: the last mode inserted for the path
(the BTreeMap's value, last-wins), or the regular mode for a path `R` does not list (:219). -/
def modeOf (modes : List (String × String)) (path : String) : String :=
  match modes.reverse.find? (·.1 == path) with
  | some (_, m) => m
  | none => "100644"

/-- A `mode` value `mode_string` reads (ingest.rs:166-174): absent, falsy, a string or an integer. -/
def modeStrOk : Option JVal → Bool
  | none => true
  | some v => !truthy v || (match v with | .str _ => true | .int _ => true | _ => false)

/-- An `R.files` entry `modes` reads (ingest.rs:149-155): not an object, an object with no string `path`, or one
whose `mode` `mode_string` reads. -/
def entryOk : JVal → Bool
  | .obj em => match get em "path" with | some (.str _) => modeStrOk (get em "mode") | _ => true
  | _ => true

/-- A repository `modes` reads (ingest.rs:135-161): absent, falsy, or an object whose `files` is absent, falsy, an
object, a string, or an array of entries `modes` reads. -/
def modesOk : Option JVal → Bool
  | none => true
  | some r =>
    !truthy r || (match r with
      | .obj m =>
        (match get m "files" with
         | none => true
         | some fv =>
           !truthy fv || (match fv with | .arr a => a.all entryOk | .obj _ => true | .str _ => true | _ => false))
      | _ => false)

/-- `bad_path`, kernel/src/k1/ingest.rs:66-68. -/
def badPath (p : String) : Bool :=
  p == "" || p.startsWith "/" || p.contains '\x00' || p.contains '\\' || (p.splitOn "/").contains ".."

/-- `Source`, kernel/src/k1/mod.rs: a file's bytes. -/
structure Source where
  data : ByteArray

/-- The body of the file loop, kernel/src/k1/ingest.rs:221-253, for one file, in Rust branch order: a bad path is
refused first (:221-224, row 7); then the mode, after the bad-path check — the symlink mode `120000` is refused
(:227-230, row 8), then any mode that is not a regular-file mode (:231-234, row 9); then, over the bound
(`n > t.bound`, the table's file_bytes_bound) a file that is not `.py` is listed, never refused (:237-240), and a
`.py` file is refused (:241-245, row 10); a `.py` file that is not UTF-8 is refused (:246-252, row 11). The mode is
looked up per path (:220), the regular mode for a path `R` does not list. The bound is `fileBytesBound`
(grammar/K1Refusals.lean, 512 * 1024), the table's `file_bytes_bound` (kernel/vocab/K1-REFUSALS.json, 524288), which
kernel/src/k1/refusals.rs:42-45 reads into `t.bound`. -/
def fileStep (path : String) (mode : String) (src : Source) : List Refusal :=
  let isSource := path.endsWith ".py"
  let n := src.data.size
  if badPath path then [⟨.path, path⟩]
  else if mode == "120000" then [⟨.symlinkEntry, path⟩]
  else if !(mode == "100644" || mode == "100755") then [⟨.unsupportedMode, path⟩]
  else if decide (fileBytesBound < n) && !isSource then []
  else if decide (fileBytesBound < n) then [⟨.size, path⟩]
  else if isSource && !ByteArray.validateUTF8 src.data then [⟨.utf8, path⟩]
  else []

/-- The file loop, kernel/src/k1/ingest.rs:218-254, over the files in the BTreeMap's order (:218), the mode looked up
per path (:220). -/
def fileLoop (modes : List (String × String)) : List (String × Source) → List Refusal
  | [] => []
  | (path, src) :: rest => fileStep path (modeOf modes path) src ++ fileLoop modes rest

/-- `ingest`, kernel/src/k1/ingest.rs:202-296, its refusals: the `_accept_` keys dropped (:204), the declaration
problems (:205), the stored digest (:207-211, row 6, after its repr), app_roots read (:212), the repository's file
modes (:214, `modes()`, exit 2 on a blocked mode), the file loop (:218-254), the requirements file (:257-263). -/
def ingest (declaration : List (String × JVal)) (stored : String) (files : List (String × Source))
    (repository : Option JVal) : Option (List Refusal) := do
  let decl := declaration.filter (fun kv => !kv.1.startsWith "_accept_")
  let refusals ← declarationProblems decl
  let digest ← if isDigest stored then some [] else do strReprOk stored; pure [⟨.declarationSha256, "/declaration_sha256"⟩]
  rootsOk decl
  let modes ← modesReader repository
  let filed := fileLoop modes files
  requirementsNameOk decl
  pure (refusals ++ digest ++ filed)

/-! ## The domain: the inputs on which the kernel's ingest returns (no exit 2 on the refusal path) -/

mutual
/-- Every string in a value, object keys included, is ASCII: what repr_value needs to return (pyrepr.rs:26-29). -/
def asciiValue : JVal → Bool
  | .null => true
  | .bool _ => true
  | .int _ => true
  | .str s => isAscii s
  | .arr a => asciiList a
  | .obj m => asciiObj m

def asciiList : List JVal → Bool
  | [] => true
  | x :: xs => asciiValue x && asciiList xs

def asciiObj : List (String × JVal) → Bool
  | [] => true
  | (k, x) :: rest => isAscii k && asciiValue x && asciiObj rest
end

/-- An absent key is repr'd as "None" (pyrepr.rs:55). -/
def asciiOpt : Option JVal → Bool
  | none => true
  | some v => asciiValue v

/-- A value the old core can iterate as app_roots (ingest.rs:121-123): an array, an object or a string. -/
def iterable : JVal → Bool
  | .arr _ => true
  | .obj _ => true
  | .str _ => true
  | _ => false

/-- A string value (ingest.rs:198). -/
def isStr : JVal → Bool
  | .str _ => true
  | _ => false

/-- **The domain**: the negation of every shape on which the kernel's ingest exits 2 (writes no reading), after the
`_accept_` keys are dropped (:156):
- a refused schema or stack whose value holds a non-ASCII string (its repr, :81 and :86, pyrepr.rs:27);
- a flag present with the wrong value holding a non-ASCII string (:106);
- a stored digest that is not 64 lowercase hex and is not ASCII (:161; never the kernel's own digest, which is hex);
- a truthy app_roots that is not an array, object or string: an integer or bool (:124);
- a repository whose file modes `modes` cannot read (ingest.rs:135-174, `modesOk`): a truthy non-object `R` (:141), a
  truthy `R.files` that is not an array, object or string (:158), or a file entry whose truthy `mode` is not a string
  or integer (:172, D2);
- a truthy requirements_file that is not a string (:199).
The shapes the JSON reader refuses before ingest (kernel/src/k1/mod.rs:129-134 and kernel/src/json.rs: a duplicate
key, a declaration that is not UTF-8, an integer over 4300 digits, nesting over 256, a truthy non-object document)
never reach ingest, so they are outside its input type here; K1Spec.lean's `Input` doc lists them. The first two
bullets of exit 2 above and the app_roots one are the shapes that doc did not list. -/
def inDomain (declaration : List (String × JVal)) (stored : String) (repository : Option JVal) : Bool :=
  let d := declaration.filter (fun kv => !kv.1.startsWith "_accept_")
  ((get d "schema").bind asStr == some declarationSchema || asciiOpt (get d "schema")) &&
  ((get d "stack").bind asStr == some stack || asciiOpt (get d "stack")) &&
  flags.all (fun fw => match get d fw.1 with | some v => isBool fw.2 v || asciiValue v | none => true) &&
  (isDigest stored || isAscii stored) &&
  (match get d "app_roots" with | some v => !truthy v || iterable v | none => true) &&
  modesOk repository &&
  (match get d "requirements_file" with | some v => !truthy v || isStr v | none => true)

/-! ## The abstraction: what K1Spec's `Input` is, for the kernel's input -/

/-- The declaration as K1Spec reads it, from the object the kernel passes ingest (kernel/src/k1/mod.rs:129-134 maps
a falsy document to the empty object, which reads as K1Spec's `emptyDeclaration`). -/
def abstractDeclaration (d : List (String × JVal)) : Declaration where
  schemaOk := (get d "schema").bind asStr == some declarationSchema
  stackOk := (get d "stack").bind asStr == some stack
  listKeyPresentNotList := listKeys.filter (fun k => match get d k with | some v => !isArr v | none => false)
  requiredAbsent := requiredKeys.filter (fun k => (get d k).isNone)
  flagPresentWrong := (flags.filter (fun fw => match get d fw.1 with | some v => !isBool fw.2 v | none => false)).map (·.1)

/-- One file as K1Spec sees it: its path and byte count, the mode `modeOf` looks up per path (ingest.rs:220), whether
its bytes are UTF-8, whether its path ends in `.py`. -/
def abstractFile (modes : List (String × String)) (f : String × Source) : File where
  path := f.1
  bytes := f.2.data.size
  mode := modeOf modes f.1
  utf8 := ByteArray.validateUTF8 f.2.data
  isPy := f.1.endsWith ".py"

/-- K1Spec's input for the kernel's ingest input, the modes `modes()` reads from the repository (`[]` off the domain,
where ingest exits 2 anyway). `names` and `located` are parse's, not ingest's. -/
def abstractInput (declaration : List (String × JVal)) (stored : String) (files : List (String × Source))
    (repository : Option JVal) : Input where
  decl := .object (abstractDeclaration (declaration.filter (fun kv => !kv.1.startsWith "_accept_")))
  storedDigestOk := isDigest stored
  files := files.map (abstractFile ((modesReader repository).getD []))
  names := []
  located := []

/-! ## The proof -/

theorem listKeyLoop_eq (d : List (String × JVal)) (ks : List String) :
    listKeyLoop d ks =
      (ks.filter (fun k => match get d k with | some v => !isArr v | none => false)).map
        (fun k => ⟨.declarationListType, "/" ++ k⟩) := by
  induction ks with
  | nil => rfl
  | cons k ks ih =>
    simp only [listKeyLoop, ih, List.filter_cons]
    cases h : get d k with
    | none => simp
    | some v => cases hv : isArr v <;> simp [hv]

theorem requiredLoop_eq (d : List (String × JVal)) (ks : List String) :
    requiredLoop d ks =
      (ks.filter (fun k => (get d k).isNone)).map (fun k => ⟨.declarationRequired, "/" ++ k⟩) := by
  induction ks with
  | nil => rfl
  | cons k ks ih =>
    simp only [requiredLoop, ih, List.filter_cons]
    cases h : get d k <;> simp

theorem flagLoop_eq (d : List (String × JVal)) (fs : List (String × Bool)) (r : List Refusal)
    (h : flagLoop d fs = some r) :
    r = ((fs.filter (fun fw => match get d fw.1 with | some v => !isBool fw.2 v | none => false)).map (·.1)).map
      (fun k => ⟨.declarationFlag, "/" ++ k⟩) := by
  induction fs generalizing r with
  | nil => simp [flagLoop] at h; simp [h]
  | cons fw fs ih =>
    obtain ⟨flag, want⟩ := fw
    simp only [flagLoop] at h
    cases hg : get d flag with
    | none =>
      simp only [hg, Option.bind_eq_bind] at h
      cases ht : flagLoop d fs with
      | none => simp [ht] at h
      | some t => simp [ht] at h; subst h; simp [hg, ih t ht]
    | some v =>
      cases hb : isBool want v
      · simp only [hg, hb, Bool.false_eq_true, ↓reduceIte, Option.bind_eq_bind] at h
        cases hr : reprOk (some v) with
        | none => simp [hr] at h
        | some u =>
          cases ht : flagLoop d fs with
          | none => simp [hr, ht] at h
          | some t => simp [hr, ht] at h; subst h; simp [hg, hb, ih t ht]
      · simp only [hg, hb, ↓reduceIte, Option.bind_eq_bind] at h
        cases ht : flagLoop d fs with
        | none => simp [ht] at h
        | some t => simp [ht] at h; subst h; simp [hg, hb, ih t ht]

theorem declarationProblems_eq (d : List (String × JVal)) (r : List Refusal) (h : declarationProblems d = some r) :
    r = declRefusals (abstractDeclaration d) := by
  unfold declarationProblems at h
  simp only [Option.bind_eq_bind] at h
  cases hs : (get d "schema").bind asStr == some declarationSchema <;>
  cases hk : (get d "stack").bind asStr == some stack <;>
  cases hrs : reprOk (get d "schema") <;> cases hrk : reprOk (get d "stack") <;>
  cases hf : flagLoop d flags <;> simp_all <;>
  (subst h; simp [declRefusals, abstractDeclaration, listKeyLoop_eq, requiredLoop_eq, flagLoop_eq d flags _ hf, hs, hk])

theorem badPath_eq (p : String) : badPath p = K1Spec.badPath p := rfl

theorem fileStep_eq (modes : List (String × String)) (f : String × Source) :
    fileStep f.1 (modeOf modes f.1) f.2 = fileRefusal (abstractFile modes f) := by
  obtain ⟨path, src⟩ := f
  simp only [fileStep, fileRefusal, abstractFile, badPath_eq]
  by_cases hb : K1Spec.badPath path = true
  · simp [hb]
  · simp only [hb, Bool.false_eq_true, ↓reduceIte]
    by_cases hm1 : (modeOf modes path == "120000") = true
    · simp [hm1]
    · simp only [hm1, Bool.false_eq_true, ↓reduceIte]
      by_cases hm2 : (modeOf modes path == "100644" || modeOf modes path == "100755") = true
      · simp only [hm2, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
        by_cases hn : fileBytesBound < src.data.size <;>
        by_cases hp : path.endsWith ".py" = true <;> by_cases hu : ByteArray.validateUTF8 src.data = true <;>
        simp [hn, hp, hu]
      · simp [hm2]

theorem fileLoop_eq (modes : List (String × String)) (files : List (String × Source)) :
    fileLoop modes files = (files.map (abstractFile modes)).flatMap fileRefusal := by
  induction files with
  | nil => rfl
  | cons f fs ih => obtain ⟨p, s⟩ := f; simp [fileLoop, ih, fileStep_eq modes (p, s)]

/-- A list already in path order is its own `sortByPath` (the BTreeMap's order is K1Spec's sort). -/
theorem sortByPath_of_sorted : ∀ l : List File, l.Pairwise (fun a b => a.path ≤ b.path) → sortByPath l = l
  | [], _ => rfl
  | f :: fs, h => by
    rw [List.pairwise_cons] at h
    simp only [sortByPath]
    rw [sortByPath_of_sorted fs h.2]
    cases fs with
    | nil => rfl
    | cons g gs => simp [insertByPath, h.1 g (List.mem_cons_self ..)]

/-- **The transcription's refusals are K1Spec's.** For every input the kernel's ingest reads (the declaration object,
the stored digest, the files in BTreeMap order: by path, ascending), when ingest returns (the kernel does not exit 2),
its refusal list is `K1Spec.ingestRefusals` of the input's abstraction. -/
theorem refusals_eq_spec (declaration : List (String × JVal)) (stored : String) (files : List (String × Source))
    (repository : Option JVal)
    (hsorted : (files.map (·.1)).Pairwise (· ≤ ·)) (r : List Refusal)
    (h : ingest declaration stored files repository = some r) :
    r = ingestRefusals (abstractInput declaration stored files repository) := by
  unfold ingest at h
  simp only [Option.bind_eq_bind] at h
  cases hd : declarationProblems (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) with
  | none => simp [hd] at h
  | some rd =>
    cases hmr : modesReader repository with
    | none =>
      cases hg : isDigest stored <;> cases hr : strReprOk stored <;>
      cases ho : rootsOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;> simp_all
    | some ml =>
      have hs : (files.map (abstractFile ml)).Pairwise (fun a b => a.path ≤ b.path) := by
        simpa [List.pairwise_map, abstractFile] using hsorted
      cases hg : isDigest stored <;>
      cases hr : strReprOk stored <;>
      cases ho : rootsOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
      cases hq : requirementsNameOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
      simp_all <;>
      (subst h
       simp [ingestRefusals, abstractInput, readDeclaration, digestRefusal, declarationProblems_eq _ rd hd, hg, hmr,
         sortByPath_of_sorted _ hs, fileLoop_eq])

mutual
theorem reprValueOk_isSome : (v : JVal) → (reprValueOk v).isSome = asciiValue v
  | .null => rfl
  | .bool _ => rfl
  | .int _ => rfl
  | .str s => by simp only [reprValueOk, asciiValue, strReprOk]; cases isAscii s <;> rfl
  | .arr a => by simp only [reprValueOk, asciiValue]; exact reprListOk_isSome a
  | .obj m => by simp only [reprValueOk, asciiValue]; exact reprObjOk_isSome m

theorem reprListOk_isSome : (a : List JVal) → (reprListOk a).isSome = asciiList a
  | [] => rfl
  | x :: xs => by
    have hx := reprValueOk_isSome x
    have hxs := reprListOk_isSome xs
    simp only [reprListOk, asciiList]
    cases h1 : reprValueOk x <;> cases h2 : reprListOk xs <;> simp_all

theorem reprObjOk_isSome : (m : List (String × JVal)) → (reprObjOk m).isSome = asciiObj m
  | [] => rfl
  | (k, x) :: rest => by
    have hx := reprValueOk_isSome x
    have hr := reprObjOk_isSome rest
    simp only [reprObjOk, asciiObj, strReprOk]
    cases hk : isAscii k <;> cases h1 : reprValueOk x <;> cases h2 : reprObjOk rest <;> simp_all
end

theorem reprOk_isSome (v : Option JVal) : (reprOk v).isSome = asciiOpt v := by
  cases v with
  | none => rfl
  | some v => exact reprValueOk_isSome v

theorem flagLoop_isSome (d : List (String × JVal)) (fs : List (String × Bool)) :
    (flagLoop d fs).isSome = fs.all (fun fw => match get d fw.1 with | some v => isBool fw.2 v || asciiValue v | none => true) := by
  induction fs with
  | nil => rfl
  | cons fw fs ih =>
    obtain ⟨flag, want⟩ := fw
    simp only [flagLoop, List.all_cons]
    cases hg : get d flag with
    | none => cases ht : flagLoop d fs <;> simp_all
    | some v =>
      have hr := reprValueOk_isSome v
      cases hb : isBool want v <;> cases hv : reprValueOk v <;> cases ht : flagLoop d fs <;>
        simp_all [reprOk]

theorem declarationProblems_isSome (d : List (String × JVal)) :
    (declarationProblems d).isSome =
      (((get d "schema").bind asStr == some declarationSchema || asciiOpt (get d "schema")) &&
       ((get d "stack").bind asStr == some stack || asciiOpt (get d "stack")) &&
       flags.all (fun fw => match get d fw.1 with | some v => isBool fw.2 v || asciiValue v | none => true)) := by
  have h1 := reprOk_isSome (get d "schema")
  have h2 := reprOk_isSome (get d "stack")
  have h3 := flagLoop_isSome d flags
  unfold declarationProblems
  cases hs : (get d "schema").bind asStr == some declarationSchema <;>
  cases hk : (get d "stack").bind asStr == some stack <;>
  cases hrs : reprOk (get d "schema") <;> cases hrk : reprOk (get d "stack") <;>
  cases hf : flagLoop d flags <;> simp_all

theorem rootsOk_isSome (d : List (String × JVal)) :
    (rootsOk d).isSome = (match get d "app_roots" with | some v => !truthy v || iterable v | none => true) := by
  unfold rootsOk
  cases get d "app_roots" with
  | none => rfl
  | some v => cases v <;> simp [truthy, iterable] <;> first | done | (split <;> simp_all) | (rename_i b; cases b <;> rfl)

theorem requirementsNameOk_isSome (d : List (String × JVal)) :
    (requirementsNameOk d).isSome = (match get d "requirements_file" with | some v => !truthy v || isStr v | none => true) := by
  unfold requirementsNameOk
  cases get d "requirements_file" with
  | none => rfl
  | some v => cases v <;> simp [truthy, isStr] <;> first | done | (split <;> simp_all) | (rename_i b; cases b <;> rfl)

/-- `mode_string` returns iff its mode is one `modesOk` reads. -/
theorem modeStr_isSome (v : Option JVal) : (modeStr v).isSome = modeStrOk v := by
  cases v with
  | none => rfl
  | some v => cases v <;> simp [modeStr, modeStrOk, truthy] <;>
      first | done | (split <;> simp_all) | (rename_i b; cases b <;> rfl)

/-- The entry loop returns iff every entry is one `modes` reads. -/
theorem modesEntryLoop_isSome (a : List JVal) : (modesEntryLoop a).isSome = a.all entryOk := by
  induction a with
  | nil => rfl
  | cons e es ih =>
    simp only [modesEntryLoop, entryOk, List.all_cons]
    cases e with
    | obj em =>
      cases hp : get em "path" with
      | none => simp_all
      | some pv =>
        cases pv with
        | str path =>
          have hm := modeStr_isSome (get em "mode")
          cases hms : modeStr (get em "mode") <;> cases hl : modesEntryLoop es <;> simp_all
        | null => simp_all
        | bool b => simp_all
        | int s => simp_all
        | arr a => simp_all
        | obj m => simp_all
    | null => simp_all
    | bool b => simp_all
    | int s => simp_all
    | str s => simp_all
    | arr a => simp_all

/-- **The modes reader returns iff `modesOk`** (`modesReader_isSome`). -/
theorem modesReader_isSome (r : Option JVal) : (modesReader r).isSome = modesOk r := by
  cases r with
  | none => rfl
  | some v =>
    cases v with
    | null => rfl
    | bool b => cases b <;> rfl
    | int s => simp only [modesReader, modesOk, truthy]; by_cases h : (s != "0") = true <;> simp [h]
    | str s => simp only [modesReader, modesOk, truthy]; by_cases h : s.isEmpty <;> simp [h]
    | arr a => simp only [modesReader, modesOk, truthy]; by_cases h : a.isEmpty <;> simp [h]
    | obj m =>
      by_cases h : m.isEmpty = true
      · simp [modesReader, modesOk, truthy, h]
      · simp only [Bool.not_eq_true] at h
        cases hf : get m "files" with
        | none => simp [modesReader, modesOk, truthy, h, hf]
        | some fv =>
          cases fv <;>
            simp [modesReader, modesOk, truthy, h, hf] <;>
            first | done | (split <;> simp_all [modesEntryLoop_isSome]) | (rename_i b; cases b <;> rfl)

/-- `modeOf_default`: with no repository modes, every path reads the regular mode. -/
theorem modeOf_default (path : String) : modeOf [] path = "100644" := rfl

/-- **Exit 2 is exactly off the domain**: the transcription returns if and only if the input is in `inDomain`. -/
theorem ingest_isSome_iff (declaration : List (String × JVal)) (stored : String) (files : List (String × Source))
    (repository : Option JVal) :
    (ingest declaration stored files repository).isSome = inDomain declaration stored repository := by
  have h1 := declarationProblems_isSome (declaration.filter (fun kv => !kv.1.startsWith "_accept_"))
  have h2 := rootsOk_isSome (declaration.filter (fun kv => !kv.1.startsWith "_accept_"))
  have h3 := requirementsNameOk_isSome (declaration.filter (fun kv => !kv.1.startsWith "_accept_"))
  have h4 := modesReader_isSome repository
  unfold ingest inDomain
  cases hd : declarationProblems (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
  cases hg : isDigest stored <;> cases ha : isAscii stored <;>
  cases ho : rootsOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
  cases hmr : modesReader repository <;>
  cases hq : requirementsNameOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
  simp_all [strReprOk]

/-- **The transcription agrees with K1Spec on its whole domain**: for every input in `inDomain` (every input on which
the kernel does not exit 2), with the files in BTreeMap order, the transcription returns, and its refusals are
K1Spec.ingestRefusals of the input's abstraction. -/
theorem refusals_agree_on_domain (declaration : List (String × JVal)) (stored : String) (files : List (String × Source))
    (repository : Option JVal)
    (hdom : inDomain declaration stored repository = true) (hsorted : (files.map (·.1)).Pairwise (· ≤ ·)) :
    ingest declaration stored files repository =
      some (ingestRefusals (abstractInput declaration stored files repository)) := by
  have hs := ingest_isSome_iff declaration stored files repository
  rw [hdom] at hs
  obtain ⟨r, hr⟩ := Option.isSome_iff_exists.1 hs
  rw [hr, refusals_eq_spec declaration stored files repository hsorted r hr]

/-- The theorem is not vacuous: an input with no declaration keys, a 64-hex stored digest and no files returns, with
the four refusals an empty declaration gets. -/
theorem ingest_returns_on_empty (stored : String) (h : isDigest stored = true) :
    ingest [] stored [] none =
      some [⟨.declarationSchema, "/schema"⟩, ⟨.declarationStack, "/stack"⟩, ⟨.declarationRequired, "/app_roots"⟩,
        ⟨.declarationRequired, "/credentials"⟩] := by
  simp [ingest, declarationProblems, get, flagLoop, flags, listKeyLoop, listKeys, requiredLoop, requiredKeys, rootsOk,
    requirementsNameOk, fileLoop, modesReader, h, reprOk, Option.bind]

end Assure.K1Ingest
