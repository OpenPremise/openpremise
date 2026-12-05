import grammar.K1Parse

/-! A line-cited Lean transcription of the Rust kernel's K1 output path: `run` (kernel/src/k1/mod.rs:122-158) from the
decoded inputs to the artifact value, with the output parts of `ingest` (kernel/src/k1/ingest.rs:153-231) and `parse`
(kernel/src/k1/parse.rs:28-79, :251-308) it calls, and the theorems that the transcription returns exactly on its
domain and that, on it, its artifact is K1Spec's `artifact`. Each definition is one Rust function or loop on that path,
with its Rust lines cited in its doc comment. A Rust `?` is an `Option`: `none` is the kernel's exit 2, which writes no
reading.

What this file does not transcribe, by name:
- the byte decode before `run`'s first value: `json::parse` of the snapshot (mod.rs:124), `read_snapshot` (:53-115),
  `without_bom` (:118-120) and `json::parse_unique` (:129). The transcription starts from the file map and the
  declaration value they give;
- the final `json::ordered` write and its newline (mod.rs:155-156);
- the refusal objects ingest and parse build, and parse's gap rows. They are parameters here. Their rules and locators
  are grammar/K1Ingest.lean's and grammar/K1Parse.lean's, which also carry the exit-2 shapes of their paths;
- a parsed file's spans (`spans::spans`, mod.rs:146), a parameter here;
- SHA-256 (`sha256::hex`) and the canonical writer (`json::canonical`), parameters here.

The correspondence between these definitions and the Rust is a premise (P-K1-OUTPUT-TRANSCRIPTION in
premises/PREMISES.json), read citation by citation. Every definition is structural recursion or a closed conditional:
nothing is partial. The JSON value type, `get` and `truthy` are grammar/K1Ingest.lean's; the rows, sources and the
candidate loop are grammar/K1Parse.lean's. -/

namespace Assure.K1Output

open Assure.K1Ingest (JVal get truthy asStr)
open Assure.K1Refusals (fileBytesBound)

/-! ## The value tree read as K1Spec's -/

mutual
/-- A kernel value as K1Spec's `Val`: the same shape, each constructor to its own. -/
def jv : JVal → K1Spec.Val
  | .null => .null
  | .bool b => .bool b
  | .int s => .int s
  | .str s => .str s
  | .arr a => .arr (jvList a)
  | .obj m => .obj (jvObj m)

def jvList : List JVal → List K1Spec.Val
  | [] => []
  | x :: xs => jv x :: jvList xs

def jvObj : List (String × JVal) → List (String × K1Spec.Val)
  | [] => []
  | (k, x) :: rest => (k, jv x) :: jvObj rest
end

/-! ## ingest's output (kernel/src/k1/ingest.rs) -/

/-- `Row::value`, ingest.rs:43-56: path, bytes, sha256, the row's mode (`modes()` looked up per path, ingest.rs:49, the
regular `100644` only when the repository does not list it), in_root, and "skipped": "size" pushed for a row listed by
digest only. -/
def rowValue (mode : String) (r : K1Parse.Row) : JVal :=
  .obj ([("path", .str r.path), ("bytes", .int (toString r.bytes)), ("sha256", .str r.sha256), ("mode", .str mode),
    ("in_root", .bool r.inRoot)] ++ (if r.skipped then [("skipped", .str "size")] else []))

/-- `roots`' items, ingest.rs:118-125: an absent or falsy app_roots is empty; an array's string elements, an object's
keys, a string's characters; a truthy integer or bool is exit 2 (:124). -/
def rootItems (d : List (String × JVal)) : Option (List String) :=
  match get d "app_roots" with
  | none => some []
  | some v =>
    if !truthy v then some []
    else match v with
      | .arr a => some (a.filterMap asStr)
      | .obj m => some (m.map (·.1))
      | .str s => some (s.toList.map String.singleton)
      | _ => none

/-- `roots`, ingest.rs:117-127: each item `trim_matches('/')` (:126), K1Spec's `stripSlash`. -/
def roots (d : List (String × JVal)) : Option (List String) := (rootItems d).map (fun l => l.map K1Spec.stripSlash)

/-- `in_root`, ingest.rs:130-132: the path is a root or, past the root's bytes, continues with "/". `starts_with(r)`
and then `starts_with('/')` past `r.len()` bytes is `startsWith (r ++ "/")`. -/
def inRoot (rs : List String) (path : String) : Bool := rs.any (fun r => path == r || path.startsWith (r ++ "/"))

/-- The file loop's listing for one file, ingest.rs:168-193: none for a bad path (:169-172), a `.py` file over the
bound (:180-184) or a `.py` file that is not UTF-8 (:185-191); a skipped row for a file that is not `.py` over the
bound (:176-179); else its row (:192). -/
def rowStep (sha : ByteArray → String) (rs : List String) (path : String) (src : K1Parse.Source) : Option K1Parse.Row :=
  let isSource := path.endsWith ".py"
  let n := src.data.size
  if K1Ingest.badPath path then none
  else if decide (fileBytesBound < n) && !isSource then some ⟨path, n, sha src.data, inRoot rs path, true⟩
  else if decide (fileBytesBound < n) then none
  else if isSource && !ByteArray.validateUTF8 src.data then none
  else some ⟨path, n, sha src.data, inRoot rs path, false⟩

/-- The file loop, ingest.rs:166-193, over the files in the BTreeMap's order (:167): the rows it pushes. -/
def rowLoop (sha : ByteArray → String) (rs : List String) : List (String × K1Parse.Source) → List K1Parse.Row
  | [] => []
  | (path, src) :: rest =>
    match rowStep sha rs path src with
    | some r => r :: rowLoop sha rs rest
    | none => rowLoop sha rs rest

/-- The requirements file's name, ingest.rs:196-202: a truthy string; a truthy value that is not a string is exit 2
(:199); else "requirements.md". -/
def reqName (d : List (String × JVal)) : Option String :=
  match get d "requirements_file" with
  | some v => if truthy v then (match v with | .str s => some s | _ => none) else some "requirements.md"
  | none => some "requirements.md"

/-- requirements_sha256, ingest.rs:203-206: the digest of the named entry's bytes, else null. -/
def reqValue (sha : ByteArray → String) (files : List (String × K1Parse.Source)) (name : String) : JVal :=
  match K1Parse.filesGet files name with
  | some src => .str (sha src.data)
  | none => .null

/-- The tree name, ingest.rs:207-209: the first 40 characters of the sha256 of the canonical list of the rows' paths
(`canonical` is `canon` of the value read as K1Spec's). -/
def treeName (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (rows : List K1Parse.Row) : String :=
  String.ofList ((sha (canon (jv (.arr (rows.map (fun r => .str r.path)))))).toList.take 40)

/-- FLAGS, ingest.rs:22-31, as the loop at :227-229 pushes them. -/
def flagFields : List (String × JVal) :=
  K1Ingest.flags.map (fun fw => (fw.1, .bool fw.2))

/-- The record's fields, ingest.rs:210-229, in its key order (the flags last, :227-229). -/
def ingestFields (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (decl : List (String × JVal))
    (stored : String) (files : List (String × K1Parse.Source)) (modes : List (String × String)) (rs : List String)
    (rows : List K1Parse.Row) (name : String) (refusals : List JVal) : List (String × JVal) :=
  let tree := treeName sha canon rows
  [("schema", .str "assure.codeauth.ingest/v1"),
   ("run_id", .str ("fastapi-" ++ String.ofList (tree.toList.take 12))),
   ("stack", .str "python/fastapi"),
   ("repository", .obj [("commit", .str tree), ("tree", .str tree)]),
   ("roots", .arr (rs.map JVal.str)),
   ("source_files", .arr (rows.map (fun r => rowValue (K1Ingest.modeOf modes r.path) r))),
   ("declaration_sha256", if K1Ingest.isDigest stored then .str stored else .null),
   ("declaration", .obj decl),
   ("requirements_sha256", reqValue sha files name),
   ("refusals", .arr refusals),
   ("charged", .bool false)] ++ flagFields

/-- The entries' sources as ingest's refusal path takes them (their bytes). -/
def ingestSources (files : List (String × K1Parse.Source)) : List (String × K1Ingest.Source) :=
  files.map (fun f => (f.1, ⟨f.2.data⟩))

/-- `ingest`, ingest.rs:153-231: its refusal path is grammar/K1Ingest.lean's `ingest` (the same `?`s); over the same
input, the `_accept_` keys dropped (:156), app_roots read (:164), the file loop (:166-193), the requirements name
(:196-202) and the record (:203-230). Returns the fields, the rows and the kept declaration. -/
def ingest (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (declaration : List (String × JVal))
    (stored : String) (files : List (String × K1Parse.Source)) (refusals : List JVal)
    (repository : Option JVal) :
    Option (List (String × JVal) × List K1Parse.Row × List (String × JVal)) := do
  let _ ← K1Ingest.ingest declaration stored (ingestSources files) repository
  let decl := declaration.filter (fun kv => !kv.1.startsWith "_accept_")
  let rs ← roots decl
  let rows := rowLoop sha rs files
  let name ← reqName decl
  let modes := (K1Ingest.modesReader repository).getD []
  pure (ingestFields sha canon decl stored files modes rs rows name refusals, rows, decl)

/-! ## parse's output (kernel/src/k1/parse.rs) -/

/-- `parser_pins`, parse.rs:28-37: PARSER_PINS as the record writes it. -/
def parserPins : JVal :=
  .arr [.obj [("suffixes", .arr [.str ".py"]), ("grammar", .str "none"), ("package", .str "none"),
    ("version", .str "3.14"),
    ("grammar_sha256", .str "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")]]

/-- One element of the `libraries` loop, parse.rs:48-58: an object's truthy string `lock_locator` gives the
characters before its last ":" (`rfind(':')` and the slice before it, K1Spec's `lockPrefix`); a truthy value that is
not a string is exit 2 (:54); anything else gives none. -/
def lockStep : JVal → Option (List String)
  | .obj m =>
    match get m "lock_locator" with
    | some loc => if truthy loc then (match loc with | .str s => some [K1Spec.lockPrefix s] | _ => none) else some []
    | none => some []
  | _ => some []

/-- The `libraries` loop, parse.rs:47-59. -/
def lockLoop : List JVal → Option (List String)
  | [] => some []
  | l :: rest =>
    match lockStep l with
    | none => none
    | some here =>
      match lockLoop rest with
      | none => none
      | some more => some (here ++ more)

/-- `locks`, parse.rs:42-64: an absent or falsy `libraries` gives none; an array its loop; an object or a string none
(no element is an object); a truthy integer or bool is exit 2 (:63). -/
def locks (d : List (String × JVal)) : Option (List String) :=
  match get d "libraries" with
  | none => some []
  | some v =>
    if !truthy v then some []
    else match v with
      | .arr items => lockLoop items
      | .obj _ => some []
      | .str _ => some []
      | _ => none

/-- `hashed`, parse.rs:41-79: the record without run_id and repository (:73-75), its source_files the rows in a root,
named by a lock, or `.py` (:65-70, :76). -/
def hashed (fields : List (String × JVal)) (modes : List (String × String)) (rows : List K1Parse.Row)
    (decl : List (String × JVal)) : Option JVal := do
  let ls ← locks decl
  let kept := rows.filter (fun r => r.inRoot || ls.contains r.path || r.path.endsWith ".py")
  pure (.obj ((fields.filter (fun kv => kv.1 != "repository" && kv.1 != "run_id")).map
    (fun kv => (kv.1, if kv.1 == "source_files" then .arr (kept.map (fun r => rowValue (K1Ingest.modeOf modes r.path) r)) else kv.2))))

/-- The empty `Module` node a `b""` candidate parses to, kernel/src/k1/parse.rs:26-32 (`empty_module`); its spans are
empty. -/
def emptyModule : JVal :=
  .obj [("_type", .str "Module"), ("body", .arr []), ("type_ignores", .arr [])]

/-- One candidate that contributed a tree, in candidate order (parse.rs:256, :277-278, :286-287, the `Parse.trees`
vector): its path and the row's sha256 (the record's `trees` value), the tree node, the entry's bytes, and whether the
node is the synthesized empty `Module` of a skipped (`b""`) candidate. -/
structure Tree where
  path : String
  sha256 : String
  tree : JVal
  data : ByteArray
  synth : Bool

/-- The candidate loop's trees, parse.rs:266-295, over the rows in source_files order: a skipped candidate is the
empty `Module` (its tree the row's sha, no entry read, :276-279); any other candidate with a snapshot tree takes it
(:285-287); a candidate whose entry has an error is a failure, not a tree (:288-289). Mirrors K1Parse.rowLoop's trees,
carrying additionally each node and the synthesized flag the mod.rs trees/spans loop needs. -/
def parsedK (files : List (String × K1Parse.Source)) (suffixes : List String) : List K1Parse.Row → List Tree
  | [] => []
  | row :: rest =>
    if !K1Parse.isCandidate suffixes row then parsedK files suffixes rest
    else if row.skipped then ⟨row.path, row.sha256, emptyModule, ByteArray.empty, true⟩ :: parsedK files suffixes rest
    else match K1Parse.filesGet files row.path with
      | some src => match src.tree with
        | some t => ⟨row.path, row.sha256, t, src.data, false⟩ :: parsedK files suffixes rest
        | none => parsedK files suffixes rest
      | none => parsedK files suffixes rest

/-- A candidate tree whose spans the mod.rs loop reads (mod.rs:172-184): a synthesized empty `Module` (empty spans, no
`spans` call), or a snapshot tree whose `spans` return. -/
def spansRowOk (spans : JVal → ByteArray → Option JVal) (t : Tree) : Bool :=
  t.synth || (spans t.tree t.data).isSome

/-- The trees and spans loop, mod.rs:170-188, over `Parse.trees` in order: a synthesized empty `Module` gives the node
and empty spans (:176-177, no entry read); any other carries the snapshot tree (:178-182, exit 2 without one) and its
spans (:183, the `?`). -/
def spansLoop (spans : JVal → ByteArray → Option JVal) :
    List Tree → Option (List (String × JVal) × List (String × JVal))
  | [] => some ([], [])
  | t :: rest =>
    if t.synth then
      match spansLoop spans rest with
      | none => none
      | some (ts, ss) => some ((t.path, t.tree) :: ts, (t.path, .arr []) :: ss)
    else match spans t.tree t.data with
      | none => none
      | some sp =>
        match spansLoop spans rest with
        | none => none
        | some (ts, ss) => some ((t.path, t.tree) :: ts, (t.path, sp) :: ss)

/-- The gated candidate trees: behind the `:265` pin gate (any pin refused) there is no candidate loop, so no tree
(parse.rs:265); otherwise the candidate loop over the collected suffixes. -/
def parsedG (files : List (String × K1Parse.Source)) (pins : List JVal) (version : String) (rows : List K1Parse.Row) :
    List Tree :=
  match K1Parse.pinLoop version pins with
  | some (pinRefs, suffixes) => if pinRefs.isEmpty then parsedK files suffixes rows else []
  | none => []

/-- `parse`, parse.rs:252-337: its refusal and gap path is grammar/K1Parse.lean's `parse` (the same `?`s, now with the
pins and version); the candidate trees are the gated loop's (:265-295); then `hashed` (:326, the `?`, always, even
behind the gate) and the record (:329-337), `gaps` only when one was pushed. Returns the fields and the candidate
trees (candidate order) the trees/spans loop reads. The refusal and gap objects are parameters. -/
def parse (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (files : List (String × K1Parse.Source))
    (fields : List (String × JVal)) (modes : List (String × String)) (rows : List K1Parse.Row)
    (decl : List (String × JVal)) (pins : List JVal) (version : String) (refusals gaps : List JVal) :
    Option (List (String × JVal) × List Tree) := do
  let _ ← K1Parse.parse files ⟨rows, decl⟩ pins version
  let h ← hashed fields modes rows decl
  let parsed := parsedG files pins version rows
  pure ([("ingest_sha256", .str (sha (canon (jv h)))), ("parser_pins", parserPins),
    ("trees", .obj (parsed.map (fun t => (t.path, .str t.sha256)))), ("refusals", .arr refusals)] ++
    (if gaps.isEmpty then [] else [("gaps", .arr gaps)]), parsed)

/-! ## run (kernel/src/k1/mod.rs:122-158) -/

/-- The declaration document's value as ingest takes it, mod.rs:129-134: an object's entries (:130), a falsy value's
none (:131), a truthy value that is not an object exit 2 (:132). The parse before it (`json::parse_unique` of the bytes
`without_bom`, :129, :133) is not transcribed. -/
def declarationObject : JVal → Option (List (String × JVal))
  | .obj m => some m
  | v => if !truthy v then some [] else none

/-- `run`, mod.rs:146-200, from the decoded file map and the declaration's value: the declaration object (:146-151),
ingest (:168), parse (:169), the trees and spans loop (:170-188), and the artifact (:189-194). `stored` stands for
:168's `sha256::hex` of the raw declaration bytes (a byte order mark included); the theorems hold for any string.
`pins` and `version` are the call-time pins (`--parser-pins`, read as `list(P or [])`) and the snapshot's Python
major.minor. -/
def run (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (spans : JVal → ByteArray → Option JVal)
    (declaration : JVal) (stored : String) (files : List (String × K1Parse.Source))
    (ingestRefs parseRefs gaps : List JVal) (pins : List JVal) (version : String) (repository : Option JVal) :
    Option JVal :=
  match declarationObject declaration with
  | none => none
  | some d =>
    match ingest sha canon d stored files ingestRefs repository with
    | none => none
    | some (fields, rows, decl) =>
      match parse sha canon files fields ((K1Ingest.modesReader repository).getD []) rows decl pins version parseRefs gaps with
      | none => none
      | some (pf, parsed) =>
        match spansLoop spans parsed with
        | none => none
        | some (ts, ss) => some (.obj [("ingest", .obj fields), ("parse", .obj pf), ("trees", .obj ts), ("spans", .obj ss)])

/-! ## The abstraction: K1Spec's input for the kernel's -/

/-- An entry as K1Spec's input file: its path, bytes, tree (read as K1Spec's), and the mode `modes()` looks up for its
path (`K1Ingest.modeOf`, ingest.rs:220). -/
def artFile (modes : List (String × String)) (f : String × K1Parse.Source) : K1Spec.ArtFile :=
  ⟨f.1, f.2.data, f.2.tree.map jv, K1Ingest.modeOf modes f.1⟩

/-- A row as K1Spec's, its mode the one `modes()` looks up for its path (`K1Ingest.modeOf`, ingest.rs:220). -/
def artRow (modes : List (String × String)) (r : K1Parse.Row) : K1Spec.ArtRow :=
  ⟨r.path, r.bytes, r.sha256, K1Ingest.modeOf modes r.path, r.inRoot, r.skipped⟩

/-! ## Lemmas on the value tree -/

theorem jvList_eq (a : List JVal) : jvList a = a.map jv := by
  induction a with
  | nil => rfl
  | cons x xs ih => simp [jvList, ih]

theorem jvObj_eq (m : List (String × JVal)) : jvObj m = m.map (fun kv => (kv.1, jv kv.2)) := by
  induction m with
  | nil => rfl
  | cons kv rest ih => obtain ⟨k, x⟩ := kv; simp [jvObj, ih]

theorem valGet_jvObj (m : List (String × JVal)) (key : String) : K1Spec.valGet (jvObj m) key = (get m key).map jv := by
  induction m with
  | nil => rfl
  | cons kv rest ih =>
    obtain ⟨k, x⟩ := kv
    simp only [jvObj, K1Spec.valGet, K1Ingest.get]
    split <;> simp_all

theorem jvObj_append (a b : List (String × JVal)) : jvObj (a ++ b) = jvObj a ++ jvObj b := by
  simp [jvObj_eq]

theorem jvObj_filter_key (m : List (String × JVal)) (p : String → Bool) :
    jvObj (m.filter (fun kv => p kv.1)) = (jvObj m).filter (fun kv => p kv.1) := by
  simp [jvObj_eq, List.filter_map, Function.comp_def]

/-! ## ingest's pieces against K1Spec's -/

theorem rootItems_arr (a : List JVal) : K1Spec.rootItems (some (.arr (jvList a))) = a.filterMap asStr := by
  induction a with
  | nil => rfl
  | cons x xs ih =>
    simp only [K1Spec.rootItems] at ih ⊢
    cases x <;> simp [jvList, jv, K1Ingest.asStr, List.filterMap_cons, ih]

theorem rootItems_isSome (d : List (String × JVal)) :
    (rootItems d).isSome = (match get d "app_roots" with | some v => !truthy v || K1Ingest.iterable v | none => true) := by
  unfold rootItems
  cases get d "app_roots" with
  | none => rfl
  | some v =>
    cases v with
    | bool b => cases b <;> simp [K1Ingest.truthy, K1Ingest.iterable]
    | int n => cases hn : (n != "0") <;> simp [K1Ingest.truthy, K1Ingest.iterable, hn]
    | null => rfl
    | str t => cases ht : t.isEmpty <;> simp [K1Ingest.truthy, K1Ingest.iterable, ht]
    | arr a => cases a <;> simp [K1Ingest.truthy, K1Ingest.iterable]
    | obj m => cases m <;> simp [K1Ingest.truthy, K1Ingest.iterable]

theorem roots_isSome (d : List (String × JVal)) :
    (roots d).isSome = (match get d "app_roots" with | some v => !truthy v || K1Ingest.iterable v | none => true) := by
  rw [← rootItems_isSome]; unfold roots; cases rootItems d <;> rfl

theorem rootItems_eq (d : List (String × JVal)) (l : List String) (h : rootItems d = some l) :
    l = K1Spec.rootItems (K1Spec.valGet (jvObj d) "app_roots") := by
  rw [valGet_jvObj]
  unfold rootItems at h
  cases hg : get d "app_roots" with
  | none => simp [hg] at h; subst h; rfl
  | some v =>
    simp only [hg] at h
    cases v with
    | null => simp [K1Ingest.truthy] at h; subst h; rfl
    | bool b => cases b <;> simp [K1Ingest.truthy] at h; subst h; rfl
    | int n => cases hn : (n != "0") <;> simp [K1Ingest.truthy, hn] at h; subst h; rfl
    | str t =>
      cases ht : t.isEmpty
      · simp [K1Ingest.truthy, ht] at h; subst h; rfl
      · have : t = "" := String.isEmpty_iff.1 ht
        subst this
        simp [K1Ingest.truthy] at h; subst h; rfl
    | arr a =>
      cases a with
      | nil => simp [K1Ingest.truthy] at h; subst h; rfl
      | cons x xs =>
        simp [K1Ingest.truthy] at h; subst h
        simp only [Option.map_some, jv]
        rw [rootItems_arr]
    | obj m =>
      cases m with
      | nil => simp [K1Ingest.truthy] at h; subst h; rfl
      | cons kv rest =>
        simp [K1Ingest.truthy] at h; subst h
        simp [jv, K1Spec.rootItems, jvObj_eq]

theorem roots_eq (d : List (String × JVal)) (rs : List String) (h : roots d = some rs) :
    rs = K1Spec.rootsOf (jvObj d) := by
  unfold roots at h
  cases hi : rootItems d with
  | none => simp [hi] at h
  | some l =>
    simp only [hi, Option.map_some, Option.some.injEq] at h
    subst h
    unfold K1Spec.rootsOf
    rw [← rootItems_eq d l hi]

theorem reqName_isSome (d : List (String × JVal)) :
    (reqName d).isSome = (match get d "requirements_file" with | some v => !truthy v || K1Ingest.isStr v | none => true) := by
  unfold reqName
  cases get d "requirements_file" with
  | none => rfl
  | some v =>
    cases v with
    | bool b => cases b <;> simp [K1Ingest.truthy, K1Ingest.isStr]
    | int n => cases hn : (n != "0") <;> simp [K1Ingest.truthy, K1Ingest.isStr, hn]
    | str t => cases ht : t.isEmpty <;> simp [K1Ingest.truthy, K1Ingest.isStr, ht]
    | null => rfl
    | arr a => cases a <;> simp [K1Ingest.truthy, K1Ingest.isStr]
    | obj m => cases m <;> simp [K1Ingest.truthy, K1Ingest.isStr]

theorem reqName_eq (d : List (String × JVal)) (n : String) (h : reqName d = some n) :
    n = K1Spec.reqName (jvObj d) := by
  unfold reqName at h
  unfold K1Spec.reqName
  rw [valGet_jvObj]
  cases hg : get d "requirements_file" with
  | none => simp [hg] at h; subst h; rfl
  | some v =>
    simp only [hg] at h
    cases v with
    | str t =>
      cases ht : t.isEmpty
      · simp [K1Ingest.truthy, ht] at h; subst h; simp [jv, ht]
      · simp [K1Ingest.truthy, ht] at h; subst h; simp [jv, ht]
    | null => simp [K1Ingest.truthy] at h; subst h; rfl
    | bool b => cases b <;> simp [K1Ingest.truthy] at h; subst h; rfl
    | int n' => cases hn : (n' != "0") <;> simp [K1Ingest.truthy, hn] at h; subst h; rfl
    | arr a => cases a <;> simp [K1Ingest.truthy] at h; subst h; rfl
    | obj m => cases m <;> simp [K1Ingest.truthy] at h; subst h; rfl

theorem sortArt_of_sorted : ∀ l : List K1Spec.ArtFile, l.Pairwise (fun a b => a.path ≤ b.path) → K1Spec.sortArt l = l
  | [], _ => rfl
  | f :: fs, h => by
    rw [List.pairwise_cons] at h
    simp only [K1Spec.sortArt]
    rw [sortArt_of_sorted fs h.2]
    cases fs with
    | nil => rfl
    | cons g gs => simp [K1Spec.insertArt, h.1 g (List.mem_cons_self ..)]

theorem inRoot_eq (rs : List String) (path : String) : inRoot rs path = K1Spec.inRootOf rs path := rfl

theorem rowStep_eq (sha : ByteArray → String) (modes : List (String × String)) (rs : List String) (path : String)
    (src : K1Parse.Source) :
    (rowStep sha rs path src).map (artRow modes) = K1Spec.rowOf sha rs (artFile modes (path, src)) := by
  unfold rowStep K1Spec.rowOf
  simp only [artFile, apply_ite (Option.map (artRow modes)), Option.map_none, Option.map_some, artRow]
  rfl

theorem rowLoop_eq (sha : ByteArray → String) (modes : List (String × String)) (rs : List String)
    (files : List (String × K1Parse.Source)) :
    (rowLoop sha rs files).map (artRow modes) = (files.map (artFile modes)).filterMap (K1Spec.rowOf sha rs) := by
  induction files with
  | nil => rfl
  | cons f fs ih =>
    obtain ⟨path, src⟩ := f
    have h := rowStep_eq sha modes rs path src
    simp only [rowLoop, List.map_cons, List.filterMap_cons, ← h]
    cases rowStep sha rs path src <;> simp [ih]

theorem rows_eq (sha : ByteArray → String) (modes : List (String × String)) (rs : List String)
    (files : List (String × K1Parse.Source)) (hsorted : (files.map (·.1)).Pairwise (· ≤ ·)) :
    (rowLoop sha rs files).map (artRow modes) = K1Spec.rowsOf sha rs (files.map (artFile modes)) := by
  rw [rowLoop_eq, K1Spec.rowsOf, sortArt_of_sorted]
  simpa [List.pairwise_map, artFile] using hsorted

theorem rowValue_eq (modes : List (String × String)) (r : K1Parse.Row) :
    jv (rowValue (K1Ingest.modeOf modes r.path) r) = K1Spec.rowVal (artRow modes r) := by
  unfold rowValue K1Spec.rowVal
  cases h : r.skipped <;> simp [jv, jvObj, artRow, h]

theorem filesGet_art (modes : List (String × String)) (files : List (String × K1Parse.Source)) (p : String) :
    K1Spec.findArt (files.map (artFile modes)) p = (K1Parse.filesGet files p).map (fun src => artFile modes (p, src)) := by
  induction files with
  | nil => rfl
  | cons f fs ih =>
    obtain ⟨k, src⟩ := f
    unfold K1Spec.findArt at ih ⊢
    simp only [List.map_cons, List.find?_cons, K1Parse.filesGet]
    cases hk : (k == p) with
    | true => have : k = p := beq_iff_eq.1 hk; subst this; simp [artFile]
    | false => simpa [artFile, hk] using ih

theorem reqValue_eq (sha : ByteArray → String) (modes : List (String × String)) (files : List (String × K1Parse.Source))
    (d : List (String × K1Spec.Val)) (n : String) (h : K1Spec.reqName d = n) :
    jv (reqValue sha files n) = K1Spec.reqVal sha d (files.map (artFile modes)) := by
  unfold K1Spec.reqVal
  rw [h, filesGet_art]
  unfold reqValue
  cases K1Parse.filesGet files n <;> simp [jv, artFile]

theorem isDigest_eq (s : String) : K1Ingest.isDigest s = K1Spec.digestOk s := rfl

/-! ## parse's pieces against K1Spec's -/

theorem lockStep_eq (l : JVal) (here : List String) (h : lockStep l = some here) :
    here = (K1Spec.lockOf (jv l)).toList := by
  cases l with
  | obj m =>
    simp only [lockStep] at h
    simp only [jv, K1Spec.lockOf, valGet_jvObj]
    cases hg : get m "lock_locator" with
    | none => simp [hg] at h; subst h; rfl
    | some loc =>
      simp only [hg] at h
      cases loc with
      | str t =>
        cases ht : t.isEmpty
        · simp [K1Ingest.truthy, ht] at h; subst h; simp [jv, ht]
        · simp [K1Ingest.truthy, ht] at h; subst h; simp [jv, ht]
      | null => simp [K1Ingest.truthy] at h; subst h; rfl
      | bool b => cases b <;> simp [K1Ingest.truthy] at h; subst h; rfl
      | int n => cases hn : (n != "0") <;> simp [K1Ingest.truthy, hn] at h; subst h; rfl
      | arr a => cases a <;> simp [K1Ingest.truthy] at h; subst h; rfl
      | obj m' => cases m' <;> simp [K1Ingest.truthy] at h; subst h; rfl
  | _ => simp [lockStep] at h; subst h; rfl

theorem lockLoop_eq (items : List JVal) (ls : List String) (h : lockLoop items = some ls) :
    ls = (jvList items).filterMap K1Spec.lockOf := by
  induction items generalizing ls with
  | nil => simp [lockLoop] at h; subst h; rfl
  | cons l rest ih =>
    simp only [lockLoop] at h
    cases hs : lockStep l with
    | none => simp [hs] at h
    | some here =>
      cases hl : lockLoop rest with
      | none => simp [hs, hl] at h
      | some more =>
        simp only [hs, hl, Option.some.injEq] at h
        subst h
        rw [lockStep_eq l here hs, ih more hl]
        cases hlo : K1Spec.lockOf (jv l) <;> simp [jvList, hlo]

theorem locks_eq (d : List (String × JVal)) (ls : List String) (h : locks d = some ls) :
    ls = K1Spec.locksOf (jvObj d) := by
  unfold locks at h
  unfold K1Spec.locksOf
  rw [valGet_jvObj]
  cases hg : get d "libraries" with
  | none => simp [hg] at h; subst h; rfl
  | some v =>
    simp only [hg] at h
    cases v with
    | arr a =>
      cases a with
      | nil => simp [K1Ingest.truthy] at h; subst h; rfl
      | cons x xs =>
        simp [K1Ingest.truthy] at h
        simp only [Option.map_some, jv]
        exact lockLoop_eq _ ls h
    | null => simp [K1Ingest.truthy] at h; subst h; rfl
    | bool b => cases b <;> simp [K1Ingest.truthy] at h; subst h; rfl
    | int n => cases hn : (n != "0") <;> simp [K1Ingest.truthy, hn] at h; subst h; rfl
    | str t => cases ht : t.isEmpty <;> simp [K1Ingest.truthy, ht] at h <;> subst h <;> rfl
    | obj m => cases m <;> simp [K1Ingest.truthy] at h <;> subst h <;> rfl

theorem lockStep_isSome (l : JVal) : (lockStep l).isSome = K1Parse.lockOk l := by
  cases l with
  | obj m =>
    simp only [lockStep, K1Parse.lockOk]
    cases get m "lock_locator" with
    | none => rfl
    | some loc =>
      cases loc with
      | bool b => cases b <;> simp [K1Ingest.truthy, K1Ingest.isStr]
      | int n => cases hn : (n != "0") <;> simp [K1Ingest.truthy, K1Ingest.isStr, hn]
      | str t => cases ht : t.isEmpty <;> simp [K1Ingest.truthy, K1Ingest.isStr, ht]
      | null => rfl
      | arr a => cases a <;> simp [K1Ingest.truthy, K1Ingest.isStr]
      | obj m' => cases m' <;> simp [K1Ingest.truthy, K1Ingest.isStr]
  | _ => rfl

theorem lockLoop_isSome (items : List JVal) : (lockLoop items).isSome = items.all K1Parse.lockOk := by
  induction items with
  | nil => rfl
  | cons l rest ih =>
    simp only [lockLoop, List.all_cons, ← lockStep_isSome, ← ih]
    cases lockStep l <;> cases lockLoop rest <;> rfl

theorem locks_isSome (d : List (String × JVal)) : (locks d).isSome = K1Parse.librariesOk d := by
  unfold locks K1Parse.librariesOk
  cases get d "libraries" with
  | none => rfl
  | some v =>
    cases v with
    | arr a => cases a <;> simp [K1Ingest.truthy, lockLoop_isSome]
    | bool b => cases b <;> simp [K1Ingest.truthy]
    | int n => cases hn : (n != "0") <;> simp [K1Ingest.truthy, hn]
    | str t => cases ht : t.isEmpty <;> simp [K1Ingest.truthy, ht]
    | null => rfl
    | obj m => cases m <;> simp [K1Ingest.truthy]

theorem hashed_isSome (fields : List (String × JVal)) (modes : List (String × String)) (rows : List K1Parse.Row)
    (decl : List (String × JVal)) : (hashed fields modes rows decl).isSome = K1Parse.librariesOk decl := by
  rw [← locks_isSome]; unfold hashed; cases locks decl <;> rfl

theorem hashed_eq (fields : List (String × JVal)) (modes : List (String × String)) (rows : List K1Parse.Row)
    (decl : List (String × JVal)) (h : JVal) (hh : hashed fields modes rows decl = some h) :
    jv h = .obj (K1Spec.hashedOf (jvObj fields) (rows.map (artRow modes)) (K1Spec.locksOf (jvObj decl))) := by
  unfold hashed at hh
  cases hl : locks decl with
  | none => simp [hl] at hh
  | some ls =>
    simp [hl] at hh
    subst hh
    rw [← locks_eq decl ls hl]
    simp only [jv, K1Spec.hashedOf, jvObj_eq, List.map_map, List.filter_map, Function.comp_def]
    congr 1
    apply List.map_congr_left
    intro kv _
    simp [apply_ite jv, jv, jvList_eq, Function.comp_def, rowValue_eq, artRow]

/-! ## ingest against K1Spec's ingest record -/

theorem roots_isSome_ok (d : List (String × JVal)) : (roots d).isSome = (K1Ingest.rootsOk d).isSome := by
  unfold roots rootItems K1Ingest.rootsOk
  cases get d "app_roots" with
  | none => rfl
  | some v =>
    cases v with
    | bool b => cases b <;> simp [K1Ingest.truthy]
    | int n => cases hn : (n != "0") <;> simp [K1Ingest.truthy, hn]
    | str t => cases ht : t.isEmpty <;> simp [K1Ingest.truthy, ht]
    | null => rfl
    | arr a => cases a <;> simp [K1Ingest.truthy]
    | obj m => cases m <;> simp [K1Ingest.truthy]

theorem reqName_isSome_ok (d : List (String × JVal)) :
    (reqName d).isSome = (K1Ingest.requirementsNameOk d).isSome := by
  unfold reqName K1Ingest.requirementsNameOk
  cases get d "requirements_file" with
  | none => rfl
  | some v =>
    cases v with
    | bool b => cases b <;> simp [K1Ingest.truthy]
    | int n => cases hn : (n != "0") <;> simp [K1Ingest.truthy, hn]
    | str t => cases ht : t.isEmpty <;> simp [K1Ingest.truthy, ht]
    | null => rfl
    | arr a => cases a <;> simp [K1Ingest.truthy]
    | obj m => cases m <;> simp [K1Ingest.truthy]

theorem ingest_parts (declaration : List (String × JVal)) (stored : String) (files : List (String × K1Ingest.Source))
    (repository : Option JVal)
    (r : List K1Spec.Refusal) (h : K1Ingest.ingest declaration stored files repository = some r) :
    (K1Ingest.rootsOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_"))).isSome ∧
      (K1Ingest.requirementsNameOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_"))).isSome := by
  unfold K1Ingest.ingest at h
  cases hd : K1Ingest.declarationProblems (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
  cases hg : K1Ingest.isDigest stored <;> cases ha : K1Ingest.isAscii stored <;>
  cases ho : K1Ingest.rootsOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
  cases hmr : K1Ingest.modesReader repository <;>
  cases hq : K1Ingest.requirementsNameOk (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) <;>
  simp_all [K1Ingest.strReprOk]

theorem ingest_isSome (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (declaration : List (String × JVal))
    (stored : String) (files : List (String × K1Parse.Source)) (refusals : List JVal) (repository : Option JVal) :
    (ingest sha canon declaration stored files refusals repository).isSome =
      K1Ingest.inDomain declaration stored repository := by
  rw [← K1Ingest.ingest_isSome_iff declaration stored (ingestSources files) repository]
  unfold ingest
  cases hi : K1Ingest.ingest declaration stored (ingestSources files) repository with
  | none => rfl
  | some r =>
    obtain ⟨h1, h2⟩ := ingest_parts _ _ _ _ r hi
    have e1 := roots_isSome_ok (declaration.filter (fun kv => !kv.1.startsWith "_accept_"))
    have e2 := reqName_isSome_ok (declaration.filter (fun kv => !kv.1.startsWith "_accept_"))
    rw [h1] at e1
    rw [h2] at e2
    cases hr : roots (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) with
    | none => simp [hr] at e1
    | some rs =>
      cases hn : reqName (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) with
      | none => simp [hn] at e2
      | some n => simp [hr, hn]

theorem ingest_eq (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (declaration : List (String × JVal))
    (stored : String) (files : List (String × K1Parse.Source)) (refusals : List JVal) (repository : Option JVal)
    (out : List (String × JVal) × List K1Parse.Row × List (String × JVal))
    (h : ingest sha canon declaration stored files refusals repository = some out) :
    ∃ rs n, roots (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) = some rs ∧
      reqName (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) = some n ∧
      out = (ingestFields sha canon (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) stored files
              ((K1Ingest.modesReader repository).getD []) rs (rowLoop sha rs files) n refusals,
             rowLoop sha rs files, declaration.filter (fun kv => !kv.1.startsWith "_accept_")) := by
  unfold ingest at h
  cases hi : K1Ingest.ingest declaration stored (ingestSources files) repository with
  | none => simp [hi] at h
  | some r =>
    cases hr : roots (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) with
    | none => simp [hi, hr] at h
    | some rs =>
      cases hn : reqName (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) with
      | none => simp [hi, hr, hn] at h
      | some n =>
        simp [hi, hr, hn] at h
        exact ⟨rs, n, rfl, rfl, h.symm⟩

theorem treeName_eq (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (modes : List (String × String))
    (rows : List K1Parse.Row) :
    treeName sha canon rows = K1Spec.treeName sha canon (rows.map (artRow modes)) := by
  simp [treeName, K1Spec.treeName, jv, jvList_eq, artRow, Function.comp_def]

theorem ingestFields_eq (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (declaration : List (String × JVal))
    (stored : String) (files : List (String × K1Parse.Source)) (modes : List (String × String)) (rs : List String)
    (n : String) (refusals : List JVal)
    (hsorted : (files.map (·.1)).Pairwise (· ≤ ·))
    (hrs : roots (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) = some rs)
    (hn : reqName (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) = some n) :
    jvObj (ingestFields sha canon (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) stored files modes rs
      (rowLoop sha rs files) n refusals) =
      K1Spec.ingestRecord sha canon (jvObj declaration) stored (files.map (artFile modes)) (jvList refusals) := by
  have hk : jvObj (declaration.filter (fun kv => !kv.1.startsWith "_accept_")) = K1Spec.keptDecl (jvObj declaration) :=
    jvObj_filter_key declaration (fun k => !k.startsWith "_accept_")
  have hr := roots_eq _ rs hrs
  have hq := reqName_eq _ n hn
  rw [hk] at hr hq
  have hq' : K1Spec.reqName (jvObj (declaration.filter (fun kv => !kv.1.startsWith "_accept_"))) = n := by
    rw [hk]; exact hq.symm
  simp only [ingestFields, K1Spec.ingestRecord]
  rw [← hr, ← rows_eq sha modes rs files hsorted, ← treeName_eq, ← hk]
  simp [jvObj, jv, jvList_eq, rowValue_eq, reqValue_eq sha modes files _ n hq', flagFields, K1Spec.flagVals,
    K1Ingest.flags, isDigest_eq, Function.comp_def]
  by_cases hd : K1Spec.digestOk stored = true <;> simp [hd, jv]

/-! ## parse against K1Spec's parse record -/

/-- A candidate tree as K1Spec's parsed file: its node read as K1Spec's `Val`. -/
def toSpecParsed (t : Tree) : K1Spec.Parsed := ⟨t.path, t.sha256, jv t.tree, t.data, t.synth⟩

theorem jv_emptyModule : jv emptyModule = K1Spec.emptyModuleVal := rfl

/-- `K1Spec.parsedOf` on a cons, by the cases of its guard. -/
theorem parsedOf_not_cand (F : List K1Spec.ArtFile) (suffixes : List String) (r : K1Spec.ArtRow)
    (rs : List K1Spec.ArtRow) (h : (r.inRoot && suffixes.any (fun s => r.path.endsWith s)) = false) :
    K1Spec.parsedOf F suffixes (r :: rs) = K1Spec.parsedOf F suffixes rs := by
  simp only [K1Spec.parsedOf, List.filterMap_cons, h, Bool.false_eq_true, ↓reduceIte]

theorem parsedOf_skip_cand (F : List K1Spec.ArtFile) (suffixes : List String) (r : K1Spec.ArtRow)
    (rs : List K1Spec.ArtRow) (hc : (r.inRoot && suffixes.any (fun s => r.path.endsWith s)) = true)
    (hsk : r.skipped = true) :
    K1Spec.parsedOf F suffixes (r :: rs) =
      ⟨r.path, r.sha256, K1Spec.emptyModuleVal, ByteArray.empty, true⟩ :: K1Spec.parsedOf F suffixes rs := by
  simp only [K1Spec.parsedOf, List.filterMap_cons, hc, hsk, ↓reduceIte]

theorem parsedOf_none (F : List K1Spec.ArtFile) (suffixes : List String) (r : K1Spec.ArtRow)
    (rs : List K1Spec.ArtRow) (hc : (r.inRoot && suffixes.any (fun s => r.path.endsWith s)) = true)
    (hsk : r.skipped = false) (hf : K1Spec.findArt F r.path = none) :
    K1Spec.parsedOf F suffixes (r :: rs) = K1Spec.parsedOf F suffixes rs := by
  simp only [K1Spec.parsedOf, List.filterMap_cons, hc, hsk, Bool.false_eq_true, ↓reduceIte, hf]

theorem parsedOf_take (F : List K1Spec.ArtFile) (suffixes : List String) (r : K1Spec.ArtRow)
    (rs : List K1Spec.ArtRow) (f : K1Spec.ArtFile) (t : K1Spec.Val)
    (hc : (r.inRoot && suffixes.any (fun s => r.path.endsWith s)) = true) (hsk : r.skipped = false)
    (hf : K1Spec.findArt F r.path = some f) (ht : f.tree = some t) :
    K1Spec.parsedOf F suffixes (r :: rs) = ⟨r.path, r.sha256, t, f.data, false⟩ :: K1Spec.parsedOf F suffixes rs := by
  simp only [K1Spec.parsedOf, List.filterMap_cons, hc, hsk, Bool.false_eq_true, ↓reduceIte, hf, ht, Option.map_some]

theorem parsedOf_untree (F : List K1Spec.ArtFile) (suffixes : List String) (r : K1Spec.ArtRow)
    (rs : List K1Spec.ArtRow) (f : K1Spec.ArtFile)
    (hc : (r.inRoot && suffixes.any (fun s => r.path.endsWith s)) = true) (hsk : r.skipped = false)
    (hf : K1Spec.findArt F r.path = some f) (ht : f.tree = none) :
    K1Spec.parsedOf F suffixes (r :: rs) = K1Spec.parsedOf F suffixes rs := by
  simp only [K1Spec.parsedOf, List.filterMap_cons, hc, hsk, Bool.false_eq_true, ↓reduceIte, hf, ht, Option.map_none]

/-- The candidate trees as K1Spec's parsed files (`K1Spec.parsedOf`), over the same suffixes: a `b""` candidate's
synthesized empty `Module`, and every other candidate's snapshot tree. -/
theorem parsedK_eq (modes : List (String × String)) (files : List (String × K1Parse.Source)) (suffixes : List String)
    (rows : List K1Parse.Row) :
    (parsedK files suffixes rows).map toSpecParsed =
      K1Spec.parsedOf (files.map (artFile modes)) suffixes (rows.map (artRow modes)) := by
  induction rows with
  | nil => rfl
  | cons row rest ih =>
    simp only [List.map_cons]
    rw [parsedK]
    by_cases hc : K1Parse.isCandidate suffixes row = true
    · simp only [hc, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      by_cases hsk : row.skipped = true
      · simp only [hsk, ↓reduceIte, List.map_cons, ih]
        rw [parsedOf_skip_cand (files.map (artFile modes)) suffixes (artRow modes row) (rest.map (artRow modes)) hc hsk]
        simp [toSpecParsed, jv_emptyModule, artRow]
      · have hsk' : row.skipped = false := by simpa using hsk
        simp only [hsk', Bool.false_eq_true, ↓reduceIte]
        have hfg := filesGet_art modes files row.path
        cases hg : K1Parse.filesGet files row.path with
        | none =>
          rw [hg] at hfg; simp only [Option.map_none] at hfg
          simp only [ih]
          rw [parsedOf_none (files.map (artFile modes)) suffixes (artRow modes row) (rest.map (artRow modes)) hc hsk' hfg]
        | some src =>
          rw [hg] at hfg; simp only [Option.map_some] at hfg
          cases ht : src.tree with
          | none =>
            simp only [ht, ih]
            rw [parsedOf_untree (files.map (artFile modes)) suffixes (artRow modes row) (rest.map (artRow modes))
              (artFile modes (row.path, src)) hc hsk' hfg (by simp [artFile, ht])]
          | some t =>
            simp only [ht, List.map_cons, ih]
            rw [parsedOf_take (files.map (artFile modes)) suffixes (artRow modes row) (rest.map (artRow modes))
              (artFile modes (row.path, src)) (jv t) hc hsk' hfg (by simp [artFile, ht])]
            simp [toSpecParsed, artFile, artRow]
    · simp only [Bool.not_eq_true] at hc
      simp only [hc, Bool.not_false, ↓reduceIte, ih]
      rw [parsedOf_not_cand (files.map (artFile modes)) suffixes (artRow modes row) (rest.map (artRow modes)) hc]

/-- The trees and spans loop returns exactly when every candidate's spans do (a synthesized empty `Module` needs
none). -/
theorem spansLoop_isSome (spans : JVal → ByteArray → Option JVal) (parsed : List Tree) :
    (spansLoop spans parsed).isSome = parsed.all (spansRowOk spans) := by
  induction parsed with
  | nil => rfl
  | cons t rest ih =>
    simp only [spansLoop, List.all_cons, spansRowOk]
    by_cases hsy : t.synth = true
    · simp only [hsy, ↓reduceIte, Bool.true_or, Bool.true_and]
      cases hl : spansLoop spans rest <;> simp_all
    · simp only [hsy, Bool.false_eq_true, ↓reduceIte, Bool.false_or]
      cases hsv : spans t.tree t.data with
      | none => simp
      | some sp => cases hl : spansLoop spans rest <;> simp_all

/-- The trees and spans loop's values, as K1Spec's parsed files' trees and spans, given spans agreement (a synthesized
empty `Module` has empty spans). -/
theorem spansLoop_eq (spans : JVal → ByteArray → Option JVal) (spansS : K1Spec.Val → ByteArray → K1Spec.Val)
    (hsp : ∀ t d, (spans t d).isSome → (spans t d).map jv = some (spansS (jv t) d))
    (parsed : List Tree) (ts ss : List (String × JVal)) (h : spansLoop spans parsed = some (ts, ss)) :
    jvObj ts = parsed.map (fun t => (t.path, jv t.tree)) ∧
      jvObj ss = parsed.map (fun t => (t.path, if t.synth then K1Spec.Val.arr [] else spansS (jv t.tree) t.data)) := by
  induction parsed generalizing ts ss with
  | nil => simp only [spansLoop, Option.some.injEq, Prod.mk.injEq] at h; obtain ⟨rfl, rfl⟩ := h; simp [jvObj]
  | cons t rest ih =>
    simp only [spansLoop] at h
    by_cases hsy : t.synth = true
    · simp only [hsy, ↓reduceIte] at h
      cases hl : spansLoop spans rest with
      | none => rw [hl] at h; simp at h
      | some r =>
        obtain ⟨ts', ss'⟩ := r
        rw [hl] at h
        simp only [Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl⟩ := h
        obtain ⟨e1, e2⟩ := ih ts' ss' hl
        refine ⟨?_, ?_⟩
        · simp [jvObj, e1, List.map_cons]
        · simp only [jvObj, e2, List.map_cons, hsy, ↓reduceIte, jv, jvList]
    · simp only [hsy, Bool.false_eq_true, ↓reduceIte] at h
      cases hsv : spans t.tree t.data with
      | none => rw [hsv] at h; simp at h
      | some sp =>
        rw [hsv] at h
        cases hl : spansLoop spans rest with
        | none => rw [hl] at h; simp at h
        | some r =>
          obtain ⟨ts', ss'⟩ := r
          rw [hl] at h
          simp only [Option.some.injEq, Prod.mk.injEq] at h
          obtain ⟨rfl, rfl⟩ := h
          obtain ⟨e1, e2⟩ := ih ts' ss' hl
          have hv := hsp t.tree t.data (by rw [hsv]; rfl)
          rw [hsv, Option.map_some, Option.some.injEq] at hv
          refine ⟨?_, ?_⟩
          · simp [jvObj, e1, List.map_cons]
          · simp only [jvObj, e2, List.map_cons, hsy, Bool.false_eq_true, ↓reduceIte, hv]

theorem parse_parts (files : List (String × K1Parse.Source)) (ing : K1Parse.Ingest) (pins : List JVal) (version : String)
    (rg : List K1Spec.Refusal × List K1Parse.Gap) (h : K1Parse.parse files ing pins version = some rg) :
    K1Parse.librariesOk ing.decl = true := by
  have h1 : K1Parse.inParseDomain files ing pins version = true := by rw [← K1Parse.parse_isSome_iff, h]; rfl
  unfold K1Parse.inParseDomain at h1
  cases hpl : K1Parse.pinLoop version pins with
  | none => rw [hpl] at h1; simp at h1
  | some ps => obtain ⟨pr, suf⟩ := ps; rw [hpl] at h1; simp only [Bool.and_eq_true] at h1; exact h1.2

theorem parse_isSome (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (files : List (String × K1Parse.Source))
    (fields : List (String × JVal)) (modes : List (String × String)) (rows : List K1Parse.Row)
    (decl : List (String × JVal)) (pins : List JVal) (version : String) (refusals gaps : List JVal) :
    (parse sha canon files fields modes rows decl pins version refusals gaps).isSome =
      K1Parse.inParseDomain files ⟨rows, decl⟩ pins version := by
  rw [← K1Parse.parse_isSome_iff]
  unfold parse
  cases hp : K1Parse.parse files ⟨rows, decl⟩ pins version with
  | none => simp
  | some rg =>
    have h2 := parse_parts files ⟨rows, decl⟩ pins version rg hp
    have h3 := hashed_isSome fields modes rows decl
    rw [h2] at h3
    cases hh : hashed fields modes rows decl with
    | none => rw [hh] at h3; simp at h3
    | some hv => simp

theorem parse_eq (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray) (files : List (String × K1Parse.Source))
    (fields : List (String × JVal)) (modes : List (String × String)) (rows : List K1Parse.Row)
    (decl : List (String × JVal)) (pins : List JVal) (version : String) (refusals gaps : List JVal)
    (out : List (String × JVal) × List Tree)
    (h : parse sha canon files fields modes rows decl pins version refusals gaps = some out) :
    ∃ hv, hashed fields modes rows decl = some hv ∧
      out = ([("ingest_sha256", .str (sha (canon (jv hv)))), ("parser_pins", parserPins),
        ("trees", .obj ((parsedG files pins version rows).map (fun t => (t.path, .str t.sha256)))),
        ("refusals", .arr refusals)] ++ (if gaps.isEmpty then [] else [("gaps", .arr gaps)]),
        parsedG files pins version rows) := by
  unfold parse at h
  cases hp : K1Parse.parse files ⟨rows, decl⟩ pins version with
  | none => rw [hp] at h; simp at h
  | some rg =>
    cases hh : hashed fields modes rows decl with
    | none => rw [hp, hh] at h; simp at h
    | some hv =>
      rw [hp, hh] at h
      simp only [bind, Option.bind, Option.pure_def, Option.some.injEq] at h
      exact ⟨hv, rfl, h.symm⟩

theorem parserPins_eq : jv parserPins = K1Spec.parserPinsVal := by
  simp [parserPins, K1Spec.parserPinsVal, jv, jvList, jvObj]

theorem jvList_isEmpty (a : List JVal) : (jvList a).isEmpty = a.isEmpty := by
  cases a <;> rfl

theorem parseFields_eq (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray)
    (fields : List (String × JVal)) (modes : List (String × String)) (rows : List K1Parse.Row)
    (decl : List (String × JVal)) (refusals gaps : List JVal) (hv : JVal) (parsed : List Tree)
    (hh : hashed fields modes rows decl = some hv) :
    jvObj ([("ingest_sha256", .str (sha (canon (jv hv)))), ("parser_pins", parserPins),
        ("trees", .obj (parsed.map (fun t => (t.path, .str t.sha256)))), ("refusals", .arr refusals)] ++
        (if gaps.isEmpty then [] else [("gaps", .arr gaps)])) =
      K1Spec.parseRecord sha canon (jvObj fields) (rows.map (artRow modes)) (K1Spec.locksOf (jvObj decl))
        (parsed.map toSpecParsed) (jvList refusals) (jvList gaps) := by
  have ht : (parsed.map toSpecParsed).map (fun p => (p.path, K1Spec.Val.str p.sha256)) =
      parsed.map (fun t => (t.path, K1Spec.Val.str t.sha256)) := by
    simp [List.map_map, Function.comp_def, toSpecParsed]
  rw [hashed_eq fields modes rows decl hv hh]
  unfold K1Spec.parseRecord
  rw [jvList_isEmpty, ht]
  cases gaps.isEmpty <;> simp [jv, jvObj_eq, parserPins_eq, Function.comp_def]

/-- The gated candidate trees as K1Spec's gated parsed files: behind the pin gate (any pin refused) both are empty;
otherwise the candidate loop's. -/
theorem parsedG_eq (modes : List (String × String)) (files : List (String × K1Parse.Source)) (pins : List JVal)
    (version : String) (rows : List K1Parse.Row) (pinRefs : List K1Spec.Refusal) (suffixes : List String)
    (hpl : K1Parse.pinLoop version pins = some (pinRefs, suffixes)) :
    (parsedG files pins version rows).map toSpecParsed =
      (if K1Spec.pinRefusals (pins.map (K1Parse.abstractPin version)) = [] then
        K1Spec.parsedOf (files.map (artFile modes)) suffixes (rows.map (artRow modes)) else []) := by
  have he := K1Parse.pinLoop_eq version pins pinRefs suffixes hpl
  unfold parsedG
  rw [hpl]
  by_cases hpe : pinRefs.isEmpty = true
  · have hz : K1Spec.pinRefusals (pins.map (K1Parse.abstractPin version)) = [] := by
      rw [← he]; exact List.isEmpty_iff.1 hpe
    simp only [hpe, ↓reduceIte, hz]
    rw [parsedK_eq modes files suffixes rows]
  · simp only [Bool.not_eq_true] at hpe
    have hnz : K1Spec.pinRefusals (pins.map (K1Parse.abstractPin version)) ≠ [] := by
      rw [← he]; intro hc; rw [List.isEmpty_iff.2 hc] at hpe; simp at hpe
    simp only [hpe, Bool.false_eq_true, ↓reduceIte, List.map_nil, hnz]

/-! ## The domain and the theorems -/

/-- A declaration value the kernel reads (mod.rs:130-132): an object, or a falsy value. -/
def declarationOk : JVal → Bool
  | .obj _ => true
  | v => !truthy v

/-- The declaration's entries as ingest takes them (mod.rs:130-131). -/
def declarationEntries : JVal → List (String × JVal)
  | .obj m => m
  | _ => []

/-- **The domain**: the negation of every shape on which the transcription exits 2:
- a truthy declaration value that is not an object (mod.rs:149-151);
- ingest's shapes, grammar/K1Ingest.lean's `inDomain` (its refusal path's `?`s are the output path's: `roots` :124,
  the requirements name :199);
- parse's shapes, grammar/K1Parse.lean's `inParseDomain`, over the rows ingest lists and the call-time pins (`hashed`'s
  `?` at parse.rs:326 is its `librariesOk`);
- a candidate tree whose spans do not return (mod.rs:183); a synthesized empty `Module` needs none.
mod.rs:178-182's entry and tree check never fail on the candidate trees (`parsedK` found each with its node). -/
def inDomain (sha : ByteArray → String) (spans : JVal → ByteArray → Option JVal) (declaration : JVal) (stored : String)
    (files : List (String × K1Parse.Source)) (pins : List JVal) (version : String) (repository : Option JVal) : Bool :=
  let d := declarationEntries declaration
  let decl := d.filter (fun kv => !kv.1.startsWith "_accept_")
  let rows := rowLoop sha ((roots decl).getD []) files
  declarationOk declaration && K1Ingest.inDomain d stored repository &&
    K1Parse.inParseDomain files ⟨rows, decl⟩ pins version &&
    (parsedG files pins version rows).all (spansRowOk spans)

theorem declarationObject_eq (v : JVal) :
    declarationObject v = if declarationOk v then some (declarationEntries v) else none := by
  cases v with
  | obj m => rfl
  | bool b => cases b <;> rfl
  | int n => simp [declarationObject, declarationOk, declarationEntries]
  | str t => simp [declarationObject, declarationOk, declarationEntries]
  | null => rfl
  | arr a => cases a <;> rfl

/-- **Exit 2 is exactly off the domain**: the transcription returns if and only if the input is in `inDomain`. -/
theorem run_isSome_iff (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray)
    (spans : JVal → ByteArray → Option JVal) (declaration : JVal) (stored : String)
    (files : List (String × K1Parse.Source)) (ingestRefs parseRefs gaps : List JVal) (pins : List JVal)
    (version : String) (repository : Option JVal) :
    (run sha canon spans declaration stored files ingestRefs parseRefs gaps pins version repository).isSome =
      inDomain sha spans declaration stored files pins version repository := by
  unfold run inDomain
  rw [declarationObject_eq]
  cases hd : declarationOk declaration with
  | false => simp
  | true =>
    simp only [↓reduceIte, Bool.true_and]
    have hi := ingest_isSome sha canon (declarationEntries declaration) stored files ingestRefs repository
    cases ho : ingest sha canon (declarationEntries declaration) stored files ingestRefs repository with
    | none =>
      rw [ho, Option.isSome_none] at hi
      rw [← hi]; simp
    | some out =>
      rw [ho, Option.isSome_some] at hi
      obtain ⟨rs, n, hrs, hn, rfl⟩ := ingest_eq _ _ _ _ _ _ _ out ho
      rw [← hi, hrs, Option.getD_some, Bool.true_and]
      dsimp only
      have hp := parse_isSome sha canon files
        (ingestFields sha canon ((declarationEntries declaration).filter (fun kv => !kv.1.startsWith "_accept_"))
          stored files ((K1Ingest.modesReader repository).getD []) rs (rowLoop sha rs files) n ingestRefs)
        ((K1Ingest.modesReader repository).getD []) (rowLoop sha rs files)
        ((declarationEntries declaration).filter (fun kv => !kv.1.startsWith "_accept_")) pins version parseRefs gaps
      cases hpo : parse sha canon files
          (ingestFields sha canon ((declarationEntries declaration).filter (fun kv => !kv.1.startsWith "_accept_"))
            stored files ((K1Ingest.modesReader repository).getD []) rs (rowLoop sha rs files) n ingestRefs)
          ((K1Ingest.modesReader repository).getD []) (rowLoop sha rs files)
          ((declarationEntries declaration).filter (fun kv => !kv.1.startsWith "_accept_")) pins version parseRefs gaps with
      | none =>
        rw [hpo, Option.isSome_none] at hp
        rw [← hp]; simp
      | some pout =>
        rw [hpo, Option.isSome_some] at hp
        obtain ⟨hv, hh, rfl⟩ := parse_eq _ _ _ _ _ _ _ _ _ _ _ pout hpo
        rw [← hp, Bool.true_and, ← spansLoop_isSome]
        dsimp only
        cases spansLoop spans (parsedG files pins version (rowLoop sha rs files)) <;> rfl

/-- **The transcription agrees with K1Spec on its whole domain.** For every input in `inDomain`, with the files in
BTreeMap order (by path, ascending), the transcription returns, and its artifact, read as K1Spec's value, is
`K1Spec.artifact` of the input read as K1Spec's, for the call-time pins' abstraction and the suffixes they collect.
This holds for every `sha`, `canon`, refusal objects and gap rows, given spans agreement (PREM-K1-003b): wherever the
kernel's spans return, they are K1Spec's `spansS` of the same tree and bytes. -/
theorem artifact_agree_on_domain (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray)
    (spans : JVal → ByteArray → Option JVal) (spansS : K1Spec.Val → ByteArray → K1Spec.Val) (declaration : JVal)
    (stored : String) (files : List (String × K1Parse.Source)) (ingestRefs parseRefs gaps : List JVal)
    (pins : List JVal) (version : String) (pinRefs : List K1Spec.Refusal) (suffixes : List String)
    (repository : Option JVal)
    (hpl : K1Parse.pinLoop version pins = some (pinRefs, suffixes))
    (hdom : inDomain sha spans declaration stored files pins version repository = true)
    (hsorted : (files.map (·.1)).Pairwise (· ≤ ·))
    (hsp : ∀ t d, (spans t d).isSome → (spans t d).map jv = some (spansS (jv t) d)) :
    (run sha canon spans declaration stored files ingestRefs parseRefs gaps pins version repository).map jv =
      some (K1Spec.artifact sha canon spansS (pins.map (K1Parse.abstractPin version)) suffixes
        (jv declaration) stored (files.map (artFile ((K1Ingest.modesReader repository).getD [])))
        (jvList ingestRefs) (jvList parseRefs) (jvList gaps)) := by
  have hs := run_isSome_iff sha canon spans declaration stored files ingestRefs parseRefs gaps pins version repository
  rw [hdom] at hs
  have hd : declarationOk declaration = true := by
    unfold inDomain at hdom; simp only [Bool.and_eq_true] at hdom; exact hdom.1.1.1
  have hdecl : K1Spec.declOrEmpty (jv declaration) = jvObj (declarationEntries declaration) := by
    cases declaration <;> rfl
  unfold run at hs ⊢
  rw [declarationObject_eq, hd] at hs ⊢
  simp only [↓reduceIte] at hs ⊢
  cases ho : ingest sha canon (declarationEntries declaration) stored files ingestRefs repository with
  | none => rw [ho] at hs; simp at hs
  | some out =>
    rw [ho] at hs
    obtain ⟨rs, n, hrs, hn, rfl⟩ := ingest_eq _ _ _ _ _ _ _ out ho
    dsimp only at hs ⊢
    cases hpo : parse sha canon files
        (ingestFields sha canon ((declarationEntries declaration).filter (fun kv => !kv.1.startsWith "_accept_"))
          stored files ((K1Ingest.modesReader repository).getD []) rs (rowLoop sha rs files) n ingestRefs)
        ((K1Ingest.modesReader repository).getD []) (rowLoop sha rs files)
        ((declarationEntries declaration).filter (fun kv => !kv.1.startsWith "_accept_")) pins version parseRefs gaps with
    | none => rw [hpo] at hs; simp at hs
    | some pout =>
      rw [hpo] at hs
      obtain ⟨hv, hh, rfl⟩ := parse_eq _ _ _ _ _ _ _ _ _ _ _ pout hpo
      dsimp only at hs ⊢
      cases hsl : spansLoop spans (parsedG files pins version (rowLoop sha rs files)) with
      | none => rw [hsl] at hs; simp at hs
      | some r =>
        obtain ⟨ts, ss⟩ := r
        obtain ⟨e1, e2⟩ := spansLoop_eq spans spansS hsp (parsedG files pins version (rowLoop sha rs files)) ts ss hsl
        have hk : jvObj ((declarationEntries declaration).filter (fun kv => !kv.1.startsWith "_accept_")) =
            K1Spec.keptDecl (jvObj (declarationEntries declaration)) :=
          jvObj_filter_key _ (fun k => !k.startsWith "_accept_")
        have hr := roots_eq _ rs hrs
        rw [hk] at hr
        have hI := ingestFields_eq sha canon (declarationEntries declaration) stored files
          ((K1Ingest.modesReader repository).getD []) rs n ingestRefs hsorted hrs hn
        have hP := parseFields_eq sha canon
          (ingestFields sha canon ((declarationEntries declaration).filter (fun kv => !kv.1.startsWith "_accept_"))
            stored files ((K1Ingest.modesReader repository).getD []) rs (rowLoop sha rs files) n ingestRefs)
          ((K1Ingest.modesReader repository).getD [])
          (rowLoop sha rs files) ((declarationEntries declaration).filter (fun kv => !kv.1.startsWith "_accept_"))
          parseRefs gaps hv (parsedG files pins version (rowLoop sha rs files)) hh
        have hPG := parsedG_eq ((K1Ingest.modesReader repository).getD []) files pins version (rowLoop sha rs files)
          pinRefs suffixes hpl
        unfold K1Spec.artifact
        rw [hdecl]
        dsimp only
        rw [← hr, ← rows_eq sha ((K1Ingest.modesReader repository).getD []) rs files hsorted, ← hPG, ← hk, ← hI, ← hP]
        simp only [Option.map_some, Option.some.injEq, jv, jvObj, List.map_map, Function.comp_def, toSpecParsed, e1, e2]
        rfl

/-- The theorems are not vacuous: the input with an empty declaration object, an empty stored digest, no files, and the
default-shaped pin at version "3.14" is in the domain for every `sha` and `spans`, and the transcription returns on
it. -/
theorem run_returns_on_empty (sha : ByteArray → String) (canon : K1Spec.Val → ByteArray)
    (spans : JVal → ByteArray → Option JVal) :
    inDomain sha spans (.obj []) "" [] K1Parse.examplePins "3.14" none = true ∧
      (run sha canon spans (.obj []) "" [] [] [] [] K1Parse.examplePins "3.14" none).isSome = true := by
  have hdp : K1Parse.inParseDomain [] (⟨[], []⟩ : K1Parse.Ingest) K1Parse.examplePins "3.14" = true :=
    K1Parse.parse_returns_on_empty.1
  have hg : parsedG [] K1Parse.examplePins "3.14" [] = [] := by
    simp only [parsedG]
    cases K1Parse.pinLoop "3.14" K1Parse.examplePins with
    | none => rfl
    | some p => obtain ⟨r, s⟩ := p; by_cases hr : r.isEmpty = true <;> simp [hr, parsedK]
  have hki : K1Ingest.inDomain [] "" none = true := by
    simp [K1Ingest.inDomain, K1Ingest.flags, K1Ingest.isDigest, K1Ingest.isAscii, K1Ingest.get,
      K1Ingest.asciiOpt, K1Ingest.modesOk]
  have h : inDomain sha spans (.obj []) "" [] K1Parse.examplePins "3.14" none = true := by
    simp only [inDomain, declarationEntries, List.filter_nil, rowLoop, declarationOk, hki, hdp, hg,
      List.all_nil, Bool.and_true]
  exact ⟨h, by rw [run_isSome_iff]; exact h⟩

end Assure.K1Output
