import grammar.TsIngest

/-! The JavaScript reader's goal function: which parse a source file is read by, script or module, and where no one
parse can be named. grammar/TsIngest.lean takes the goal as a parameter (`GoalFn G`) and says its cases and `G` come
from another part; this file is that part's decision table and its theorems. TsIngest is not changed.

The table `goalOf` reads seven facts the kernel computes for a path and the rows pin: the path's suffix (one of the
eight, by TsIngest's bytes); the reading of the nearest `package.json`; the file's module form; its Annex B lexeme;
whether the pinned release detects the module goal by default; whether it strips types by default; and what the
start shows. A `case` only lists a file; a decided goal the runtime does not take is the wrong direction, so every
arm that decides is a rule of Node for a process Node itself starts with no flag, no NODE_OPTIONS value and no
registered hook.

Where each part of the rule that is not in this table enters:
* ONE RECORD FOR THE MAKERS (a decided `.js` or `.ts` file's tree is its first record for the script goal, the second
  for the module goal, a cut record by its `same_as`): the kernel's, where it picks the record of a decided goal;
  the makers read no tree of a `case` file. This table only names the goal.
* WHICH COMMAND IS THE START (the declaration's start, else the closed list of shown starts, and the stricter rules
  where several differ), and how a NODE_OPTIONS value shown in a read file is read into flags and preloads: the
  kernel's finders, which hand this table one `StartShows` value for the whole input.
* A START BY A PROGRAM THAT IS NOT NODE ITSELF: it withholds the line, not a file; the makers' or the trunk's unit,
  above this table, which still hands up the start it saw.
* A HOOK REGISTERED IN CODE (the closed list of forms in any read source file): in this unit the kernel's finder
  reports it as `StartShows.hook`, so every goal is withheld; what lifts it is the makers' reach, a later unit.
* The unproved item for the start where nothing is shown, and the limit for a `package.json` above the repository's
  root: claims text, which neither a reading nor this table carries. -/

namespace Assure.TsGoal

open Assure.TsIngest

/-! ## The types -/

/-- The two goals a decided file is read by. -/
inductive Goal where
  | script
  | module
  deriving DecidableEq, Repr

/-- The eight suffixes. TsIngest has no type of them, only its table of bytes (`suffixTable`); `Suffix.bytes` gives
each its bytes, in the table's order. -/
inductive Suffix where
  | ts
  | tsx
  | mts
  | cts
  | js
  | jsx
  | mjs
  | cjs
  deriving DecidableEq, Repr

/-- A suffix's bytes, as TsIngest's table writes them. -/
def Suffix.bytes : Suffix → Path
  | .ts => [0x2E, 0x74, 0x73]
  | .tsx => [0x2E, 0x74, 0x73, 0x78]
  | .mts => [0x2E, 0x6D, 0x74, 0x73]
  | .cts => [0x2E, 0x63, 0x74, 0x73]
  | .js => [0x2E, 0x6A, 0x73]
  | .jsx => [0x2E, 0x6A, 0x73, 0x78]
  | .mjs => [0x2E, 0x6D, 0x6A, 0x73]
  | .cjs => [0x2E, 0x63, 0x6A, 0x73]

/-- The eight, in the order of TsIngest's table. -/
def Suffix.all : List Suffix := [.ts, .tsx, .mts, .cts, .js, .jsx, .mjs, .cjs]

/-- The suffix whose bytes these are, where they are one of the eight. -/
def Suffix.ofBytes (x : Path) : Option Suffix := Suffix.all.find? (fun s => s.bytes == x)

/-- A path's suffix, by TsIngest's `suffix`, where it is one of the eight. -/
def Suffix.ofPath (p : Path) : Option Suffix := (suffix p).bind Suffix.ofBytes

/-- The script kind TsIngest's table gives a suffix. -/
def Suffix.kind : Suffix → ScriptKind
  | .ts => .ts
  | .tsx => .tsx
  | .mts => .ts
  | .cts => .ts
  | .js => .js
  | .jsx => .jsx
  | .mjs => .js
  | .cjs => .js

/-- A file's module form, from its script record (G3): none of the five; a SURE form of kind name `k` at offset `o`
(an import statement, an export modifier on any top-level statement, an `import.meta` reference at the top level;
where a file holds both classes, the sure form is named); or a RETRY form of kind name `k` at offset `o` and no sure
form (`await` outside every function body, read wide; an import MetaProperty below the top level; a top-level `let`,
`const` or `class` binding a wrapper name, at any depth of its pattern). `k` is the form's kind NAME as the kernel's
data file names it, never a compiler's number; the offset is the first form's. -/
inductive ModuleForm where
  | none
  | sure (k : List Char) (o : Nat)
  | retry (k : List Char) (o : Nat)
  deriving DecidableEq, Repr

/-- The Annex B `<!--` lexeme form (G4): none, or at offset `o`, the offset of its `<`. -/
inductive AnnexB where
  | none
  | at (o : Nat)
  deriving DecidableEq, Repr

/-- A value of a release table, for Detects and for Strips (G6): yes, no, or not one value for the pin. -/
inductive Tri where
  | yes
  | no
  | unknown
  deriving DecidableEq, Repr

/-- What the start shows (G8), each with the path of the file that shows it: nothing; one of the two flags (the one
that turns detection off, the one that sets the default type), which reaches every TypeScript decision and the
ambiguous ones; or a hook, a changed `require.extensions`, a preload, or a NODE_OPTIONS value holding a preload or
not read whole, which reaches every decision; a hook carries the offset of the first hook form in its file where
the file is code that holds one (a start file that shows a preload carries none). The kernel's finders sort what is shown, by G8 (c) and (g), into one of
the three. -/
inductive StartShows where
  | none
  | flag (file : Path)
  | hook (file : Path) (offset : Option Nat)
  deriving DecidableEq, Repr

/-- The reading of the nearest `package.json` for a path (G2 (a) to (f)), each with that file's path where
there is one: its reading names a type, the text `s`; it states no type; its reading failed at a step (TsIngest's
reason 6); the nearest `package.json` path is not a regular file the reading read; the source path has a
`node_modules` segment; or none stands from the file's folder up to the tree's root (G2 (e)'s second half, ruled by
G2 (g)). `nearestReading` below computes it from the input. -/
inductive TypeReading where
  | present (pkg : Path) (s : List Char)
  | absent (pkg : Path)
  | failed (pkg : Path) (step : PkgStep)
  | notRegular (pkg : Path)
  | nodeModules
  | noneToRoot
  deriving DecidableEq, Repr

/-- THE CASE ARGUMENT `c`, STRUCTURED. The reading writes a case's argument as an object: its member `arm` is one
word of a closed list, and the word is this type's constructor's name, one for one (no page label); the arm's
arguments are its other members, by the binder's name: `pkg` (the nearest `package.json`'s path, spelled as the
reading spells paths), `kind` (the form's kind name), `offset`, `strips` and `detects` (the table value's word), and
`file` (the path of the file that shows the start). An arm with no argument is the object with `arm` alone. No
sentence stands in a reading; the sentences a customer reads are worded where claims are worded. -/
inductive G where
  /-- A `.mts` or `.cts` file where the pinned release's Strips is not yes. -/
  | suffixStrips (strips : Tri)
  /-- The nearest `package.json` states a type that is neither text. -/
  | otherType (pkg : Path)
  /-- The nearest `package.json`'s reading failed. -/
  | readingFailed (pkg : Path)
  /-- The nearest `package.json` path is not a regular file the reading read. -/
  | notRegular (pkg : Path)
  /-- The path has a `node_modules` segment. -/
  | nodeModules
  /-- No `package.json` up to the tree's root, which the upload does not show is the repository's. -/
  | noneToRoot
  /-- Node registers no `.jsx` or `.tsx` suffix. -/
  | unregisteredSuffix
  /-- A retry form of a kind at an offset, and no sure form. -/
  | retryForm (kind : List Char) (offset : Nat)
  /-- A sure form of a kind at an offset, where Detects is not yes. -/
  | sureForm (kind : List Char) (offset : Nat) (detects : Tri)
  /-- The `<!--` lexeme at an offset under a script goal. -/
  | annexB (offset : Nat)
  /-- A `.ts` file where the pinned release's Strips is not yes. -/
  | tsStrips (strips : Tri)
  /-- A `.ts` file with no stated type. -/
  | tsUntyped
  /-- A start flag shown, on a TypeScript or ambiguous decision. -/
  | startFlag (file : Path)
  /-- A hook, a changed `require.extensions`, a preload, or a NODE_OPTIONS value holding one, shown; the offset of
  the first hook form in the file where the file is code that holds one, else none (the reading then writes no
  `offset` member). -/
  | startHook (file : Path) (offset : Option Nat)
  deriving DecidableEq, Repr

/-- The table's outcome: a decided goal, or one of TsIngest's two goal cases. -/
inductive GoalOutcome where
  | decided (g : Goal)
  | case (c : GoalCase G)
  deriving DecidableEq, Repr

/-- The type text `module`. -/
def moduleText : List Char := "module".toList

/-- The type text `commonjs`. -/
def commonjsText : List Char := "commonjs".toList

/-! ## The table

The arms in their one order for one path, which the kernel's table follows arm for arm: a hook first (it withholds
every decision); then `core`: G1 by suffix (a `.mts` or `.cts` path with a `node_modules` segment first takes that
arm), G2x, and for `.js` the walk's reading (then G3 where no type is stated), for `.ts` a `node_modules` segment,
then G5 (a), then the walk's reading (then G5 (c) where no type is stated); then a start flag over a decision it
reaches; then G4 over a script decision. The walk's six readings are six constructors, so their order is only the
order of the match. -/

/-- The walk to the nearest `package.json` (G2), with the arm a type absent takes. -/
def byType (r : TypeReading) (absentArm : GoalOutcome) : GoalOutcome :=
  match r with
  | .notRegular pkg => .case (.outsideText (.notRegular pkg))
  | .failed pkg _ => .case (.outsideText (.readingFailed pkg))
  | .present pkg s =>
    if s = moduleText then .decided .module
    else if s = commonjsText then .decided .script
    else .case (.outsideText (.otherType pkg))
  | .absent _ => absentArm
  | .noneToRoot => .case (.twoTrees .noneToRoot)
  | .nodeModules => .case (.twoTrees .nodeModules)

/-- Ambiguous input (G3), with no Annex B arm (G4 comes last): neither class, script; a sure form under Detects yes,
module; a sure form under Detects no or unknown, a case; a retry form and no sure form, a case. -/
def ambiguous (m : ModuleForm) (det : Tri) : GoalOutcome :=
  match m with
  | .none => .decided .script
  | .sure k o =>
    match det with
    | .yes => .decided .module
    | d => .case (.twoTrees (.sureForm k o d))
  | .retry k o => .case (.twoTrees (.retryForm k o))

/-- G1, G2x, G2, G3 and G5: the goal by suffix, stated type and module form, before the start and Annex B. -/
def core (sfx : Suffix) (r : TypeReading) (m : ModuleForm) (det str : Tri) : GoalOutcome :=
  match sfx with
  | .mjs => .decided .module
  | .cjs => .decided .script
  | .mts =>
    match r with
    | .nodeModules => .case (.twoTrees .nodeModules)
    | _ =>
      match str with
      | .yes => .decided .module
      | v => .case (.twoTrees (.suffixStrips v))
  | .cts =>
    match r with
    | .nodeModules => .case (.twoTrees .nodeModules)
    | _ =>
      match str with
      | .yes => .decided .script
      | v => .case (.twoTrees (.suffixStrips v))
  | .jsx => .case (.twoTrees .unregisteredSuffix)
  | .tsx => .case (.twoTrees .unregisteredSuffix)
  | .js => byType r (ambiguous m det)
  | .ts =>
    match r with
    | .nodeModules => .case (.twoTrees .nodeModules)
    | _ =>
      match str with
      | .yes => byType r (.case (.twoTrees .tsUntyped))
      | v => .case (.twoTrees (.tsStrips v))

/-- The files a start flag reaches (G8 (a), as the table rules it): every TypeScript file (`.ts`, `.mts`, `.cts`,
`.tsx`), a stated type included, and a `.js` file whose nearest `package.json` states no type (ambiguous input). -/
def flagReaches (sfx : Suffix) (r : TypeReading) : Bool :=
  match sfx, r with
  | .ts, _ => true
  | .mts, _ => true
  | .cts, _ => true
  | .tsx, _ => true
  | .js, .absent _ => true
  | _, _ => false

/-- G8 (a): under a start flag, a decision the flag reaches is withheld; a case keeps its own argument. -/
def flagArm (st : StartShows) (reach : Bool) (o : GoalOutcome) : GoalOutcome :=
  match st, o with
  | .flag f, .decided g => if reach then .case (.twoTrees (.startFlag f)) else .decided g
  | _, o => o

/-- G4: under a script decision, the `<!--` lexeme makes the file a case naming its offset. -/
def annexArm (a : AnnexB) (o : GoalOutcome) : GoalOutcome :=
  match a, o with
  | .at off, .decided .script => .case (.twoTrees (.annexB off))
  | _, o => o

/-- THE TABLE: a hook first; then G1, G2x, G2, G3 and G5 (`core`); then G8 (a); then G4. -/
def goalOf (sfx : Suffix) (r : TypeReading) (m : ModuleForm) (a : AnnexB) (det str : Tri) (st : StartShows) :
    GoalOutcome :=
  match st with
  | .hook f o => .case (.twoTrees (.startHook f o))
  | _ => annexArm a (flagArm st (flagReaches sfx r) (core sfx r m det str))

/-! ## The walk to the nearest `package.json` (G2), from TsIngest's own entries and reading -/

/-- The bytes `package.json`. -/
def pkgName : Path := [0x70, 0x61, 0x63, 0x6B, 0x61, 0x67, 0x65, 0x2E, 0x6A, 0x73, 0x6F, 0x6E]

/-- The bytes `node_modules`. -/
def nodeModulesName : Path := [0x6E, 0x6F, 0x64, 0x65, 0x5F, 0x6D, 0x6F, 0x64, 0x75, 0x6C, 0x65, 0x73]

/-- Segments joined by `/`. -/
def joinSegs (l : List Path) : Path := (l.intersperse [0x2F]).flatten

/-- The `package.json` paths the walk asks for a source path, nearest first: in the file's own folder, then in each
folder above it, to the tree's root. -/
def chain (p : Path) : List Path :=
  let ds := (segments p).dropLast
  ((List.range (ds.length + 1)).reverse.map (fun k => ds.take k)).map (fun d => joinSegs (d ++ [pkgName]))

/-- Whether some path of the input lies under `q` as a folder (a folder named `package.json`). -/
def inFolder (I : Input) (q : Path) : Bool := I.paths.any (fun p => (q ++ [0x2F]).isPrefixOf p)

/-- What the walk reads at one candidate path: nothing where the input holds neither an entry at it nor a path
under it; TsIngest's reading of the bytes where the entry is a file of one of the two regular modes within the bound
for one file and the candidate's own path has no fault of form (TsIngest's `pathFault`, reason 1's predicate); else
`notRegular` (an unreadable entry, the third mode, over the bound, a folder, or a path with a fault of form: a prefix
of another path, over the path bound, a folder name that is not UTF-8). So the walk reads a candidate only where the
listing lists it by no reason or by reason 6, as the kernel's walk does. -/
noncomputable def readAt (I : Input) (q : Path) : Option TypeReading :=
  match I.entry q with
  | some (.file m b _) =>
    if pathFault I q = none ∧ (m = .regular ∨ m = .executable) ∧ b.length ≤ I.bounds.fileBytes then
      some (match readPackageJson I.bounds.jsonDepth b with
        | .present s => .present q s
        | .absent => .absent q
        | .failed st => .failed q st)
    else some (.notRegular q)
  | some .unreadable => some (.notRegular q)
  | none => if inFolder I q then some (.notRegular q) else none

/-- THE WALK (G2): a source path with a `node_modules` segment reads `nodeModules`; else the first candidate of the
chain that the walk reads anything at decides; none to the root reads `noneToRoot`. -/
noncomputable def nearestReading (I : Input) (p : Path) : TypeReading :=
  if (segments p).contains nodeModulesName then .nodeModules
  else ((chain p).findSome? (readAt I)).getD .noneToRoot

/-! ## TsIngest's parameter from the table -/

/-- The facts the kernel computes that stay parameters, as functions of the input and the path (the release's two
values and the start are of the whole input). The reading of the nearest `package.json` is not one of them: it is
`nearestReading`, computed here from the input. -/
structure Facts where
  form : Input → Path → ModuleForm
  annex : Input → Path → AnnexB
  detects : Input → Tri
  strips : Input → Tri
  start : Input → StartShows

/-- The table at a path with one of the eight suffixes. -/
noncomputable def Facts.outcome (F : Facts) (I : Input) (p : Path) (x : Suffix) : GoalOutcome :=
  goalOf x (nearestReading I p) (F.form I p) (F.annex I p) (F.detects I) (F.strips I) (F.start I)

/-- TsIngest's goal parameter: a path without one of the eight suffixes has no goal case (TsIngest asks a goal only
of a source file); a case lists the file; a decided goal, either one, is no case. -/
noncomputable def goalFn (F : Facts) : GoalFn G := fun I p =>
  match Suffix.ofPath p with
  | none => none
  | some x =>
    match F.outcome I p x with
    | .case c => some c
    | .decided _ => none

/-! ## Theorems -/

/-- The suffixes' bytes are TsIngest's table's, in its order. -/
theorem suffix_bytes_table : Suffix.all.map Suffix.bytes = suffixTable.map Prod.fst := rfl

/-- Each suffix's kind is TsIngest's table's for its bytes. -/
theorem suffix_kind_table (s : Suffix) : List.lookup s.bytes suffixTable = some s.kind := by
  cases s <;> rfl

/-- The bytes name their suffix back. -/
theorem suffix_ofBytes_bytes (s : Suffix) : Suffix.ofBytes s.bytes = some s := by
  cases s <;> rfl

/-- A suffix found by bytes has those bytes. -/
theorem suffix_ofBytes_some (x : Path) (s : Suffix) (h : Suffix.ofBytes x = some s) : s.bytes = x := by
  unfold Suffix.ofBytes at h
  have hm := List.find?_some h
  simpa using hm

/-- A path's suffix, where it is one of the eight, is the one TsIngest's `scriptKind` reads. -/
theorem suffix_ofPath_kind (p : Path) (s : Suffix) (h : Suffix.ofPath p = some s) :
    scriptKind p = some s.kind := by
  unfold Suffix.ofPath at h
  unfold scriptKind
  cases hs : suffix p with
  | none => rw [hs] at h; cases h
  | some x =>
    rw [hs] at h
    have hb := suffix_ofBytes_some x s h
    subst hb
    exact suffix_kind_table s

/-- (a) TOTALITY. `goalOf` is a total function by construction (a structural match on finite types, every arm
written; Lean accepts no partial `def` here), so every argument list has exactly one outcome, and it is decided or a
case. -/
theorem goalOf_total (sfx : Suffix) (r : TypeReading) (m : ModuleForm) (a : AnnexB) (det str : Tri)
    (st : StartShows) :
    (∃ g : Goal, goalOf sfx r m a det str st = .decided g) ∨
      (∃ c : GoalCase G, goalOf sfx r m a det str st = .case c) := by
  cases goalOf sfx r m a det str st with
  | decided g => exact Or.inl ⟨g, rfl⟩
  | case c => exact Or.inr ⟨c, rfl⟩

theorem annexArm_decided (a : AnnexB) (o : GoalOutcome) (g : Goal) (h : annexArm a o = .decided g) :
    o = .decided g ∧ (g = .script → a = .none) := by
  cases a with
  | none => exact ⟨by simpa [annexArm] using h, fun _ => rfl⟩
  | «at» off =>
    cases o with
    | decided g' =>
      cases g' with
      | script => simp [annexArm] at h
      | module =>
        simp only [annexArm] at h
        cases h
        exact ⟨rfl, (fun hg => by cases hg)⟩
    | case c => simp [annexArm] at h

theorem flagArm_decided (st : StartShows) (reach : Bool) (o : GoalOutcome) (g : Goal)
    (h : flagArm st reach o = .decided g) : o = .decided g ∧ (∀ f : Path, st = .flag f → reach = false) := by
  cases st with
  | none => exact ⟨by simpa [flagArm] using h, (fun _ hs => by cases hs)⟩
  | hook _ _ => exact ⟨by simpa [flagArm] using h, (fun _ hs => by cases hs)⟩
  | flag _ =>
    cases o with
    | decided g' =>
      cases reach with
      | false => exact ⟨by simpa [flagArm] using h, fun _ _ => rfl⟩
      | true => simp [flagArm] at h
    | case c => simp [flagArm] at h

/-- A decided outcome of the table is `core`'s, under no hook, with no flag reaching it, and with no Annex B lexeme
where it is script. -/
theorem goalOf_decided (sfx : Suffix) (r : TypeReading) (m : ModuleForm) (a : AnnexB) (det str : Tri)
    (st : StartShows) (g : Goal) (h : goalOf sfx r m a det str st = .decided g) :
    core sfx r m det str = .decided g ∧ (∀ (f : Path) (o : Option Nat), st ≠ .hook f o) ∧
      (∀ f : Path, st = .flag f → flagReaches sfx r = false) ∧ (g = .script → a = .none) := by
  cases st with
  | hook _ _ => simp [goalOf] at h
  | none =>
    simp only [goalOf] at h
    obtain ⟨h1, ha⟩ := annexArm_decided a _ g h
    obtain ⟨h2, _⟩ := flagArm_decided _ _ _ g h1
    exact ⟨h2, (fun _ _ hs => by cases hs), (fun _ hs => by cases hs), ha⟩
  | flag f0 =>
    simp only [goalOf] at h
    obtain ⟨h1, ha⟩ := annexArm_decided a _ g h
    obtain ⟨h2, hf⟩ := flagArm_decided _ _ _ g h1
    exact ⟨h2, (fun _ _ hs => by cases hs), hf, ha⟩

theorem byType_decided (r : TypeReading) (absentArm : GoalOutcome) (g : Goal)
    (h : byType r absentArm = .decided g) :
    (∃ pkg : Path, r = .present pkg moduleText ∧ g = .module) ∨
      (∃ pkg : Path, r = .present pkg commonjsText ∧ g = .script) ∨
      ((∃ pkg : Path, r = .absent pkg) ∧ absentArm = .decided g) := by
  cases r with
  | present pkg s =>
    simp only [byType] at h
    by_cases h1 : s = moduleText
    · subst h1
      simp at h
      exact Or.inl ⟨pkg, rfl, h.symm⟩
    · by_cases h2 : s = commonjsText
      · subst h2
        simp [h1] at h
        exact Or.inr (Or.inl ⟨pkg, rfl, h.symm⟩)
      · simp [h1, h2] at h
  | absent pkg => exact Or.inr (Or.inr ⟨⟨pkg, rfl⟩, h⟩)
  | failed pkg step => simp [byType] at h
  | notRegular pkg => simp [byType] at h
  | nodeModules => simp [byType] at h
  | noneToRoot => simp [byType] at h

theorem ambiguous_script (m : ModuleForm) (det : Tri) (h : ambiguous m det = .decided .script) :
    m = .none := by
  cases m with
  | none => rfl
  | sure k o => cases det <;> simp [ambiguous] at h
  | retry k o => simp [ambiguous] at h

theorem ambiguous_module (m : ModuleForm) (det : Tri) (h : ambiguous m det = .decided .module) :
    (∃ k : List Char, ∃ o : Nat, m = .sure k o) ∧ det = .yes := by
  cases m with
  | none => simp [ambiguous] at h
  | sure k o => cases det <;> simp [ambiguous] at h ⊢
  | retry k o => simp [ambiguous] at h

/-- `core` decides script only by a script suffix, a stated `commonjs`, or a type absent with no module form. -/
theorem core_script (sfx : Suffix) (r : TypeReading) (m : ModuleForm) (det str : Tri)
    (h : core sfx r m det str = .decided .script) :
    (sfx = .cjs ∨ (sfx = .cts ∧ str = .yes) ∨ (∃ pkg : Path, r = .present pkg commonjsText) ∨
      (sfx = .js ∧ (∃ pkg : Path, r = .absent pkg) ∧ m = .none)) ∧ (sfx = .ts → str = .yes) := by
  cases sfx with
  | cjs => exact ⟨Or.inl rfl, (fun hs => by cases hs)⟩
  | mjs => simp [core] at h
  | mts => cases r <;> cases str <;> simp [core] at h
  | cts => cases r <;> cases str <;> simp [core] at h ⊢
  | jsx => simp [core] at h
  | tsx => simp [core] at h
  | js =>
    simp only [core] at h
    refine ⟨?_, (fun hs => by cases hs)⟩
    rcases byType_decided r _ _ h with ⟨_, _, hg⟩ | ⟨_, hr, _⟩ | ⟨hr, ha⟩
    · cases hg
    · exact Or.inr (Or.inr (Or.inl ⟨_, hr⟩))
    · exact Or.inr (Or.inr (Or.inr ⟨rfl, hr, ambiguous_script m det ha⟩))
  | ts =>
    cases r with
    | nodeModules => simp [core] at h
    | present pkg s =>
      cases str with
      | yes =>
        simp only [core] at h
        refine ⟨?_, fun _ => rfl⟩
        rcases byType_decided _ _ _ h with ⟨_, _, hg⟩ | ⟨_, hr, _⟩ | ⟨⟨_, hr⟩, _⟩
        · cases hg
        · exact Or.inr (Or.inr (Or.inl ⟨_, hr⟩))
        · cases hr
      | no => simp [core] at h
      | unknown => simp [core] at h
    | absent pkg => cases str <;> simp [core, byType] at h
    | failed pkg step => cases str <;> simp [core, byType] at h
    | notRegular pkg => cases str <;> simp [core, byType] at h
    | noneToRoot => cases str <;> simp [core, byType] at h

/-- `core` decides module only by a module suffix, a stated `module`, or a sure form under Detects yes in a `.js`
file; a `.ts` or `.mts` file only under Strips yes. -/
theorem core_module (sfx : Suffix) (r : TypeReading) (m : ModuleForm) (det str : Tri)
    (h : core sfx r m det str = .decided .module) :
    (sfx = .mjs ∨ sfx = .mts ∨ (∃ pkg : Path, r = .present pkg moduleText) ∨
      (sfx = .js ∧ (∃ k : List Char, ∃ o : Nat, m = .sure k o) ∧ det = .yes)) ∧
      (sfx = .ts → str = .yes) ∧ (sfx = .mts → str = .yes) := by
  cases sfx with
  | mjs => exact ⟨Or.inl rfl, (fun hs => by cases hs), (fun hs => by cases hs)⟩
  | cjs => simp [core] at h
  | mts => cases r <;> cases str <;> simp [core] at h ⊢
  | cts => cases r <;> cases str <;> simp [core] at h
  | jsx => simp [core] at h
  | tsx => simp [core] at h
  | js =>
    simp only [core] at h
    refine ⟨?_, (fun hs => by cases hs), (fun hs => by cases hs)⟩
    rcases byType_decided r _ _ h with ⟨_, hr, _⟩ | ⟨_, _, hg⟩ | ⟨_, ha⟩
    · exact Or.inr (Or.inr (Or.inl ⟨_, hr⟩))
    · cases hg
    · exact Or.inr (Or.inr (Or.inr ⟨rfl, ambiguous_module m det ha⟩))
  | ts =>
    cases r with
    | nodeModules => simp [core] at h
    | present pkg s =>
      cases str with
      | yes =>
        simp only [core] at h
        refine ⟨?_, fun _ => rfl, (fun hs => by cases hs)⟩
        rcases byType_decided _ _ _ h with ⟨_, hr, _⟩ | ⟨_, _, hg⟩ | ⟨⟨_, hr⟩, _⟩
        · exact Or.inr (Or.inr (Or.inl ⟨_, hr⟩))
        · cases hg
        · cases hr
      | no => simp [core] at h
      | unknown => simp [core] at h
    | absent pkg => cases str <;> simp [core, byType] at h
    | failed pkg step => cases str <;> simp [core, byType] at h
    | notRegular pkg => cases str <;> simp [core, byType] at h
    | noneToRoot => cases str <;> simp [core, byType] at h

/-- (b) `script` is decided ONLY by a script suffix (`.cjs`; `.cts` under Strips yes), a stated `commonjs`, or no
stated type (`absent`, in a `.js` file) with ModuleForm `none`; and in each, only with AnnexB `none`; and a `.ts`
file (by a stated `commonjs`) only under Strips yes, the conjunct `module_only` has. -/
theorem script_only (sfx : Suffix) (r : TypeReading) (m : ModuleForm) (a : AnnexB) (det str : Tri)
    (st : StartShows) (h : goalOf sfx r m a det str st = .decided .script) :
    (sfx = .cjs ∨ (sfx = .cts ∧ str = .yes) ∨ (∃ pkg : Path, r = .present pkg commonjsText) ∨
      (sfx = .js ∧ (∃ pkg : Path, r = .absent pkg) ∧ m = .none)) ∧ a = .none ∧ (sfx = .ts → str = .yes) := by
  obtain ⟨hc, _, _, ha⟩ := goalOf_decided sfx r m a det str st .script h
  obtain ⟨h1, h2⟩ := core_script sfx r m det str hc
  exact ⟨h1, ha rfl, h2⟩

/-- (c) `module` is decided ONLY by a module suffix (`.mjs`; `.mts` under Strips yes), a stated `module` (in a `.ts`
file only under Strips yes), or a `sure` form under Detects `yes` in a `.js` file. A `.ts` file with no stated type
is never decided (theorem (f)), so the sure-form arm never decides a `.ts` file. -/
theorem module_only (sfx : Suffix) (r : TypeReading) (m : ModuleForm) (a : AnnexB) (det str : Tri)
    (st : StartShows) (h : goalOf sfx r m a det str st = .decided .module) :
    (sfx = .mjs ∨ sfx = .mts ∨ (∃ pkg : Path, r = .present pkg moduleText) ∨
      (sfx = .js ∧ (∃ k : List Char, ∃ o : Nat, m = .sure k o) ∧ det = .yes)) ∧
      (sfx = .ts → str = .yes) ∧ (sfx = .mts → str = .yes) := by
  obtain ⟨hc, _, _, _⟩ := goalOf_decided sfx r m a det str st .module h
  exact core_module sfx r m det str hc

/-- (d) A `.jsx` file is NEVER decided, a stated type included. -/
theorem jsx_never (r : TypeReading) (m : ModuleForm) (a : AnnexB) (det str : Tri) (st : StartShows) (g : Goal) :
    goalOf .jsx r m a det str st ≠ .decided g := by
  intro h
  obtain ⟨hc, _, _, _⟩ := goalOf_decided .jsx r m a det str st g h
  simp [core] at hc

/-- (d) A `.tsx` file is NEVER decided, a stated type included. -/
theorem tsx_never (r : TypeReading) (m : ModuleForm) (a : AnnexB) (det str : Tri) (st : StartShows) (g : Goal) :
    goalOf .tsx r m a det str st ≠ .decided g := by
  intro h
  obtain ⟨hc, _, _, _⟩ := goalOf_decided .tsx r m a det str st g h
  simp [core] at hc

/-- (e) A `retry` form (which by `ModuleForm` means no sure form) is never decided `module` by the ambiguous arm:
where a file with a retry form is decided module, it is by its suffix or a stated `module`, never by the form. -/
theorem retry_never_module (sfx : Suffix) (r : TypeReading) (k : List Char) (o : Nat) (a : AnnexB) (det str : Tri)
    (st : StartShows) (h : goalOf sfx r (.retry k o) a det str st = .decided .module) :
    sfx = .mjs ∨ sfx = .mts ∨ (∃ pkg : Path, r = .present pkg moduleText) := by
  obtain ⟨hm, _, _⟩ := module_only sfx r (.retry k o) a det str st h
  rcases hm with hs | hs | hr | ⟨_, ⟨k', o', ho⟩, _⟩
  · exact Or.inl hs
  · exact Or.inr (Or.inl hs)
  · exact Or.inr (Or.inr hr)
  · cases ho

/-- (e), as G3 words it: a `.js` file whose nearest `package.json` states no type, with a retry form, is never
decided `module`. -/
theorem retry_ambiguous_never_module (pkg : Path) (k : List Char) (o : Nat) (a : AnnexB) (det str : Tri)
    (st : StartShows) : goalOf .js (.absent pkg) (.retry k o) a det str st ≠ .decided .module := by
  intro h
  rcases retry_never_module .js (.absent pkg) k o a det str st h with hs | hs | ⟨_, hr⟩
  · cases hs
  · cases hs
  · cases hr

/-- (f) A `.ts` file with no stated type (its reading anything but `present` with `module` or `commonjs`) is never
decided. -/
theorem ts_untyped_never (r : TypeReading) (m : ModuleForm) (a : AnnexB) (det str : Tri) (st : StartShows)
    (g : Goal) (hr : ∀ pkg : Path, r ≠ .present pkg moduleText ∧ r ≠ .present pkg commonjsText) :
    goalOf .ts r m a det str st ≠ .decided g := by
  intro h
  obtain ⟨hc, _, _, _⟩ := goalOf_decided .ts r m a det str st g h
  cases g with
  | script =>
    rcases (core_script .ts r m det str hc).1 with hs | ⟨hs, _⟩ | ⟨pkg, hp⟩ | ⟨hs, _⟩
    · cases hs
    · cases hs
    · exact (hr pkg).2 hp
    · cases hs
  | module =>
    obtain ⟨hm, _, _⟩ := core_module .ts r m det str hc
    rcases hm with hs | hs | ⟨pkg, hp⟩ | ⟨hs, _⟩
    · cases hs
    · cases hs
    · exact (hr pkg).1 hp
    · cases hs

/-- (g) Under `StartShows = hook` nothing is decided. -/
theorem hook_never (sfx : Suffix) (r : TypeReading) (m : ModuleForm) (a : AnnexB) (det str : Tri) (f : Path)
    (o : Option Nat) (g : Goal) : goalOf sfx r m a det str (.hook f o) ≠ .decided g := by
  intro h
  simp [goalOf] at h

/-- (g) Under `StartShows = flag` no TypeScript file (`.ts`, `.mts`, `.cts`, `.tsx`) is decided. -/
theorem flag_typescript_never (sfx : Suffix) (r : TypeReading) (m : ModuleForm) (a : AnnexB) (det str : Tri)
    (f : Path) (g : Goal) (hs : sfx = .ts ∨ sfx = .mts ∨ sfx = .cts ∨ sfx = .tsx) :
    goalOf sfx r m a det str (.flag f) ≠ .decided g := by
  intro h
  obtain ⟨_, _, hf, _⟩ := goalOf_decided sfx r m a det str (.flag f) g h
  have hfr := hf f rfl
  rcases hs with hs | hs | hs | hs <;> subst hs <;> simp [flagReaches] at hfr

/-- (g) Under `StartShows = flag` no ambiguous file (a `.js` file whose nearest `package.json` states no type) is
decided. -/
theorem flag_ambiguous_never (pkg : Path) (m : ModuleForm) (a : AnnexB) (det str : Tri) (f : Path) (g : Goal) :
    goalOf .js (.absent pkg) m a det str (.flag f) ≠ .decided g := by
  intro h
  obtain ⟨_, _, hf, _⟩ := goalOf_decided .js (.absent pkg) m a det str (.flag f) g h
  simp [flagReaches] at hf

/-- (g), the other half of G8 (a): a flag keeps every decision it does not reach (a decisive `.mjs` or `.cjs`
suffix, a `.js` file under a stated type). -/
theorem flag_keeps (sfx : Suffix) (r : TypeReading) (m : ModuleForm) (a : AnnexB) (det str : Tri)
    (f : Path) (hr : flagReaches sfx r = false) :
    goalOf sfx r m a det str (.flag f) = goalOf sfx r m a det str .none := by
  simp [goalOf, flagArm, hr]
  cases core sfx r m det str <;> simp

/-! ## Theorems: the walk (G2) -/

/-- Skipping candidates the walk reads nothing at. -/
theorem findSome_skip {α β : Type} (f : α → Option β) (pre rest : List α) (h : ∀ x ∈ pre, f x = none) :
    (pre ++ rest).findSome? f = rest.findSome? f := by
  induction pre with
  | nil => rfl
  | cons x xs ih =>
    have hx : f x = none := h x (List.mem_cons_self ..)
    rw [List.cons_append, List.findSome?_cons, hx]
    exact ih (fun y hy => h y (List.mem_cons_of_mem _ hy))

/-- Two functions equal on a list find the same. -/
theorem findSome_congr {α β : Type} (f g : α → Option β) (l : List α) (h : ∀ x ∈ l, f x = g x) :
    l.findSome? f = l.findSome? g := by
  induction l with
  | nil => rfl
  | cons x xs ih =>
    rw [List.findSome?_cons, List.findSome?_cons, h x (List.mem_cons_self ..)]
    rw [ih (fun y hy => h y (List.mem_cons_of_mem _ hy))]

/-- THE WALK (1) THE NEAREST FOLDER'S `package.json` IS THE ONE READ: where the source path has no `node_modules` segment
and the walk reads nothing at every candidate nearer than `q`, the reading is what it reads at `q`. -/
theorem nearestReading_nearest (I : Input) (p : Path) (pre post : List Path) (q : Path) (r : TypeReading)
    (hn : (segments p).contains nodeModulesName = false) (hc : chain p = pre ++ q :: post)
    (hpre : ∀ q' ∈ pre, readAt I q' = none) (hq : readAt I q = some r) : nearestReading I p = r := by
  unfold nearestReading
  rw [hn, hc, findSome_skip _ pre _ hpre, List.findSome?_cons, hq]
  rfl

/-- THE WALK (2) A `package.json` IN NO FOLDER ON THE FILE'S OWN CHAIN NEVER CHANGES THE READING: two inputs with the same
bounds that hold the same entry, the same folder or none, and the same fault of form, at every candidate of the
path's chain read the same, whatever either holds anywhere else. -/
theorem nearestReading_off_chain (I J : Input) (p : Path) (hb : I.bounds = J.bounds)
    (he : ∀ q ∈ chain p, I.entry q = J.entry q) (hf : ∀ q ∈ chain p, inFolder I q = inFolder J q)
    (hp : ∀ q ∈ chain p, pathFault I q = pathFault J q) :
    nearestReading I p = nearestReading J p := by
  unfold nearestReading
  have h : ∀ q ∈ chain p, readAt I q = readAt J q := by
    intro q hq
    unfold readAt
    rw [he q hq, hf q hq, hp q hq, hb]
  rw [findSome_congr _ _ _ h]

/-- THE WALK (3) `present s` ONLY WHERE TsIngest'S OWN READING OF THAT ENTRY'S BYTES IS `present s`: the entry at the
path the reading names is a file of a regular mode within the bound for one file, that path has no fault of form
(TsIngest's `pathFault`), and `readPackageJson` of its bytes is `present s`. -/
theorem nearestReading_present (I : Input) (p q : Path) (s : List Char) (h : nearestReading I p = .present q s) :
    ∃ m b r, I.entry q = some (.file m b r) ∧ pathFault I q = none ∧ (m = .regular ∨ m = .executable) ∧
      b.length ≤ I.bounds.fileBytes ∧ readPackageJson I.bounds.jsonDepth b = .present s := by
  unfold nearestReading at h
  split at h
  · cases h
  · cases hfs : (chain p).findSome? (readAt I) with
    | none => rw [hfs] at h; cases h
    | some r =>
      rw [hfs] at h
      simp only [Option.getD_some] at h
      subst h
      obtain ⟨x, _, hx⟩ := List.exists_of_findSome?_eq_some hfs
      unfold readAt at hx
      split at hx
      · rename_i m b rs he
        split at hx
        · rename_i hm
          cases ho : readPackageJson I.bounds.jsonDepth b with
          | present s' =>
            rw [ho] at hx
            simp only [Option.some.injEq, TypeReading.present.injEq] at hx
            obtain ⟨rfl, rfl⟩ := hx
            exact ⟨m, b, rs, he, hm.1, hm.2.1, hm.2.2, ho⟩
          | absent => rw [ho] at hx; cases hx
          | failed st => rw [ho] at hx; cases hx
        · cases hx
      · cases hx
      · split at hx <;> cases hx

/-- THE WALK (4) A CANDIDATE WHOSE OWN PATH HAS A FAULT OF FORM IS NOT READ: where the input holds an entry at a
candidate and TsIngest's `pathFault` gives a fault for that path (it is listed by reason 1), the walk reads
`notRegular` there, whatever its bytes. -/
theorem readAt_fault (I : Input) (q : Path) (e : Entry) (f : PathFault) (he : I.entry q = some e)
    (hf : pathFault I q = some f) : readAt I q = some (.notRegular q) := by
  unfold readAt
  rw [he]
  cases e with
  | file m b r => simp [hf]
  | unreadable => rfl

/-- TsIngest's parameter gives a case exactly where the table gives one, at a path with one of the eight suffixes. -/
theorem goalFn_some (F : Facts) (I : Input) (p : Path) (c : GoalCase G) :
    goalFn F I p = some c ↔ ∃ x : Suffix, Suffix.ofPath p = some x ∧ F.outcome I p x = .case c := by
  unfold goalFn
  constructor
  · intro h
    cases hx : Suffix.ofPath p with
    | none => simp [hx] at h
    | some x =>
      simp only [hx] at h
      cases ho : F.outcome I p x with
      | case c' =>
        simp only [ho, Option.some.injEq] at h
        exact ⟨x, rfl, by rw [ho, h]⟩
      | decided g => simp [ho] at h
  · rintro ⟨x, hx, ho⟩
    rw [hx]
    simp only [ho]

/-- A decided goal, either one, is no case in TsIngest's parameter. -/
theorem goalFn_decided (F : Facts) (I : Input) (p : Path) (x : Suffix) (g : Goal) (hx : Suffix.ofPath p = some x)
    (ho : F.outcome I p x = .decided g) : goalFn F I p = none := by
  unfold goalFn
  rw [hx]
  simp only [ho]

end Assure.TsGoal
