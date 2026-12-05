import grammar.K1Refusals

/-! The functional spec of the K1 ingest and parse refusals of the old core's FastAPI reader
(assure/checkers/identity/adapters/python_fastapi/pipeline.py at 343cd51a700ea3a00f4b4943435cfcebc5bb1001), written
over an abstract input: what the reader reads of the declaration, the repository's digest and the files, each as a
decided fact. The rule vocabulary and its emission order are grammar/K1Refusals.lean; this file says which refusals,
in which order, and proves the order is the table's (kernel/vocab/K1-REFUSALS.json) and that the emission does not
depend on the order the files are listed in. Every definition is structural recursion or a closed conditional:
nothing is partial, so each is total and the kernel unfolds it on any input. The ingest function itself
(pipeline.py:90-165) is `ingestRefusals`; the parse gap-versus-refusal split (pipeline.py:918-925) is `parseRefusals`
and `parseGaps` over `declaredPaths` (pipeline.py:980-991), with the module-naming rule it calls from
assure/checkers/identity/adapters/python_fastapi/extract.py at the same commit (`importRoot`, extract.py:150-162;
`moduleOf`, extract.py:164-171). -/

namespace Assure.K1Spec

open Assure.K1Refusals

/-- One repository file as ingest sees it: its path, byte count, mode string, whether the bytes decode as UTF-8, and
whether the path ends in `.py`. -/
structure File where
  path : String
  bytes : Nat
  mode : String
  utf8 : Bool
  isPy : Bool

/-- The fields of the declaration object that ingest reads, abstractly (pipeline.py:65-87). -/
structure Declaration where
  schemaOk : Bool
  stackOk : Bool
  /-- Of the seven list keys, those present and not a list, in the seven keys' order. -/
  listKeyPresentNotList : List String
  /-- Of app_roots and credentials, those absent, in that order. -/
  requiredAbsent : List String
  /-- Of the seven flags, those present with the wrong value, in FLAGS order. -/
  flagPresentWrong : List String

/-- The object {}: schema and stack absent (so neither is the wanted constant), no list key and no flag present, both
required keys absent. -/
def emptyDeclaration : Declaration where
  schemaOk := false
  stackOk := false
  listKeyPresentNotList := []
  requiredAbsent := ["app_roots", "credentials"]
  flagPresentWrong := []

/-- The declaration document's shape as ingest reads it: a falsy JSON value (null, false, 0, "", []) or an object. A
truthy non-object is not an input: `(declaration or {}).items()` raises on it (pipeline.py:95) and the kernel exits 2. -/
inductive DeclarationIn where
  | falsy
  | object (d : Declaration)

/-- `(declaration or {})`, pipeline.py:95: a falsy declaration is read as {}. -/
def readDeclaration : DeclarationIn → Declaration
  | .falsy => emptyDeclaration
  | .object d => d

/-- What ingest and parse read: the declaration, whether the stored digest is 64 lowercase hex, the files, and the two
sets `declared_paths` reads off the declaration: `names`, the qualified names it binds to source (pipeline.py:944-962
`declared_names`), and `located`, the files its locators name (pipeline.py:965-977 `declared_locator_paths`).
The domain is the kernel's accepted inputs; these shapes are outside it, and the kernel exits 2 on them (no reading):
- a duplicate key in any declaration object (kernel/src/k1/mod.rs:126-133, `json::parse_unique`);
- a truthy `requirements_file` that is not a string (kernel/src/k1/ingest.rs:194-202; pipeline.py:148 reads its str());
- a truthy `lock_locator` that is not a string (kernel/src/k1/parse.rs:50-55; pipeline.py:865 reads its str());
- a declaration that is not UTF-8 (pipeline.py:1147 decodes UTF-8 and raises);
- an integer of more than 4300 digits in either input (kernel/src/json.rs `MAX_INT_DIGITS`; json.loads raises);
- declaration nesting deeper than 256 (kernel/src/json.rs `DECLARATION_MAX_NESTING`; pipeline.py:965-977 recurses). -/
structure Input where
  decl : DeclarationIn
  storedDigestOk : Bool
  files : List File
  names : List String
  located : List String

/-- One refusal: its rule and where it points (a JSON pointer for declaration and digest rules, a path for the rest). -/
structure Refusal where
  rule : Rule
  at_ : String
  deriving DecidableEq, Repr

/-- `_bad_path`, pipeline.py:60-62: empty, a leading "/", a NUL or a backslash, or a ".." segment. -/
def badPath (p : String) : Bool :=
  p == "" || p.startsWith "/" || p.contains '\x00' || p.contains '\\' || (p.splitOn "/").contains ".."

/-- `_declaration_problems`, pipeline.py:65-87, in emission order, over the object `readDeclaration` gives: schema,
stack, then one refusal per list key, per required key and per flag, each in the order the input gives them. The type
branch (:66-69) is not reached through ingest: `(declaration or {})` (:95) decides first. -/
def declRefusals (d : Declaration) : List Refusal :=
  (if d.schemaOk then [] else [⟨.declarationSchema, "/schema"⟩]) ++
  (if d.stackOk then [] else [⟨.declarationStack, "/stack"⟩]) ++
  d.listKeyPresentNotList.map (fun k => ⟨.declarationListType, "/" ++ k⟩) ++
  d.requiredAbsent.map (fun k => ⟨.declarationRequired, "/" ++ k⟩) ++
  d.flagPresentWrong.map (fun k => ⟨.declarationFlag, "/" ++ k⟩)

/-- The stored-digest rule, pipeline.py:97-100: one refusal at "/declaration_sha256" when the digest is not 64 hex. -/
def digestRefusal (ok : Bool) : List Refusal :=
  if ok then [] else [⟨.declarationSha256, "/declaration_sha256"⟩]

/-- One file's refusal, pipeline.py:111-139: the first of path, symlink, mode, size, UTF-8 that applies, else none. A
file that is not `.py` over the bound is listed, never refused (:124-129). -/
def fileRefusal (f : File) : List Refusal :=
  if badPath f.path then [⟨.path, f.path⟩]
  else if f.mode == "120000" then [⟨.symlinkEntry, f.path⟩]
  else if !(f.mode == "100644" || f.mode == "100755") then [⟨.unsupportedMode, f.path⟩]
  else if f.isPy && decide (fileBytesBound < f.bytes) then [⟨.size, f.path⟩]
  else if f.isPy && !f.utf8 then [⟨.utf8, f.path⟩]
  else []

/-- Insert a file into a list already in path order (the same insertion sort as `Assure.Premise.insert`). -/
def insertByPath (f : File) : List File → List File
  | [] => [f]
  | g :: gs => if decide (f.path ≤ g.path) then f :: g :: gs else g :: insertByPath f gs

/-- `sorted(files)`, pipeline.py:107: the files by path. -/
def sortByPath : List File → List File
  | [] => []
  | f :: fs => insertByPath f (sortByPath fs)

/-- `ingest`, pipeline.py:90-165 (refusals only): declaration, then the stored digest, then the files in path order. -/
def ingestRefusals (i : Input) : List Refusal :=
  declRefusals (readDeclaration i.decl) ++ digestRefusal i.storedDigestOk ++ (sortByPath i.files).flatMap fileRefusal

/-- The refusal class a parse-error kind is recorded under, pipeline.py:909-915. -/
def parseErrorRule : ParseErrorKind → Rule
  | .syntaxError => .syntaxError
  | .valueError => .valueError
  | .recursionError => .recursionError

/-- The failure's sort and gap line: a SyntaxError's `lineno or 1` (pipeline.py:910, so 0 or none gives 1); the other
kinds the constant 1 (:914). -/
def gapLine : ParseErrorKind → Option Nat → Nat
  | .syntaxError, some (n + 1) => n + 1
  | _, _ => 1

/-- pipeline.py:922: a parse failure stays a refusal when no tree was built or the path is declared; else it is a gap. -/
def keepsRefusal (treesEmpty : Bool) (declared : Bool) : Bool := treesEmpty || declared

/-- The import-root walk of extract.py:158-159 over a directory given as its segments, last segment first: while the
directory is not "" and it, or its parent, holds an `__init__.py` among the candidates `cands` (the set `have`), step to the parent (the parent
of the segments `s :: rest` is `rest`, `p.rpartition("/")[0]`). Structural on the segments. -/
def rootWalk (cands : List String) : List String → List String
  | [] => []
  | s :: rest =>
    let d := "/".intercalate (s :: rest).reverse
    if d != "" && (cands.contains (d ++ "/__init__.py") || cands.contains ("/".intercalate rest.reverse ++ "/__init__.py"))
    then rootWalk cands rest else s :: rest

/-- `_import_roots`, extract.py:150-162, for one candidate path: the walk from the path's directory
(`p.rpartition("/")[0]`, :155), "" being the clone root. -/
def importRoot (cands : List String) (p : String) : String :=
  "/".intercalate (rootWalk cands (p.splitOn "/").dropLast.reverse).reverse

/-- `_module_of`, extract.py:164-171: `.py` dropped, the root and its "/" dropped when the root is not "" and the path is
under it, a final `__init__` segment dropped, the segments joined by ".". -/
def moduleOf (path root : String) : String :=
  let p := match path.dropSuffix? ".py" with
    | some q => q.toString
    | none => path
  let p := if root == "" then p else match p.dropPrefix? (root ++ "/") with
    | some q => q.toString
    | none => p
  let parts := p.splitOn "/"
  ".".intercalate (if parts.getLast? == some "__init__" then parts.dropLast else parts)

/-- `declared_paths`, pipeline.py:980-991: the candidates a locator names, or whose module (from its import root among
the candidates) is a declared name or a prefix of one at a "." (an empty module names nothing). -/
def declaredPaths (names located cands : List String) : List String :=
  cands.filter fun p =>
    located.contains p ||
      (let m := moduleOf p (importRoot cands p)
       m != "" && names.any (fun n => n == m || n.startsWith (m ++ ".")))

/-- `parse`, pipeline.py:872 (failures part, :918-925): of the failures, already sorted by (path, line) (:921), those
that keep their refusal, given the candidate paths `cands` (:897-906) and whether no tree was built. The parser-pin
rows (:882-893) and the `:898` gate are `parseRefusalsP` and `parseGapsP` below, which call this behind the gate. -/
def parseRefusals (i : Input) (cands : List String) (treesEmpty : Bool) (fails : List (String × ParseErrorKind)) :
    List Refusal :=
  (fails.filter (fun f => keepsRefusal treesEmpty ((declaredPaths i.names i.located cands).contains f.1))).map
    (fun f => ⟨parseErrorRule f.2, f.1⟩)

/-- The other failures, pipeline.py:924-925: each is a `parse.gaps` row at its path, in the same order. -/
def parseGaps (i : Input) (cands : List String) (treesEmpty : Bool) (fails : List (String × ParseErrorKind)) :
    List String :=
  (fails.filter (fun f => !keepsRefusal treesEmpty ((declaredPaths i.names i.located cands).contains f.1))).map (·.1)

/-- The emission slots of a refusal list. -/
def orders (l : List Refusal) : List Nat := l.map (·.rule.order)

/-- A pairwise relation that always holds holds on every list. -/
theorem pairwise_true {α : Type} (l : List α) : l.Pairwise (fun _ _ => True) := by
  induction l with
  | nil => exact .nil
  | cons _ _ ih => exact .cons (fun _ _ => trivial) ih

/-- The declaration refusals come out in the table's emission order (:65-87). -/
theorem declRefusals_sorted (d : Declaration) : (orders (declRefusals d)).Pairwise (· ≤ ·) := by
  unfold declRefusals
  cases d.schemaOk <;> cases d.stackOk <;>
    simp [orders, List.pairwise_append, List.pairwise_map, Rule.order, pairwise_true] <;> grind

/-- Every declaration refusal sits at slot 5 or earlier. -/
theorem declRefusals_order_le (d : Declaration) : ∀ r ∈ declRefusals d, r.rule.order ≤ 5 := by
  unfold declRefusals
  cases d.schemaOk <;> cases d.stackOk <;> simp [Rule.order] <;> grind

/-- The type rule (:68-69) is never emitted through ingest: every declaration refusal is at slot 1 or later. -/
theorem declRefusals_no_type (d : Declaration) : ∀ r ∈ declRefusals d, r.rule ≠ .declarationType := by
  unfold declRefusals
  cases d.schemaOk <;> cases d.stackOk <;> simp <;> grind

/-- A falsy declaration reads as {} and gives the schema, stack and two required refusals (a closed instance, stated
for the reader; not acceptance). -/
theorem falsy_declRefusals : declRefusals (readDeclaration .falsy) =
    [⟨.declarationSchema, "/schema"⟩, ⟨.declarationStack, "/stack"⟩, ⟨.declarationRequired, "/app_roots"⟩,
     ⟨.declarationRequired, "/credentials"⟩] := rfl

/-- The digest refusal is at most one, at slot 6. -/
theorem digestRefusal_order (ok : Bool) : ∀ r ∈ digestRefusal ok, r.rule.order = 6 := by
  cases ok <;> simp [digestRefusal, Rule.order]

/-- A file refusal is at most one (:111-139: each branch ends the loop body with `continue`). -/
theorem fileRefusal_length_le_one (f : File) : (fileRefusal f).length ≤ 1 := by
  unfold fileRefusal
  repeat' split
  all_goals simp

/-- A file refusal is one of the five file rules. -/
theorem fileRefusal_stage (f : File) : ∀ r ∈ fileRefusal f,
    r.rule = .path ∨ r.rule = .symlinkEntry ∨ r.rule = .unsupportedMode ∨ r.rule = .size ∨ r.rule = .utf8 := by
  unfold fileRefusal
  repeat' split
  all_goals simp_all

/-- Every file refusal sits in slots 7 to 11. -/
theorem fileRefusal_order (f : File) : ∀ r ∈ fileRefusal f, 7 ≤ r.rule.order ∧ r.rule.order ≤ 11 := by
  intro r hr
  rcases fileRefusal_stage f r hr with h | h | h | h | h <;> simp [h, Rule.order]

/-- A declaration refusal comes strictly before any file refusal. -/
theorem decl_before_file (d : Declaration) (f : File) :
    ∀ r ∈ declRefusals d, ∀ s ∈ fileRefusal f, r.rule.order < s.rule.order := by
  intro r hr s hs
  have := declRefusals_order_le d r hr; have := fileRefusal_order f s hs; omega

/-- The digest refusal comes strictly before any file refusal. -/
theorem digest_before_file (ok : Bool) (f : File) :
    ∀ r ∈ digestRefusal ok, ∀ s ∈ fileRefusal f, r.rule.order < s.rule.order := by
  intro r hr s hs
  have := digestRefusal_order ok r hr; have := fileRefusal_order f s hs; omega

/-- The definitional shape of the ingest emission: declaration, digest, then the files in path order. -/
theorem ingestRefusals_shape (i : Input) : ingestRefusals i =
    declRefusals (readDeclaration i.decl) ++ digestRefusal i.storedDigestOk ++ (sortByPath i.files).flatMap fileRefusal := rfl

/-- Refusal order is the table's emission order: the declaration and digest part is monotone in slot, and each of its
refusals comes strictly before every file refusal. (The file part alone is not monotone across files: one file may
emit utf8 and the next path; within a file there is at most one refusal.) -/
theorem ingestRefusals_sorted (i : Input) :
    (orders (declRefusals (readDeclaration i.decl) ++ digestRefusal i.storedDigestOk)).Pairwise (· ≤ ·) ∧
    ∀ r ∈ declRefusals (readDeclaration i.decl) ++ digestRefusal i.storedDigestOk,
      ∀ s ∈ (sortByPath i.files).flatMap fileRefusal, r.rule.order < s.rule.order := by
  constructor
  · simp only [orders, List.map_append, List.pairwise_append]
    refine ⟨declRefusals_sorted (readDeclaration i.decl), ?_, ?_⟩
    · cases i.storedDigestOk <;> simp [digestRefusal]
    · intro a ha b hb
      obtain ⟨r, hr, rfl⟩ := List.mem_map.1 ha
      obtain ⟨s, hs, rfl⟩ := List.mem_map.1 hb
      have := declRefusals_order_le (readDeclaration i.decl) r hr; have := digestRefusal_order i.storedDigestOk s hs; omega
  · intro r hr s hs
    obtain ⟨f, _, hf⟩ := List.mem_flatMap.1 hs
    rcases List.mem_append.1 hr with h | h
    · exact decl_before_file (readDeclaration i.decl) f r h s hf
    · exact digest_before_file i.storedDigestOk f r h s hf

/-- Every ingest refusal sits at slot 11 or earlier, so before every parse row. -/
theorem ingestRefusals_order_le (i : Input) : ∀ r ∈ ingestRefusals i, r.rule.order ≤ 11 := by
  intro r hr
  rcases List.mem_append.1 hr with h | h
  · rcases List.mem_append.1 h with h | h
    · have := declRefusals_order_le (readDeclaration i.decl) r h; omega
    · have := digestRefusal_order i.storedDigestOk r h; omega
  · obtain ⟨f, _, hf⟩ := List.mem_flatMap.1 h
    exact (fileRefusal_order f r hf).2

/-- The parse rows are slots 13 to 15. -/
theorem parseRefusals_order (i : Input) (c : List String) (t : Bool) (fs : List (String × ParseErrorKind)) :
    ∀ r ∈ parseRefusals i c t fs, 13 ≤ r.rule.order := by
  intro r hr
  obtain ⟨f, _, rfl⟩ := List.mem_map.1 hr
  cases f.2 <;> simp [parseErrorRule, Rule.order]

/-- Parse rows come after every ingest row. -/
theorem ingest_before_parse (i : Input) (c : List String) (t : Bool) (fs : List (String × ParseErrorKind)) :
    ∀ r ∈ ingestRefusals i, ∀ s ∈ parseRefusals i c t fs, r.rule.order < s.rule.order := by
  intro r hr s hs
  have := ingestRefusals_order_le i r hr; have := parseRefusals_order i c t fs s hs; omega

/-- A declared path is a candidate. -/
theorem declaredPaths_sub (n l c : List String) : ∀ p ∈ declaredPaths n l c, p ∈ c := by
  intro p hp
  exact (List.mem_filter.1 hp).1

/-- Every failure is exactly one of a refusal or a gap (pipeline.py:922-925). -/
theorem parse_split (i : Input) (c : List String) (t : Bool) (fs : List (String × ParseErrorKind)) :
    (parseRefusals i c t fs).length + (parseGaps i c t fs).length = fs.length := by
  unfold parseRefusals parseGaps
  induction fs with
  | nil => rfl
  | cons f fs ih =>
    simp only [List.filter_cons]
    split <;> simp_all <;> omega

/-- With no tree built every failure keeps its refusal: no gap. -/
theorem parseGaps_treesEmpty (i : Input) (c : List String) (fs : List (String × ParseErrorKind)) :
    parseGaps i c true fs = [] := by
  simp [parseGaps, keepsRefusal]

/-- The gap line is at least 1. -/
theorem gapLine_pos (k : ParseErrorKind) (l : Option Nat) : 1 ≤ gapLine k l := by
  cases k <;> cases l <;> simp [gapLine] <;> split <;> omega

/-- `insertByPath` only reorders. -/
theorem insertByPath_perm (f : File) (l : List File) : (insertByPath f l).Perm (f :: l) := by
  induction l with
  | nil => exact .refl _
  | cons g gs ih =>
    unfold insertByPath
    split
    · exact .refl _
    · exact ((List.Perm.cons g ih).trans (List.Perm.swap f g gs))

/-- `sortByPath` only reorders. -/
theorem sortByPath_perm (l : List File) : (sortByPath l).Perm l := by
  induction l with
  | nil => exact .refl _
  | cons f fs ih => exact (insertByPath_perm f _).trans (List.Perm.cons f ih)

/-- Inserting into a list in path order keeps it in path order. -/
theorem insertByPath_sorted (f : File) (l : List File) (h : l.Pairwise (fun a b => a.path ≤ b.path)) :
    (insertByPath f l).Pairwise (fun a b => a.path ≤ b.path) := by
  induction l with
  | nil => simp [insertByPath]
  | cons g gs ih =>
    rw [List.pairwise_cons] at h
    unfold insertByPath
    split
    · rename_i hle
      have hle := of_decide_eq_true hle
      refine List.pairwise_cons.2 ⟨?_, List.pairwise_cons.2 h⟩
      intro b hb
      rcases List.mem_cons.1 hb with rfl | hb
      · exact hle
      · exact String.le_trans hle (h.1 b hb)
    · rename_i hnle
      have hle : g.path ≤ f.path :=
        (String.le_total f.path g.path).resolve_left (fun x => hnle (decide_eq_true x))
      refine List.pairwise_cons.2 ⟨?_, ih h.2⟩
      intro b hb
      rcases List.mem_cons.1 ((insertByPath_perm f gs).mem_iff.1 hb) with rfl | hb
      · exact hle
      · exact h.1 b hb

/-- `sortByPath` yields path order. -/
theorem sortByPath_sorted (l : List File) : (sortByPath l).Pairwise (fun a b => a.path ≤ b.path) := by
  induction l with
  | nil => exact .nil
  | cons f fs ih => exact insertByPath_sorted f _ ih

/-- In a list whose paths are distinct, equal paths mean equal files. -/
theorem eq_of_path_eq {l : List File} (h : (l.map (·.path)).Nodup) {a b : File} (ha : a ∈ l) (hb : b ∈ l)
    (e : a.path = b.path) : a = b := by
  induction l with
  | nil => simp at ha
  | cons x xs ih =>
    rw [List.map_cons, List.nodup_cons] at h
    rcases List.mem_cons.1 ha with h1 | h1 <;> rcases List.mem_cons.1 hb with h2 | h2
    · rw [h1, h2]
    · exact absurd (by rw [h1] at e; exact e ▸ List.mem_map_of_mem (f := (·.path)) h2) h.1
    · exact absurd (by rw [h2] at e; exact e ▸ List.mem_map_of_mem (f := (·.path)) h1) h.1
    · exact ih h.2 h1 h2

/-- Two listings of the same files, with distinct paths, sort to the same list. -/
theorem sortByPath_perm_eq {l₁ l₂ : List File} (hp : l₁.Perm l₂) (hn : (l₁.map (·.path)).Nodup) :
    sortByPath l₁ = sortByPath l₂ := by
  refine List.Perm.eq_of_pairwise (le := fun a b => a.path ≤ b.path) ?_ (sortByPath_sorted l₁)
    (sortByPath_sorted l₂) (((sortByPath_perm l₁).trans hp).trans (sortByPath_perm l₂).symm)
  intro a b ha hb hab hba
  have ha' := (sortByPath_perm l₁).mem_iff.1 ha
  have hb' := hp.symm.mem_iff.1 ((sortByPath_perm l₂).mem_iff.1 hb)
  exact eq_of_path_eq hn ha' hb' (String.le_antisymm hab hba)

/-- Determinism: the same declaration and digest and the same files in any listing order (paths distinct) give the same
refusals in the same order. -/
theorem ingestRefusals_perm (i j : Input) (hd : i.decl = j.decl) (hs : i.storedDigestOk = j.storedDigestOk)
    (hf : i.files.Perm j.files) (hn : (i.files.map (·.path)).Nodup) : ingestRefusals i = ingestRefusals j := by
  unfold ingestRefusals
  rw [hd, hs, sortByPath_perm_eq hf hn]

/-! ## The parser-pin gate (pipeline.py:878-898, the call-time pins)

The parser pins the old core reads at call time (pipeline.py:168-171, :882-893): a row-12 `parser_pin` refusal per
pin that is missing, not an object, or whose `want` keys do not match, and the `:898` gate that drops the whole
candidate loop (so every parse failure and gap) when any pin refusal fired. K1Parse's `pinLoop` transcribes the Rust
`pins.rs`; this is the spec it meets, over an abstract pin whose shape is a decided fact. -/

/-- One parser pin as `pin_refusals` reads its shape (pipeline.py:886-893): not an object, or an object whose four
`want` keys (grammar, package, version, grammar_sha256) do (`fieldsOk`) or do not match the wanted pin. -/
inductive PinIn where
  | notObject
  | object (fieldsOk : Bool)
  deriving DecidableEq, Repr

/-- The row-12 refusals indexed from `i` (pipeline.py:886-893): each pin that is not an object, or an object whose
fields do not match, is refused at "/parser_pins/{i}". -/
def pinRefusalsFrom (i : Nat) : List PinIn → List Refusal
  | [] => []
  | p :: ps =>
    (match p with
     | .object true => []
     | _ => [⟨.parserPin, "/parser_pins/" ++ toString i⟩]) ++ pinRefusalsFrom (i + 1) ps

/-- `pin_refusals`, pipeline.py:882-893: an empty pin list gives the one "no pin" refusal at "/parser_pins"
(:882-884); otherwise each pin that is not an object (:886-888) or an object whose fields differ from `want`
(:890-893) is refused at "/parser_pins/{i}". -/
def pinRefusals (ps : List PinIn) : List Refusal :=
  if ps.isEmpty then [⟨.parserPin, "/parser_pins"⟩] else pinRefusalsFrom 0 ps

/-- `parse` with the pins before the candidate loop (pipeline.py:878-898): the pin refusals, and, only behind the
`:898` gate (no pin refused), the parse failures that keep their refusal. -/
def parseRefusalsP (ps : List PinIn) (i : Input) (cands : List String) (treesEmpty : Bool)
    (fails : List (String × ParseErrorKind)) : List Refusal :=
  pinRefusals ps ++ (if pinRefusals ps = [] then parseRefusals i cands treesEmpty fails else [])

/-- The `parse.gaps` rows behind the `:898` gate: none when any pin refused. -/
def parseGapsP (ps : List PinIn) (i : Input) (cands : List String) (treesEmpty : Bool)
    (fails : List (String × ParseErrorKind)) : List String :=
  if pinRefusals ps = [] then parseGaps i cands treesEmpty fails else []

/-- Every pin refusal sits at slot 12 (the `parser_pin` row). -/
theorem pinRefusalsFrom_order (i : Nat) (ps : List PinIn) : ∀ r ∈ pinRefusalsFrom i ps, r.rule.order = 12 := by
  induction ps generalizing i with
  | nil => simp [pinRefusalsFrom]
  | cons p ps ih =>
    intro r hr
    simp only [pinRefusalsFrom, List.mem_append] at hr
    rcases hr with h | h
    · cases p with
      | notObject => simp only [List.mem_singleton] at h; simp [h, Rule.order]
      | object b => cases b with
        | true => simp at h
        | false => simp only [List.mem_singleton] at h; simp [h, Rule.order]
    · exact ih (i + 1) r h

/-- Every parser-pin refusal is slot 12 (`pinRefusals_order`). -/
theorem pinRefusals_order (ps : List PinIn) : ∀ r ∈ pinRefusals ps, r.rule.order = 12 := by
  intro r hr
  unfold pinRefusals at hr
  split at hr
  · simp only [List.mem_singleton] at hr; simp [hr, Rule.order]
  · exact pinRefusalsFrom_order 0 ps r hr

/-- Parse rows (pin refusals at slot 12, parse-error refusals at 13-15) come after every ingest row (slots ≤ 11). -/
theorem ingest_before_parseP (ps : List PinIn) (i : Input) (c : List String) (t : Bool)
    (fs : List (String × ParseErrorKind)) :
    ∀ r ∈ ingestRefusals i, ∀ s ∈ parseRefusalsP ps i c t fs, r.rule.order < s.rule.order := by
  intro r hr s hs
  have hle := ingestRefusals_order_le i r hr
  unfold parseRefusalsP at hs
  rcases List.mem_append.1 hs with h | h
  · have := pinRefusals_order ps s h; omega
  · split at h
    · have := parseRefusals_order i c t fs s h; omega
    · simp at h

/-- The `:898` gate: with any pin refused there is no gap. -/
theorem pin_gate (ps : List PinIn) (i : Input) (c : List String) (t : Bool)
    (fs : List (String × ParseErrorKind)) (h : pinRefusals ps ≠ []) : parseGapsP ps i c t fs = [] := by
  simp [parseGapsP, h]

/-- The refusals and gaps together account for every failure (when the gate is open), and reduce to the pin refusals
alone when it is closed. -/
theorem parse_splitP (ps : List PinIn) (i : Input) (c : List String) (t : Bool)
    (fs : List (String × ParseErrorKind)) :
    (parseRefusalsP ps i c t fs).length + (parseGapsP ps i c t fs).length
      = (pinRefusals ps).length + (if pinRefusals ps = [] then fs.length else 0) := by
  unfold parseRefusalsP parseGapsP
  by_cases h : pinRefusals ps = []
  · simp only [h, ↓reduceIte, List.length_append]
    have := parse_split i c t fs; omega
  · simp [h]

/-! ## The artifact (PREM-K1-003a)

The K1 artifact for one input, `{"ingest": I, "parse": P, "trees": T, "spans": S}`. I is the old core's ingest record
(pipeline.py:152-166) and P its parse record (pipeline.py:929-937), from
assure/checkers/identity/adapters/python_fastapi/pipeline.py at 343cd51a700ea3a00f4b4943435cfcebc5bb1001
(P-K1-OLDCORE-REF). The four-key shape and its order, and T (each parsed path's tree as the snapshot holds it) and S
(each parsed path's spans) keyed by the parsed paths in parse's order, are the kernel's output contract, which
oracle/projections/k1.py states (:8-10, :34-36, :171-180; P-K1-YARDSTICK). The old side's capture step that assembles
them (host k1_capture.py) is pinned by no premise.

The input is K1's (oracle/projections/k1.py:81-88 fixture_triple): every file listed with mode 100644, so neither mode
rule (pipeline.py:115-122) applies; a repository with no commit and no tree; the parser pins the adapter's own, so no
pin refusal (pipeline.py:882-893) fires. What the records hold that this section does not state is a parameter, and
every statement about the section quantifies it: `sha` (`sha256_bytes`, pipeline.py:42-43), `canon` (`canonical()`,
pipeline.py:37-39), each record's refusal objects and the gap rows (their texts and lines are PREM-K1-003c's), and a
parsed file's spans (PREM-K1-003b's). A file's bytes decode as UTF-8 exactly when `ByteArray.validateUTF8` holds, as
`File.utf8` already reads them. Every definition is structural recursion or a closed conditional. -/

/-- A value of the records: None, a bool, an int (the decimal digits json.dumps writes), a str, a list, and a dict
with its entries in insertion order. -/
inductive Val where
  | null
  | bool (b : Bool)
  | int (digits : String)
  | str (s : String)
  | arr (a : List Val)
  | obj (m : List (String × Val))

/-- `d.get(key)`: the entry with the key (the first; a declaration object the kernel reads has distinct keys). -/
def valGet : List (String × Val) → String → Option Val
  | [], _ => none
  | (k, v) :: rest, key => if k == key then some v else valGet rest key

/-- One input file: its path, its bytes, the snapshot's tree for it when ast.parse built one (none otherwise), and the
mode `modes()` looks up for its path (ingest.rs:220; the regular `100644` when the repository does not list it). -/
structure ArtFile where
  path : String
  data : ByteArray
  tree : Option Val
  mode : String

/-- Insert a file into a list already in path order. -/
def insertArt (f : ArtFile) : List ArtFile → List ArtFile
  | [] => [f]
  | g :: gs => if decide (f.path ≤ g.path) then f :: g :: gs else g :: insertArt f gs

/-- `sorted(files)`, pipeline.py:107: the files by path. -/
def sortArt : List ArtFile → List ArtFile
  | [] => []
  | f :: fs => insertArt f (sortArt fs)

/-- The file with the path, `files[path]` (pipeline.py:108, :149-150). -/
def findArt (files : List ArtFile) (p : String) : Option ArtFile := files.find? (·.path == p)

/-- `str(r).strip("/")`, pipeline.py:101: the leading and trailing "/" dropped. -/
def stripSlash (s : String) : String :=
  String.ofList ((s.toList.dropWhile (· == '/')).reverse.dropWhile (· == '/')).reverse

/-- The str items of `decl.get("app_roots") or []`, pipeline.py:101: a list's str elements, a dict's keys, a str's
characters; nothing for a falsy value or none. A truthy int or bool cannot be iterated (the old core raises): not an
input. -/
def rootItems : Option Val → List String
  | some (.arr a) => a.filterMap (fun | .str s => some s | _ => none)
  | some (.obj m) => m.map (·.1)
  | some (.str s) => s.toList.map String.singleton
  | _ => []

/-- `roots`, pipeline.py:101. -/
def rootsOf (d : List (String × Val)) : List String := (rootItems (valGet d "app_roots")).map stripSlash

/-- `any(path == r or path.startswith(r + "/") for r in roots)`, pipeline.py:128, :144. -/
def inRootOf (roots : List String) (path : String) : Bool := roots.any (fun r => path == r || path.startsWith (r ++ "/"))

/-- A source_files row, pipeline.py:127-129, :143-144. Its `mode` is the one `modes()` looks up for its path. -/
structure ArtRow where
  path : String
  bytes : Nat
  sha256 : String
  mode : String
  inRoot : Bool
  skipped : Bool

/-- A row as the record holds it: path, bytes, sha256, mode, in_root, and "skipped": "size" for a file listed by
digest only (pipeline.py:127-129, :143-144). The mode is the input's (ingest.rs:49, `Row.value`), the regular
`100644` only when the repository does not list the path. -/
def rowVal (r : ArtRow) : Val :=
  .obj ([("path", .str r.path), ("bytes", .int (toString r.bytes)), ("sha256", .str r.sha256), ("mode", .str r.mode),
    ("in_root", .bool r.inRoot)] ++ (if r.skipped then [("skipped", .str "size")] else []))

/-- The file loop's listing for one file, pipeline.py:107-144: no row for a refused file (a bad path, :111-114; a
`.py` file over the bound, :130-134, or not UTF-8, :135-139); a skipped row for a file that is not `.py` over the
bound (:124-129); else its row (:140-144). -/
def rowOf (sha : ByteArray → String) (roots : List String) (f : ArtFile) : Option ArtRow :=
  let isPy := f.path.endsWith ".py"
  let n := f.data.size
  if badPath f.path then none
  else if decide (fileBytesBound < n) && !isPy then some ⟨f.path, n, sha f.data, f.mode, inRootOf roots f.path, true⟩
  else if decide (fileBytesBound < n) then none
  else if isPy && !ByteArray.validateUTF8 f.data then none
  else some ⟨f.path, n, sha f.data, f.mode, inRootOf roots f.path, false⟩

/-- source_files, pipeline.py:107-144. -/
def rowsOf (sha : ByteArray → String) (roots : List String) (files : List ArtFile) : List ArtRow :=
  (sortArt files).filterMap (rowOf sha roots)

/-- `str(decl.get("requirements_file") or "requirements.md")`, pipeline.py:148: a truthy str, else the default (a
truthy value that is not a str is not an input). -/
def reqName (d : List (String × Val)) : String :=
  match valGet d "requirements_file" with
  | some (.str s) => if s.isEmpty then "requirements.md" else s
  | _ => "requirements.md"

/-- requirements_sha256, pipeline.py:148-150: the digest of the named file's bytes when it is an input file, else
None. -/
def reqVal (sha : ByteArray → String) (d : List (String × Val)) (files : List ArtFile) : Val :=
  match findArt files (reqName d) with
  | some f => .str (sha f.data)
  | none => .null

/-- DIGEST_RE.fullmatch, pipeline.py:46: 64 lowercase hex. -/
def digestOk (s : String) : Bool :=
  s.length == 64 && s.toList.all (fun (c : Char) => c.isDigit || (decide ('a' ≤ c) && decide (c ≤ 'f')))

/-- The tree name, pipeline.py:151: with no tree in the repository, the first 40 characters of the sha of the
canonical list of the rows' paths. -/
def treeName (sha : ByteArray → String) (canon : Val → ByteArray) (rows : List ArtRow) : String :=
  String.ofList ((sha (canon (.arr (rows.map (fun r => .str r.path))))).toList.take 40)

/-- FLAGS, pipeline.py:21-22, in its order. -/
def flagVals : List (String × Val) :=
  [("execution_authorized", .bool false), ("hardware_authorized", .bool false),
   ("industrial_release_authorized", .bool false), ("release_allowed", .bool false),
   ("physical_validation", .bool false), ("simulation", .bool true), ("self_approved", .bool false)]

/-- `(declaration or {})`, pipeline.py:95: a dict's entries, a falsy declaration's none (a truthy value that is not a
dict is not an input: `.items()` raises on it). -/
def declOrEmpty : Val → List (String × Val)
  | .obj m => m
  | _ => []

/-- The declaration ingest keeps, pipeline.py:95: the keys beginning `_accept_` dropped. -/
def keptDecl (decl : List (String × Val)) : List (String × Val) := decl.filter (fun kv => !kv.1.startsWith "_accept_")

/-- ingest's record, pipeline.py:152-166, in its key order, over the declaration object, the stored digest and the
files, with its refusal objects given. -/
def ingestRecord (sha : ByteArray → String) (canon : Val → ByteArray) (decl : List (String × Val)) (stored : String)
    (files : List ArtFile) (refusals : List Val) : List (String × Val) :=
  let d := keptDecl decl
  let roots := rootsOf d
  let rows := rowsOf sha roots files
  let tree := treeName sha canon rows
  [("schema", .str "assure.codeauth.ingest/v1"),
   ("run_id", .str ("fastapi-" ++ String.ofList (tree.toList.take 12))),
   ("stack", .str "python/fastapi"),
   ("repository", .obj [("commit", .str tree), ("tree", .str tree)]),
   ("roots", .arr (roots.map Val.str)),
   ("source_files", .arr (rows.map rowVal)),
   ("declaration_sha256", if digestOk stored then .str stored else .null),
   ("declaration", .obj d),
   ("requirements_sha256", reqVal sha d files),
   ("refusals", .arr refusals),
   ("charged", .bool false)] ++ flagVals

/-- `str(l.get("lock_locator")).rpartition(":")[0]`, pipeline.py:865: the characters before the last ":", none when
there is no ":". -/
def lockPrefix (s : String) : String := String.ofList ((s.toList.reverse.dropWhile (· != ':')).drop 1).reverse

/-- The lock of one `libraries` item, pipeline.py:865-866: a dict with a truthy lock_locator (a str; a truthy value
that is not a str is not an input). -/
def lockOf : Val → Option String
  | .obj m => match valGet m "lock_locator" with
    | some (.str s) => if s.isEmpty then none else some (lockPrefix s)
    | _ => none
  | _ => none

/-- `locks`, pipeline.py:865-866, over `decl.get("libraries") or []`: a list's dict elements (a dict's keys and a str's
characters are never dicts; a truthy int or bool is not an input). -/
def locksOf (d : List (String × Val)) : List String :=
  match valGet d "libraries" with
  | some (.arr a) => a.filterMap lockOf
  | _ => []

/-- `_hashed`, pipeline.py:861-869: the ingest record without run_id and repository, its source_files the rows in a
declared root, named by a lock, or a `.py` file (`attachment_sources`, :174-177). -/
def hashedOf (record : List (String × Val)) (rows : List ArtRow) (locks : List String) : List (String × Val) :=
  let kept := rows.filter (fun r => r.inRoot || locks.contains r.path || r.path.endsWith ".py")
  (record.filter (fun kv => kv.1 != "repository" && kv.1 != "run_id")).map
    (fun kv => (kv.1, if kv.1 == "source_files" then .arr (kept.map rowVal) else kv.2))

/-- PARSER_PINS (assure/checkers/identity/adapters/python_fastapi/__init__.py:26-34) as parse writes them
(pipeline.py:931: `dict(p, suffixes=list(...))` keeps the pin's key order). -/
def parserPinsVal : Val :=
  .arr [.obj [("suffixes", .arr [.str ".py"]), ("grammar", .str "none"), ("package", .str "none"),
    ("version", .str "3.14"),
    ("grammar_sha256", .str "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")]]

/-- The empty `Module` node a candidate read as `b""` parses to (pipeline.py:905, `SOURCE_CACHE.get(..., b"")`, then
`ast.parse("")`; kernel/src/k1/parse.rs:26-32 `empty_module`). -/
def emptyModuleVal : Val :=
  .obj [("_type", .str "Module"), ("body", .arr []), ("type_ignores", .arr [])]

/-- One parsed file: its row's path and sha256, its tree, its bytes, and whether the tree is the synthesized empty
`Module` of a `b""` candidate (a candidate row listed by digest only, whose cached bytes are empty). -/
structure Parsed where
  path : String
  sha256 : String
  tree : Val
  data : ByteArray
  synth : Bool

/-- The parsed files, pipeline.py:897-917, in source_files order: the rows in a declared root whose path ends in a
pin suffix (the call-time suffixes, no longer the constant `.py`). A `b""` candidate (a skipped row, listed by digest
only) reads empty bytes and parses to the empty `Module` (:905); any other candidate takes the snapshot's tree. -/
def parsedOf (files : List ArtFile) (suffixes : List String) (rows : List ArtRow) : List Parsed :=
  rows.filterMap fun r =>
    if r.inRoot && suffixes.any (fun s => r.path.endsWith s) then
      if r.skipped then some ⟨r.path, r.sha256, emptyModuleVal, ByteArray.empty, true⟩
      else match findArt files r.path with
        | some f => f.tree.map (fun t => ⟨r.path, r.sha256, t, f.data, false⟩)
        | none => none
    else none

/-- parse's record, pipeline.py:929-937, in its key order: the sha of the canonical `_hashed` ingest record, the pins,
`trees` ({path: the file's sha256}), the refusal objects, and `gaps` only when there is one. -/
def parseRecord (sha : ByteArray → String) (canon : Val → ByteArray) (record : List (String × Val)) (rows : List ArtRow)
    (locks : List String) (parsed : List Parsed) (refusals gaps : List Val) : List (String × Val) :=
  [("ingest_sha256", .str (sha (canon (.obj (hashedOf record rows locks))))),
   ("parser_pins", parserPinsVal),
   ("trees", .obj (parsed.map (fun p => (p.path, .str p.sha256)))),
   ("refusals", .arr refusals)] ++ (if gaps.isEmpty then [] else [("gaps", .arr gaps)])

/-- **The artifact**: `{"ingest": I, "parse": P, "trees": T, "spans": S}` (oracle/projections/k1.py:8-10, :34-36),
T and S keyed by the parsed paths in parse's order, for every `sha`, `canon`, refusal objects, gap rows and `spans`.
`ps` are the call-time pins and `suffixes` the suffixes they collect: behind the pin gate (any pin refused,
pipeline.py:898) no candidate is parsed, so T, S and parse's `trees` are empty; a `b""` candidate's empty `Module`
has empty spans. -/
def artifact (sha : ByteArray → String) (canon : Val → ByteArray) (spans : Val → ByteArray → Val)
    (ps : List PinIn) (suffixes : List String)
    (declaration : Val) (stored : String) (files : List ArtFile) (ingestRefs parseRefs gaps : List Val) : Val :=
  let d := keptDecl (declOrEmpty declaration)
  let rows := rowsOf sha (rootsOf d) files
  let record := ingestRecord sha canon (declOrEmpty declaration) stored files ingestRefs
  let parsed := if pinRefusals ps = [] then parsedOf files suffixes rows else []
  .obj [("ingest", .obj record),
    ("parse", .obj (parseRecord sha canon record rows (locksOf d) parsed parseRefs gaps)),
    ("trees", .obj (parsed.map (fun p => (p.path, p.tree)))),
    ("spans", .obj (parsed.map (fun p => (p.path, if p.synth then .arr [] else spans p.tree p.data))))]

/-! ## The spans (PREM-K1-003b)

A parsed file's spans: one row `{kind, name, line, end_line, sha256}` per target, in the targets' sorted order. The
targets and the row shape are the kernel's output contract as oracle/projections/k1.py states them (span_targets
:124-135, the row :34-36; P-K1-YARDSTICK): every module-level statement that is not a def or class (kind "stmt", named
by its node type), and every def and class at any depth (kind "def" or "class", named by `name`), sorted by (line,
end_line, kind, name). A span's hash is the old core's (assure/checkers/identity/readset.py:148-152 at 343cd51a,
P-K1-OLDCORE-REF): the sha256 of the UTF-8 bytes of "".join of `text.splitlines(keepends=True)[first-1:last]`, the text
the file's bytes decoded (`_text`, :104-109; on valid UTF-8 the decode is `String.fromUTF8?`). The tree is the
snapshot's node form (tools/py_ast_snapshot.py, P-PY-AST-SNAPSHOT): an object with a `_type` key is a node, and a
node's children are the nodes among its fields and the nodes in its fields' lists. SHA-256 (`sha`) is a parameter. -/

/-- A span target: its kind, name, first and last line. -/
structure Target where
  kind : String
  name : String
  line : Int
  endLine : Int
  deriving DecidableEq

/-- `v.get(key)` of a node. -/
def nodeGet : Val → String → Option Val
  | .obj m, key => valGet m key
  | _, _ => none

/-- A node of the snapshot's node form: an object with a `_type` key. -/
def isNode (v : Val) : Bool := (nodeGet v "_type").isSome

/-- The node's type name (its `_type`), "" for a value that is not a node. -/
def typeName (v : Val) : String :=
  match nodeGet v "_type" with
  | some (.str s) => s
  | _ => ""

/-- A def's or a class's `name`. -/
def nameOf (v : Val) : String :=
  match nodeGet v "name" with
  | some (.str s) => s
  | _ => ""

/-- An integer field (`lineno`, `end_lineno`). -/
def intOf (v : Val) (key : String) : Int :=
  match nodeGet v key with
  | some (.int d) => d.toInt?.getD 0
  | _ => 0

/-- `isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef))`. -/
def isDefType (t : String) : Bool := t == "FunctionDef" || t == "AsyncFunctionDef"

/-- A module-level statement's target (k1.py:127-129): kind "stmt", named by its type. -/
def stmtTarget (v : Val) : Option Target :=
  let t := typeName v
  if isDefType t || t == "ClassDef" then none else some ⟨"stmt", t, intOf v "lineno", intOf v "end_lineno"⟩

/-- A node's own target in the walk (k1.py:130-134): a def or a class. -/
def defTarget (v : Val) : Option Target :=
  let t := typeName v
  if isDefType t then some ⟨"def", nameOf v, intOf v "lineno", intOf v "end_lineno"⟩
  else if t == "ClassDef" then some ⟨"class", nameOf v, intOf v "lineno", intOf v "end_lineno"⟩
  else none

mutual
/-- The defs and classes of a node and everything under it (`ast.walk`, k1.py:130; the walk's order does not show,
since the targets are sorted by the whole target). -/
def walkTargets : Val → List Target
  | .obj m => walkObj m
  | v => (defTarget v).toList

/-- `walkTargets` of an object: its own target, then its fields'. -/
def walkObj (m : List (String × Val)) : List Target := (defTarget (.obj m)).toList ++ walkFields m

/-- The walk under one field: a field holding a node, and the nodes of a field holding a list (none under `_type`). -/
def fieldWalk : String → Val → List Target
  | k, .obj m => if k == "_type" then [] else if isNode (.obj m) then walkObj m else []
  | k, .arr items => if k == "_type" then [] else walkItems items
  | _, _ => []

def walkFields : List (String × Val) → List Target
  | [] => []
  | (k, v) :: rest => fieldWalk k v ++ walkFields rest

def walkItems : List Val → List Target
  | [] => []
  | x :: xs => (if isNode x then walkTargets x else []) ++ walkItems xs
end

/-- `(a.line, a.end_line, a.kind, a.name) < (b.line, b.end_line, b.kind, b.name)`, the tuple order of k1.py:135. -/
def targetLT (a b : Target) : Prop :=
  a.line < b.line ∨ (a.line = b.line ∧ (a.endLine < b.endLine ∨ (a.endLine = b.endLine ∧
    (a.kind < b.kind ∨ (a.kind = b.kind ∧ a.name < b.name)))))

instance (a b : Target) : Decidable (targetLT a b) := by unfold targetLT; infer_instance

/-- Insert a target after every target not greater than it. -/
def insertTarget (t : Target) : List Target → List Target
  | [] => [t]
  | u :: us => if decide (targetLT t u) then t :: u :: us else u :: insertTarget t us

/-- `sorted(out, key=lambda t: (t[2], t[3], t[0], t[1]))`, k1.py:135. -/
def sortTargets : List Target → List Target
  | [] => []
  | t :: ts => insertTarget t (sortTargets ts)

/-- `span_targets(tree)`, k1.py:124-135: the module-level statements that are not defs or classes (`tree.body`; a
tree without a list body has none), then every def and class of the walk, sorted. -/
def spanTargets (tree : Val) : List Target :=
  let body := match nodeGet tree "body" with
    | some (.arr stmts) => stmts.filterMap stmtTarget
    | _ => []
  sortTargets (body ++ walkTargets tree)

/-- One of `str.splitlines`' line boundaries other than "\r": "\n", "\x0b", "\x0c", "\x1c", "\x1d", "\x1e", U+0085,
U+2028, U+2029 ("\r", alone or before "\n", is handled apart). -/
def isLineBreak (c : Char) : Bool :=
  c == '\n' || c == '\x0b' || c == '\x0c' || c == '\x1c' || c == '\x1d' || c == '\x1e' || c == '\x85' ||
    c == '\u2028' || c == '\u2029'

/-- `str.splitlines(keepends=True)` over the characters, the current line's characters held reversed: a line ends
after a boundary ("\r\n" as one); a last line without a boundary is kept when not empty. -/
def splitLinesAux : List Char → List Char → List (List Char)
  | [], cur => if cur.isEmpty then [] else [cur.reverse]
  | '\r' :: '\n' :: rest, cur => ('\n' :: '\r' :: cur).reverse :: splitLinesAux rest []
  | c :: rest, cur =>
    if c == '\r' || isLineBreak c then (c :: cur).reverse :: splitLinesAux rest [] else splitLinesAux rest (c :: cur)

def splitLines (s : String) : List (List Char) := splitLinesAux s.toList []

/-- `lines[a:b]` with step 1: a negative bound counts from the end, then each is clamped to [0, len]. -/
def pySlice {α : Type} (l : List α) (a b : Int) : List α :=
  let n : Int := l.length
  let norm (x : Int) : Int := if x < 0 then max (x + n) 0 else min x n
  (l.drop (norm a).toNat).take ((norm b).toNat - (norm a).toNat)

/-- `_text(bytes)` on valid UTF-8 (readset.py:104-109). -/
def textOf (d : ByteArray) : String := (String.fromUTF8? d).getD ""

/-- One span row (k1.py:34-36): kind, name, line, end_line, and the hash of lines [line, end_line] (readset.py:151:
`text.splitlines(keepends=True)[first - 1:last]`, joined, its UTF-8 bytes hashed). -/
def spanRow (sha : ByteArray → String) (lines : List (List Char)) (t : Target) : Val :=
  .obj [("kind", .str t.kind), ("name", .str t.name), ("line", .int (toString t.line)),
    ("end_line", .int (toString t.endLine)),
    ("sha256", .str (sha (String.ofList (pySlice lines (t.line - 1) t.endLine).flatten).toUTF8))]

/-- **The spans** of a parsed file, for every `sha`: its targets' rows, in their sorted order. -/
def spans (sha : ByteArray → String) (tree : Val) (d : ByteArray) : Val :=
  .arr ((spanTargets tree).map (spanRow sha (splitLines (textOf d))))

/-! ## The refusal texts (PREM-K1-003c)

The refusal objects the old core writes, line-cited to assure/checkers/identity/adapters/python_fastapi/pipeline.py at
343cd51a700ea3a00f4b4943435cfcebc5bb1001 (P-K1-OLDCORE-REF): `refusal()` (:49-57) and each text site of ingest
(`_declaration_problems` :65-87, the stored digest :97-100, the file loop :107-139) and of parse (:909-915). A string's
`repr`, a value's type name and a UTF-8 decode error's text are CPython's (P-PY-TEXT-SEMANTICS); the decode error's
text is `utf8Message`, `str(e)[:120]` of the UnicodeDecodeError CPython's 'utf-8' decoder raises on the bytes, stated
from the bytes by `utf8DecodeError` (Unicode Table 3-7, maximal subparts). The snapshot's error entries (kind,
msg, lineno) are the old core's `e.msg`, `e.lineno` and `str(e)[:120]` (P-PY-AST-SNAPSHOT). -/

/-- A refusal's locator, `pointer=` or `path=` (pipeline.py:53-56). -/
inductive RLoc where
  | pointer (p : String)
  | path (p : String)

/-- `refusal(cls, rule, expected, actual, stage, path= | pointer=)`, pipeline.py:49-57, in its key order. -/
def refusalVal (cls rule expected actual stage : String) (loc : RLoc) : Val :=
  .obj ([("class", .str cls), ("rule", .str rule), ("expected", .str expected), ("actual", .str actual),
    ("stage", .str stage)] ++ (match loc with | .pointer p => [("pointer", .str p)] | .path p => [("path", .str p)]))

/-- A lowercase hex digit. -/
def hexDigit (n : Nat) : Char := if n < 10 then Char.ofNat (48 + n) else Char.ofNat (87 + n)

/-- Two lowercase hex digits, `%02x` of a code below 256. -/
def hex2 (n : Nat) : List Char := [hexDigit (n / 16 % 16), hexDigit (n % 16)]

/-- One character of an ASCII str's repr under quote `q`: a backslash, `\t`, `\n`, `\r` and the quote escaped, any other
code below 0x20 and DEL as `\xNN`. -/
def reprChar (q : Char) (c : Char) : List Char :=
  if c == '\\' then ['\\', '\\'] else if c == '\t' then ['\\', 't'] else if c == '\n' then ['\\', 'n']
  else if c == '\r' then ['\\', 'r'] else if c == q then ['\\', c]
  else if decide (c.toNat < 0x20) || c.toNat == 0x7f then '\\' :: 'x' :: hex2 c.toNat else [c]

/-- `repr(s)` of an ASCII str: single quotes unless it holds a single quote and no double quote. -/
def pyStrRepr (s : String) : String :=
  let q := if s.toList.contains '\'' && !s.toList.contains '"' then '"' else '\''
  String.ofList (q :: s.toList.flatMap (reprChar q) ++ [q])

mutual
/-- `repr(v)` of a value json.loads makes (no float): None, True, False, the int's digits, the str's repr, a list as
`[a, b]`, a dict as `{'k': v}` in key order. -/
def pyReprV : Val → String
  | .null => "None"
  | .bool b => if b then "True" else "False"
  | .int d => d
  | .str s => pyStrRepr s
  | .arr a => "[" ++ ", ".intercalate (pyReprL a) ++ "]"
  | .obj m => "{" ++ ", ".intercalate (pyReprO m) ++ "}"

def pyReprL : List Val → List String
  | [] => []
  | x :: xs => pyReprV x :: pyReprL xs

def pyReprO : List (String × Val) → List String
  | [] => []
  | (k, x) :: rest => (pyStrRepr k ++ ": " ++ pyReprV x) :: pyReprO rest
end

/-- `repr(d.get(k))`: an absent key is None. -/
def pyRepr : Option Val → String
  | none => "None"
  | some v => pyReprV v

/-- `type(v).__name__` of a value json.loads makes. -/
def pyTypeName : Val → String
  | .null => "NoneType"
  | .bool _ => "bool"
  | .int _ => "int"
  | .str _ => "str"
  | .arr _ => "list"
  | .obj _ => "dict"

/-- The list keys `_declaration_problems` checks, pipeline.py:76, in that order. -/
def listKeyNames : List String :=
  ["app_roots", "app_objects", "credentials", "guards", "libraries", "public_routes", "config_surfaces"]

/-- The value is the str `s` (`d.get(k) != s` is false exactly then). -/
def isStrOf (s : String) : Option Val → Bool
  | some (.str t) => t == s
  | _ => false

/-- The schema's refusal, pipeline.py:70-72: none when the value is the str "assure.identity.declaration/v1". -/
def schemaText (d : List (String × Val)) : List Val :=
  if isStrOf "assure.identity.declaration/v1" (valGet d "schema") then []
  else [refusalVal "declaration_invalid" "const" "assure.identity.declaration/v1" (pyRepr (valGet d "schema")) "ingest"
    (.pointer "/schema")]

/-- The stack's refusal, pipeline.py:73-75. -/
def stackText (d : List (String × Val)) : List Val :=
  if isStrOf "python/fastapi" (valGet d "stack") then []
  else [refusalVal "declaration_invalid" "const" "python/fastapi" (pyRepr (valGet d "stack")) "ingest" (.pointer "/stack")]

/-- One list key's refusal, pipeline.py:77-79: present and not a list. -/
def listText (d : List (String × Val)) (k : String) : Option Val :=
  match valGet d k with
  | some (.arr _) => none
  | some v => some (refusalVal "declaration_invalid" "type" "array" (pyTypeName v) "ingest" (.pointer ("/" ++ k)))
  | none => none

/-- One required key's refusal, pipeline.py:81-82: absent. -/
def reqText (d : List (String × Val)) (k : String) : Option Val :=
  match valGet d k with
  | some _ => none
  | none => some (refusalVal "declaration_invalid" "required" k "absent" "ingest" (.pointer ("/" ++ k)))

/-- `v is w` for a wanted bool `w`: only the JSON bool itself is Python's singleton (an int 0 is not False). -/
def sameBool : Val → Val → Bool
  | .bool b, .bool w => b == w
  | _, _ => false

/-- One flag's refusal, pipeline.py:84-86: present and not identically the wanted bool; expected the wanted bool's repr,
actual the value's. -/
def flagText (d : List (String × Val)) (fw : String × Val) : Option Val :=
  match valGet d fw.1 with
  | some v =>
    if sameBool v fw.2 then none
    else some (refusalVal "declaration_invalid" "const" (pyRepr (some fw.2)) (pyRepr (some v)) "ingest" (.pointer ("/" ++ fw.1)))
  | none => none

/-- `_declaration_problems`, pipeline.py:70-86, over the declaration ingest keeps (an object): schema, stack, each list
key (:76-79), each required key (:80-82), each flag (:83-86), in that order. -/
def declTexts (d : List (String × Val)) : List Val :=
  schemaText d ++ stackText d ++ listKeyNames.filterMap (listText d) ++ ["app_roots", "credentials"].filterMap (reqText d) ++
    flagVals.filterMap (flagText d)

/-- The stored digest's refusal, pipeline.py:97-100: none for 64 lowercase hex. -/
def digestText (stored : String) : List Val :=
  if digestOk stored then []
  else [refusalVal "representation" "declaration_sha256" "the stored raw/declaration.json digest (64 hex)"
    (pyStrRepr stored) "ingest" (.pointer "/declaration_sha256")]

/-- The continuation-byte ranges a lead byte (as a number) requires, Unicode Table 3-7, which CPython's 'utf-8'
decoder follows: none for a byte that cannot start a sequence (0x80-0xC1, 0xF5-0xFF). -/
def contRanges (n : Nat) : Option (List (Nat × Nat)) :=
  if n < 0x80 then some []
  else if n < 0xC2 then none
  else if n < 0xE0 then some [(0x80, 0xBF)]
  else if n = 0xE0 then some [(0xA0, 0xBF), (0x80, 0xBF)]
  else if n = 0xED then some [(0x80, 0x9F), (0x80, 0xBF)]
  else if n < 0xF0 then some [(0x80, 0xBF), (0x80, 0xBF)]
  else if n = 0xF0 then some [(0x90, 0xBF), (0x80, 0xBF), (0x80, 0xBF)]
  else if n < 0xF4 then some [(0x80, 0xBF), (0x80, 0xBF), (0x80, 0xBF)]
  else if n = 0xF4 then some [(0x80, 0x8F), (0x80, 0xBF), (0x80, 0xBF)]
  else none

/-- How the bytes after a lead byte meet its continuation ranges: all met (the rest of the bytes), the bytes ending
first, or the first byte out of range, after `consumed` bytes of the sequence (its maximal subpart). -/
inductive ContMatch where
  | ok (rest : List UInt8)
  | short
  | bad (consumed : Nat)

def contMatch : List (Nat × Nat) → List UInt8 → Nat → ContMatch
  | [], rest, _ => .ok rest
  | _ :: _, [], _ => .short
  | (lo, hi) :: rs, x :: xs, i => if lo ≤ x.toNat ∧ x.toNat ≤ hi then contMatch rs xs (i + 1) else .bad i

/-- The decoder's scan from position `p` (fuel bounds the steps; each consumes at least one byte): the first error's
start, its length (none when the data ends inside a sequence) and CPython's reason. -/
def decodeScan : Nat → List UInt8 → Nat → Option (Nat × Option Nat × String)
  | 0, _, _ => none
  | _ + 1, [], _ => none
  | f + 1, b :: bs, p =>
    match contRanges b.toNat with
    | none => some (p, some 1, "invalid start byte")
    | some rs =>
      match contMatch rs bs 1 with
      | .ok rest => decodeScan f rest (p + 1 + rs.length)
      | .short => some (p, none, "unexpected end of data")
      | .bad i => some (p, some i, "invalid continuation byte")

/-- **The first error of CPython's 'utf-8' decoder** on the bytes: its start, its length (none: the data ends inside a
sequence) and its reason; none when the bytes decode. -/
def utf8DecodeError (d : ByteArray) : Option (Nat × Option Nat × String) := decodeScan d.size d.toList 0

/-- The byte at a position (0 past the end). -/
def byteAt (d : ByteArray) (p : Nat) : UInt8 := (d.toList.drop p).headD 0

/-- `str(e)` of the error from `p` to `e` (exclusive): one byte as `0x%02x`, else the position range; then `[:120]`. -/
def utf8Text (d : ByteArray) (p e : Nat) (reason : String) : String :=
  String.ofList ((if e - p == 1 then
      "'utf-8' codec can't decode byte 0x" ++ String.ofList (hex2 (byteAt d p).toNat) ++ " in position " ++ toString p ++
        ": " ++ reason
    else "'utf-8' codec can't decode bytes in position " ++ toString p ++ "-" ++ toString (e - 1) ++ ": " ++ reason).toList.take
      120)

/-- **`str(e)[:120]` of CPython's UnicodeDecodeError** for bytes that are not UTF-8 (pipeline.py:139). -/
def utf8Message (d : ByteArray) : String :=
  match utf8DecodeError d with
  | some (p, len, reason) => utf8Text d p (match len with | some k => p + k | none => d.size) reason
  | none => ""

/-- One file's refusal text, pipeline.py:111-139: a bad path (:111-113), the symlink mode (:115-118, row 8), any other
mode that is not a regular-file mode (:119-122, row 9, the mode written as the input gives it), a `.py` file over the
bound (:130-133, the bound and size written in decimal), a `.py` file that is not UTF-8 (:135-139, `utf8Msg` its decode
error's text, `utf8Message` in `ingestTexts`); a file that is not `.py` over the bound is listed (:124-129). The mode is
the one `modes()` looks up for the file's path (ingest.rs:223-235). -/
def fileTextOf (utf8Msg : ByteArray → String) (f : ArtFile) : Option Val :=
  let isPy := f.path.endsWith ".py"
  let n := f.data.size
  if badPath f.path then
    some (refusalVal "representation" "path" "a relative path with no `..`, leading `/` or NUL" f.path "ingest" (.path f.path))
  else if f.mode == "120000" then
    some (refusalVal "representation" "unsupported_entry" ("mode " ++ "100644|100755") ("mode " ++ "120000") "ingest"
      (.path f.path))
  else if !(f.mode == "100644" || f.mode == "100755") then
    some (refusalVal "representation" "unsupported_entry" ("mode " ++ "100644|100755") ("mode " ++ f.mode) "ingest"
      (.path f.path))
  else if decide (fileBytesBound < n) && !isPy then none
  else if decide (fileBytesBound < n) then
    some (refusalVal "representation" "size" ("<= " ++ toString fileBytesBound ++ " bytes") (toString n ++ " bytes") "ingest"
      (.path f.path))
  else if isPy && !ByteArray.validateUTF8 f.data then
    some (refusalVal "representation" "parse" "UTF-8 source" (utf8Msg f.data) "ingest" (.path f.path))
  else none

/-- **Ingest's refusal objects**, pipeline.py:94-139: the declaration's (over `(declaration or {})` with the `_accept_`
keys dropped), the stored digest's, then each file's in path order. -/
def ingestTextsOf (utf8Msg : ByteArray → String) (declaration : Val) (stored : String) (files : List ArtFile) : List Val :=
  declTexts (keptDecl (declOrEmpty declaration)) ++ digestText stored ++ (sortArt files).filterMap (fileTextOf utf8Msg)

/-- **Ingest's refusal objects**, with the decode error's text CPython's (`utf8Message`). -/
def ingestTexts (declaration : Val) (stored : String) (files : List ArtFile) : List Val :=
  ingestTextsOf utf8Message declaration stored files

/-- One parse failure as the snapshot gives it (tools/py_ast_snapshot.py): its path, its error's kind, msg and lineno
(none when absent or null). -/
structure FailT where
  path : String
  kind : String
  msg : String
  lineno : Option Int

/-- The failure's sort and gap line, pipeline.py:910, :914: a SyntaxError's `lineno or 1`, else 1. -/
def failSortLine (f : FailT) : Int :=
  if f.kind == "SyntaxError" then (match f.lineno with | some n => if n == 0 then 1 else n | none => 1) else 1

/-- The refusal a failure would be, pipeline.py:910-911 (`f"{e.msg} at {path}:{e.lineno or 0}"`) and :914
(`str(e)[:120]`, the snapshot's msg). -/
def failText (f : FailT) : Val :=
  if f.kind == "SyntaxError" then
    refusalVal "parse_error" "syntax" "a syntax tree" (f.msg ++ " at " ++ f.path ++ ":" ++ toString (f.lineno.getD 0))
      "parse" (.path f.path)
  else refusalVal "parse_error" "syntax" "a syntax tree" f.msg "parse" (.path f.path)

/-- A `parse.gaps` row, pipeline.py:925. -/
def gapRow (f : FailT) : Val :=
  .obj [("path", .str f.path), ("line", .int (toString (failSortLine f))), ("class", .str "parse_error")]

/-- `(a.path, a.line) <= (b.path, b.line)`. -/
def failKeyLE (a b : FailT) : Bool :=
  decide (a.path < b.path) || (a.path == b.path && decide (failSortLine a ≤ failSortLine b))

def insertFailT (f : FailT) : List FailT → List FailT
  | [] => [f]
  | g :: gs => if failKeyLE f g then f :: g :: gs else g :: insertFailT f gs

/-- `sorted(failures, key=lambda t: t[:2])`, pipeline.py:921, stable. -/
def sortFailT : List FailT → List FailT
  | [] => []
  | f :: fs => insertFailT f (sortFailT fs)

/-- **Parse's refusal objects and gap rows**, pipeline.py:919-925: of the failures, sorted, those that keep their
refusal (no tree built, or the path declared) are refusals, the others gap rows. -/
def parseTexts (names located cands : List String) (treesEmpty : Bool) (fails : List FailT) : List Val × List Val :=
  let keep := fun (f : FailT) => keepsRefusal treesEmpty ((declaredPaths names located cands).contains f.path)
  let s := sortFailT fails
  ((s.filter keep).map failText, (s.filter (fun f => !keep f)).map gapRow)

/-! ### The texts and the rules: consistency (D-c1)

Forgetting a refusal object's texts gives back the rule and locator the proved section states: ingest's objects read as
`ingestRefusals` of the input's abstraction, and parse's objects and gap rows, by locator and path, as `parseRefusals`
and `parseGaps`. So this section cannot drift from the one above it. -/

/-- A str field of an object, "" otherwise. -/
def strField (v : Val) (k : String) : String :=
  match v with
  | .obj m => match valGet m k with | some (.str s) => s | _ => ""
  | _ => ""

/-- A refusal object's locator: its pointer, else its path. -/
def locOf (v : Val) : String :=
  match v with
  | .obj m => match valGet m "pointer" with | some (.str p) => p | _ => strField v "path"
  | _ => ""

/-- The ingest rule an object's class, rule and locator name (K1-REFUSALS.json rows 0-11 as ingest writes them). -/
def ingestRuleOf (v : Val) : Option Rule :=
  let c := strField v "class"
  let r := strField v "rule"
  let p := locOf v
  if c == "declaration_invalid" then
    if r == "const" then some (if p == "/schema" then .declarationSchema else if p == "/stack" then .declarationStack
      else .declarationFlag)
    else if r == "type" then some (if p == "" then .declarationType else .declarationListType)
    else if r == "required" then some .declarationRequired
    else none
  else if c == "representation" then
    if r == "declaration_sha256" then some .declarationSha256 else if r == "path" then some .path
    else if r == "unsupported_entry" then
      some (if strField v "actual" == "mode " ++ "120000" then .symlinkEntry else .unsupportedMode)
    else if r == "size" then some .size else if r == "parse" then some .utf8 else none
  else none

/-- An object read as a rule and locator. -/
def readRefusal (v : Val) : Option Refusal := (ingestRuleOf v).map (fun r => ⟨r, locOf v⟩)

/-- The declaration as K1Spec's abstract one, read off the object ingest keeps. -/
def declOf (d : List (String × Val)) : Declaration where
  schemaOk := isStrOf "assure.identity.declaration/v1" (valGet d "schema")
  stackOk := isStrOf "python/fastapi" (valGet d "stack")
  listKeyPresentNotList := listKeyNames.filter (fun k => (listText d k).isSome)
  requiredAbsent := ["app_roots", "credentials"].filter (fun k => (reqText d k).isSome)
  flagPresentWrong := (flagVals.filter (fun fw => (flagText d fw).isSome)).map (·.1)

/-- A file as K1Spec's abstract one, with the mode the input gives it. -/
def fileOf (f : ArtFile) : File := ⟨f.path, f.data.size, f.mode, ByteArray.validateUTF8 f.data, f.path.endsWith ".py"⟩

theorem readRefusal_pointer (cls rule exp act stage p : String) :
    readRefusal (refusalVal cls rule exp act stage (.pointer p)) =
      (ingestRuleOf (refusalVal cls rule exp act stage (.pointer p))).map (fun r => ⟨r, p⟩) := by
  simp [readRefusal, locOf, refusalVal, valGet]

theorem append_slash_ne_empty (k : String) : ("/" ++ k == "") = false := by
  simp

theorem schemaText_read (d : List (String × Val)) :
    (schemaText d).map readRefusal = (if (declOf d).schemaOk then [] else [some ⟨.declarationSchema, "/schema"⟩]) := by
  unfold schemaText declOf
  split <;> simp [readRefusal, locOf, refusalVal, valGet, ingestRuleOf, strField]

theorem stackText_read (d : List (String × Val)) :
    (stackText d).map readRefusal = (if (declOf d).stackOk then [] else [some ⟨.declarationStack, "/stack"⟩]) := by
  unfold stackText declOf
  split <;> simp [readRefusal, locOf, refusalVal, valGet, ingestRuleOf, strField]

theorem listText_read (d : List (String × Val)) (ks : List String) :
    (ks.filterMap (listText d)).map readRefusal =
      (ks.filter (fun k => (listText d k).isSome)).map (fun k => some ⟨.declarationListType, "/" ++ k⟩) := by
  induction ks with
  | nil => rfl
  | cons k rest ih =>
    simp only [List.filterMap_cons, List.filter_cons]
    cases hl : listText d k with
    | none => simpa using ih
    | some v =>
      have hv : v = refusalVal "declaration_invalid" "type" "array" (pyTypeName (match valGet d k with
          | some x => x | none => .null)) "ingest" (.pointer ("/" ++ k)) := by
        unfold listText at hl
        cases hg : valGet d k with
        | none => simp [hg] at hl
        | some x => cases x <;> simp [hg] at hl <;> exact hl.symm
      subst hv
      simp [ih, readRefusal, locOf, refusalVal, valGet, ingestRuleOf, strField, append_slash_ne_empty]

theorem reqText_read (d : List (String × Val)) (ks : List String) :
    (ks.filterMap (reqText d)).map readRefusal =
      (ks.filter (fun k => (reqText d k).isSome)).map (fun k => some ⟨.declarationRequired, "/" ++ k⟩) := by
  induction ks with
  | nil => rfl
  | cons k rest ih =>
    simp only [List.filterMap_cons, List.filter_cons]
    cases hl : reqText d k with
    | none => simpa using ih
    | some v =>
      have hv : v = refusalVal "declaration_invalid" "required" k "absent" "ingest" (.pointer ("/" ++ k)) := by
        unfold reqText at hl
        cases hg : valGet d k <;> simp [hg] at hl; exact hl.symm
      subst hv
      simp [ih, readRefusal, locOf, refusalVal, valGet, ingestRuleOf, strField]

theorem flagText_read (d : List (String × Val)) (fs : List (String × Val))
    (hn : ∀ fw ∈ fs, ("/" ++ fw.1 == "/schema") = false ∧ ("/" ++ fw.1 == "/stack") = false) :
    (fs.filterMap (flagText d)).map readRefusal =
      ((fs.filter (fun fw => (flagText d fw).isSome)).map (·.1)).map (fun k => some ⟨.declarationFlag, "/" ++ k⟩) := by
  induction fs with
  | nil => rfl
  | cons fw rest ih =>
    have ih' := ih (fun x hx => hn x (List.mem_cons_of_mem _ hx))
    obtain ⟨h1, h2⟩ := hn fw List.mem_cons_self
    simp only [List.filterMap_cons, List.filter_cons]
    cases hl : flagText d fw with
    | none => simpa using ih'
    | some v =>
      have hv : ∃ e a, v = refusalVal "declaration_invalid" "const" e a "ingest" (.pointer ("/" ++ fw.1)) := by
        unfold flagText at hl
        cases hg : valGet d fw.1 with
        | none => simp [hg] at hl
        | some x =>
          simp only [hg] at hl
          split at hl
          · simp at hl
          · exact ⟨_, _, (Option.some.inj hl).symm⟩
      obtain ⟨e, a, rfl⟩ := hv
      simp [ih', readRefusal, locOf, refusalVal, valGet, ingestRuleOf, strField, h1, h2]

theorem declTexts_read (d : List (String × Val)) :
    (declTexts d).map readRefusal = (declRefusals (declOf d)).map some := by
  have hn : ∀ fw ∈ flagVals, ("/" ++ fw.1 == "/schema") = false ∧ ("/" ++ fw.1 == "/stack") = false := by
    simp [flagVals]
  unfold declTexts declRefusals
  simp only [List.map_append, schemaText_read, stackText_read, listText_read, reqText_read, flagText_read d flagVals hn]
  simp only [declOf]
  by_cases ha : isStrOf "assure.identity.declaration/v1" (valGet d "schema") = true <;>
    by_cases hb : isStrOf "python/fastapi" (valGet d "stack") = true <;>
    simp [ha, hb, List.map_map, Function.comp_def]

theorem digestText_read (stored : String) :
    (digestText stored).map readRefusal = (digestRefusal (digestOk stored)).map some := by
  unfold digestText digestRefusal
  split <;> simp [readRefusal, locOf, refusalVal, valGet, ingestRuleOf, strField]

theorem fileTextOf_read (utf8Msg : ByteArray → String) (f : ArtFile) :
    ((fileTextOf utf8Msg f).map readRefusal).toList = (fileRefusal (fileOf f)).map some := by
  unfold fileTextOf fileRefusal fileOf
  dsimp only
  by_cases h1 : badPath f.path = true
  · simp [h1, readRefusal, locOf, refusalVal, valGet, ingestRuleOf, strField]
  · by_cases hs : f.mode = "120000"
    · simp [h1, hs, readRefusal, locOf, refusalVal, valGet, ingestRuleOf, strField]
    · by_cases hr : (f.mode == "100644" || f.mode == "100755") = true
      · by_cases h2 : fileBytesBound < f.data.size <;> by_cases h3 : f.path.endsWith ".py" = true <;>
          by_cases h4 : ByteArray.validateUTF8 f.data = true <;>
          simp [h1, hs, hr, h2, h3, h4, readRefusal, locOf, refusalVal, valGet, ingestRuleOf, strField]
      · simp [h1, hs, hr, readRefusal, locOf, refusalVal, valGet, ingestRuleOf, strField]
        intro h
        exact hs ((String.append_right_inj "mode ").mp (h.trans (by simp)))

theorem sortArt_fileOf (files : List ArtFile) : (sortArt files).map fileOf = sortByPath (files.map fileOf) := by
  have hi : ∀ (f : ArtFile) (l : List ArtFile), (insertArt f l).map fileOf = insertByPath (fileOf f) (l.map fileOf) := by
    intro f l
    induction l with
    | nil => rfl
    | cons g gs ih =>
      simp only [insertArt, insertByPath, List.map_cons]
      by_cases h : f.path ≤ g.path <;> simp [h, ih, fileOf]
  induction files with
  | nil => rfl
  | cons f fs ih => simp [sortArt, sortByPath, hi, ih]

/-- **Ingest's texts are consistent with its rules**: each object, read as a rule and locator, is `ingestRefusals` of
the input's abstraction, in order. -/
theorem ingestTextsOf_consistent (utf8Msg : ByteArray → String) (declaration : Val) (stored : String)
    (files : List ArtFile) :
    (ingestTextsOf utf8Msg declaration stored files).map readRefusal =
      (ingestRefusals ⟨.object (declOf (keptDecl (declOrEmpty declaration))), digestOk stored, files.map fileOf, [], []⟩).map
        some := by
  unfold ingestTextsOf ingestRefusals
  simp only [List.map_append, declTexts_read, digestText_read, readDeclaration, ← sortArt_fileOf, List.flatMap_map]
  congr 1
  induction (sortArt files) with
  | nil => rfl
  | cons f fs ih =>
    have := fileTextOf_read utf8Msg f
    simp only [List.filterMap_cons, List.flatMap_cons, List.map_append]
    cases hf : fileTextOf utf8Msg f with
    | none => simp only [hf, Option.map_none, Option.toList_none] at this; simp [ih, ← this]
    | some v =>
      simp only [hf, Option.map_some, Option.toList_some] at this
      simp only [List.map_cons, ih]
      rw [← this]; rfl

theorem ingestTexts_consistent (declaration : Val) (stored : String) (files : List ArtFile) :
    (ingestTexts declaration stored files).map readRefusal =
      (ingestRefusals ⟨.object (declOf (keptDecl (declOrEmpty declaration))), digestOk stored, files.map fileOf, [], []⟩).map
        some :=
  ingestTextsOf_consistent utf8Message declaration stored files

/-- The kind a failure's error names. Any other kind is outside the domain (K1Parse's `failureOk`): `kindOf` reads it as
a SyntaxError while `failText` renders it msg-only, a difference no input in the domain reaches. -/
def kindOf (f : FailT) : ParseErrorKind :=
  if f.kind == "ValueError" then .valueError else if f.kind == "RecursionError" then .recursionError else .syntaxError

/-- A gap row's path. -/
def gapPathOf (v : Val) : String := strField v "path"

/-- **Parse's texts are consistent with its rules**: the refusal objects' locators are `parseRefusals`', and the gap
rows' paths `parseGaps`, of the failures in their sorted order with their kinds. -/
theorem parseTexts_consistent (names located cands : List String) (treesEmpty : Bool) (fails : List FailT) :
    (parseTexts names located cands treesEmpty fails).1.map locOf =
        (parseRefusals ⟨.falsy, true, [], names, located⟩ cands treesEmpty
          ((sortFailT fails).map (fun f => (f.path, kindOf f)))).map (·.at_) ∧
      (parseTexts names located cands treesEmpty fails).2.map gapPathOf =
        parseGaps ⟨.falsy, true, [], names, located⟩ cands treesEmpty
          ((sortFailT fails).map (fun f => (f.path, kindOf f))) := by
  unfold parseTexts parseRefusals parseGaps
  simp only [List.map_map, List.filter_map, Function.comp_def]
  constructor
  · congr 1
    all_goals (try (funext f; unfold failText; split <;> simp [locOf, refusalVal, valGet, strField]))
  · congr 1
    all_goals (try (funext f; simp [gapPathOf, gapRow, strField, valGet]))

/-! ### The parser-pin refusal texts (pipeline.py:878-893)

The pin layer above (the proved section) states the pin refusals' rule and locator (`pinRefusals`); this states their
texts, as the old core writes them (pipeline.py:878-893), so row 12's whole text is K1Spec's, not a given. `want`
(pipeline.py:880) is the four keys grammar "none", package "none", version (the running Python's `%d.%d`, a parameter),
grammar_sha256 the empty sha256; `dumps` is `json.dumps` with sort_keys (a parameter, as K1Output takes canonical());
`default=str` (pipeline.py:893) is reached by no value json.loads makes, so it never shows. -/

/-- `EMPTY_SHA256`, pipeline.py:24: the sha256 of the empty byte string. -/
def emptySha256 : String := "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"

/-- `want`, pipeline.py:880: the wanted pin's four keys, in their source order. -/
def pinWantVal (version : String) : Val :=
  .obj [("grammar", .str "none"), ("package", .str "none"), ("version", .str version),
    ("grammar_sha256", .str emptySha256)]

/-- `want`'s keys, pipeline.py:880, in order. -/
def pinKeys : List String := ["grammar", "package", "version", "grammar_sha256"]

/-- `actual = {k: pin.get(k) for k in want}`, pipeline.py:890: the pin's four `want` keys, an absent key as null. -/
def pinActualVal (m : List (String × Val)) : Val :=
  .obj (pinKeys.map (fun k => (k, (valGet m k).getD .null)))

/-- The object pin's `want` fields match, pipeline.py:891 (`actual != want` is false exactly then): the four `want`
keys are present and are the wanted strings (version the given, grammar_sha256 the empty sha256). `want`'s values are
all strings, so a missing or non-string field is simply unequal. -/
def pinFieldsOk (version : String) (m : List (String × Val)) : Bool :=
  isStrOf "none" (valGet m "grammar") && isStrOf "none" (valGet m "package") &&
    isStrOf version (valGet m "version") && isStrOf emptySha256 (valGet m "grammar_sha256")

/-- One pin as the pin layer's `PinIn` reads its shape (pipeline.py:886-891): not an object, or an object whose `want`
fields do or do not match. -/
def pinInOf (version : String) : Val → PinIn
  | .obj m => .object (pinFieldsOk version m)
  | _ => .notObject

/-- One pin's refusal text at index `i`, pipeline.py:886-893: a pin that is not an object gives "a pin object" against
its Python type name (:887-888); an object whose `want` fields differ gives `dumps want` against `dumps actual`
(:890-893); an object that matches gives none. -/
def pinTextOne (dumps : Val → String) (version : String) (i : Nat) : Val → List Val
  | .obj m =>
    if pinFieldsOk version m then []
    else [refusalVal "parser_unavailable" "pin" (dumps (pinWantVal version)) (dumps (pinActualVal m)) "parse"
      (.pointer ("/parser_pins/" ++ toString i))]
  | v => [refusalVal "parser_unavailable" "pin" "a pin object" (pyTypeName v) "parse"
      (.pointer ("/parser_pins/" ++ toString i))]

/-- The pin texts indexed from `i`, pipeline.py:885-893, in order. -/
def pinTextsFrom (dumps : Val → String) (version : String) (i : Nat) : List Val → List Val
  | [] => []
  | p :: ps => pinTextOne dumps version i p ++ pinTextsFrom dumps version (i + 1) ps

/-- **The parser-pin refusal objects**, pipeline.py:878-893: an empty pin list gives the one "no pin" refusal at
"/parser_pins" (:882-884); otherwise each pin's text, indexed (:885-893). -/
def pinTextsOf (dumps : Val → String) (version : String) (pins : List Val) : List Val :=
  if pins.isEmpty then
    [refusalVal "parser_unavailable" "pin" "one pin for .py (grammar none)" "no pin" "parse" (.pointer "/parser_pins")]
  else pinTextsFrom dumps version 0 pins

/-- The parser-pin rule reader (K1-REFUSALS.json row 12), extending `readRefusal` (rows 0-11) to the pin row: an object
whose class and rule name the row is `parserPin` at its locator. -/
def readPinRefusal (v : Val) : Option Refusal :=
  if strField v "class" == "parser_unavailable" && strField v "rule" == "pin" then some ⟨.parserPin, locOf v⟩ else none

/-- One pin's refusal text reads back to the pin layer's `pinRefusalsFrom` body for that pin. -/
theorem pinTextOne_read (dumps : Val → String) (version : String) (i : Nat) (p : Val) :
    (pinTextOne dumps version i p).map readPinRefusal =
      (match pinInOf version p with
       | .object true => []
       | _ => [some (⟨.parserPin, "/parser_pins/" ++ toString i⟩ : Refusal)]) := by
  cases p with
  | obj m =>
    simp only [pinTextOne, pinInOf]
    by_cases h : pinFieldsOk version m <;>
      simp [h, readPinRefusal, refusalVal, strField, locOf, valGet]
  | _ => simp [pinTextOne, pinInOf, readPinRefusal, refusalVal, strField, locOf, valGet]

/-- The indexed pin texts read back to `pinRefusalsFrom` of the pins' abstraction, in order. -/
theorem pinTextsFrom_read (dumps : Val → String) (version : String) (i : Nat) (pins : List Val) :
    (pinTextsFrom dumps version i pins).map readPinRefusal =
      (pinRefusalsFrom i (pins.map (pinInOf version))).map some := by
  induction pins generalizing i with
  | nil => rfl
  | cons p ps ih =>
    simp only [pinTextsFrom, List.map_cons, List.map_append, pinRefusalsFrom, ih (i + 1), pinTextOne_read]
    cases hp : pinInOf version p with
    | notObject => simp
    | object b => cases b <;> simp

/-- **The pin texts are consistent with the pin layer's rules**: each object, read as a rule and locator, is
`pinRefusals` of the pins' abstraction, in order, so this text section cannot drift from the pin layer above. -/
theorem pinTextsOf_read (dumps : Val → String) (version : String) (pins : List Val) :
    (pinTextsOf dumps version pins).map readPinRefusal = (pinRefusals (pins.map (pinInOf version))).map some := by
  unfold pinTextsOf pinRefusals
  by_cases h : pins.isEmpty
  · have : (pins.map (pinInOf version)).isEmpty = true := by simp_all
    simp [h, this, readPinRefusal, refusalVal, strField, locOf, valGet]
  · have : (pins.map (pinInOf version)).isEmpty = false := by simp_all
    simp only [h, this, Bool.false_eq_true, ↓reduceIte]
    exact pinTextsFrom_read dumps version 0 pins

end Assure.K1Spec
