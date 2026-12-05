import grammar.Utf8
import grammar.K1JsonRfc

/-! What the reading of a snapshot of JavaScript and TypeScript files says of every path, wherever that does not turn
on whether a file is a module: paths and suffixes, the three lists, the reasons, text, lines and
spans, the reading of a `package.json`, and the whole-input stop. The standards: The Unicode Standard, Version 16.0.0,
§3.9 (UTF-8, through `Assure.Utf8`); ECMA-262, the clause Line Terminators (the four terminators, and a carriage
return directly followed by a line feed as one); RFC 8259 (JSON, through `Assure.K1Json.Rfc`). The
module goal is a parameter, a function from an input and a path to an optional goal case, and every theorem here holds
for every such function. The six bounds are parameters too: no number here is a bound. -/

namespace Assure.TsIngest

open Assure.Utf8

/-! ## The input -/

/-- Bytes, and a path, are lists of bytes. -/
abbrev Bytes := List UInt8

/-- A path is a list of bytes. -/
abbrev Path := List UInt8

/-- A mode is one of three: regular, regular and executable, any other. -/
inductive FileMode where
  | regular
  | executable
  | other
  deriving DecidableEq, Repr

/-- What the snapshot document holds of the compiler's parse of a file: the syntactic diagnostics of category
Error, each a code and an offset; the offsets of the nodes that carry the error mark; the offsets of the missing
nodes; the compiler's line starts; the tree's depth; and every position the tree holds. -/
structure ParseRecord where
  diagnostics : List (Nat × Nat)
  errorMarks : List Nat
  missingNodes : List Nat
  lineStarts : List Nat
  depth : Nat
  positions : List Nat
  deriving DecidableEq, Repr

/-- A parse record's place in its entry, first or second. A record carries no label and names no goal. -/
inductive Place where
  | first
  | second
  deriving DecidableEq, Repr

/-- An entry's parse records: none, one, or two in order; the type has exactly those three cases. -/
inductive Records where
  | zero
  | one (r : ParseRecord)
  | two (r1 r2 : ParseRecord)
  deriving DecidableEq, Repr

/-- The record at a place, where the entry holds one there. -/
def Records.atPlace : Records → Place → Option ParseRecord
  | .one r, .first => some r
  | .two r _, .first => some r
  | .two _ r, .second => some r
  | _, _ => none

/-- An entry is either unreadable, or a mode with the file's bytes and its parse records: none, one, or two in
order. -/
inductive Entry where
  | unreadable
  | file (mode : FileMode) (bytes : Bytes) (records : Records)
  deriving DecidableEq, Repr

/-- The six bounds, parameters and never numbers of this part:
bytes of a path; bytes of one file; depth of a tree;
depth of nesting in a `package.json`; count of files;
bytes in all. -/
structure Bounds where
  pathBytes : Nat
  fileBytes : Nat
  treeDepth : Nat
  jsonDepth : Nat
  fileCount : Nat
  totalBytes : Nat
  deriving DecidableEq, Repr

/-- An input is a finite list of paths with their entries, no path twice, and the six bounds. -/
structure Input where
  entries : List (Path × Entry)
  nodup : (entries.map Prod.fst).Nodup
  bounds : Bounds

/-- The paths of an input. -/
def Input.paths (I : Input) : List Path := I.entries.map Prod.fst

/-- The entry an input holds for a path. -/
def Input.entry (I : Input) (p : Path) : Option Entry := List.lookup p I.entries

/-! ## Paths -/

/-- A path's segments, the bytes between its `/` bytes (0x2F); an empty path is one empty segment. -/
def segments (p : Path) : List Path := p.splitOn 0x2F

/-- A segment that is empty, `.` or `..`. -/
def IsBadSegment (s : Path) : Prop := s = [] ∨ s = [0x2E] ∨ s = [0x2E, 0x2E]

/-- The seven faults of form of a path, in the order in which the first of two that apply is given. -/
inductive PathFault where
  | tooLong
  | absolute
  | badSegment
  | nul
  | backslash
  | notUtf8
  | prefixOfOther
  deriving DecidableEq, Repr

/-- The path is a proper prefix, ending at a segment, of another path of the input. -/
def IsSegmentPrefixOf (p q : Path) : Prop := ∃ rest, q = p ++ 0x2F :: rest

/-- Case by case, each in its own words. -/
def FaultHolds (I : Input) (p : Path) : PathFault → Prop
  | .tooLong => I.bounds.pathBytes < p.length
  | .absolute => p.head? = some 0x2F
  | .badSegment => ∃ s ∈ segments p, IsBadSegment s
  | .nul => (0 : UInt8) ∈ p
  | .backslash => (0x5C : UInt8) ∈ p
  | .notUtf8 => ¬ WellFormed p
  | .prefixOfOther => ∃ q ∈ I.paths, IsSegmentPrefixOf p q

/-- The order of the seven faults of form. -/
def PathFault.order : PathFault → Nat
  | .tooLong => 1
  | .absolute => 2
  | .badSegment => 3
  | .nul => 4
  | .backslash => 5
  | .notUtf8 => 6
  | .prefixOfOther => 7

/-- The path's FIRST fault of form is `f`: the fault holds, and no fault earlier in the order holds. -/
def FirstFault (I : Input) (p : Path) (f : PathFault) : Prop :=
  FaultHolds I p f ∧ ∀ f', f'.order < f.order → ¬ FaultHolds I p f'

open Classical in
/-- The path's fault of form, or none; where two apply, the first in the order. Bytes are compared as bytes:
nothing here folds letter case or normalises. -/
noncomputable def pathFault (I : Input) (p : Path) : Option PathFault :=
  if FaultHolds I p .tooLong then some .tooLong
  else if FaultHolds I p .absolute then some .absolute
  else if FaultHolds I p .badSegment then some .badSegment
  else if FaultHolds I p .nul then some .nul
  else if FaultHolds I p .backslash then some .backslash
  else if FaultHolds I p .notUtf8 then some .notUtf8
  else if FaultHolds I p .prefixOfOther then some .prefixOfOther
  else none

/-! ### Theorems: paths -/

theorem pathFault_forall (Q : PathFault → Prop) :
    (∀ f, Q f) ↔
      Q .tooLong ∧ Q .absolute ∧ Q .badSegment ∧ Q .nul ∧ Q .backslash ∧ Q .notUtf8 ∧ Q .prefixOfOther := by
  constructor
  · intro h; exact ⟨h _, h _, h _, h _, h _, h _, h _⟩
  · intro ⟨h0, h1, h2, h3, h4, h5, h6⟩ f; cases f <;> assumption

theorem pathFault_spec (I : Input) (p : Path) (f : PathFault) :
    pathFault I p = some f ↔ FaultHolds I p f ∧ ∀ f', f'.order < f.order → ¬ FaultHolds I p f' := by
  unfold pathFault
  rw [pathFault_forall (fun f' => f'.order < f.order → ¬ FaultHolds I p f')]
  by_cases h0 : FaultHolds I p .tooLong <;>
    by_cases h1 : FaultHolds I p .absolute <;> by_cases h2 : FaultHolds I p .badSegment <;>
    by_cases h3 : FaultHolds I p .nul <;> by_cases h4 : FaultHolds I p .backslash <;>
    by_cases h5 : FaultHolds I p .notUtf8 <;> by_cases h6 : FaultHolds I p .prefixOfOther <;>
    cases f <;> simp [h0, h1, h2, h3, h4, h5, h6, PathFault.order]

theorem pathFault_none (I : Input) (p : Path) : pathFault I p = none ↔ ∀ f, ¬ FaultHolds I p f := by
  unfold pathFault
  rw [pathFault_forall (fun f => ¬ FaultHolds I p f)]
  by_cases h0 : FaultHolds I p .tooLong <;>
    by_cases h1 : FaultHolds I p .absolute <;> by_cases h2 : FaultHolds I p .badSegment <;>
    by_cases h3 : FaultHolds I p .nul <;> by_cases h4 : FaultHolds I p .backslash <;>
    by_cases h5 : FaultHolds I p .notUtf8 <;> by_cases h6 : FaultHolds I p .prefixOfOther <;>
    simp [h0, h1, h2, h3, h4, h5, h6]

theorem pathFault_empty (I : Input) : pathFault I [] = some .badSegment := by
  have h0 : ¬ FaultHolds I [] .tooLong := by simp [FaultHolds]
  have h1 : ¬ FaultHolds I [] .absolute := by simp [FaultHolds]
  have h2 : FaultHolds I [] .badSegment := ⟨[], by decide, Or.inl rfl⟩
  unfold pathFault
  simp only [h0, h1, h2, ite_false, ite_true]

theorem firstFault_tooLong (I : Input) (p : Path) :
    FirstFault I p .tooLong ↔ I.bounds.pathBytes < p.length := by
  constructor
  · intro h; exact h.1
  · intro h; refine ⟨h, fun f' hlt => ?_⟩; cases f' <;> simp [PathFault.order] at hlt

theorem pathFault_tooLong (I : Input) (p : Path) :
    pathFault I p = some .tooLong ↔ I.bounds.pathBytes < p.length := by
  rw [pathFault_spec]; exact firstFault_tooLong I p

theorem pathFault_order_injective (a b : PathFault) (h : a.order = b.order) : a = b := by
  cases a <;> cases b <;> simp_all [PathFault.order]

/-! ## Suffixes -/

/-- The last segment of a path. -/
def lastSegment (p : Path) : Path := (segments p).getLast?.getD []

/-- `x` is the suffix of `p` where it is the part of the last segment from that segment's
last `.`, and that `.` is not the segment's first byte. -/
def IsSuffix (p x : Path) : Prop :=
  ∃ pre rest, lastSegment p = pre ++ x ∧ x = 0x2E :: rest ∧ pre ≠ [] ∧ (0x2E : UInt8) ∉ rest

/-- The suffix of a segment, by the last `.` from the right. -/
def suffixOfSegment (s : Path) : Option Path :=
  let k := s.reverse.takeWhile (· ≠ 0x2E)
  if k.length + 1 < s.length then some (0x2E :: k.reverse) else none

/-- The suffix of a path. -/
def suffix (p : Path) : Option Path := suffixOfSegment (lastSegment p)

/-- The four script kinds. -/
inductive ScriptKind where
  | ts
  | tsx
  | js
  | jsx
  deriving DecidableEq, Repr

/-- The closed table of the eight suffixes, as bytes, and their script kinds: `.ts .mts .cts` are TS, `.tsx`
TSX, `.js .mjs .cjs` JS, `.jsx` JSX. -/
def suffixTable : List (Path × ScriptKind) :=
  [([0x2E, 0x74, 0x73], .ts), ([0x2E, 0x74, 0x73, 0x78], .tsx), ([0x2E, 0x6D, 0x74, 0x73], .ts),
   ([0x2E, 0x63, 0x74, 0x73], .ts), ([0x2E, 0x6A, 0x73], .js), ([0x2E, 0x6A, 0x73, 0x78], .jsx),
   ([0x2E, 0x6D, 0x6A, 0x73], .js), ([0x2E, 0x63, 0x6A, 0x73], .js)]

/-- The script kind a path's suffix names, where it is one of the eight. -/
def scriptKind (p : Path) : Option ScriptKind := (suffix p).bind (fun x => List.lookup x suffixTable)

/-- The path has one of the eight suffixes. -/
def HasSourceSuffix (p : Path) : Prop := ∃ x k, IsSuffix p x ∧ (x, k) ∈ suffixTable

/-- A last segment ending in `.d.ts`, `.d.mts` or `.d.cts` marks a declaration file. -/
def IsDeclaration (p : Path) : Prop :=
  ∃ pre, lastSegment p = pre ++ [0x2E, 0x64, 0x2E, 0x74, 0x73] ∨
    lastSegment p = pre ++ [0x2E, 0x64, 0x2E, 0x6D, 0x74, 0x73] ∨
    lastSegment p = pre ++ [0x2E, 0x64, 0x2E, 0x63, 0x74, 0x73]

/-! ### Theorems: suffixes -/

theorem split_at_first (a : UInt8) : ∀ (l1 l2 m1 m2 : List UInt8), a ∉ l1 → a ∉ l2 →
    l1 ++ a :: m1 = l2 ++ a :: m2 → l1 = l2
  | [], [], _, _, _, _, _ => rfl
  | [], b :: l2, _, _, _, h2, h => by
    simp only [List.nil_append, List.cons_append, List.cons.injEq] at h
    exact absurd (h.1 ▸ List.mem_cons_self) h2
  | b :: l1, [], _, _, h1, _, h => by
    simp only [List.nil_append, List.cons_append, List.cons.injEq] at h
    exact absurd (h.1.symm ▸ List.mem_cons_self) h1
  | b :: l1, c :: l2, m1, m2, h1, h2, h => by
    simp only [List.cons_append, List.cons.injEq] at h
    rw [h.1, split_at_first a l1 l2 m1 m2 (fun hm => h1 (List.mem_cons_of_mem _ hm))
      (fun hm => h2 (List.mem_cons_of_mem _ hm)) h.2]

theorem suffix_unique (p x y : Path) (hx : IsSuffix p x) (hy : IsSuffix p y) : x = y := by
  obtain ⟨pre, rest, h1, rfl, _, h4⟩ := hx
  obtain ⟨pre', rest', h1', rfl, _, h4'⟩ := hy
  have e : rest.reverse ++ 0x2E :: pre.reverse = rest'.reverse ++ 0x2E :: pre'.reverse := by
    have := congrArg List.reverse (h1.symm.trans h1')
    simpa using this
  have := split_at_first 0x2E _ _ _ _ (by simpa using h4) (by simpa using h4') e
  rw [List.reverse_inj] at this
  rw [this]

theorem takeWhile_all (q : UInt8 → Bool) (l : List UInt8) : ∀ a ∈ l.takeWhile q, q a = true := by
  induction l with
  | nil => simp
  | cons b l ih =>
    intro a ha
    rw [List.takeWhile_cons] at ha
    split at ha
    · simp only [List.mem_cons] at ha
      rcases ha with rfl | ha
      · assumption
      · exact ih a ha
    · simp at ha

theorem suffixOfSegment_spec (s x : Path) :
    suffixOfSegment s = some x ↔
      ∃ pre rest, s = pre ++ x ∧ x = 0x2E :: rest ∧ pre ≠ [] ∧ (0x2E : UInt8) ∉ rest := by
  unfold suffixOfSegment
  constructor
  · intro h
    dsimp only at h
    split at h
    · rename_i hlen
      simp only [Option.some.injEq] at h
      subst h
      have hsplit := (List.takeWhile_append_dropWhile (p := (· ≠ (0x2E : UInt8))) (l := s.reverse))
      generalize hk : s.reverse.takeWhile (· ≠ (0x2E : UInt8)) = k at hsplit hlen
      generalize hd : s.reverse.dropWhile (· ≠ (0x2E : UInt8)) = d at hsplit
      have hlen' : k.length + 1 < (k ++ d).length := by rw [hsplit, List.length_reverse]; exact hlen
      have hdne : d ≠ [] := by intro h0; subst h0; simp at hlen'; omega
      have hhead := List.head_dropWhile_not (fun a : UInt8 => decide (a ≠ 0x2E)) (l := s.reverse) (by rw [hd]; exact hdne)
      cases d with
      | nil => exact absurd rfl hdne
      | cons e d' =>
        have he : e = 0x2E := by
          simp only [hd, List.head_cons, decide_eq_false_iff_not, Decidable.not_not] at hhead
          exact hhead
        subst he
        have hd' : d' ≠ [] := by intro h0; subst h0; simp at hlen'
        refine ⟨d'.reverse, k.reverse, ?_, rfl, by simpa using hd', ?_⟩
        · have := congrArg List.reverse hsplit
          simp only [List.reverse_reverse, List.reverse_append, List.reverse_cons] at this
          rw [← this]; simp
        · intro hm
          have := takeWhile_all (fun a : UInt8 => decide (a ≠ 0x2E)) s.reverse 0x2E (by rw [hk]; simpa using hm)
          simp at this
    · cases h
  · rintro ⟨pre, rest, rfl, rfl, hpre, hrest⟩
    have hr : (pre ++ 0x2E :: rest).reverse = rest.reverse ++ 0x2E :: pre.reverse := by simp
    have ht : (pre ++ 0x2E :: rest).reverse.takeWhile (· ≠ (0x2E : UInt8)) = rest.reverse := by
      rw [hr, List.takeWhile_append_of_pos (fun a ha => by
        have : a ∈ rest := by simpa using ha
        simp only [decide_eq_true_eq]; intro h; subst h; exact hrest this)]
      simp
    rw [ht]
    have : rest.reverse.length + 1 < (pre ++ 0x2E :: rest).length := by
      have : pre.length ≠ 0 := by simpa using hpre
      simp; omega
    simp [hpre]

theorem suffix_spec (p x : Path) : suffix p = some x ↔ IsSuffix p x := by
  unfold suffix IsSuffix
  exact suffixOfSegment_spec _ _

theorem lookup_some_mem {β : Type} (a : Path) (b : β) : ∀ (l : List (Path × β)), List.lookup a l = some b → (a, b) ∈ l
  | [], h => by cases h
  | (c, d) :: l, h => by
    unfold List.lookup at h
    split at h
    · rename_i he
      simp only [Option.some.injEq] at h
      have : a = c := by simpa using he
      subst this; subst h; exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (lookup_some_mem a b l h)

theorem scriptKind_iff (p : Path) : HasSourceSuffix p ↔ ∃ k, scriptKind p = some k := by
  unfold HasSourceSuffix scriptKind
  constructor
  · rintro ⟨x, k, hs, hm⟩
    rw [(suffix_spec p x).2 hs]
    simp only [suffixTable, List.mem_cons, Prod.mk.injEq, List.not_mem_nil, or_false] at hm
    rcases hm with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ |
      ⟨rfl, rfl⟩ <;> exact ⟨_, rfl⟩
  · rintro ⟨k, hk⟩
    cases hs : suffix p with
    | none => rw [hs] at hk; cases hk
    | some x =>
      rw [hs] at hk
      exact ⟨x, k, (suffix_spec p x).1 hs, lookup_some_mem x k suffixTable hk⟩

theorem declaration_has_source_suffix (p : Path) (h : IsDeclaration p) : HasSourceSuffix p := by
  obtain ⟨pre, h | h | h⟩ := h
  · exact ⟨[0x2E, 0x74, 0x73], .ts, ⟨pre ++ [0x2E, 0x64], [0x74, 0x73], by rw [h]; simp, rfl, by simp,
      by decide⟩, by decide⟩
  · exact ⟨[0x2E, 0x6D, 0x74, 0x73], .ts, ⟨pre ++ [0x2E, 0x64], [0x6D, 0x74, 0x73], by rw [h]; simp, rfl,
      by simp, by decide⟩, by decide⟩
  · exact ⟨[0x2E, 0x63, 0x74, 0x73], .ts, ⟨pre ++ [0x2E, 0x64], [0x63, 0x74, 0x73], by rw [h]; simp, rfl,
      by simp, by decide⟩, by decide⟩

/-! ## Text -/

/-- (The Unicode Standard 16.0.0, §3.9 D92) `cs` is the text of the bytes: the list of scalar values whose UTF-8 forms, in
order and all of them, are the bytes. -/
def IsText (b : Bytes) (cs : List Nat) : Prop :=
  (∀ c ∈ cs, IsScalar c) ∧ (cs.map encode).flatten = b.map UInt8.toNat

open Classical in
/-- The text of a file's bytes, where they are well-formed UTF-8 (§3.9 D92): the one list of scalar values
whose UTF-8 forms the bytes are, every one of them, none removed, skipped or replaced, an initial U+FEFF included. -/
noncomputable def text (b : Bytes) : Option (List Nat) :=
  if h : WellFormed b then some (Classical.choose h) else none

/-- The rule for reason 5's offset, as its own definition: scanning from the head, where the bytes at the present
offset begin with the UTF-8 form of one scalar value of one, two, three or four bytes, step over it; the offset is
the first at which they do not, or the count of bytes. -/
inductive ScanStop : Bytes → Nat → Prop
  | stop {l : Bytes} : (∀ k, 1 ≤ k → k ≤ 4 → k ≤ l.length → ¬ EncodesChar (l.take k)) → ScanStop l 0
  | step {l : Bytes} {k p : Nat} : 1 ≤ k → k ≤ 4 → k ≤ l.length → EncodesChar (l.take k) →
      ScanStop (l.drop k) p → ScanStop l (k + p)

theorem scanStop_exists (l : Bytes) : ∃ p, ScanStop l p := by
  induction h : l.length using Nat.strongRecOn generalizing l with
  | _ n ih =>
    by_cases hk : ∃ k, 1 ≤ k ∧ k ≤ 4 ∧ k ≤ l.length ∧ EncodesChar (l.take k)
    · obtain ⟨k, h1, h4, hl, he⟩ := hk
      obtain ⟨p, hp⟩ := ih (l.drop k).length (by rw [List.length_drop]; omega) (l.drop k) rfl
      exact ⟨k + p, ScanStop.step h1 h4 hl he hp⟩
    · exact ⟨0, ScanStop.stop (fun k h1 h4 hl he => hk ⟨k, h1, h4, hl, he⟩)⟩

/-- Reason 5's offset, the scan's. -/
noncomputable def scanOffset (l : Bytes) : Nat := Classical.choose (scanStop_exists l)

/-! ### Theorems: text -/

theorem text_spec (b : Bytes) (cs : List Nat) : text b = some cs ↔ IsText b cs := by
  unfold text
  constructor
  · intro h
    by_cases hw : WellFormed b
    · simp only [hw, ↓reduceDIte, Option.some.injEq] at h
      subst h
      obtain ⟨h1, h2⟩ := Classical.choose_spec hw
      exact ⟨h1, h2.symm⟩
    · simp only [hw, ↓reduceDIte] at h
      cases h
  · intro ⟨h1, h2⟩
    have hw : WellFormed b := ⟨cs, h1, h2.symm⟩
    simp only [hw, ↓reduceDIte, Option.some.injEq]
    obtain ⟨k1, k2⟩ := Classical.choose_spec hw
    exact encodeAll_inj _ _ k1 h1 (by rw [← k2, h2])

theorem text_none_iff (b : Bytes) : text b = none ↔ ¬ WellFormed b := by
  unfold text
  by_cases hw : WellFormed b <;> simp [hw]

theorem text_keeps_bom (b : Bytes) (cs : List Nat) (h : text (0xEF :: 0xBB :: 0xBF :: b) = some cs) :
    cs.head? = some 0xFEFF := by
  obtain ⟨h1, h2⟩ := (text_spec _ cs).1 h
  cases cs with
  | nil => simp at h2
  | cons c cs =>
    have he : encode 0xFEFF = [0xEF, 0xBB, 0xBF] := by decide
    have hs : IsScalar 0xFEFF := by unfold IsScalar; omega
    simp only [List.map_cons, List.flatten_cons] at h2
    have h3 : encode c ++ (cs.map encode).flatten = encode 0xFEFF ++ b.map UInt8.toNat := by
      rw [h2, he]; rfl
    have := (encode_append_inj c 0xFEFF (h1 c (by simp)) hs _ _ h3).1
    simp [this]

/-- A well-formed non-empty list begins with one character of one to four bytes. -/
theorem wellFormed_first_char (m : Bytes) (hw : WellFormed m) (hne : m ≠ []) :
    ∃ k, 1 ≤ k ∧ k ≤ 4 ∧ k ≤ m.length ∧ EncodesChar (m.take k) := by
  obtain ⟨cs, hcs, he⟩ := hw
  cases cs with
  | nil =>
    simp only [List.map_nil, List.flatten_nil, List.map_eq_nil_iff] at he
    exact absurd he hne
  | cons c cs =>
    simp only [List.map_cons, List.flatten_cons] at he
    have hc := hcs c (by simp)
    have hl : (encode c).length ≤ m.length := by
      have := congrArg List.length he
      simp only [List.length_map, List.length_append] at this
      omega
    refine ⟨(encode c).length, ?_, ?_, hl, c, hc, ?_⟩
    · have := encode_ne_nil c
      cases h : encode c with
      | nil => exact absurd h this
      | cons _ _ => simp
    · rcases encode_cases c hc with ⟨_, h⟩ | ⟨_, _, h⟩ | ⟨_, _, h⟩ | ⟨_, _, h⟩ <;> rw [h] <;> simp
    · rw [List.map_take, he, List.take_left' rfl]

theorem scanStop_errorStart (l : Bytes) (p : Nat) (h : ScanStop l p) : IsErrorStart l p := by
  induction h with
  | @stop l hs =>
    refine ⟨Nat.zero_le _, by simpa using wellFormed_nil, fun q hq hql hw => ?_⟩
    have hne : l.take q ≠ [] := by
      intro h0
      have := congrArg List.length h0
      simp only [List.length_take, List.length_nil] at this
      omega
    obtain ⟨k, h1, h4, hk, he⟩ := wellFormed_first_char (l.take q) hw hne
    simp only [List.length_take] at hk
    rw [List.take_take, Nat.min_eq_left (by omega)] at he
    exact hs k h1 h4 (by omega) he
  | @step l k p h1 h4 hk he _ ih =>
    obtain ⟨ih1, ih2, ih3⟩ := ih
    have hdl : (l.drop k).length = l.length - k := by simp
    refine ⟨by omega, ?_, fun q hq hql hw => ?_⟩
    · rw [List.take_add, wellFormed_char_append _ _ he]
      exact ih2
    · have hq' : q = k + (q - k) := by omega
      rw [hq', List.take_add, wellFormed_char_append _ _ he] at hw
      exact ih3 (q - k) (by omega) (by omega) hw

theorem scanStop_iff (l : Bytes) (p : Nat) : ScanStop l p ↔ IsErrorStart l p := by
  constructor
  · exact scanStop_errorStart l p
  · intro h
    obtain ⟨p', hp'⟩ := scanStop_exists l
    have := errorStart_unique l p p' h (scanStop_errorStart l p' hp')
    rw [this]; exact hp'

theorem scanStop_only (l : Bytes) (p q : Nat) (hp : ScanStop l p) : IsErrorStart l q ↔ q = p := by
  constructor
  · intro hq; exact errorStart_unique l q p hq ((scanStop_iff l p).1 hp)
  · intro hq; rw [hq]; exact (scanStop_iff l p).1 hp

theorem scanStop_lt_iff (l : Bytes) (p : Nat) (hp : ScanStop l p) : p < l.length ↔ ¬ WellFormed l := by
  obtain ⟨h1, h2, h3⟩ := (scanStop_iff l p).1 hp
  constructor
  · intro hlt hw
    exact h3 l.length hlt (Nat.le_refl _) (by rw [List.take_length]; exact hw)
  · intro hw
    apply Nat.lt_of_le_of_ne h1
    intro heq
    rw [heq, List.take_length] at h2
    exact hw h2

theorem scanOffset_spec (l : Bytes) : ScanStop l (scanOffset l) := Classical.choose_spec (scanStop_exists l)

theorem scanOffset_iff (l : Bytes) (p : Nat) : scanOffset l = p ↔ ScanStop l p := by
  constructor
  · intro h; rw [← h]; exact scanOffset_spec l
  · intro hp
    exact ((scanStop_only l (scanOffset l) p (scanOffset_spec l)).1 ((scanStop_iff l p).1 hp)).symm

/-! ## Lines -/

/-- A scalar value's length in UTF-16 code units. -/
def u16 (c : Nat) : Nat := if c < 0x10000 then 1 else 2

/-- (ECMA-262, Line Terminators) The four line terminators: line feed, carriage return, U+2028, U+2029. -/
def IsTerminator (c : Nat) : Prop := c = 0x0A ∨ c = 0x0D ∨ c = 0x2028 ∨ c = 0x2029

/-- The line starts after the first, from code unit offset `pos`; a carriage return directly followed by a line
feed is one terminator. -/
def startsFrom (pos : Nat) : List Nat → List Nat
  | [] => []
  | 0x0D :: 0x0A :: rest => (pos + 2) :: startsFrom (pos + 2) rest
  | c :: rest =>
    if c = 0x0A ∨ c = 0x0D ∨ c = 0x2028 ∨ c = 0x2029 then (pos + u16 c) :: startsFrom (pos + u16 c) rest
    else startsFrom (pos + u16 c) rest

/-- The line starts of a text, in UTF-16 code units: 0, and the offset after each terminator. -/
def lineStarts (t : List Nat) : List Nat := 0 :: startsFrom 0 t

/-- The terminators of a text, so counted: a carriage return directly followed by a line feed is one. -/
def terminatorCount : List Nat → Nat
  | [] => 0
  | 0x0D :: 0x0A :: rest => 1 + terminatorCount rest
  | c :: rest => (if c = 0x0A ∨ c = 0x0D ∨ c = 0x2028 ∨ c = 0x2029 then 1 else 0) + terminatorCount rest

/-- The first index at which two lists of starts differ, a difference of length counted at the shorter list's
length; none where they are equal. -/
def firstDiff : List Nat → List Nat → Nat → Option Nat
  | [], [], _ => none
  | [], _ :: _, i => some i
  | _ :: _, [], i => some i
  | a :: as, b :: bs, i => if a = b then firstDiff as bs (i + 1) else some i

/-- The comparison of the text's line starts with the compiler's. -/
def compareStarts (ours theirs : List Nat) : Option Nat := firstDiff ours theirs 0

/-! ### Theorems: lines -/

theorem lineStarts_head (t : List Nat) : (lineStarts t).head? = some 0 := rfl

theorem u16_pos (c : Nat) : 1 ≤ u16 c := by unfold u16; split <;> omega

theorem startsFrom_gt (pos : Nat) (t : List Nat) :
    (∀ x ∈ startsFrom pos t, pos < x) ∧ (startsFrom pos t).Pairwise (· < ·) := by
  fun_induction startsFrom pos t with
  | case1 => simp
  | case2 pos rest ih =>
    obtain ⟨ih1, ih2⟩ := ih
    refine ⟨?_, ?_⟩
    · intro x hx
      simp only [List.mem_cons] at hx
      rcases hx with rfl | hx
      · omega
      · have := ih1 x hx; omega
    · exact List.Pairwise.cons (fun x hx => ih1 x hx) ih2
  | case3 pos c rest _ hc ih =>
    obtain ⟨ih1, ih2⟩ := ih
    have := u16_pos c
    refine ⟨?_, ?_⟩
    · intro x hx
      simp only [List.mem_cons] at hx
      rcases hx with rfl | hx
      · omega
      · have := ih1 x hx; omega
    · exact List.Pairwise.cons (fun x hx => ih1 x hx) ih2
  | case4 pos c rest _ hc ih =>
    obtain ⟨ih1, ih2⟩ := ih
    have := u16_pos c
    exact ⟨fun x hx => by have := ih1 x hx; omega, ih2⟩

theorem lineStarts_increasing (t : List Nat) : (lineStarts t).Pairwise (· < ·) := by
  obtain ⟨h1, h2⟩ := startsFrom_gt 0 t
  exact List.Pairwise.cons (fun x hx => h1 x hx) h2

theorem lineStarts_nil : lineStarts [] = [0] := rfl

theorem startsFrom_length (pos : Nat) (t : List Nat) : (startsFrom pos t).length = terminatorCount t := by
  fun_induction startsFrom pos t with
  | case1 => rfl
  | case2 pos rest ih => simp [terminatorCount, ih]; omega
  | case3 pos c rest h0 hc ih =>
    rw [terminatorCount.eq_3 c rest h0]
    simp [hc, ih]; omega
  | case4 pos c rest h0 hc ih =>
    rw [terminatorCount.eq_3 c rest h0]
    simp [hc, ih]

theorem lineStarts_length (t : List Nat) : (lineStarts t).length = terminatorCount t + 1 := by
  simp [lineStarts, startsFrom_length]

theorem firstDiff_none (a b : List Nat) (i : Nat) : firstDiff a b i = none ↔ a = b := by
  induction a generalizing b i with
  | nil => cases b <;> simp [firstDiff]
  | cons x xs ih =>
    cases b with
    | nil => simp [firstDiff]
    | cons y ys =>
      simp only [firstDiff]
      by_cases h : x = y
      · simp [h, ih]
      · simp [h]

theorem firstDiff_some (a b : List Nat) (i j : Nat) :
    firstDiff a b i = some j ↔ ∃ k, j = i + k ∧ a.take k = b.take k ∧ a[k]? ≠ b[k]? := by
  induction a generalizing b i with
  | nil =>
    cases b with
    | nil => simp [firstDiff]
    | cons y ys =>
      simp only [firstDiff, Option.some.injEq]
      constructor
      · intro h; exact ⟨0, by omega, by simp, by simp⟩
      · rintro ⟨k, hj, h1, h2⟩
        cases k with
        | zero => omega
        | succ k => simp at h1
  | cons x xs ih =>
    cases b with
    | nil =>
      simp only [firstDiff, Option.some.injEq]
      constructor
      · intro h; exact ⟨0, by omega, by simp, by simp⟩
      · rintro ⟨k, hj, h1, h2⟩
        cases k with
        | zero => omega
        | succ k => simp at h1
    | cons y ys =>
      simp only [firstDiff]
      by_cases h : x = y
      · subst h
        simp only [ite_true]
        rw [ih]
        constructor
        · rintro ⟨k, rfl, h1, h2⟩
          exact ⟨k + 1, by omega, by simp [h1], by simpa using h2⟩
        · rintro ⟨k, hj, h1, h2⟩
          cases k with
          | zero => simp at h2
          | succ k => exact ⟨k, by omega, by simpa using h1, by simpa using h2⟩
      · simp only [h, ite_false, Option.some.injEq]
        constructor
        · intro hj; exact ⟨0, by omega, by simp, by simp [h]⟩
        · rintro ⟨k, hj, h1, h2⟩
          cases k with
          | zero => omega
          | succ k => simp at h1; exact absurd h1.1 h

theorem compareStarts_none (a b : List Nat) : compareStarts a b = none ↔ a = b := firstDiff_none a b 0

theorem compareStarts_some (a b : List Nat) (i : Nat) :
    compareStarts a b = some i ↔ a.take i = b.take i ∧ a[i]? ≠ b[i]? := by
  unfold compareStarts
  rw [firstDiff_some]
  constructor
  · rintro ⟨k, rfl, h1, h2⟩; simpa using ⟨h1, h2⟩
  · intro ⟨h1, h2⟩; exact ⟨i, by omega, h1, h2⟩

/-! ## Spans -/

/-- A text's length in UTF-16 code units. -/
def u16Length (t : List Nat) : Nat := (t.map u16).sum

/-- The two cases in which an offset has no byte offset, told apart. -/
inductive NoByteOffset where
  | insideCharacter
  | pastEnd
  deriving DecidableEq, Repr

/-- The byte offset of code unit offset `n`: the length in bytes of the UTF-8 encoding of the scalar values the
text's first `n` code units make up; none inside one scalar value's two code units, or past the text's length. -/
def byteOffset : List Nat → Nat → Except NoByteOffset Nat
  | _, 0 => .ok 0
  | [], _ + 1 => .error .pastEnd
  | c :: rest, n + 1 =>
    if u16 c = 2 ∧ n = 0 then .error .insideCharacter
    else (byteOffset rest (n + 1 - u16 c)).map (· + (encode c).length)

/-! ### Theorems: spans -/

theorem u16Length_cons (c : Nat) (t : List Nat) : u16Length (c :: t) = u16 c + u16Length t := by
  simp [u16Length]

theorem u16_le_two (c : Nat) : u16 c ≤ 2 := by unfold u16; split <;> omega

theorem byteOffset_ok_iff (t : List Nat) (n o : Nat) :
    byteOffset t n = .ok o ↔
      ∃ k, k ≤ t.length ∧ u16Length (t.take k) = n ∧ o = ((t.take k).map encode).flatten.length := by
  induction t generalizing n o with
  | nil =>
    cases n with
    | zero =>
      simp only [byteOffset, Except.ok.injEq]
      constructor
      · intro h; exact ⟨0, by simp, by simp [u16Length], by subst h; simp⟩
      · rintro ⟨k, _, _, ho⟩; simp at ho; omega
    | succ n =>
      simp only [byteOffset]
      constructor
      · intro h; cases h
      · rintro ⟨k, _, hk, _⟩; simp [u16Length] at hk
  | cons c rest ih =>
    have hp := u16_pos c
    cases n with
    | zero =>
      simp only [byteOffset, Except.ok.injEq]
      constructor
      · intro h; exact ⟨0, by simp, by simp [u16Length], by subst h; simp⟩
      · rintro ⟨k, _, hk, ho⟩
        cases k with
        | zero => simp at ho; omega
        | succ k => simp only [List.take_succ_cons, u16Length_cons] at hk; omega
    | succ n =>
      simp only [byteOffset]
      by_cases hc : u16 c = 2 ∧ n = 0
      · simp only [hc, and_self, ite_true]
        constructor
        · intro h; cases h
        · rintro ⟨k, _, hk, _⟩
          cases k with
          | zero => simp [u16Length] at hk
          | succ k => simp only [List.take_succ_cons, u16Length_cons] at hk; omega
      · simp only [hc, ite_false]
        have hge : u16 c ≤ n + 1 := by have := u16_le_two c; omega
        cases hr : byteOffset rest (n + 1 - u16 c) with
        | error e =>
          simp only [Except.map]
          constructor
          · intro h; cases h
          · rintro ⟨k, hk1, hk, ho⟩
            cases k with
            | zero => simp [u16Length] at hk
            | succ k =>
              simp only [List.take_succ_cons, u16Length_cons] at hk
              have := (ih (n + 1 - u16 c) (((rest.take k).map encode).flatten.length)).2
                ⟨k, by simp at hk1; omega, by omega, rfl⟩
              rw [hr] at this; cases this
        | ok o' =>
          simp only [Except.map, Except.ok.injEq]
          have ho' := (ih (n + 1 - u16 c) o').1 hr
          obtain ⟨k', hk1, hk2, hk3⟩ := ho'
          constructor
          · intro h
            refine ⟨k' + 1, by simp; omega, ?_, ?_⟩
            · simp only [List.take_succ_cons, u16Length_cons]; omega
            · simp only [List.take_succ_cons, List.map_cons, List.flatten_cons, List.length_append]; omega
          · rintro ⟨k, hk1', hk, ho⟩
            cases k with
            | zero => simp [u16Length] at hk
            | succ k =>
              simp only [List.take_succ_cons, u16Length_cons] at hk
              have := (ih (n + 1 - u16 c) (((rest.take k).map encode).flatten.length)).2
                ⟨k, by simp at hk1'; omega, by omega, rfl⟩
              rw [hr, Except.ok.injEq] at this
              simp only [List.take_succ_cons, List.map_cons, List.flatten_cons, List.length_append] at ho
              omega

theorem byteOffset_pastEnd_iff (t : List Nat) (n : Nat) :
    byteOffset t n = .error .pastEnd ↔ u16Length t < n := by
  induction t generalizing n with
  | nil => cases n <;> simp [byteOffset, u16Length]
  | cons c rest ih =>
    have hp := u16_pos c
    have h2 := u16_le_two c
    cases n with
    | zero => simp [byteOffset, u16Length_cons]
    | succ n =>
      simp only [byteOffset, u16Length_cons]
      by_cases hc : u16 c = 2 ∧ n = 0
      · simp only [hc, and_self, ite_true]
        constructor
        · intro h; cases h
        · intro h; omega
      · simp only [hc, ite_false]
        have := ih (n + 1 - u16 c)
        cases hr : byteOffset rest (n + 1 - u16 c) with
        | error e =>
          rw [hr] at this
          simp only [Except.map, Except.error.injEq] at this ⊢
          rw [this]; omega
        | ok o' =>
          rw [hr] at this
          simp only [Except.map]
          constructor
          · intro h; cases h
          · intro h
            have := this.2 (by omega)
            cases this

theorem byteOffset_inside_iff (t : List Nat) (n : Nat) :
    byteOffset t n = .error .insideCharacter ↔
      n ≤ u16Length t ∧ ¬ ∃ k, k ≤ t.length ∧ u16Length (t.take k) = n := by
  have hok := fun o => byteOffset_ok_iff t n o
  have hpe := byteOffset_pastEnd_iff t n
  cases h : byteOffset t n with
  | ok o =>
    rw [h] at hok
    constructor
    · intro h'; cases h'
    · rintro ⟨_, hn⟩
      obtain ⟨k, hk1, hk2, _⟩ := (hok o).1 rfl
      exact absurd ⟨k, hk1, hk2⟩ hn
  | error e =>
    rw [h] at hok hpe
    cases e with
    | insideCharacter =>
      simp only [true_iff]
      refine ⟨Nat.le_of_not_lt (fun hlt => by have := hpe.2 hlt; cases this), ?_⟩
      rintro ⟨k, hk1, hk2⟩
      have := (hok _).2 ⟨k, hk1, hk2, rfl⟩
      cases this
    | pastEnd =>
      have := hpe.1 rfl
      constructor
      · intro h'; cases h'
      · intro ⟨hle, _⟩; omega

theorem byteOffset_zero (t : List Nat) : byteOffset t 0 = .ok 0 := by
  cases t <;> rfl

theorem byteOffset_end (b : Bytes) (t : List Nat) (h : text b = some t) :
    byteOffset t (u16Length t) = .ok b.length := by
  obtain ⟨_, h2⟩ := (text_spec b t).1 h
  rw [byteOffset_ok_iff]
  refine ⟨t.length, Nat.le_refl _, by rw [List.take_length], ?_⟩
  rw [List.take_length, h2, List.length_map]

theorem u16Length_take_mono (t : List Nat) (j k : Nat) (h : j ≤ k) :
    u16Length (t.take j) ≤ u16Length (t.take k) := by
  induction t generalizing j k with
  | nil => simp
  | cons c rest ih =>
    cases j with
    | zero => simp [u16Length]
    | succ j =>
      cases k with
      | zero => omega
      | succ k =>
        simp only [List.take_succ_cons, u16Length_cons]
        have := ih j k (by omega); omega

theorem flatten_take_lt (t : List Nat) (j k : Nat) (h : j < k) (hk : k ≤ t.length) :
    ((t.take j).map encode).flatten.length < ((t.take k).map encode).flatten.length := by
  induction t generalizing j k with
  | nil => simp at hk; omega
  | cons c rest ih =>
    cases k with
    | zero => omega
    | succ k =>
      have hne : 0 < (encode c).length := by
        have := encode_ne_nil c
        cases he : encode c with
        | nil => exact absurd he this
        | cons _ _ => simp
      cases j with
      | zero => simp only [List.take_zero, List.map_nil, List.flatten_nil, List.length_nil,
          List.take_succ_cons, List.map_cons, List.flatten_cons, List.length_append]; omega
      | succ j =>
        simp only [List.take_succ_cons, List.map_cons, List.flatten_cons, List.length_append]
        have := ih j k (by omega) (by simp at hk; omega); omega

theorem byteOffset_strictMono (t : List Nat) (m n x y : Nat) (hm : byteOffset t m = .ok x)
    (hn : byteOffset t n = .ok y) (hlt : m < n) : x < y := by
  obtain ⟨k1, _, hm', rfl⟩ := (byteOffset_ok_iff t m x).1 hm
  obtain ⟨k2, hk2, hn', rfl⟩ := (byteOffset_ok_iff t n y).1 hn
  have hk : k1 < k2 := by
    apply Nat.lt_of_not_le
    intro hc
    have := u16Length_take_mono t k2 k1 hc
    omega
  exact flatten_take_lt t k1 k2 hk hk2

theorem startsFrom_prefix (pos : Nat) (t : List Nat) (x : Nat) (hx : x ∈ startsFrom pos t) :
    ∃ k, k ≤ t.length ∧ x = pos + u16Length (t.take k) := by
  fun_induction startsFrom pos t with
  | case1 => simp at hx
  | case2 pos rest ih =>
    simp only [List.mem_cons] at hx
    rcases hx with rfl | hx
    · exact ⟨2, by simp, by simp [u16Length, u16]⟩
    · obtain ⟨k, hk, rfl⟩ := ih hx
      refine ⟨k + 2, by simp; omega, ?_⟩
      simp only [List.take_succ_cons, u16Length_cons]
      simp [u16]; omega
  | case3 pos c rest _ _ ih =>
    simp only [List.mem_cons] at hx
    rcases hx with rfl | hx
    · exact ⟨1, by simp, by simp [u16Length]⟩
    · obtain ⟨k, hk, rfl⟩ := ih hx
      exact ⟨k + 1, by simp; omega, by simp only [List.take_succ_cons, u16Length_cons]; omega⟩
  | case4 pos c rest _ _ ih =>
    obtain ⟨k, hk, rfl⟩ := ih hx
    exact ⟨k + 1, by simp; omega, by simp only [List.take_succ_cons, u16Length_cons]; omega⟩

theorem lineStart_has_byteOffset (t : List Nat) (n : Nat) (h : n ∈ lineStarts t) :
    ∃ o, byteOffset t n = .ok o := by
  simp only [lineStarts, List.mem_cons] at h
  rcases h with rfl | h
  · exact ⟨0, byteOffset_zero t⟩
  · obtain ⟨k, hk, hn⟩ := startsFrom_prefix 0 t n h
    exact ⟨_, (byteOffset_ok_iff t n _).2 ⟨k, hk, by omega, rfl⟩⟩

/-! ## The reading of a `package.json` -/

/-- The last segment `package.json`, as bytes. -/
def packageJson : Path := [0x70, 0x61, 0x63, 0x6B, 0x61, 0x67, 0x65, 0x2E, 0x6A, 0x73, 0x6F, 0x6E]

/-- The text's characters, as RFC 8259's grammar (`Assure.K1Json.Rfc`) reads them. -/
def chars (t : List Nat) : List Char := t.map Char.ofNat

/-- The value `v` stands at depth `d` in the tree: the top-level value at depth 0, a container's members one
deeper than the container. -/
inductive StandsAt : K1Json.Rfc.Tree → Nat → K1Json.Rfc.Tree → Prop
  | top (t : K1Json.Rfc.Tree) : StandsAt t 0 t
  | inArr {a : List K1Json.Rfc.Tree} {t v : K1Json.Rfc.Tree} {d : Nat} :
      t ∈ a → StandsAt t d v → StandsAt (.arr a) (d + 1) v
  | inObj {m : List (List K1Json.Rfc.SUnit × K1Json.Rfc.Tree)} {k : List K1Json.Rfc.SUnit}
      {t v : K1Json.Rfc.Tree} {d : Nat} : (k, t) ∈ m → StandsAt t d v → StandsAt (.obj m) (d + 1) v

/-- A member's name is `type` where its units have the reading `type` by the grammar's `Decode`. -/
def IsTypeName (us : List K1Json.Rfc.SUnit) : Prop := K1Json.Rfc.Decode us ['t', 'y', 'p', 'e']

/-- The fourth step: among the top-level members, at most one has the name `type`. -/
def AtMostOneType (m : List (List K1Json.Rfc.SUnit × K1Json.Rfc.Tree)) : Prop :=
  ∀ i j (hi : i < m.length) (hj : j < m.length), IsTypeName m[i].1 → IsTypeName m[j].1 → i = j

/-- The five steps, in their order. -/
inductive PkgStep where
  | notJsonText
  | tooDeep
  | notObject
  | typeTwice
  | typeNotString
  deriving DecidableEq, Repr

/-- What the reading gives: `type` absent, or the reading of its value's units; or the first step that fails. -/
inductive PkgOutcome where
  | absent
  | present (s : List Char)
  | failed (step : PkgStep)
  deriving DecidableEq, Repr

/-- The five steps written out, over the file's bytes and the bound for nesting: the bytes are well-formed
UTF-8 and their text is an RFC 8259 JSON text; no value stands deeper than the bound; the top-level value is an
object; at most one top-level member has the name `type`; where one has, its value is a string whose units have a
reading. -/
inductive PkgReads (bound : Nat) (b : Bytes) : PkgOutcome → Prop
  | notJsonText : (∀ cs, IsText b cs → ¬ K1Json.Rfc.Rfc8259Text (chars cs)) →
      PkgReads bound b (.failed .notJsonText)
  | tooDeep {cs : List Nat} {t : K1Json.Rfc.Tree} : IsText b cs → K1Json.Rfc.TextTree (chars cs) t →
      (∃ d v, StandsAt t d v ∧ bound < d) → PkgReads bound b (.failed .tooDeep)
  | notObject {cs : List Nat} {t : K1Json.Rfc.Tree} : IsText b cs → K1Json.Rfc.TextTree (chars cs) t →
      (∀ d v, StandsAt t d v → d ≤ bound) → (∀ m, t ≠ .obj m) → PkgReads bound b (.failed .notObject)
  | typeTwice {cs : List Nat} {m : List (List K1Json.Rfc.SUnit × K1Json.Rfc.Tree)} : IsText b cs →
      K1Json.Rfc.TextTree (chars cs) (.obj m) → (∀ d v, StandsAt (.obj m) d v → d ≤ bound) →
      ¬ AtMostOneType m → PkgReads bound b (.failed .typeTwice)
  | typeNotString {cs : List Nat} {m : List (List K1Json.Rfc.SUnit × K1Json.Rfc.Tree)}
      {k : List K1Json.Rfc.SUnit} {v : K1Json.Rfc.Tree} : IsText b cs →
      K1Json.Rfc.TextTree (chars cs) (.obj m) → (∀ d v, StandsAt (.obj m) d v → d ≤ bound) →
      AtMostOneType m → (k, v) ∈ m → IsTypeName k →
      (¬ ∃ us s, v = .str us ∧ K1Json.Rfc.Decode us s) → PkgReads bound b (.failed .typeNotString)
  | absent {cs : List Nat} {m : List (List K1Json.Rfc.SUnit × K1Json.Rfc.Tree)} : IsText b cs →
      K1Json.Rfc.TextTree (chars cs) (.obj m) → (∀ d v, StandsAt (.obj m) d v → d ≤ bound) →
      (∀ k v, (k, v) ∈ m → ¬ IsTypeName k) → PkgReads bound b .absent
  | present {cs : List Nat} {m : List (List K1Json.Rfc.SUnit × K1Json.Rfc.Tree)}
      {k us : List K1Json.Rfc.SUnit} {s : List Char} : IsText b cs →
      K1Json.Rfc.TextTree (chars cs) (.obj m) → (∀ d v, StandsAt (.obj m) d v → d ≤ bound) →
      AtMostOneType m → (k, .str us) ∈ m → IsTypeName k → K1Json.Rfc.Decode us s →
      PkgReads bound b (.present s)

theorem pkgReads_total (bound : Nat) (b : Bytes) : ∃ o, PkgReads bound b o := by
  by_cases hj : ∃ cs t, IsText b cs ∧ K1Json.Rfc.TextTree (chars cs) t
  · obtain ⟨cs, t, hcs, ht⟩ := hj
    by_cases hd : ∃ d v, StandsAt t d v ∧ bound < d
    · exact ⟨_, .tooDeep hcs ht hd⟩
    · have hd' : ∀ d v, StandsAt t d v → d ≤ bound :=
        fun d v hs => Nat.le_of_not_lt (fun hlt => hd ⟨d, v, hs, hlt⟩)
      by_cases ho : ∃ m, t = .obj m
      · obtain ⟨m, rfl⟩ := ho
        by_cases h1 : AtMostOneType m
        · by_cases hty : ∃ k v, (k, v) ∈ m ∧ IsTypeName k
          · obtain ⟨k, v, hm, hk⟩ := hty
            by_cases hs : ∃ us s, v = .str us ∧ K1Json.Rfc.Decode us s
            · obtain ⟨us, s, rfl, hs⟩ := hs
              exact ⟨_, .present hcs ht hd' h1 hm hk hs⟩
            · exact ⟨_, .typeNotString hcs ht hd' h1 hm hk hs⟩
          · exact ⟨_, .absent hcs ht hd' (fun k v hm hk => hty ⟨k, v, hm, hk⟩)⟩
        · exact ⟨_, .typeTwice hcs ht hd' h1⟩
      · exact ⟨_, .notObject hcs ht hd' (fun m h => ho ⟨m, h⟩)⟩
  · exact ⟨_, .notJsonText (fun cs hcs hr => by
      obtain ⟨t, ht⟩ := hr
      exact hj ⟨cs, t, hcs, ht⟩)⟩

/-- The reading of a `package.json`: an outcome that its five steps give for the bytes and the bound, taken by
choice; `readPackageJson_spec` states it by the relation `PkgReads`, which has no choice in it. -/
noncomputable def readPackageJson (bound : Nat) (b : Bytes) : PkgOutcome :=
  Classical.choose (pkgReads_total bound b)

/-! ### Theorems: the reading of a `package.json` -/

/-- Two lists of characters of one class, each followed by a rest that does not start with a character of the
class, within one list, are equal. -/
theorem munch_eq (S : Char → Prop) {x x' r r' : List Char} (hx : ∀ c ∈ x, S c) (hx' : ∀ c ∈ x', S c)
    (hr : ∀ c l, r = c :: l → ¬ S c) (hr' : ∀ c l, r' = c :: l → ¬ S c) (h : x ++ r = x' ++ r') : x = x' := by
  induction x generalizing x' with
  | nil =>
    cases x' with
    | nil => rfl
    | cons c l => exact absurd (hx' c (by simp)) (hr c _ (by simpa using h))
  | cons c l ih =>
    cases x' with
    | nil => exact absurd (hx c (by simp)) (hr' c _ (by simpa using h.symm))
    | cons c' l' =>
      simp only [List.cons_append, List.cons.injEq] at h
      obtain ⟨rfl, h⟩ := h
      rw [ih (fun d hd => hx d (by simp [hd])) (fun d hd => hx' d (by simp [hd])) h]

/-- Every character of an RFC 8259 §2 whitespace run is one of the four whitespace characters. -/
theorem wsRun_all {w : List Char} (h : K1Json.Rfc.WsRun w) : ∀ c ∈ w, K1Json.Rfc.WsChar c := by
  induction h with
  | nil => simp
  | cons hc _ ih =>
    intro d hd; simp at hd
    rcases hd with rfl | hd
    · exact hc
    · exact ih d hd

/-- Two RFC 8259 §2 whitespace runs, each followed within one list by a rest that does not start with whitespace,
are equal, and so are the rests. -/
theorem ws_eq {w w' r r' : List Char} (h : K1Json.Rfc.WsRun w) (h' : K1Json.Rfc.WsRun w')
    (hr : ∀ c l, r = c :: l → ¬ K1Json.Rfc.WsChar c) (hr' : ∀ c l, r' = c :: l → ¬ K1Json.Rfc.WsChar c)
        (e : w ++ r = w' ++ r') :
    w = w' ∧ r = r' := by
  have := munch_eq K1Json.Rfc.WsChar (wsRun_all h) (wsRun_all h') hr hr' e
  subst this; exact ⟨rfl, List.append_cancel_left e⟩

/-- An RFC 8259 §6 digit `1-9` is a digit. -/
theorem dig_of_dig19 {c : Char} (h : K1Json.Rfc.Dig19 c) : K1Json.Rfc.Dig c := by
  unfold K1Json.Rfc.Dig19 at h; unfold K1Json.Rfc.Dig; exact ⟨Char.le_trans (by decide) h.1, h.2⟩

/-- RFC 8259 §6: an `int` starts with a digit and is made of digits. -/
theorem intPart_digits {i : List Char} (h : K1Json.Rfc.IntPart i) :
    (∃ c l, i = c :: l ∧ K1Json.Rfc.Dig c) ∧ ∀ c ∈ i, K1Json.Rfc.Dig c := by
  cases h with
  | zero => exact
      ⟨⟨_, _, rfl, by unfold K1Json.Rfc.Dig; decide⟩, by intro d hd; simp at hd; subst hd; unfold K1Json.Rfc.Dig; decide⟩
  | lead hc hds =>
    refine ⟨⟨_, _, rfl, dig_of_dig19 hc⟩, ?_⟩
    intro d hd; simp at hd
    rcases hd with rfl | hd
    · exact dig_of_dig19 hc
    · exact hds d hd

/-- RFC 8259 §6: a `number` starts with a minus sign or a digit. -/
theorem num_head {cs i f e : List Char} {neg : Bool} (h : K1Json.Rfc.Num cs neg i f e) :
    ∃ c l, cs = c :: l ∧ (c = '-' ∨ K1Json.Rfc.Dig c) := by
  cases h with
  | mk hi _ _ =>
    obtain ⟨⟨c, l, rfl, hc⟩, -⟩ := intPart_digits hi
    cases neg
    · exact ⟨c, l ++ f ++ e, by simp, Or.inr hc⟩
    · exact ⟨'-', c :: l ++ f ++ e, by simp, Or.inl rfl⟩

/-- RFC 8259 §6: every character of a `number` is a digit, a decimal point, an `e` or `E`, or a sign. -/
theorem num_chars {cs i f e : List Char} {neg : Bool} (h : K1Json.Rfc.Num cs neg i f e) :
    ∀ c ∈ cs, K1Json.Rfc.Dig c ∨ c = '.' ∨ c = 'e' ∨ c = 'E' ∨ c = '-' ∨ c = '+' := by
  cases h with
  | mk hi hf he =>
    have hi' := (intPart_digits hi).2
    intro c hc
    simp only [List.mem_append] at hc
    rcases hc with ((hc | hc) | hc) | hc
    · cases neg <;> simp at hc; exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl hc))))
    · exact Or.inl (hi' c hc)
    · cases hf with
      | none => simp at hc
      | some _ hds =>
        simp at hc
        rcases hc with rfl | hc
        · exact Or.inr (Or.inl rfl)
        · exact Or.inl (hds c hc)
    · cases he with
      | none => simp at hc
      | some hee hs _ hds =>
        simp at hc
        rcases hc with rfl | hc | hc
        · rcases hee with rfl | rfl <;> simp
        · rcases hs with rfl | rfl | rfl <;> simp_all
        · exact Or.inl (hds c hc)

/-- What follows a value inside an RFC 8259 text, when anything does: whitespace, a comma, or a closing bracket or
brace; none of these is a character of a `number`. -/
theorem follow_not_num {r : List Char} (hr : ∀ c l, r = c :: l → K1Json.Rfc.WsChar c ∨ c = ',' ∨ c = ']' ∨ c = '}') :
    ∀ c l, r = c :: l → ¬ (K1Json.Rfc.Dig c ∨ c = '.' ∨ c = 'e' ∨ c = 'E' ∨ c = '-' ∨ c = '+') := by
  intro c l e
  rcases hr c l e with (rfl | rfl | rfl | rfl) | rfl | rfl | rfl <;> unfold K1Json.Rfc.Dig <;> decide

/-- RFC 8259 §6: two `number`s, each followed within one list by what may follow a value, are one number with
one sign, integer part, fraction and exponent. -/
theorem num_eq {cs cs' i f e i' f' e' r r' : List Char} {neg neg' : Bool} (h : K1Json.Rfc.Num cs neg i f e)
    (h' : K1Json.Rfc.Num cs' neg' i' f' e')
    (hr : ∀ c l, r = c :: l → K1Json.Rfc.WsChar c ∨ c = ',' ∨ c = ']' ∨ c = '}')
    (hr' : ∀ c l, r' = c :: l → K1Json.Rfc.WsChar c ∨ c = ',' ∨ c = ']' ∨ c = '}') (eq : cs ++ r = cs' ++ r') :
    cs = cs' ∧ neg = neg' ∧ i = i' ∧ f = f' ∧ e = e' := by
  have hc := munch_eq _ (num_chars h) (num_chars h') (follow_not_num hr) (follow_not_num hr') eq
  refine ⟨hc, ?_⟩
  cases h with
  | mk hi hf he =>
    cases h' with
    | mk hi' hf' he' =>
      clear eq; have eq := hc; clear hc
      obtain ⟨⟨c, l, rfl, hcd⟩, hid⟩ := intPart_digits hi
      obtain ⟨⟨c', l', rfl, hcd'⟩, hid'⟩ := intPart_digits hi'
      have hfe : ∀ c l, f ++ e = c :: l → ¬ K1Json.Rfc.Dig c := by
        intro d m hm
        cases hf with
        | none =>
          cases he with
          | none => simp at hm
          | some hee _ _ _ => simp at hm; obtain ⟨rfl, -⟩ := hm; rcases hee with rfl | rfl <;> unfold K1Json.Rfc.Dig
              <;> decide
        | some _ _ => simp at hm; obtain ⟨rfl, -⟩ := hm; unfold K1Json.Rfc.Dig; decide
      have hfe' : ∀ c l, f' ++ e' = c :: l → ¬ K1Json.Rfc.Dig c := by
        intro d m hm
        cases hf' with
        | none =>
          cases he' with
          | none => simp at hm
          | some hee _ _ _ => simp at hm; obtain ⟨rfl, -⟩ := hm; rcases hee with rfl | rfl <;> unfold K1Json.Rfc.Dig
              <;> decide
        | some _ _ => simp at hm; obtain ⟨rfl, -⟩ := hm; unfold K1Json.Rfc.Dig; decide
      have hneg : neg = neg' := by
        cases neg <;> cases neg'
        · rfl
        all_goals first
          | rfl
          | (simp at eq; obtain ⟨h, -⟩ := eq; subst h
             first | (revert hcd; unfold K1Json.Rfc.Dig; decide) | (revert hcd'; unfold K1Json.Rfc.Dig; decide))
      subst hneg
      have eq2 : (c :: l) ++ (f ++ e) = (c' :: l') ++ (f' ++ e') := by
        cases neg <;> simpa [List.append_assoc] using eq
      have hi2 := munch_eq K1Json.Rfc.Dig hid hid' hfe hfe' eq2
      rw [hi2] at eq2 ⊢
      have eq3 := List.append_cancel_left eq2
      refine ⟨rfl, rfl, ?_⟩
      cases hf with
      | none =>
        cases hf' with
        | none => exact ⟨rfl, by simpa using eq3⟩
        | some _ _ =>
          exfalso
          cases he with
          | none => simp at eq3
          | some hee _ _ _ => simp at eq3; obtain ⟨rfl, -⟩ := eq3; rcases hee with h | h <;> revert h <;> decide
      | some hne hds =>
        cases hf' with
        | none =>
          exfalso
          cases he' with
          | none => simp at eq3
          | some hee _ _ _ => simp at eq3; obtain ⟨h, -⟩ := eq3; rcases hee with rfl | rfl <;> revert h <;> decide
        | some hne' hds' =>
          simp only [List.cons_append, List.cons.injEq, true_and] at eq3
          have hde : ∀ c l, e = c :: l → ¬ K1Json.Rfc.Dig c := by
            intro d m hm; cases he with
            | none => simp at hm
            | some hee _ _ _ => simp at hm; obtain ⟨rfl, -⟩ := hm; rcases hee with rfl | rfl <;> unfold K1Json.Rfc.Dig
                <;> decide
          have hde' : ∀ c l, e' = c :: l → ¬ K1Json.Rfc.Dig c := by
            intro d m hm; cases he' with
            | none => simp at hm
            | some hee _ _ _ => simp at hm; obtain ⟨rfl, -⟩ := hm; rcases hee with rfl | rfl <;> unfold K1Json.Rfc.Dig
                <;> decide
          have := munch_eq K1Json.Rfc.Dig hds hds' hde hde' eq3
          subst this
          exact ⟨rfl, List.append_cancel_left eq3⟩

/-- RFC 8259 §7: a `char` of a string starts with a character that is not a quotation mark. -/
theorem schar_head {x : List Char} {u : K1Json.Rfc.SUnit} (h : K1Json.Rfc.SChar x u) :
    ∃ c l, x = c :: l ∧ c ≠ Char.ofNat 34 := by
  cases h with
  | plain hc => exact ⟨_, _, rfl, hc.2.1⟩
  | hex _ _ _ _ => exact ⟨_, _, rfl, by decide⟩
  | _ => exact ⟨_, _, rfl, by decide⟩

/-- RFC 8259 §7: two `char`s at the start of one list are one sequence with one unit. -/
theorem schar_eq {x x' s s' : List Char} {u u' : K1Json.Rfc.SUnit} (h : K1Json.Rfc.SChar x u)
    (h' : K1Json.Rfc.SChar x' u')
    (e : x ++ s = x' ++ s') : x = x' ∧ u = u' := by
  cases h <;> cases h' <;> simp at e <;> (try simp_all [K1Json.Rfc.Unescaped]) <;>
      (try (obtain ⟨rfl, rfl, rfl, rfl, -⟩ := e; simp_all))

/-- RFC 8259 §7: two string bodies, each followed within one list by a quotation mark, are one body with one list
of units, and the rests after the quotation marks are equal. -/
theorem sbody_eq {b b' r r' : List Char} {us us' : List K1Json.Rfc.SUnit} (h : K1Json.Rfc.SBody b us)
    (h' : K1Json.Rfc.SBody b' us')
    (e : b ++ Char.ofNat 34 :: r = b' ++ Char.ofNat 34 :: r') : b = b' ∧ us = us' ∧ r = r' := by
  induction h generalizing b' us' with
  | nil =>
    cases h' with
    | nil => simpa using e
    | cons hx _ =>
      obtain ⟨c, l, rfl, hc⟩ := schar_head hx
      simp at e; exact absurd e.1.symm hc
  | cons hx _ ih =>
    cases h' with
    | nil =>
      obtain ⟨c, l, rfl, hc⟩ := schar_head hx
      simp at e; exact absurd e.1 hc
    | cons hx' hs' =>
      simp only [List.append_assoc] at e
      obtain ⟨rfl, rfl⟩ := schar_eq hx hx' e
      obtain ⟨rfl, rfl, rfl⟩ := ih hs' (List.append_cancel_left e)
      exact ⟨rfl, rfl, rfl⟩

/-- RFC 8259 §3: a `value` starts with `t`, `f`, `n`, a quotation mark, an opening bracket or brace, a minus sign
or a digit. -/
theorem jvalue_first {v : List Char} {t : K1Json.Rfc.Tree} (h : K1Json.Rfc.JValue v t) :
    ∃ c l, v = c :: l ∧
        (c = 't' ∨ c = 'f' ∨ c = 'n' ∨ c = Char.ofNat 34 ∨ c = '[' ∨ c = '{' ∨ c = '-' ∨ K1Json.Rfc.Dig c) := by
  cases h with
  | tru => exact ⟨_, _, K1Json.Rfc.lit_true, by simp⟩
  | fls => exact ⟨_, _, K1Json.Rfc.lit_false, by simp⟩
  | nul => exact ⟨_, _, K1Json.Rfc.lit_null, by simp⟩
  | num hn =>
    obtain ⟨c, l, rfl, hc⟩ := num_head hn
    refine ⟨c, l, rfl, ?_⟩
    rcases hc with rfl | hc
    · simp
    · simp [hc]
  | _ => exact ⟨_, _, rfl, by simp⟩

/-- RFC 8259 §3: the first character of a `value` is not whitespace, a comma, or a closing bracket or brace. -/
theorem jvalue_first_ne {v : List Char} {t : K1Json.Rfc.Tree} (h : K1Json.Rfc.JValue v t) :
    ∃ c l, v = c :: l ∧ ¬ K1Json.Rfc.WsChar c ∧ c ≠ ',' ∧ c ≠ ']' ∧ c ≠ '}' := by
  obtain ⟨c, l, rfl, hc⟩ := jvalue_first h
  refine ⟨c, l, rfl, ?_⟩
  rcases hc with rfl | rfl | rfl | rfl | rfl | rfl | rfl | hc
  all_goals try (unfold K1Json.Rfc.WsChar; decide)
  unfold K1Json.Rfc.Dig at hc; unfold K1Json.Rfc.WsChar; obtain ⟨h1, h2⟩ := hc
  refine ⟨?_, ?_, ?_, ?_⟩ <;> (try rintro (rfl | rfl | rfl | rfl)) <;> (try rintro rfl) <;> revert h1 h2 <;> decide

/-- A list that starts with a character that is not whitespace does not start with whitespace. -/
theorem nws_cons {x : Char} {r : List Char}
    (hx : ¬ K1Json.Rfc.WsChar x) : ∀ c l, x :: r = c :: l → ¬ K1Json.Rfc.WsChar c := by
  intro c l e; simp at e; obtain ⟨rfl, -⟩ := e; exact hx

/-- RFC 8259 §3: a `value` followed by anything does not start with whitespace. -/
theorem nws_value {v : List Char} {t : K1Json.Rfc.Tree} (h : K1Json.Rfc.JValue v t) (s : List Char) :
    ∀ c l, v ++ s = c :: l → ¬ K1Json.Rfc.WsChar c := by
  obtain ⟨c0, l0, rfl, hc, -⟩ := jvalue_first_ne h
  intro c l e; simp at e; obtain ⟨rfl, -⟩ := e; exact hc

/-- RFC 8259 §2: a whitespace run followed by a comma or a closing bracket or brace starts with whitespace, a
comma, or a closing bracket or brace. -/
theorem follow_ws {w r : List Char} {x : Char} (hw : K1Json.Rfc.WsRun w) (hx : x = ',' ∨ x = ']' ∨ x = '}') :
    ∀ c l, w ++ x :: r = c :: l → K1Json.Rfc.WsChar c ∨ c = ',' ∨ c = ']' ∨ c = '}' := by
  intro c l e
  cases hw with
  | nil => simp at e; obtain ⟨rfl, -⟩ := e; exact Or.inr hx
  | cons hc _ => simp at e; obtain ⟨rfl, -⟩ := e; exact Or.inl hc

/-- RFC 8259 §2: a whitespace run, where it is not empty, starts with whitespace. -/
theorem follow_ws_end {w : List Char} (hw : K1Json.Rfc.WsRun w) :
    ∀ c l, w = c :: l → K1Json.Rfc.WsChar c ∨ c = ',' ∨ c = ']' ∨ c = '}' := by
  intro c l e
  cases hw with
  | nil => simp at e
  | cons hc _ => simp at e; obtain ⟨rfl, -⟩ := e; exact Or.inl hc

/-- RFC 8259 §5: elements start with a whitespace run and then a character that is neither whitespace nor a
closing bracket. -/
theorem jelems_head {es : List Char} {ts : List K1Json.Rfc.Tree} (h : K1Json.Rfc.JElems es ts) :
    ∃ w c l, K1Json.Rfc.WsRun w ∧ es = w ++ c :: l ∧ ¬ K1Json.Rfc.WsChar c ∧ c ≠ ']' := by
  cases h with
  | one hw1 hv _ =>
    obtain ⟨c, l, rfl, hc, -, hc2, -⟩ := jvalue_first_ne hv
    exact ⟨_, c, _, hw1, by simp only [List.append_assoc, List.cons_append]; exact rfl, hc, hc2⟩
  | cons hw1 hv _ _ =>
    obtain ⟨c, l, rfl, hc, -, hc2, -⟩ := jvalue_first_ne hv
    exact ⟨_, c, _, hw1, by simp only [List.append_assoc, List.cons_append]; exact rfl, hc, hc2⟩

/-- RFC 8259 §4: members start with a whitespace run and then a quotation mark. -/
theorem jmembers_head {ms : List Char} {m : List (List K1Json.Rfc.SUnit × K1Json.Rfc.Tree)}
    (h : K1Json.Rfc.JMembers ms m) :
    ∃ w l, K1Json.Rfc.WsRun w ∧ ms = w ++ Char.ofNat 34 :: l := by
  cases h with
  | one hw1 _ _ _ _ _ => exact ⟨_, _, hw1, rfl⟩
  | cons hw1 _ _ _ _ _ _ => exact ⟨_, _, hw1, rfl⟩

mutual
/-- RFC 8259 §3: two `value`s, each followed within one list by what may follow a value, are one value with one
tree. -/
theorem jvalue_eq {v : List Char} {t : K1Json.Rfc.Tree}
    (h : K1Json.Rfc.JValue v t) : ∀ {v' r r' : List Char} {t' : K1Json.Rfc.Tree},
    K1Json.Rfc.JValue v' t' → (∀ c l, r = c :: l → K1Json.Rfc.WsChar c ∨ c = ',' ∨ c = ']' ∨ c = '}') →
    (∀ c l, r' = c :: l → K1Json.Rfc.WsChar c ∨ c = ',' ∨ c = ']' ∨ c = '}') → v ++ r = v' ++ r' → v = v' ∧ t = t' :=
  match h with
  | .tru => by
    intro h' hr hr' e
    cases h' with
    | tru => exact ⟨rfl, rfl⟩
    | num hn =>
      obtain ⟨c, l, rfl, hc⟩ := num_head hn
      simp [K1Json.Rfc.lit_true] at e; obtain ⟨rfl, -⟩ := e; exfalso; revert hc; unfold K1Json.Rfc.Dig; decide
    | _ => simp [K1Json.Rfc.lit_true, K1Json.Rfc.lit_false, K1Json.Rfc.lit_null] at e
  | .fls => by
    intro h' hr hr' e
    cases h' with
    | fls => exact ⟨rfl, rfl⟩
    | num hn =>
      obtain ⟨c, l, rfl, hc⟩ := num_head hn
      simp [K1Json.Rfc.lit_false] at e; obtain ⟨rfl, -⟩ := e; exfalso; revert hc; unfold K1Json.Rfc.Dig; decide
    | _ => simp [K1Json.Rfc.lit_true, K1Json.Rfc.lit_false, K1Json.Rfc.lit_null] at e
  | .nul => by
    intro h' hr hr' e
    cases h' with
    | nul => exact ⟨rfl, rfl⟩
    | num hn =>
      obtain ⟨c, l, rfl, hc⟩ := num_head hn
      simp [K1Json.Rfc.lit_null] at e; obtain ⟨rfl, -⟩ := e; exfalso; revert hc; unfold K1Json.Rfc.Dig; decide
    | _ => simp [K1Json.Rfc.lit_true, K1Json.Rfc.lit_false, K1Json.Rfc.lit_null] at e
  | .num hn => by
    intro h' hr hr' e
    cases h' with
    | num hn' =>
      obtain ⟨rfl, rfl, rfl, rfl, rfl⟩ := num_eq hn hn' hr hr' e
      exact ⟨rfl, rfl⟩
    | _ =>
      obtain ⟨c, l, rfl, hc⟩ := num_head hn
      simp [K1Json.Rfc.lit_true, K1Json.Rfc.lit_false, K1Json.Rfc.lit_null] at e
      obtain ⟨rfl, -⟩ := e; exfalso; revert hc; unfold K1Json.Rfc.Dig; decide
  | .str hb => by
    intro h' hr hr' e
    cases h' with
    | str hb' =>
      simp only [List.cons_append, List.append_assoc, List.cons.injEq, true_and] at e
      obtain ⟨rfl, rfl, -⟩ := sbody_eq hb hb' e
      exact ⟨rfl, rfl⟩
    | num hn =>
      obtain ⟨c, l, rfl, hc⟩ := num_head hn
      simp at e; obtain ⟨rfl, -⟩ := e; exfalso; revert hc; unfold K1Json.Rfc.Dig; decide
    | _ => simp [K1Json.Rfc.lit_true, K1Json.Rfc.lit_false, K1Json.Rfc.lit_null] at e
  | .arrEmpty hw => by
    intro h' hr hr' e
    cases h' with
    | arrEmpty hw' =>
      simp only [List.cons_append, List.append_assoc, List.cons.injEq, true_and] at e
      obtain ⟨rfl, -⟩ := ws_eq hw hw' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e
      exact ⟨rfl, rfl⟩
    | arr hes =>
      simp only [List.cons_append, List.append_assoc, List.cons.injEq, true_and] at e
      obtain ⟨w1, c, l, hw1, rfl, hc, hc'⟩ := jelems_head hes
      simp only [List.append_assoc, List.cons_append] at e
      obtain ⟨rfl, e⟩ := ws_eq hw hw1 (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) (nws_cons hc) e
      simp at e; exact absurd e.1.symm hc'
    | num hn =>
      obtain ⟨c, l, rfl, hc⟩ := num_head hn
      simp at e; obtain ⟨rfl, -⟩ := e; exfalso; revert hc; unfold K1Json.Rfc.Dig; decide
    | _ => simp [K1Json.Rfc.lit_true, K1Json.Rfc.lit_false, K1Json.Rfc.lit_null] at e
  | .arr hes => by
    intro h' hr hr' e
    cases h' with
    | arr hes' =>
      simp only [List.cons_append, List.append_assoc, List.cons.injEq, true_and] at e
      obtain ⟨rfl, rfl⟩ := jelems_eq hes hes' e
      exact ⟨rfl, rfl⟩
    | arrEmpty hw =>
      simp only [List.cons_append, List.append_assoc, List.cons.injEq, true_and] at e
      obtain ⟨w1, c, l, hw1, rfl, hc, hc'⟩ := jelems_head hes
      simp only [List.append_assoc, List.cons_append] at e
      obtain ⟨rfl, e⟩ := ws_eq hw1 hw (nws_cons hc) (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e
      simp at e; exact absurd e.1 hc'
    | num hn =>
      obtain ⟨c, l, rfl, hc⟩ := num_head hn
      simp at e; obtain ⟨rfl, -⟩ := e; exfalso; revert hc; unfold K1Json.Rfc.Dig; decide
    | _ => simp [K1Json.Rfc.lit_true, K1Json.Rfc.lit_false, K1Json.Rfc.lit_null] at e
  | .objEmpty hw => by
    intro h' hr hr' e
    cases h' with
    | objEmpty hw' =>
      simp only [List.cons_append, List.append_assoc, List.cons.injEq, true_and] at e
      obtain ⟨rfl, -⟩ := ws_eq hw hw' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e
      exact ⟨rfl, rfl⟩
    | obj hms =>
      simp only [List.cons_append, List.append_assoc, List.cons.injEq, true_and] at e
      obtain ⟨w1, l, hw1, rfl⟩ := jmembers_head hms
      simp only [List.append_assoc, List.cons_append] at e
      obtain ⟨rfl, e⟩ := ws_eq hw hw1 (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e
      simp at e
    | num hn =>
      obtain ⟨c, l, rfl, hc⟩ := num_head hn
      simp at e; obtain ⟨rfl, -⟩ := e; exfalso; revert hc; unfold K1Json.Rfc.Dig; decide
    | _ => simp [K1Json.Rfc.lit_true, K1Json.Rfc.lit_false, K1Json.Rfc.lit_null] at e
  | .obj hms => by
    intro h' hr hr' e
    cases h' with
    | obj hms' =>
      simp only [List.cons_append, List.append_assoc, List.cons.injEq, true_and] at e
      obtain ⟨rfl, rfl⟩ := jmembers_eq hms hms' e
      exact ⟨rfl, rfl⟩
    | objEmpty hw =>
      simp only [List.cons_append, List.append_assoc, List.cons.injEq, true_and] at e
      obtain ⟨w1, l, hw1, rfl⟩ := jmembers_head hms
      simp only [List.append_assoc, List.cons_append] at e
      obtain ⟨rfl, e⟩ := ws_eq hw1 hw (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e
      simp at e
    | num hn =>
      obtain ⟨c, l, rfl, hc⟩ := num_head hn
      simp at e; obtain ⟨rfl, -⟩ := e; exfalso; revert hc; unfold K1Json.Rfc.Dig; decide
    | _ => simp [K1Json.Rfc.lit_true, K1Json.Rfc.lit_false, K1Json.Rfc.lit_null] at e

/-- RFC 8259 §5: two runs of elements, each followed within one list by a closing bracket, are one run with one
list of trees. -/
theorem jelems_eq {es : List Char} {ts : List K1Json.Rfc.Tree}
    (h : K1Json.Rfc.JElems es ts) : ∀ {es' r r' : List Char} {ts' : List K1Json.Rfc.Tree},
    K1Json.Rfc.JElems es' ts' → es ++ ']' :: r = es' ++ ']' :: r' → es = es' ∧ ts = ts' :=
  match h with
  | .one hw1 hv hw2 => by
    intro h' e
    cases h' with
    | one hw1' hv' hw2' =>
      simp only [List.append_assoc] at e
      obtain ⟨rfl, e1⟩ := ws_eq hw1 hw1' (nws_value hv _) (nws_value hv' _) e
      obtain ⟨rfl, rfl⟩ := jvalue_eq hv hv' (follow_ws hw2 (by simp)) (follow_ws hw2' (by simp)) e1
      have e2 := List.append_cancel_left e1
      obtain ⟨rfl, -⟩ := ws_eq hw2 hw2' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e2
      exact ⟨rfl, rfl⟩
    | cons hw1' hv' hw2' _ =>
      simp only [List.append_assoc, List.cons_append] at e
      obtain ⟨rfl, e1⟩ := ws_eq hw1 hw1' (nws_value hv _) (nws_value hv' _) e
      obtain ⟨rfl, rfl⟩ := jvalue_eq hv hv' (follow_ws hw2 (by simp)) (follow_ws hw2' (by simp)) e1
      have e2 := List.append_cancel_left e1
      obtain ⟨rfl, e3⟩ := ws_eq hw2 hw2' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e2
      simp at e3
  | .cons hw1 hv hw2 hrest => by
    intro h' e
    cases h' with
    | one hw1' hv' hw2' =>
      simp only [List.append_assoc, List.cons_append] at e
      obtain ⟨rfl, e1⟩ := ws_eq hw1 hw1' (nws_value hv _) (nws_value hv' _) e
      obtain ⟨rfl, rfl⟩ := jvalue_eq hv hv' (follow_ws hw2 (by simp)) (follow_ws hw2' (by simp)) e1
      have e2 := List.append_cancel_left e1
      obtain ⟨rfl, e3⟩ := ws_eq hw2 hw2' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e2
      simp at e3
    | cons hw1' hv' hw2' hrest' =>
      simp only [List.append_assoc, List.cons_append] at e
      obtain ⟨rfl, e1⟩ := ws_eq hw1 hw1' (nws_value hv _) (nws_value hv' _) e
      obtain ⟨rfl, rfl⟩ := jvalue_eq hv hv' (follow_ws hw2 (by simp)) (follow_ws hw2' (by simp)) e1
      have e2 := List.append_cancel_left e1
      obtain ⟨rfl, e3⟩ := ws_eq hw2 hw2' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e2
      simp only [List.cons.injEq, true_and] at e3
      obtain ⟨rfl, rfl⟩ := jelems_eq hrest hrest' e3
      exact ⟨rfl, rfl⟩

/-- RFC 8259 §4: two runs of members, each followed within one list by a closing brace, are one run with one list
of names and trees. -/
theorem jmembers_eq {ms : List Char} {m : List (List K1Json.Rfc.SUnit × K1Json.Rfc.Tree)}
    (h : K1Json.Rfc.JMembers ms m) :
    ∀ {ms' r r' : List Char} {m' : List (List K1Json.Rfc.SUnit × K1Json.Rfc.Tree)},
    K1Json.Rfc.JMembers ms' m' → ms ++ '}' :: r = ms' ++ '}' :: r' → ms = ms' ∧ m = m' :=
  match h with
  | .one hw1 hb hw2 hw3 hv hw4 => by
    intro h' e
    cases h' with
    | one hw1' hb' hw2' hw3' hv' hw4' =>
      simp only [List.append_assoc, List.cons_append] at e
      obtain ⟨rfl, e1⟩ := ws_eq hw1 hw1' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e
      simp only [List.cons.injEq, true_and] at e1
      obtain ⟨rfl, rfl, e2⟩ := sbody_eq hb hb' e1
      obtain ⟨rfl, e3⟩ := ws_eq hw2 hw2' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e2
      simp only [List.cons.injEq, true_and] at e3
      obtain ⟨rfl, e4⟩ := ws_eq hw3 hw3' (nws_value hv _) (nws_value hv' _) e3
      obtain ⟨rfl, rfl⟩ := jvalue_eq hv hv' (follow_ws hw4 (by simp)) (follow_ws hw4' (by simp)) e4
      have e5 := List.append_cancel_left e4
      obtain ⟨rfl, -⟩ := ws_eq hw4 hw4' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e5
      exact ⟨rfl, rfl⟩
    | cons hw1' hb' hw2' hw3' hv' hw4' _ =>
      simp only [List.append_assoc, List.cons_append] at e
      obtain ⟨rfl, e1⟩ := ws_eq hw1 hw1' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e
      simp only [List.cons.injEq, true_and] at e1
      obtain ⟨rfl, rfl, e2⟩ := sbody_eq hb hb' e1
      obtain ⟨rfl, e3⟩ := ws_eq hw2 hw2' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e2
      simp only [List.cons.injEq, true_and] at e3
      obtain ⟨rfl, e4⟩ := ws_eq hw3 hw3' (nws_value hv _) (nws_value hv' _) e3
      obtain ⟨rfl, rfl⟩ := jvalue_eq hv hv' (follow_ws hw4 (by simp)) (follow_ws hw4' (by simp)) e4
      have e5 := List.append_cancel_left e4
      obtain ⟨rfl, e6⟩ := ws_eq hw4 hw4' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e5
      simp at e6
  | .cons hw1 hb hw2 hw3 hv hw4 hrest => by
    intro h' e
    cases h' with
    | one hw1' hb' hw2' hw3' hv' hw4' =>
      simp only [List.append_assoc, List.cons_append] at e
      obtain ⟨rfl, e1⟩ := ws_eq hw1 hw1' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e
      simp only [List.cons.injEq, true_and] at e1
      obtain ⟨rfl, rfl, e2⟩ := sbody_eq hb hb' e1
      obtain ⟨rfl, e3⟩ := ws_eq hw2 hw2' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e2
      simp only [List.cons.injEq, true_and] at e3
      obtain ⟨rfl, e4⟩ := ws_eq hw3 hw3' (nws_value hv _) (nws_value hv' _) e3
      obtain ⟨rfl, rfl⟩ := jvalue_eq hv hv' (follow_ws hw4 (by simp)) (follow_ws hw4' (by simp)) e4
      have e5 := List.append_cancel_left e4
      obtain ⟨rfl, e6⟩ := ws_eq hw4 hw4' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e5
      simp at e6
    | cons hw1' hb' hw2' hw3' hv' hw4' hrest' =>
      simp only [List.append_assoc, List.cons_append] at e
      obtain ⟨rfl, e1⟩ := ws_eq hw1 hw1' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e
      simp only [List.cons.injEq, true_and] at e1
      obtain ⟨rfl, rfl, e2⟩ := sbody_eq hb hb' e1
      obtain ⟨rfl, e3⟩ := ws_eq hw2 hw2' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e2
      simp only [List.cons.injEq, true_and] at e3
      obtain ⟨rfl, e4⟩ := ws_eq hw3 hw3' (nws_value hv _) (nws_value hv' _) e3
      obtain ⟨rfl, rfl⟩ := jvalue_eq hv hv' (follow_ws hw4 (by simp)) (follow_ws hw4' (by simp)) e4
      have e5 := List.append_cancel_left e4
      obtain ⟨rfl, e6⟩ := ws_eq hw4 hw4' (nws_cons (by unfold K1Json.Rfc.WsChar; decide))
          (nws_cons (by unfold K1Json.Rfc.WsChar; decide)) e5
      simp only [List.cons.injEq, true_and] at e6
      obtain ⟨rfl, rfl⟩ := jmembers_eq hrest hrest' e6
      exact ⟨rfl, rfl⟩
end

/-- Two trees that RFC 8259's grammar (§2 to §7, as `Assure.K1Json.Rfc` states it) gives for one JSON text are
equal. The proof splits on these forms and no other. Whitespace (§2): a run of the four whitespace characters ends
at the first character that is not one of them, which is a value's first character, a name's quotation mark, a
name separator, a value separator, a closing bracket or brace, or the text's end. Numbers (§6): a number ends at the
first character that is not a digit, a decimal point, `e`, `E`, `+` or `-`, which is whitespace, a value
separator, a closing bracket or brace, or the text's end; within it the minus sign is present where the first
character is one, the integer part ends at the first character that is not a digit, the fraction is present where
a decimal point follows and its digits end at the first character that is not a digit, and the exponent is the
rest. Strings (§7): a body ends at the first quotation mark that is not part of an escape. -/
theorem textTree_unique (cs : List Char) (t t' : K1Json.Rfc.Tree) (h : K1Json.Rfc.TextTree cs t)
    (h' : K1Json.Rfc.TextTree cs t') : t = t' := by
  obtain ⟨w1, v, w2, hw1, hv, hw2, rfl⟩ := h
  obtain ⟨w1', v', w2', hw1', hv', hw2', e⟩ := h'
  simp only [List.append_assoc] at e
  obtain ⟨rfl, e1⟩ := ws_eq hw1 hw1' (nws_value hv _) (nws_value hv' _) e
  exact (jvalue_eq hv hv' (follow_ws_end hw2) (follow_ws_end hw2') e1).2

theorem decode_unique (us : List K1Json.Rfc.SUnit) (s s' : List Char) (h : K1Json.Rfc.Decode us s)
    (h' : K1Json.Rfc.Decode us s') : s = s' := by
  induction h generalizing s' with
  | nil => cases h'; rfl
  | ch _ ih =>
    cases h' with
    | ch hd' => rw [ih _ hd']
  | bmp hn _ ih =>
    cases h' with
    | bmp _ hd' => rw [ih _ hd']
    | pair h1 h2 _ _ _ => omega
  | pair h1 h2 _ _ _ ih =>
    cases h' with
    | bmp hn _ => omega
    | pair _ _ _ _ hd' => rw [ih _ hd']

theorem text_inj (b : Bytes) (cs cs' : List Nat) (h : text b = some cs) (h' : text b = some cs') : cs = cs' := by
  rw [h] at h'; exact Option.some.inj h'

/-- Helper: a list of bytes has at most one text. -/
theorem isText_unique (b : Bytes) (cs cs' : List Nat) (h : IsText b cs) (h' : IsText b cs') : cs = cs' :=
  text_inj b cs cs' ((text_spec b cs).2 h) ((text_spec b cs').2 h')

theorem member_unique (m : List (List K1Json.Rfc.SUnit × K1Json.Rfc.Tree)) (ham : AtMostOneType m)
    (k k' : List K1Json.Rfc.SUnit) (v v' : K1Json.Rfc.Tree) (h1 : (k, v) ∈ m) (h2 : (k', v') ∈ m)
    (hk : IsTypeName k) (hk' : IsTypeName k') : (k, v) = (k', v') := by
  obtain ⟨i, hi, e1⟩ := List.getElem_of_mem h1
  obtain ⟨j, hj, e2⟩ := List.getElem_of_mem h2
  have := ham i j hi hj (by rw [e1]; exact hk) (by rw [e2]; exact hk')
  subst this
  rw [← e1, ← e2]

theorem pkgReads_unique (bound : Nat) (b : Bytes) (o o' : PkgOutcome) (h : PkgReads bound b o)
    (h' : PkgReads bound b o') : o = o' := by
  cases h with
  | notJsonText nj =>
    cases h' with
    | notJsonText _ => rfl
    | tooDeep hcs' ht' _ => exact (nj _ hcs' ⟨_, ht'⟩).elim
    | notObject hcs' ht' _ _ => exact (nj _ hcs' ⟨_, ht'⟩).elim
    | typeTwice hcs' ht' _ _ => exact (nj _ hcs' ⟨_, ht'⟩).elim
    | typeNotString hcs' ht' _ _ _ _ _ => exact (nj _ hcs' ⟨_, ht'⟩).elim
    | absent hcs' ht' _ _ => exact (nj _ hcs' ⟨_, ht'⟩).elim
    | present hcs' ht' _ _ _ _ _ => exact (nj _ hcs' ⟨_, ht'⟩).elim
  | tooDeep hcs ht hdeep =>
    obtain ⟨d, v, hs, hlt⟩ := hdeep
    cases h' with
    | notJsonText nj' => exact (nj' _ hcs ⟨_, ht⟩).elim
    | tooDeep _ _ _ => rfl
    | notObject hcs' ht' hd' _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; obtain rfl := textTree_unique _ _ _ ht ht'
      have := hd' d v hs; omega
    | typeTwice hcs' ht' hd' _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; obtain rfl := textTree_unique _ _ _ ht ht'
      have := hd' d v hs; omega
    | typeNotString hcs' ht' hd' _ _ _ _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; obtain rfl := textTree_unique _ _ _ ht ht'
      have := hd' d v hs; omega
    | absent hcs' ht' hd' _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; obtain rfl := textTree_unique _ _ _ ht ht'
      have := hd' d v hs; omega
    | present hcs' ht' hd' _ _ _ _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; obtain rfl := textTree_unique _ _ _ ht ht'
      have := hd' d v hs; omega
  | notObject hcs ht hd hno =>
    cases h' with
    | notJsonText nj' => exact (nj' _ hcs ⟨_, ht⟩).elim
    | tooDeep hcs' ht' hdeep' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; obtain rfl := textTree_unique _ _ _ ht ht'
      obtain ⟨d, v, hs, hlt⟩ := hdeep'; have := hd d v hs; omega
    | notObject _ _ _ _ => rfl
    | typeTwice hcs' ht' _ _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; obtain rfl := textTree_unique _ _ _ ht ht'
      exact (hno _ rfl).elim
    | typeNotString hcs' ht' _ _ _ _ _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; obtain rfl := textTree_unique _ _ _ ht ht'
      exact (hno _ rfl).elim
    | absent hcs' ht' _ _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; obtain rfl := textTree_unique _ _ _ ht ht'
      exact (hno _ rfl).elim
    | present hcs' ht' _ _ _ _ _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; obtain rfl := textTree_unique _ _ _ ht ht'
      exact (hno _ rfl).elim
  | typeTwice hcs ht hd htw =>
    cases h' with
    | notJsonText nj' => exact (nj' _ hcs ⟨_, ht⟩).elim
    | tooDeep hcs' ht' hdeep' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'; subst e
      obtain ⟨d, v, hs, hlt⟩ := hdeep'; have := hd d v hs; omega
    | notObject hcs' ht' _ hno' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'; subst e
      exact (hno' _ rfl).elim
    | typeTwice _ _ _ _ => rfl
    | typeNotString hcs' ht' _ ham' _ _ _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e; exact (htw ham').elim
    | absent hcs' ht' _ hnone' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e
      exact (htw (fun i j hi hj h1 _ => (hnone' _ _ (List.getElem_mem hi) h1).elim)).elim
    | present hcs' ht' _ ham' _ _ _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e; exact (htw ham').elim
  | typeNotString hcs ht hd ham hm hk hns =>
    cases h' with
    | notJsonText nj' => exact (nj' _ hcs ⟨_, ht⟩).elim
    | tooDeep hcs' ht' hdeep' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'; subst e
      obtain ⟨d, v, hs, hlt⟩ := hdeep'; have := hd d v hs; omega
    | notObject hcs' ht' _ hno' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'; subst e
      exact (hno' _ rfl).elim
    | typeTwice hcs' ht' _ htw' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e; exact (htw' ham).elim
    | typeNotString _ _ _ _ _ _ _ => rfl
    | absent hcs' ht' _ hnone' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e; exact (hnone' _ _ hm hk).elim
    | present hcs' ht' _ _ hm' hk' hdec' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e
      have := member_unique _ ham _ _ _ _ hm hm' hk hk'
      simp only [Prod.mk.injEq] at this
      exact (hns ⟨_, _, this.2, hdec'⟩).elim
  | absent hcs ht hd hnone =>
    cases h' with
    | notJsonText nj' => exact (nj' _ hcs ⟨_, ht⟩).elim
    | tooDeep hcs' ht' hdeep' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'; subst e
      obtain ⟨d, v, hs, hlt⟩ := hdeep'; have := hd d v hs; omega
    | notObject hcs' ht' _ hno' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'; subst e
      exact (hno' _ rfl).elim
    | typeTwice hcs' ht' _ htw' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e
      exact (htw' (fun i j hi hj h1 _ => (hnone _ _ (List.getElem_mem hi) h1).elim)).elim
    | typeNotString hcs' ht' _ _ hm' hk' _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e; exact (hnone _ _ hm' hk').elim
    | absent _ _ _ _ => rfl
    | present hcs' ht' _ _ hm' hk' _ =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e; exact (hnone _ _ hm' hk').elim
  | present hcs ht hd ham hm hk hdec =>
    cases h' with
    | notJsonText nj' => exact (nj' _ hcs ⟨_, ht⟩).elim
    | tooDeep hcs' ht' hdeep' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'; subst e
      obtain ⟨d, v, hs, hlt⟩ := hdeep'; have := hd d v hs; omega
    | notObject hcs' ht' _ hno' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'; subst e
      exact (hno' _ rfl).elim
    | typeTwice hcs' ht' _ htw' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e; exact (htw' ham).elim
    | typeNotString hcs' ht' _ _ hm' hk' hns' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e
      have := member_unique _ ham _ _ _ _ hm' hm hk' hk
      simp only [Prod.mk.injEq] at this
      exact (hns' ⟨_, _, this.2, hdec⟩).elim
    | absent hcs' ht' _ hnone' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e; exact (hnone' _ _ hm hk).elim
    | present hcs' ht' _ _ hm' hk' hdec' =>
      obtain rfl := isText_unique b _ _ hcs hcs'; have e := textTree_unique _ _ _ ht ht'
      cases e
      have := member_unique _ ham _ _ _ _ hm hm' hk hk'
      simp only [Prod.mk.injEq, K1Json.Rfc.Tree.str.injEq] at this
      obtain ⟨_, rfl⟩ := this
      rw [decode_unique _ _ _ hdec hdec']

theorem readPackageJson_spec (bound : Nat) (b : Bytes) : PkgReads bound b (readPackageJson bound b) :=
  Classical.choose_spec (pkgReads_total bound b)

theorem readPackageJson_iff (bound : Nat) (b : Bytes) (o : PkgOutcome) :
    readPackageJson bound b = o ↔ PkgReads bound b o := by
  constructor
  · intro h; rw [← h]; exact readPackageJson_spec bound b
  · intro h; exact pkgReads_unique bound b _ _ (readPackageJson_spec bound b) h

/-- A JSON value's characters begin with an ASCII character (RFC 8259 §3 to §7: a literal's letter, a minus sign
or a digit, a quotation mark, a bracket or a brace). -/
theorem jvalue_head (v : List Char) (t : K1Json.Rfc.Tree) (h : K1Json.Rfc.JValue v t) :
    ∃ c r, v = c :: r ∧ c.toNat < 0x80 := by
  cases h with
  | tru => exact ⟨'t', _, rfl, by decide⟩
  | fls => exact ⟨'f', _, rfl, by decide⟩
  | nul => exact ⟨'n', _, rfl, by decide⟩
  | num hn =>
    cases hn with
    | mk hi _ _ =>
      split
      · exact ⟨'-', _, by simp <;> rfl, by decide⟩
      · cases hi with
        | zero => exact ⟨'0', _, by simp <;> rfl, by decide⟩
        | @lead c ds hc _ =>
          refine ⟨c, _, by simp <;> rfl, ?_⟩
          obtain ⟨_, h2⟩ := hc
          have : c.toNat ≤ 57 := by
            rw [Char.le_def] at h2
            exact (UInt32.le_iff_toNat_le).1 h2
          omega
  | str _ => exact ⟨Char.ofNat 34, _, rfl, by decide⟩
  | arrEmpty _ => exact ⟨'[', _, rfl, by decide⟩
  | arr _ => exact ⟨'[', _, rfl, by decide⟩
  | objEmpty _ => exact ⟨'{', _, rfl, by decide⟩
  | obj _ => exact ⟨'{', _, rfl, by decide⟩

/-- An RFC 8259 JSON text begins with an ASCII character (its whitespace, or its value's first character). -/
theorem textTree_head (cs : List Char) (t : K1Json.Rfc.Tree) (h : K1Json.Rfc.TextTree cs t) :
    ∃ c r, cs = c :: r ∧ c.toNat < 0x80 := by
  obtain ⟨w1, v, w2, hw1, hv, _, rfl⟩ := h
  cases hw1 with
  | nil =>
    obtain ⟨c, r, rfl, hc⟩ := jvalue_head v t hv
    exact ⟨c, r ++ w2, by simp, hc⟩
  | @cons c w hc _ =>
    refine ⟨c, w ++ (v ++ w2), by simp, ?_⟩
    rcases hc with rfl | rfl | rfl | rfl <;> decide

theorem pkgReads_bom (bound : Nat) (b : Bytes) (o : PkgOutcome) (h : PkgReads bound (0xEF :: 0xBB :: 0xBF :: b) o) :
    o = .failed .notJsonText := by
  have bad : ∀ cs t, IsText (0xEF :: 0xBB :: 0xBF :: b) cs → ¬ K1Json.Rfc.TextTree (chars cs) t := by
    intro cs t hcs ht
    have h0 := text_keeps_bom b cs ((text_spec _ cs).2 hcs)
    obtain ⟨c, r, hc, hlt⟩ := textTree_head _ _ ht
    cases cs with
    | nil => simp at h0
    | cons c0 cs' =>
      simp only [List.head?_cons, Option.some.injEq] at h0
      subst h0
      simp only [chars, List.map_cons, List.cons.injEq] at hc
      rw [← hc.1] at hlt
      exact absurd hlt (by decide)
  cases h with
  | notJsonText _ => rfl
  | tooDeep hcs ht _ => exact absurd ht (bad _ _ hcs)
  | notObject hcs ht _ _ => exact absurd ht (bad _ _ hcs)
  | typeTwice hcs ht _ _ => exact absurd ht (bad _ _ hcs)
  | typeNotString hcs ht _ _ _ _ _ => exact absurd ht (bad _ _ hcs)
  | absent hcs ht _ _ => exact absurd ht (bad _ _ hcs)
  | present hcs ht _ _ _ _ _ => exact absurd ht (bad _ _ hcs)

theorem pkg_bom_fails_first (bound : Nat) (b : Bytes) :
    readPackageJson bound (0xEF :: 0xBB :: 0xBF :: b) = .failed .notJsonText := by
  have hs := readPackageJson_spec bound (0xEF :: 0xBB :: 0xBF :: b)
  generalize readPackageJson bound (0xEF :: 0xBB :: 0xBF :: b) = o at hs ⊢
  have bad : ∀ cs t, IsText (0xEF :: 0xBB :: 0xBF :: b) cs → ¬ K1Json.Rfc.TextTree (chars cs) t := by
    intro cs t hcs ht
    have h0 := text_keeps_bom b cs ((text_spec _ cs).2 hcs)
    obtain ⟨c, r, hc, hlt⟩ := textTree_head _ _ ht
    cases cs with
    | nil => simp at h0
    | cons c0 cs' =>
      simp only [List.head?_cons, Option.some.injEq] at h0
      subst h0
      simp only [chars, List.map_cons, List.cons.injEq] at hc
      rw [← hc.1] at hlt
      exact absurd hlt (by decide)
  cases hs with
  | notJsonText _ => rfl
  | tooDeep hcs ht _ => exact absurd ht (bad _ _ hcs)
  | notObject hcs ht _ _ => exact absurd ht (bad _ _ hcs)
  | typeTwice hcs ht _ _ => exact absurd ht (bad _ _ hcs)
  | typeNotString hcs ht _ _ _ _ _ => exact absurd ht (bad _ _ hcs)
  | absent hcs ht _ _ => exact absurd ht (bad _ _ hcs)
  | present hcs ht _ _ _ _ _ => exact absurd ht (bad _ _ hcs)

/-! ## The reasons and the three lists -/

/-- The module goal's case, which the part that states the goal supplies: reason 7's case, a cause outside the
text; or reason 11's, the two trees. The argument's type is that part's. -/
inductive GoalCase (G : Type) where
  | outsideText (c : G)
  | twoTrees (c : G)
  deriving DecidableEq, Repr

/-- The goal's part, a parameter: a function from an input and a path to an optional goal case. -/
abbrev GoalFn (G : Type) := Input → Path → Option (GoalCase G)

/-- Which of reason 2's two cases holds: the entry is unreadable; or it is a readable source file that holds no
parse record. -/
inductive UnusableCase where
  | unreadable
  | noParseRecord
  deriving DecidableEq, Repr

/-- The fourteen reasons, in order, each with its typed arguments; a reason read on a parse record carries that
record's place. -/
inductive Reason (G : Type) where
  | pathForm (fault : PathFault)
  | entryUnusable (which : UnusableCase)
  | notARegularFile
  | overSizeBound (bytes bound : Nat)
  | notUtf8 (offset : Nat)
  | dataReadingFailed (step : PkgStep)
  | moduleGoalOutsideText (c : G)
  | diagnosticReported (code offset : Nat) (place : Place)
  | errorMarkWithoutDiagnostic (offset : Nat) (place : Place)
  | missingNodeWithoutDiagnostic (offset : Nat) (place : Place)
  | moduleGoalTwoTrees (c : G)
  | lineStartsDiffer (index : Nat) (place : Place)
  | positionWithoutByteOffset (offset : Nat) (which : NoByteOffset) (place : Place)
  | tooDeepForTheForm (depth bound : Nat) (place : Place)
  deriving DecidableEq, Repr

/-- The reasons' fourteen codes, the reasons without their arguments. -/
inductive ReasonCode where
  | pathForm | entryUnusable | notARegularFile | overSizeBound | notUtf8 | dataReadingFailed
  | moduleGoalOutsideText | diagnosticReported | errorMarkWithoutDiagnostic | missingNodeWithoutDiagnostic
  | moduleGoalTwoTrees | lineStartsDiffer | positionWithoutByteOffset | tooDeepForTheForm
  deriving DecidableEq, Repr

/-- A reason's code. -/
def Reason.code {G : Type} : Reason G → ReasonCode
  | .pathForm _ => .pathForm
  | .entryUnusable _ => .entryUnusable
  | .notARegularFile => .notARegularFile
  | .overSizeBound _ _ => .overSizeBound
  | .notUtf8 _ => .notUtf8
  | .dataReadingFailed _ => .dataReadingFailed
  | .moduleGoalOutsideText _ => .moduleGoalOutsideText
  | .diagnosticReported _ _ _ => .diagnosticReported
  | .errorMarkWithoutDiagnostic _ _ => .errorMarkWithoutDiagnostic
  | .missingNodeWithoutDiagnostic _ _ => .missingNodeWithoutDiagnostic
  | .moduleGoalTwoTrees _ => .moduleGoalTwoTrees
  | .lineStartsDiffer _ _ => .lineStartsDiffer
  | .positionWithoutByteOffset _ _ _ => .positionWithoutByteOffset
  | .tooDeepForTheForm _ _ _ => .tooDeepForTheForm

/-- The order of the reasons, 1 to 14, stated on the codes; a reason's place in the order is its code's. -/
def ReasonCode.order : ReasonCode → Nat
  | .pathForm => 1
  | .entryUnusable => 2
  | .notARegularFile => 3
  | .overSizeBound => 4
  | .notUtf8 => 5
  | .dataReadingFailed => 6
  | .moduleGoalOutsideText => 7
  | .diagnosticReported => 8
  | .errorMarkWithoutDiagnostic => 9
  | .missingNodeWithoutDiagnostic => 10
  | .moduleGoalTwoTrees => 11
  | .lineStartsDiffer => 12
  | .positionWithoutByteOffset => 13
  | .tooDeepForTheForm => 14

/-- Reason 1 applies: some fault of form holds of the path. -/
def P1 (I : Input) (p : Path) : Prop := ∃ f, FaultHolds I p f

/-- Reason 2 applies: the entry is unreadable; or it is a file of one of the two regular modes, within the bound for
one file, well-formed UTF-8, with one of the eight suffixes, which holds no parse record. -/
def P2 (I : Input) (p : Path) : Prop :=
  I.entry p = some .unreadable ∨
  ∃ m b, I.entry p = some (.file m b .zero) ∧ (m = .regular ∨ m = .executable) ∧
    b.length ≤ I.bounds.fileBytes ∧ WellFormed b ∧ HasSourceSuffix p

/-- Reason 3 applies: the entry is a file whose mode is the third. -/
def P3 (I : Input) (p : Path) : Prop := ∃ b r, I.entry p = some (.file .other b r)

/-- Reason 4 applies: the entry is a file with more bytes than the bound for one file. -/
def P4 (I : Input) (p : Path) : Prop :=
  ∃ m b r, I.entry p = some (.file m b r) ∧ I.bounds.fileBytes < b.length

/-- Reason 5 applies: the entry is a file, the path has one of the eight suffixes, and the bytes are not well-formed
UTF-8. -/
def P5 (I : Input) (p : Path) : Prop :=
  ∃ m b r, I.entry p = some (.file m b r) ∧ HasSourceSuffix p ∧ ¬ WellFormed b

/-- Reason 6 applies: the entry is a file, the last segment is `package.json`, and some outcome of the bytes and the
bound, by the relation `PkgReads`, is a failing step. -/
def P6 (I : Input) (p : Path) : Prop :=
  ∃ m b r s, I.entry p = some (.file m b r) ∧ lastSegment p = packageJson ∧
    PkgReads I.bounds.jsonDepth b (.failed s)

/-- Reason 7 applies: the path has one of the eight suffixes and the goal function gives a case outside the text. -/
def P7 {G : Type} (g : GoalFn G) (I : Input) (p : Path) : Prop :=
  HasSourceSuffix p ∧ ∃ c, g I p = some (.outsideText c)

/-- Reason 8 applies: one of the eight suffixes, and some parse record of the entry holds a diagnostic. -/
def P8 (I : Input) (p : Path) : Prop :=
  HasSourceSuffix p ∧ ∃ m b rs pl r, I.entry p = some (.file m b rs) ∧ rs.atPlace pl = some r ∧
    r.diagnostics ≠ []

/-- Reason 9 applies: one of the eight suffixes, and some parse record of the entry holds no diagnostic and holds an
error mark. -/
def P9 (I : Input) (p : Path) : Prop :=
  HasSourceSuffix p ∧ ∃ m b rs pl r, I.entry p = some (.file m b rs) ∧ rs.atPlace pl = some r ∧
    r.diagnostics = [] ∧ r.errorMarks ≠ []

/-- Reason 10 applies: one of the eight suffixes, and some parse record of the entry holds no diagnostic and holds a
missing node. -/
def P10 (I : Input) (p : Path) : Prop :=
  HasSourceSuffix p ∧ ∃ m b rs pl r, I.entry p = some (.file m b rs) ∧ rs.atPlace pl = some r ∧
    r.diagnostics = [] ∧ r.missingNodes ≠ []

/-- Reason 11 applies: the path has one of the eight suffixes and the goal function gives the case of the two
trees. -/
def P11 {G : Type} (g : GoalFn G) (I : Input) (p : Path) : Prop :=
  HasSourceSuffix p ∧ ∃ c, g I p = some (.twoTrees c)

/-- Reason 12 applies: one of the eight suffixes, the entry holds well-formed bytes, and for some parse record of
it the comparison of line starts gives an index. -/
def P12 (I : Input) (p : Path) : Prop :=
  HasSourceSuffix p ∧ ∃ m b rs pl r cs i, I.entry p = some (.file m b rs) ∧ IsText b cs ∧
    rs.atPlace pl = some r ∧ compareStarts (lineStarts cs) r.lineStarts = some i

/-- Reason 13 applies: one of the eight suffixes, the entry holds well-formed bytes, and some parse record of it holds
a position where the byte offset is not defined. -/
def P13 (I : Input) (p : Path) : Prop :=
  HasSourceSuffix p ∧ ∃ m b rs pl r cs q w, I.entry p = some (.file m b rs) ∧ IsText b cs ∧
    rs.atPlace pl = some r ∧ q ∈ r.positions ∧ byteOffset cs q = .error w

/-- Reason 14 applies: one of the eight suffixes, and some parse record of the entry has a depth more than the bound
for a tree. -/
def P14 (I : Input) (p : Path) : Prop :=
  HasSourceSuffix p ∧ ∃ m b rs pl r, I.entry p = some (.file m b rs) ∧ rs.atPlace pl = some r ∧
    I.bounds.treeDepth < r.depth

/-- When the reason of each code applies, by its own predicate. -/
def Applies {G : Type} (g : GoalFn G) (I : Input) (p : Path) : ReasonCode → Prop
  | .pathForm => P1 I p
  | .entryUnusable => P2 I p
  | .notARegularFile => P3 I p
  | .overSizeBound => P4 I p
  | .notUtf8 => P5 I p
  | .dataReadingFailed => P6 I p
  | .moduleGoalOutsideText => P7 g I p
  | .diagnosticReported => P8 I p
  | .errorMarkWithoutDiagnostic => P9 I p
  | .missingNodeWithoutDiagnostic => P10 I p
  | .moduleGoalTwoTrees => P11 g I p
  | .lineStartsDiffer => P12 I p
  | .positionWithoutByteOffset => P13 I p
  | .tooDeepForTheForm => P14 I p

/-- A diagnostic of the least offset and, among those, the least code. -/
def IsLeastDiagnostic (ds : List (Nat × Nat)) (d : Nat × Nat) : Prop :=
  d ∈ ds ∧ ∀ e ∈ ds, d.2 < e.2 ∨ (d.2 = e.2 ∧ d.1 ≤ e.1)

/-- A least offset of a list. -/
def IsLeast (l : List Nat) (n : Nat) : Prop := n ∈ l ∧ ∀ k ∈ l, n ≤ k

/-- The least position of a record without a byte offset in the text, and which case it is. -/
def IsLeastNoOffset (cs : List Nat) (qs : List Nat) (q : Nat) (w : NoByteOffset) : Prop :=
  q ∈ qs ∧ byteOffset cs q = .error w ∧ ∀ q' ∈ qs, (∃ w', byteOffset cs q' = .error w') → q ≤ q'

/-- The record at place `pl` is the first record, in the entry's order, that meets the condition `C`. -/
def FirstMeets (rs : Records) (C : ParseRecord → Prop) (pl : Place) (r : ParseRecord) : Prop :=
  rs.atPlace pl = some r ∧ C r ∧ (pl = .second → ∀ r0, rs.atPlace .first = some r0 → ¬ C r0)

/-- The arguments each reason carries, by what it says of the path; a reason read on a parse record takes them from
the first record, in the entry's order, that meets its predicate's condition, and carries that record's place. -/
def ArgsOf {G : Type} (g : GoalFn G) (I : Input) (p : Path) : Reason G → Prop
  | .pathForm f => FirstFault I p f
  | .entryUnusable .unreadable => I.entry p = some .unreadable
  | .entryUnusable .noParseRecord => ∃ m b, I.entry p = some (.file m b .zero) ∧
      (m = .regular ∨ m = .executable) ∧ b.length ≤ I.bounds.fileBytes ∧ WellFormed b ∧ HasSourceSuffix p
  | .notARegularFile => True
  | .overSizeBound n k => (∃ m b r, I.entry p = some (.file m b r) ∧ n = b.length) ∧ k = I.bounds.fileBytes
  | .notUtf8 o => ∃ m b r, I.entry p = some (.file m b r) ∧ ScanStop b o
  | .dataReadingFailed s => ∃ m b r, I.entry p = some (.file m b r) ∧ PkgReads I.bounds.jsonDepth b (.failed s)
  | .moduleGoalOutsideText c => g I p = some (.outsideText c)
  | .diagnosticReported c o pl => ∃ m b rs r, I.entry p = some (.file m b rs) ∧
      FirstMeets rs (fun r => r.diagnostics ≠ []) pl r ∧ IsLeastDiagnostic r.diagnostics (c, o)
  | .errorMarkWithoutDiagnostic o pl => ∃ m b rs r, I.entry p = some (.file m b rs) ∧
      FirstMeets rs (fun r => r.diagnostics = [] ∧ r.errorMarks ≠ []) pl r ∧ IsLeast r.errorMarks o
  | .missingNodeWithoutDiagnostic o pl => ∃ m b rs r, I.entry p = some (.file m b rs) ∧
      FirstMeets rs (fun r => r.diagnostics = [] ∧ r.missingNodes ≠ []) pl r ∧ IsLeast r.missingNodes o
  | .moduleGoalTwoTrees c => g I p = some (.twoTrees c)
  | .lineStartsDiffer i pl => ∃ m b rs r cs, I.entry p = some (.file m b rs) ∧ IsText b cs ∧
      FirstMeets rs (fun r => ∃ j, compareStarts (lineStarts cs) r.lineStarts = some j) pl r ∧
      compareStarts (lineStarts cs) r.lineStarts = some i
  | .positionWithoutByteOffset q w pl => ∃ m b rs r cs, I.entry p = some (.file m b rs) ∧ IsText b cs ∧
      FirstMeets rs (fun r => ∃ q' w', q' ∈ r.positions ∧ byteOffset cs q' = .error w') pl r ∧
      IsLeastNoOffset cs r.positions q w
  | .tooDeepForTheForm d k pl => (∃ m b rs r, I.entry p = some (.file m b rs) ∧
      FirstMeets rs (fun r => I.bounds.treeDepth < r.depth) pl r ∧ d = r.depth) ∧ k = I.bounds.treeDepth

/-- What the reading says of one path. -/
inductive Answer (G : Type) where
  | source
  | data (bytes : Bytes)
  | listed (reason : Reason G)
  deriving DecidableEq, Repr

/-- What the reading says of one path, by predicates with no choice in them: listed with a reason whose predicate
holds, whose arguments are what it says of the path, and before which no reason's predicate holds; or, where no
reason's predicate holds, read as source where the suffix is one of the eight and carried as data, the entry's
bytes, where it is not. -/
def IsAnswer {G : Type} (g : GoalFn G) (I : Input) (p : Path) : Answer G → Prop
  | .listed r => Applies g I p r.code ∧ ArgsOf g I p r ∧ ∀ k, k.order < r.code.order → ¬ Applies g I p k
  | .source => (∀ k, ¬ Applies g I p k) ∧ HasSourceSuffix p
  | .data b => (∀ k, ¬ Applies g I p k) ∧ ¬ HasSourceSuffix p ∧ ∃ m rs, I.entry p = some (.file m b rs)

/-- A least element of a list among those of a property. -/
theorem exists_least_of (l : List Nat) (P : Nat → Prop) (h : ∃ q ∈ l, P q) :
    ∃ q ∈ l, P q ∧ ∀ q' ∈ l, P q' → q ≤ q' := by
  obtain ⟨q, hq, hP⟩ := h
  induction q using Nat.strongRecOn with
  | _ q ih =>
    by_cases hlt : ∃ q' ∈ l, P q' ∧ q' < q
    · obtain ⟨q', hq', hP', hlt'⟩ := hlt
      exact ih q' hlt' hq' hP'
    · exact ⟨q, hq, hP, fun q' hq' hP' => Nat.le_of_not_lt (fun h => hlt ⟨q', hq', hP', h⟩)⟩

theorem least_diagnostic_exists (ds : List (Nat × Nat)) (h : ds ≠ []) : ∃ d, IsLeastDiagnostic ds d := by
  obtain ⟨e, he⟩ := List.exists_mem_of_ne_nil ds h
  obtain ⟨o, ho, _, homin⟩ := exists_least_of (ds.map Prod.snd) (fun _ => True)
    ⟨e.2, List.mem_map_of_mem he, trivial⟩
  obtain ⟨d0, hd0, hd0o⟩ := List.mem_map.1 ho
  have h0 : (d0.1, o) ∈ ds := by rw [← hd0o]; exact hd0
  obtain ⟨c, _, hco, hcmin⟩ := exists_least_of (ds.map Prod.fst) (fun c => (c, o) ∈ ds)
    ⟨d0.1, List.mem_map_of_mem hd0, h0⟩
  refine ⟨(c, o), hco, fun e he => ?_⟩
  have h1 := homin e.2 (List.mem_map_of_mem he) trivial
  rcases Nat.lt_or_eq_of_le h1 with hlt | heq
  · exact Or.inl hlt
  · refine Or.inr ⟨heq, hcmin e.1 (List.mem_map_of_mem he) ?_⟩
    have : (e.1, e.2) ∈ ds := he
    rw [heq]; exact this

theorem firstMeets_exists (rs : Records) (C : ParseRecord → Prop) (h : ∃ pl r, rs.atPlace pl = some r ∧ C r) :
    ∃ pl r, FirstMeets rs C pl r := by
  obtain ⟨pl, r, hr, hc⟩ := h
  cases rs with
  | zero => cases pl <;> simp [Records.atPlace] at hr
  | one r1 =>
    cases pl with
    | first => exact ⟨.first, r, hr, hc, fun h => nomatch h⟩
    | second => simp [Records.atPlace] at hr
  | two r1 r2 =>
    by_cases h1 : C r1
    · exact ⟨.first, r1, rfl, h1, fun h => nomatch h⟩
    · cases pl with
      | first =>
        simp only [Records.atPlace, Option.some.injEq] at hr
        subst hr; exact absurd hc h1
      | second =>
        refine ⟨.second, r, hr, hc, fun _ r0 h0 => ?_⟩
        simp only [Records.atPlace, Option.some.injEq] at h0
        subst h0; exact h1

theorem args_exist {G : Type} (g : GoalFn G) (I : Input) (p : Path) (k : ReasonCode) (h : Applies g I p k) :
    ∃ r : Reason G, r.code = k ∧ ArgsOf g I p r := by
  cases k with
  | pathForm =>
    obtain ⟨f0, hf0⟩ := h
    cases hp : pathFault I p with
    | none => exact absurd hf0 ((pathFault_none I p).1 hp f0)
    | some f => exact ⟨.pathForm f, rfl, (pathFault_spec I p f).1 hp⟩
  | entryUnusable =>
    rcases h with he | ⟨m, b, he, hm, hl, hw, hs⟩
    · exact ⟨.entryUnusable .unreadable, rfl, he⟩
    · exact ⟨.entryUnusable .noParseRecord, rfl, m, b, he, hm, hl, hw, hs⟩
  | notARegularFile => exact ⟨.notARegularFile, rfl, trivial⟩
  | overSizeBound =>
    obtain ⟨m, b, r, he, _⟩ := h
    exact ⟨.overSizeBound b.length I.bounds.fileBytes, rfl, ⟨m, b, r, he, rfl⟩, rfl⟩
  | notUtf8 =>
    obtain ⟨m, b, r, he, _, _⟩ := h
    obtain ⟨o, ho⟩ := scanStop_exists b
    exact ⟨.notUtf8 o, rfl, m, b, r, he, ho⟩
  | dataReadingFailed =>
    obtain ⟨m, b, r, s, he, _, hs⟩ := h
    exact ⟨.dataReadingFailed s, rfl, m, b, r, he, hs⟩
  | moduleGoalOutsideText => obtain ⟨_, c, hc⟩ := h; exact ⟨.moduleGoalOutsideText c, rfl, hc⟩
  | diagnosticReported =>
    obtain ⟨_, m, b, rs, pl, r, he, hr, hd⟩ := h
    obtain ⟨pl0, r0, hf⟩ := firstMeets_exists rs (fun r => r.diagnostics ≠ []) ⟨pl, r, hr, hd⟩
    obtain ⟨d, hd'⟩ := least_diagnostic_exists r0.diagnostics hf.2.1
    exact ⟨.diagnosticReported d.1 d.2 pl0, rfl, m, b, rs, r0, he, hf, hd'⟩
  | errorMarkWithoutDiagnostic =>
    obtain ⟨_, m, b, rs, pl, r, he, hr, hd, hne⟩ := h
    obtain ⟨pl0, r0, hf⟩ :=
      firstMeets_exists rs (fun r => r.diagnostics = [] ∧ r.errorMarks ≠ []) ⟨pl, r, hr, hd, hne⟩
    obtain ⟨x, hx⟩ := List.exists_mem_of_ne_nil _ hf.2.1.2
    obtain ⟨o, ho, _, hmin⟩ := exists_least_of r0.errorMarks (fun _ => True) ⟨x, hx, trivial⟩
    exact ⟨.errorMarkWithoutDiagnostic o pl0, rfl, m, b, rs, r0, he, hf, ho, fun k hk => hmin k hk trivial⟩
  | missingNodeWithoutDiagnostic =>
    obtain ⟨_, m, b, rs, pl, r, he, hr, hd, hne⟩ := h
    obtain ⟨pl0, r0, hf⟩ :=
      firstMeets_exists rs (fun r => r.diagnostics = [] ∧ r.missingNodes ≠ []) ⟨pl, r, hr, hd, hne⟩
    obtain ⟨x, hx⟩ := List.exists_mem_of_ne_nil _ hf.2.1.2
    obtain ⟨o, ho, _, hmin⟩ := exists_least_of r0.missingNodes (fun _ => True) ⟨x, hx, trivial⟩
    exact ⟨.missingNodeWithoutDiagnostic o pl0, rfl, m, b, rs, r0, he, hf, ho, fun k hk => hmin k hk trivial⟩
  | moduleGoalTwoTrees => obtain ⟨_, c, hc⟩ := h; exact ⟨.moduleGoalTwoTrees c, rfl, hc⟩
  | lineStartsDiffer =>
    obtain ⟨_, m, b, rs, pl, r, cs, i, he, ht, hr, hi⟩ := h
    obtain ⟨pl0, r0, hf⟩ := firstMeets_exists rs
      (fun r => ∃ j, compareStarts (lineStarts cs) r.lineStarts = some j) ⟨pl, r, hr, i, hi⟩
    obtain ⟨j, hj⟩ := hf.2.1
    exact ⟨.lineStartsDiffer j pl0, rfl, m, b, rs, r0, cs, he, ht, hf, hj⟩
  | positionWithoutByteOffset =>
    obtain ⟨_, m, b, rs, pl, r, cs, q, w, he, ht, hr, hq, hw⟩ := h
    obtain ⟨pl0, r0, hf⟩ := firstMeets_exists rs
      (fun r => ∃ q' w', q' ∈ r.positions ∧ byteOffset cs q' = .error w') ⟨pl, r, hr, q, w, hq, hw⟩
    obtain ⟨q1, w1, hq1, hw1⟩ := hf.2.1
    obtain ⟨q0, hq0, ⟨w0, hw0⟩, hmin⟩ := exists_least_of r0.positions (fun q => ∃ w, byteOffset cs q = .error w)
      ⟨q1, hq1, w1, hw1⟩
    exact ⟨.positionWithoutByteOffset q0 w0 pl0, rfl, m, b, rs, r0, cs, he, ht, hf, hq0, hw0, hmin⟩
  | tooDeepForTheForm =>
    obtain ⟨_, m, b, rs, pl, r, he, hr, hd⟩ := h
    obtain ⟨pl0, r0, hf⟩ := firstMeets_exists rs (fun r => I.bounds.treeDepth < r.depth) ⟨pl, r, hr, hd⟩
    exact ⟨.tooDeepForTheForm r0.depth I.bounds.treeDepth pl0, rfl, ⟨m, b, rs, r0, he, hf, rfl⟩, rfl⟩

theorem least_reason_exists {G : Type} (g : GoalFn G) (I : Input) (p : Path) (k : ReasonCode)
    (h : Applies g I p k) :
    ∃ r : Reason G, Applies g I p r.code ∧ ArgsOf g I p r ∧
      ∀ k', k'.order < r.code.order → ¬ Applies g I p k' := by
  have least : ∀ n (k : ReasonCode), k.order = n → Applies g I p k →
      ∃ k0, Applies g I p k0 ∧ ∀ k', k'.order < k0.order → ¬ Applies g I p k' := by
    intro n
    induction n using Nat.strongRecOn with
    | _ n ih =>
      intro k hn hk
      by_cases hlt : ∃ k', k'.order < k.order ∧ Applies g I p k'
      · obtain ⟨k', hlt', hk'⟩ := hlt
        exact ih k'.order (hn ▸ hlt') k' rfl hk'
      · exact ⟨k, hk, fun k' hlt' hk' => hlt ⟨k', hlt', hk'⟩⟩
  obtain ⟨k0, hk0, hmin⟩ := least k.order k rfl h
  obtain ⟨r, hr, ha⟩ := args_exist g I p k0 hk0
  subst hr
  exact ⟨r, hk0, ha, hmin⟩

open Classical in
/-- The listing. A path is listed with the least reason, in the order, whose predicate holds, its arguments
what the reason says of the path; with none, it is read as source where its suffix is one of the eight, and carried
as data where it is not. -/
noncomputable def listing {G : Type} (g : GoalFn G) (I : Input) (p : Path) : Answer G :=
  if h : ∃ k, Applies g I p k then .listed (Classical.choose (least_reason_exists g I p _ (Classical.choose_spec h)))
  else if HasSourceSuffix p then .source
  else match I.entry p with
    | some (.file _ b _) => .data b
    | _ => .data []

open Classical in
/-- The paths of list 1, read as source. -/
noncomputable def list1 {G : Type} (g : GoalFn G) (I : Input) : List Path :=
  I.paths.filter (fun p => decide (listing g I p = .source))

/-- The paths of list 2, carried as data, with their bytes. -/
noncomputable def list2 {G : Type} (g : GoalFn G) (I : Input) : List (Path × Bytes) :=
  I.paths.filterMap (fun p => match listing g I p with | .data b => some (p, b) | _ => none)

/-- The paths of list 3, listed and not read, with their reasons. -/
noncomputable def list3 {G : Type} (g : GoalFn G) (I : Input) : List (Path × Reason G) :=
  I.paths.filterMap (fun p => match listing g I p with | .listed r => some (p, r) | _ => none)

/-! ### Theorems: the reasons and the three lists -/

theorem entry_of_mem (I : Input) (p : Path) (hp : p ∈ I.paths) : ∃ e, I.entry p = some e := by
  unfold Input.entry
  unfold Input.paths at hp
  revert hp
  generalize I.entries = l
  intro hp
  induction l with
  | nil => simp at hp
  | cons x xs ih =>
    unfold List.lookup
    split
    · exact ⟨_, rfl⟩
    · simp only [List.map_cons, List.mem_cons] at hp
      rcases hp with h | h
      · rename_i hne; subst h; simp_all
      · exact ih h

theorem reasonCode_order_injective (a b : ReasonCode) (h : a.order = b.order) : a = b := by
  cases a <;> cases b <;> simp_all [ReasonCode.order]

theorem exactly_one_list {G : Type} (g : GoalFn G) (I : Input) (p : Path) (hp : p ∈ I.paths) :
    (p ∈ list1 g I ∧ (∀ b, (p, b) ∉ list2 g I) ∧ ∀ r, (p, r) ∉ list3 g I) ∨
    (p ∉ list1 g I ∧ (∃ b, (p, b) ∈ list2 g I) ∧ ∀ r, (p, r) ∉ list3 g I) ∨
    (p ∉ list1 g I ∧ (∀ b, (p, b) ∉ list2 g I) ∧ ∃ r, (p, r) ∈ list3 g I) := by
  have m1 : p ∈ list1 g I ↔ listing g I p = .source := by
    unfold list1; simp [List.mem_filter, hp]
  have m2 : ∀ b, (p, b) ∈ list2 g I ↔ listing g I p = .data b := by
    intro b; unfold list2
    simp only [List.mem_filterMap]
    constructor
    · rintro ⟨q, _, hq⟩
      split at hq
      · rename_i b' hb; simp only [Option.some.injEq, Prod.mk.injEq] at hq
        obtain ⟨rfl, rfl⟩ := hq; exact hb
      · cases hq
    · intro hb; exact ⟨p, hp, by rw [hb]⟩
  have m3 : ∀ r, (p, r) ∈ list3 g I ↔ listing g I p = .listed r := by
    intro r; unfold list3
    simp only [List.mem_filterMap]
    constructor
    · rintro ⟨q, _, hq⟩
      split at hq
      · rename_i r' hr; simp only [Option.some.injEq, Prod.mk.injEq] at hq
        obtain ⟨rfl, rfl⟩ := hq; exact hr
      · cases hq
    · intro hr; exact ⟨p, hp, by rw [hr]⟩
  simp only [m1, m2, m3]
  cases listing g I p with
  | source => left; simp
  | data b => right; left; simp
  | listed r => right; right; simp

theorem listing_listed_iff {G : Type} (g : GoalFn G) (I : Input) (p : Path) :
    (∃ r, listing g I p = .listed r) ↔ ∃ k, Applies g I p k := by
  unfold listing
  by_cases h : ∃ k, Applies g I p k
  · simp [h]
  · simp only [h, ↓reduceDIte, iff_false]
    rintro ⟨r, hr⟩
    split at hr
    · cases hr
    · split at hr <;> cases hr

theorem listing_least {G : Type} (g : GoalFn G) (I : Input) (p : Path) (r : Reason G)
    (h : listing g I p = .listed r) :
    Applies g I p r.code ∧ ArgsOf g I p r ∧ ∀ k, k.order < r.code.order → ¬ Applies g I p k := by
  unfold listing at h
  by_cases hk : ∃ k, Applies g I p k
  · simp only [hk, ↓reduceDIte, Answer.listed.injEq] at h
    subst h
    exact Classical.choose_spec (least_reason_exists g I p _ (Classical.choose_spec hk))
  · simp only [hk, ↓reduceDIte] at h
    split at h
    · cases h
    · split at h <;> cases h

theorem listing_le_applies {G : Type} (g : GoalFn G) (I : Input) (p : Path) (r : Reason G)
    (h : listing g I p = .listed r) (k : ReasonCode) (hk : Applies g I p k) : r.code.order ≤ k.order :=
  Nat.le_of_not_lt (fun hlt => (listing_least g I p r h).2.2 k hlt hk)

theorem listing_not_higher {G : Type} (g : GoalFn G) (I : Input) (p : Path) (r : Reason G)
    (h : listing g I p = .listed r) (k k' : ReasonCode) (hk : Applies g I p k) (hlt : k.order < k'.order) :
    r.code ≠ k' := by
  intro hc
  have := listing_le_applies g I p r h k hk
  rw [hc] at this
  omega

theorem listing_unlisted {G : Type} (g : GoalFn G) (I : Input) (p : Path) (hp : p ∈ I.paths)
    (h : ∀ k, ¬ Applies g I p k) :
    (HasSourceSuffix p → listing g I p = .source) ∧
    (¬ HasSourceSuffix p → ∃ m b r, I.entry p = some (.file m b r) ∧ listing g I p = .data b) := by
  have hk : ¬ ∃ k, Applies g I p k := fun ⟨k, hk⟩ => h k hk
  constructor
  · intro hs
    unfold listing
    simp only [hk, ↓reduceDIte, hs, ite_true]
  · intro hs
    obtain ⟨e, he⟩ := entry_of_mem I p hp
    cases e with
    | unreadable => exact (h .entryUnusable (Or.inl he)).elim
    | file m b r =>
      refine ⟨m, b, r, he, ?_⟩
      unfold listing
      simp only [hk, ↓reduceDIte, hs, ite_false, he]

theorem lookup_perm {β : Type} (a : Path) {l1 l2 : List (Path × β)} (hp : l1.Perm l2)
    (hn : (l1.map Prod.fst).Nodup) : List.lookup a l1 = List.lookup a l2 := by
  induction hp with
  | nil => rfl
  | cons x _ ih =>
    unfold List.lookup
    split
    · rfl
    · exact ih (List.nodup_cons.1 hn).2
  | swap x y l =>
    have hxy : y.1 ≠ x.1 := by
      have := (List.nodup_cons.1 hn).1
      simp only [List.map_cons, List.mem_cons, not_or] at this
      exact this.1
    simp only [List.lookup]
    cases hy : a == y.1 <;> cases hx : a == x.1
    all_goals first
      | rfl
      | exact absurd ((beq_iff_eq.1 hy).symm.trans (beq_iff_eq.1 hx)) hxy
  | trans h1 _ ih1 ih2 =>
    exact (ih1 hn).trans (ih2 ((h1.map Prod.fst).nodup_iff.1 hn))

theorem choose_congr {α : Type} {P Q : α → Prop} (h : P = Q) (hp : ∃ x, P x) (hq : ∃ x, Q x) :
    Classical.choose hp = Classical.choose hq := by
  subst h; rfl

theorem listing_perm {G : Type} (g : GoalFn G) (I J : Input) (p : Path) (hperm : I.entries.Perm J.entries)
    (hb : I.bounds = J.bounds) (hg : g I p = g J p) : listing g I p = listing g J p := by
  have he : I.entry p = J.entry p := lookup_perm p hperm I.nodup
  have hpaths : ∀ q, q ∈ I.paths ↔ q ∈ J.paths := fun q => (hperm.map Prod.fst).mem_iff
  have hF : FaultHolds I p = FaultHolds J p := by
    funext f
    cases f with
    | prefixOfOther =>
      simp only [FaultHolds]
      exact propext ⟨fun ⟨q, hq, h⟩ => ⟨q, (hpaths q).1 hq, h⟩, fun ⟨q, hq, h⟩ => ⟨q, (hpaths q).2 hq, h⟩⟩
    | tooLong => simp only [FaultHolds, hb]
    | _ => rfl
  have hA : Applies g I p = Applies g J p := by
    funext k
    cases k <;> simp only [Applies, P1, P2, P3, P4, P5, P6, P7, P8, P9, P10, P11, P12, P13, P14, he, hb, hF, hg]
  have hR : ArgsOf g I p = ArgsOf g J p := by
    funext r
    cases r <;> simp only [ArgsOf, FirstFault, he, hb, hF, hg]
  unfold listing
  by_cases h : ∃ k, Applies g I p k
  · have h' : ∃ k, Applies g J p k := hA ▸ h
    simp only [h, h', ↓reduceDIte, Answer.listed.injEq]
    apply choose_congr
    rw [hA, hR]
  · have h' : ¬ ∃ k, Applies g J p k := hA ▸ h
    simp only [h, h', ↓reduceDIte, he]

theorem data_bytes {G : Type} (g : GoalFn G) (I : Input) (p : Path) (b : Bytes) (hp : p ∈ I.paths)
    (h : listing g I p = .data b) : ∃ m r, I.entry p = some (.file m b r) := by
  unfold listing at h
  by_cases hk : ∃ k, Applies g I p k
  · simp only [hk, ↓reduceDIte] at h
    cases h
  · simp only [hk, ↓reduceDIte] at h
    by_cases hs : HasSourceSuffix p
    · simp only [hs, ite_true] at h
      cases h
    · simp only [hs, ite_false] at h
      obtain ⟨e, he⟩ := entry_of_mem I p hp
      rw [he] at h
      cases e with
      | unreadable => exact (hk ⟨.entryUnusable, Or.inl he⟩).elim
      | file m b' r =>
        simp only [Answer.data.injEq] at h
        subst h
        exact ⟨m, r, he⟩

theorem listing_spec {G : Type} (g : GoalFn G) (I : Input) (p : Path) (hp : p ∈ I.paths) :
    IsAnswer g I p (listing g I p) := by
  have hn : (∀ r, listing g I p ≠ .listed r) → ∀ k, ¬ Applies g I p k := fun hne k hk => by
    obtain ⟨r, hr⟩ := (listing_listed_iff g I p).2 ⟨k, hk⟩
    exact hne r hr
  cases hl : listing g I p with
  | listed r => exact listing_least g I p r hl
  | source =>
    have hn' := hn (fun r h => by rw [hl] at h; cases h)
    refine ⟨hn', Classical.byContradiction (fun hs => ?_)⟩
    obtain ⟨_, _, _, _, h2⟩ := (listing_unlisted g I p hp hn').2 hs
    rw [hl] at h2; cases h2
  | data b =>
    have hn' := hn (fun r h => by rw [hl] at h; cases h)
    refine ⟨hn', fun hs => ?_, data_bytes g I p b hp hl⟩
    have h1 := (listing_unlisted g I p hp hn').1 hs
    rw [hl] at h1; cases h1

theorem mem_list1 {G : Type} (g : GoalFn G) (I : Input) (p : Path) :
    p ∈ list1 g I ↔ p ∈ I.paths ∧ listing g I p = .source := by
  unfold list1; simp [List.mem_filter]

theorem mem_list2 {G : Type} (g : GoalFn G) (I : Input) (p : Path) (b : Bytes) :
    (p, b) ∈ list2 g I ↔ p ∈ I.paths ∧ listing g I p = .data b := by
  unfold list2
  simp only [List.mem_filterMap]
  constructor
  · rintro ⟨q, hq, hq'⟩
    split at hq'
    · rename_i b' hb; simp only [Option.some.injEq, Prod.mk.injEq] at hq'
      obtain ⟨rfl, rfl⟩ := hq'; exact ⟨hq, hb⟩
    · cases hq'
  · rintro ⟨hp, hb⟩; exact ⟨p, hp, by rw [hb]⟩

theorem mem_list3 {G : Type} (g : GoalFn G) (I : Input) (p : Path) (r : Reason G) :
    (p, r) ∈ list3 g I ↔ p ∈ I.paths ∧ listing g I p = .listed r := by
  unfold list3
  simp only [List.mem_filterMap]
  constructor
  · rintro ⟨q, hq, hq'⟩
    split at hq'
    · rename_i r' hr; simp only [Option.some.injEq, Prod.mk.injEq] at hq'
      obtain ⟨rfl, rfl⟩ := hq'; exact ⟨hq, hr⟩
    · cases hq'
  · rintro ⟨hp, hr⟩; exact ⟨p, hp, by rw [hr]⟩

theorem list1_iff {G : Type} (g : GoalFn G) (I : Input) (p : Path) :
    p ∈ list1 g I ↔ p ∈ I.paths ∧ IsAnswer g I p .source := by
  rw [mem_list1]
  constructor
  · rintro ⟨hp, hl⟩; exact ⟨hp, hl ▸ listing_spec g I p hp⟩
  · rintro ⟨hp, hn, hs⟩; exact ⟨hp, (listing_unlisted g I p hp hn).1 hs⟩

theorem list2_iff {G : Type} (g : GoalFn G) (I : Input) (p : Path) (b : Bytes) :
    (p, b) ∈ list2 g I ↔ p ∈ I.paths ∧ IsAnswer g I p (.data b) := by
  rw [mem_list2]
  constructor
  · rintro ⟨hp, hl⟩; exact ⟨hp, hl ▸ listing_spec g I p hp⟩
  · rintro ⟨hp, hn, hs, m, rs, he⟩
    refine ⟨hp, ?_⟩
    obtain ⟨m', b', r', he', hl⟩ := (listing_unlisted g I p hp hn).2 hs
    rw [he] at he'
    simp only [Option.some.injEq, Entry.file.injEq] at he'
    rw [hl, he'.2.1]

theorem list3_spec {G : Type} (g : GoalFn G) (I : Input) (p : Path) (r : Reason G) (h : (p, r) ∈ list3 g I) :
    p ∈ I.paths ∧ IsAnswer g I p (.listed r) := by
  obtain ⟨hp, hl⟩ := (mem_list3 g I p r).1 h
  exact ⟨hp, hl ▸ listing_spec g I p hp⟩

theorem list3_iff {G : Type} (g : GoalFn G) (I : Input) (p : Path) :
    (∃ r, (p, r) ∈ list3 g I) ↔ p ∈ I.paths ∧ ∃ k, Applies g I p k := by
  constructor
  · rintro ⟨r, hr⟩
    obtain ⟨hp, hl⟩ := (mem_list3 g I p r).1 hr
    exact ⟨hp, (listing_listed_iff g I p).1 ⟨r, hl⟩⟩
  · rintro ⟨hp, hk⟩
    obtain ⟨r, hr⟩ := (listing_listed_iff g I p).2 hk
    exact ⟨r, (mem_list3 g I p r).2 ⟨hp, hr⟩⟩

theorem source_holds {G : Type} (g : GoalFn G) (I : Input) (p : Path) (hp : p ∈ I.paths)
    (h : listing g I p = .source) :
    ∃ m b rs, I.entry p = some (.file m b rs) ∧ (∃ pl r, rs.atPlace pl = some r) ∧
      (m = .regular ∨ m = .executable) ∧ WellFormed b ∧ b.length ≤ I.bounds.fileBytes := by
  unfold listing at h
  by_cases hk : ∃ k, Applies g I p k
  · simp only [hk, ↓reduceDIte] at h
    cases h
  · simp only [hk, ↓reduceDIte] at h
    have hs : HasSourceSuffix p := by
      by_cases hn : HasSourceSuffix p
      · exact hn
      · simp only [hn, ite_false] at h
        split at h <;> cases h
    have na : ∀ k, ¬ Applies g I p k := fun k hk' => hk ⟨k, hk'⟩
    obtain ⟨e, he⟩ := entry_of_mem I p hp
    cases e with
    | unreadable => exact (na .entryUnusable (Or.inl he)).elim
    | file m b r =>
      have h3 : m ≠ .other := fun hm => na .notARegularFile ⟨b, r, by rw [he, hm]⟩
      have h4 : b.length ≤ I.bounds.fileBytes :=
        Nat.le_of_not_lt (fun hl => na .overSizeBound ⟨m, b, r, he, hl⟩)
      have h5 : WellFormed b := Classical.byContradiction (fun hw => na .notUtf8 ⟨m, b, r, he, hs, hw⟩)
      have hm : m = .regular ∨ m = .executable := by cases m <;> simp_all
      cases r with
      | zero => exact (na .entryUnusable (Or.inr ⟨m, b, he, hm, h4, h5, hs⟩)).elim
      | one r => exact ⟨m, b, _, he, ⟨.first, r, rfl⟩, hm, h5, h4⟩
      | two r1 r2 => exact ⟨m, b, _, he, ⟨.first, r1, rfl⟩, hm, h5, h4⟩

/-! ## The stop -/

/-- The four stops; the first two belong to the document and no function of this part gives them. -/
inductive Stop where
  | frameUnreadable
  | otherRelease
  | tooManyFiles (count bound : Nat)
  | tooManyBytes (total bound : Nat)
  deriving DecidableEq, Repr

/-- An entry's bytes, counted toward the bytes in all; an unreadable entry has none. -/
def Entry.size : Entry → Nat
  | .unreadable => 0
  | .file _ b _ => b.length

/-- The bytes in all. -/
def totalBytes (I : Input) : Nat := (I.entries.map (fun e => e.2.size)).sum

/-- The stop, or none: more files than the count bound; more bytes in all than the total bound. -/
def stop (I : Input) : Option Stop :=
  if I.bounds.fileCount < I.entries.length then some (.tooManyFiles I.entries.length I.bounds.fileCount)
  else if I.bounds.totalBytes < totalBytes I then some (.tooManyBytes (totalBytes I) I.bounds.totalBytes)
  else none

/-- The reading of an input: a stop, or every path with what is said of it. -/
noncomputable def reading {G : Type} (g : GoalFn G) (I : Input) : Except Stop (List (Path × Answer G)) :=
  match stop I with
  | some s => .error s
  | none => .ok (I.paths.map (fun p => (p, listing g I p)))

/-! ### Theorems: the stop -/

theorem stop_none_iff (I : Input) :
    stop I = none ↔ I.entries.length ≤ I.bounds.fileCount ∧ totalBytes I ≤ I.bounds.totalBytes := by
  unfold stop
  split
  · simp; omega
  · split
    · simp; omega
    · simp; omega

theorem stop_not_document (I : Input) : stop I ≠ some .frameUnreadable ∧ stop I ≠ some .otherRelease := by
  unfold stop
  split <;> (try split) <;> simp

theorem stop_of_sizes (I J : Input) (hb : I.bounds = J.bounds)
    (hs : I.entries.map (fun e => e.2.size) = J.entries.map (fun e => e.2.size)) : stop I = stop J := by
  have hl : I.entries.length = J.entries.length := by
    have := congrArg List.length hs
    simpa using this
  have ht : totalBytes I = totalBytes J := by unfold totalBytes; rw [hs]
  unfold stop
  rw [hl, ht, hb]

/-- The stop is the same for two inputs with the same bounds whose entries' sizes are the same in any order. -/
theorem stop_of_sizes_perm (I J : Input) (hb : I.bounds = J.bounds)
    (hs : (I.entries.map (fun e => e.2.size)).Perm (J.entries.map (fun e => e.2.size))) : stop I = stop J := by
  have hl : I.entries.length = J.entries.length := by simpa using hs.length_eq
  have ht : totalBytes I = totalBytes J := hs.sum_nat
  unfold stop
  rw [hl, ht, hb]

theorem reading_error {G : Type} (g : GoalFn G) (I : Input) (s : Stop) (h : reading g I = .error s) :
    stop I = some s := by
  unfold reading at h
  split at h
  · rename_i s' hs; simp only [Except.error.injEq] at h; rw [hs, h]
  · cases h

theorem reading_of_no_stop {G : Type} (g : GoalFn G) (I : Input) (h : stop I = none) :
    reading g I = .ok (I.paths.map (fun p => (p, listing g I p))) := by
  unfold reading
  rw [h]

theorem all_listed_has_reading {G : Type} (g : GoalFn G) (I : Input)
    (hc : I.entries.length ≤ I.bounds.fileCount) (ht : totalBytes I ≤ I.bounds.totalBytes)
    (hl : ∀ p ∈ I.paths, ∃ r, listing g I p = .listed r) :
    ∃ ls, reading g I = .ok ls ∧ ls.map Prod.fst = I.paths ∧ ∀ e ∈ ls, ∃ r, e.2 = .listed r := by
  refine ⟨I.paths.map (fun p => (p, listing g I p)), reading_of_no_stop g I ((stop_none_iff I).2 ⟨hc, ht⟩), ?_, ?_⟩
  · simp only [List.map_map]
    exact List.map_id'' (fun _ => rfl) _
  · intro e he
    simp only [List.mem_map] at he
    obtain ⟨p, hp, rfl⟩ := he
    exact hl p hp

theorem reading_error_iff {G : Type} (g : GoalFn G) (I : Input) (s : Stop) :
    reading g I = .error s ↔ stop I = some s := by
  constructor
  · exact reading_error g I s
  · intro h; unfold reading; rw [h]

theorem reading_ok_spec {G : Type} (g : GoalFn G) (I : Input) (ls : List (Path × Answer G))
    (h : reading g I = .ok ls) :
    stop I = none ∧ ls.map Prod.fst = I.paths ∧ ∀ e ∈ ls, e.1 ∈ I.paths ∧ IsAnswer g I e.1 e.2 := by
  unfold reading at h
  split at h
  · cases h
  · rename_i hs
    simp only [Except.ok.injEq] at h
    subst h
    refine ⟨hs, ?_, ?_⟩
    · simp only [List.map_map]
      exact List.map_id'' (fun _ => rfl) _
    · intro e he
      simp only [List.mem_map] at he
      obtain ⟨p, hp, rfl⟩ := he
      exact ⟨hp, listing_spec g I p hp⟩

end Assure.TsIngest
