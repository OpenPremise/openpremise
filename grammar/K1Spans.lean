import grammar.K1Output

/-! A line-cited Lean transcription of the Rust kernel's K1 spans (kernel/src/k1/spans.rs), and the theorems that the
transcription returns exactly on its domain and that, on it, its rows are K1Spec's `spans` of the same tree and bytes.
Each definition is one Rust function or loop, with the same branch order and its lines cited in its doc comment. A
Rust `?` is an `Option`: `none` is the kernel's exit 2, which writes no reading.

The transcription reads text as characters: every cut `split_lines` makes is at a `char_indices` boundary
(spans.rs:90, :96, :98, :101), so `&text[start..end]` is the characters consumed since the last cut, and
`std::str::from_utf8` gives `String.fromUTF8?`'s characters. `t.line - 1` (spans.rs:127) wraps in the release build
(oracle/build_kernel.py:30), which `wrapSub1` states. SHA-256 is a parameter. The correspondence between these
definitions and the Rust is a premise (P-K1-OUTPUT-TRANSCRIPTION, re-keyed by PREM-K1-003b), read citation by
citation. Every definition is structural recursion or a closed conditional; the breadth-first walk carries fuel, and
`bfs_perm` shows the fuel the transcription gives it never runs out. -/

namespace Assure.K1Spans

open Assure.K1Ingest (JVal)
open Assure.K1Output (jv jvList jvObj)

/-! ## The transcription -/

/-- `type_of`, spans.rs:18-20: the node's `_type` string, "" when absent or not a string. -/
def typeOf (n : JVal) : String := ((K1Parse.valueGet n "_type").bind K1Ingest.asStr).getD ""

/-- `Value::is_node`, kernel/src/json.rs:77-79: an object with a `_type` key. -/
def isNode (v : JVal) : Bool := (K1Parse.valueGet v "_type").isSome

/-- `int_field`, spans.rs:22-27: an integer field read as i64 (`str::parse::<i64>` of the reader's integer text,
`String.toInt?` within i64); a field that is absent, not an integer or out of range is exit 2 (:24, :25). -/
def intField (n : JVal) (key : String) : Option Int :=
  match K1Parse.valueGet n key with
  | some (.int s) =>
    match s.toInt? with
    | some z => if K1Parse.inI64 z then some z else none
    | none => none
  | _ => none

/-- `is_def`, spans.rs:29-31. -/
def isDef (t : String) : Bool := t == "FunctionDef" || t == "AsyncFunctionDef"

/-- One module-level statement, spans.rs:40-43: a statement that is not a def or a class is a "stmt" target named by
its type, its line numbers read (:42, the two `?`s); a def or class gives none. -/
def stmtStep (stmt : JVal) : Option (Option K1Spec.Target) :=
  let t := typeOf stmt
  if !isDef t && t != "ClassDef" then
    match intField stmt "lineno" with
    | none => none
    | some l =>
      match intField stmt "end_lineno" with
      | none => none
      | some e => some (some ⟨"stmt", t, l, e⟩)
  else some none

/-- The module-level loop, spans.rs:39-44. -/
def bodyLoop : List JVal → Option (List K1Spec.Target)
  | [] => some []
  | stmt :: rest =>
    match stmtStep stmt with
    | none => none
    | some o =>
      match bodyLoop rest with
      | none => none
      | some ts => some (o.toList ++ ts)

/-- The module-level statements, spans.rs:38-45: a tree whose `body` is not a list has none. -/
def bodyTargets (tree : JVal) : Option (List K1Spec.Target) :=
  match K1Parse.valueGet tree "body" with
  | some (.arr body) => bodyLoop body
  | _ => some []

/-- The children the walk queues for one field, spans.rs:52-65: none for `_type` (:52-54); a node (:56); a list's
nodes in order (:57-63); nothing else (:64). -/
def fieldChildren : String → JVal → List JVal
  | k, .obj m => if k == "_type" then [] else if isNode (.obj m) then [.obj m] else []
  | k, .arr items => if k == "_type" then [] else items.filter isNode
  | _, _ => []

/-- A node's children, spans.rs:50-67: its fields' children in field order; a value that is not an object has none. -/
def children : JVal → List JVal
  | .obj m => m.flatMap (fun kv => fieldChildren kv.1 kv.2)
  | _ => []

/-- The target a visited node gives, spans.rs:68-80: a def (:69-70) or a class (:71-72) with its `name` (:76-79, exit
2 without a string name) and line numbers (:80, the two `?`s); any other node gives none (:73-74). -/
def nodeStep (n : JVal) : Option (Option K1Spec.Target) :=
  let t := typeOf n
  if isDef t || t == "ClassDef" then
    let kind := if isDef t then "def" else "class"
    match K1Parse.valueGet n "name" with
    | some (.str s) =>
      match intField n "lineno" with
      | none => none
      | some l =>
        match intField n "end_lineno" with
        | none => none
        | some e => some (some ⟨kind, s, l, e⟩)
    | _ => none
  else some none

/-- The breadth-first walk, spans.rs:46-81, over the queue: the front node's children are queued (:50-67) and its
target taken (:68-80). `fuel` bounds the loop by the tree's size; `bfs_perm` shows it does not run out. -/
def bfs : Nat → List JVal → Option (List K1Spec.Target)
  | 0, _ => none
  | _ + 1, [] => some []
  | f + 1, n :: q =>
    match nodeStep n with
    | none => none
    | some o =>
      match bfs f (q ++ children n) with
      | none => none
      | some ts => some (o.toList ++ ts)

mutual
/-- A value's size: one for itself and each value under it. -/
def nsize : JVal → Nat
  | .obj m => 1 + fsize m
  | .arr a => 1 + isize a
  | _ => 1

def fsize : List (String × JVal) → Nat
  | [] => 0
  | (_, v) :: rest => nsize v + fsize rest

def isize : List JVal → Nat
  | [] => 0
  | x :: xs => nsize x + isize xs
end

/-- `targets`, spans.rs:36-84: the module-level statements (:38-45), then the walk from the root (:47-81), sorted by
the whole target (:82; `sort_by` over a key that is the whole target gives the one sorted order, K1Spec's
`sortTargets`). -/
def targets (tree : JVal) : Option (List K1Spec.Target) :=
  match bodyTargets tree with
  | none => none
  | some b =>
    match bfs (nsize tree + 1) [tree] with
    | none => none
    | some w => some (K1Spec.sortTargets (b ++ w))

/-- `split_lines`, spans.rs:87-111, over the characters, the current line's characters held reversed: "\r\n" ends a
line with both (:93-96); "\r" alone ends one (:97-99); "\n", "\x0b", "\x0c", "\x1c", "\x1d", "\x1e", U+0085, U+2028,
U+2029 end one (:101); any other character continues it (:102); a last line without a boundary is pushed (:107-109). -/
def splitLoop : List Char → List Char → List (List Char)
  | [], cur => if cur.isEmpty then [] else [cur.reverse]
  | '\r' :: '\n' :: rest, cur => ('\n' :: '\r' :: cur).reverse :: splitLoop rest []
  | c :: rest, cur =>
    if c == '\r' then (c :: cur).reverse :: splitLoop rest []
    else if c == '\n' || c == '\x0b' || c == '\x0c' || c == '\x1c' || c == '\x1d' || c == '\x1e' || c == '\x85' ||
        c == '\u2028' || c == '\u2029' then (c :: cur).reverse :: splitLoop rest []
    else splitLoop rest (c :: cur)

/-- `py_slice`, spans.rs:114-119: Python's [start:stop] bounds over `len` items. -/
def pySliceBounds (len : Nat) (start stop : Int) : Nat × Nat :=
  let n : Int := len
  let norm (x : Int) : Int := if x < 0 then max (x + n) 0 else min x n
  let s := norm start
  let e := norm stop
  if e ≤ s then (0, 0) else (s.toNat, e.toNat)

/-- `t.line - 1`, spans.rs:127, in the release build: i64 subtraction wraps, so i64::MIN gives i64::MAX. -/
def wrapSub1 (x : Int) : Int := if x = -(2 ^ 63) then 2 ^ 63 - 1 else x - 1

/-- One row, spans.rs:127-135: the lines [line - 1, end_line) (:127-128), joined, hashed (:134). -/
def rowOf (sha : ByteArray → String) (lines : List (List Char)) (t : K1Spec.Target) : JVal :=
  let b := pySliceBounds lines.length (wrapSub1 t.line) t.endLine
  .obj [("kind", .str t.kind), ("name", .str t.name), ("line", .int (toString t.line)),
    ("end_line", .int (toString t.endLine)),
    ("sha256", .str (sha (String.ofList ((lines.drop b.1).take (b.2 - b.1)).flatten).toUTF8))]

/-- `spans`, spans.rs:122-138: the file as UTF-8 (:123, exit 2 otherwise), its lines (:124), the targets (:126, the
`?`), one row each (:126-136). -/
def spans (sha : ByteArray → String) (tree : JVal) (data : ByteArray) : Option JVal :=
  match String.fromUTF8? data with
  | none => none
  | some text =>
    match targets tree with
    | none => none
    | some ts => some (.arr (ts.map (rowOf sha (splitLoop text.toList []))))

/-! ## The domain -/

/-- An integer field `int_field` reads (spans.rs:22-27). -/
def intOk (n : JVal) (key : String) : Bool := (intField n key).isSome

/-- A visited node `nodeStep` reads (spans.rs:68-80): not a def or class, or one with a string `name` and both line
numbers. -/
def stepOk (n : JVal) : Bool :=
  let t := typeOf n
  if isDef t || t == "ClassDef" then
    (match K1Parse.valueGet n "name" with | some (.str _) => true | _ => false) && intOk n "lineno" &&
      intOk n "end_lineno"
  else true

mutual
/-- Every node the walk visits under a value (the value itself included) is one `nodeStep` reads. -/
def treeOk : JVal → Bool
  | .obj m => treeObj m
  | v => stepOk v

def treeObj (m : List (String × JVal)) : Bool := stepOk (.obj m) && fieldsOk m

def fieldOk : String → JVal → Bool
  | k, .obj m => if k == "_type" then true else if isNode (.obj m) then treeObj m else true
  | k, .arr items => if k == "_type" then true else itemsOk items
  | _, _ => true

def fieldsOk : List (String × JVal) → Bool
  | [] => true
  | (k, v) :: rest => fieldOk k v && fieldsOk rest

def itemsOk : List JVal → Bool
  | [] => true
  | x :: xs => (if isNode x then treeOk x else true) && itemsOk xs
end

/-- A module-level statement `stmtStep` reads (spans.rs:40-43): a def or class, or one with both line numbers. -/
def stmtOk (stmt : JVal) : Bool :=
  let t := typeOf stmt
  if !isDef t && t != "ClassDef" then intOk stmt "lineno" && intOk stmt "end_lineno" else true

/-- The module-level statements `bodyTargets` reads (spans.rs:38-45). -/
def bodyOk (tree : JVal) : Bool :=
  match K1Parse.valueGet tree "body" with
  | some (.arr body) => body.all stmtOk
  | _ => true

/-- **The domain**: the negation of every shape on which the kernel's spans exit 2 (writes no reading):
- a file that is not UTF-8 (spans.rs:123);
- a module-level statement that is not a def or class, or a def or class anywhere the walk reaches, without an
  integer `lineno` or `end_lineno` in i64 range (:22-27, :42, :80);
- a def or class the walk reaches without a string `name` (:76-79).
A `lineno` of i64::MIN is in the domain: the kernel does not exit on it, and `t.line - 1` wraps (:127); the agreement
theorem takes `noMinLine` as a named hypothesis for it. -/
def inSpansDomain (tree : JVal) (d : ByteArray) : Bool :=
  (String.fromUTF8? d).isSome && bodyOk tree && treeOk tree

/-- The named hypothesis of the agreement: no target's `lineno` is i64::MIN (CPython line numbers are at least 1,
P-PY-AST-SNAPSHOT). -/
def noMinLine (tree : JVal) : Prop := ∀ t ∈ K1Spec.spanTargets (jv tree), t.line ≠ -(2 ^ 63)

/-! ## Lemmas on the value tree -/

theorem nodeGet_jv (n : JVal) (k : String) : K1Spec.nodeGet (jv n) k = (K1Parse.valueGet n k).map jv := by
  cases n <;> simp [jv, K1Spec.nodeGet, K1Parse.valueGet, K1Output.valGet_jvObj]

theorem typeOf_eq (n : JVal) : typeOf n = K1Spec.typeName (jv n) := by
  unfold typeOf K1Spec.typeName
  rw [nodeGet_jv]
  cases K1Parse.valueGet n "_type" with
  | none => rfl
  | some v => cases v <;> simp [jv, K1Ingest.asStr]

theorem isNode_eq (n : JVal) : isNode n = K1Spec.isNode (jv n) := by
  unfold isNode K1Spec.isNode
  rw [nodeGet_jv]
  cases K1Parse.valueGet n "_type" <;> rfl

theorem intField_eq (n : JVal) (k : String) (z : Int) (h : intField n k = some z) : K1Spec.intOf (jv n) k = z := by
  unfold intField at h
  unfold K1Spec.intOf
  rw [nodeGet_jv]
  cases hg : K1Parse.valueGet n k with
  | none => simp [hg] at h
  | some v =>
    simp only [hg] at h
    cases v with
    | int s =>
      cases ht : s.toInt? with
      | none => simp [ht] at h
      | some w =>
        simp only [ht] at h
        by_cases hw : K1Parse.inI64 w = true
        · simp [hw] at h; subst h; simp [jv, ht]
        · simp [hw] at h
    | _ => simp at h

theorem isDef_eq (t : String) : isDef t = K1Spec.isDefType t := rfl

/-! ## The lines -/

theorem splitLoop_eq (xs cur : List Char) : splitLoop xs cur = K1Spec.splitLinesAux xs cur := by
  fun_induction splitLoop xs cur <;> simp_all [K1Spec.splitLinesAux, K1Spec.isLineBreak]

/-! ## The walk: its children, its size, and the breadth-first order against K1Spec's walk -/

theorem walkItems_eq (items : List JVal) :
    K1Spec.walkItems (jvList items) = (items.filter isNode).flatMap (fun x => K1Spec.walkTargets (jv x)) := by
  induction items with
  | nil => simp [jvList, K1Spec.walkItems]
  | cons x xs ih =>
    simp only [jvList, K1Spec.walkItems, List.filter_cons, ih]
    rw [← isNode_eq]
    cases isNode x <;> simp

theorem fieldWalk_eq (k : String) (v : JVal) :
    K1Spec.fieldWalk k (jv v) = (fieldChildren k v).flatMap (fun x => K1Spec.walkTargets (jv x)) := by
  cases v with
  | obj mm =>
    have h := isNode_eq (.obj mm)
    simp only [jv] at h ⊢
    by_cases hk : (k == "_type") = true
    · simp only [K1Spec.fieldWalk, fieldChildren, hk, ↓reduceIte, List.flatMap_nil]
    · simp only [K1Spec.fieldWalk, fieldChildren, hk, Bool.false_eq_true, ↓reduceIte, ← h]
      cases isNode (.obj mm) <;> simp [jv, K1Spec.walkTargets]
  | arr items =>
    by_cases hk : (k == "_type") = true
    · simp only [jv, K1Spec.fieldWalk, fieldChildren, hk, ↓reduceIte, List.flatMap_nil]
    · simp only [jv, K1Spec.fieldWalk, fieldChildren, hk, Bool.false_eq_true, ↓reduceIte, walkItems_eq]
  | _ => simp [jv, K1Spec.fieldWalk, fieldChildren]

theorem walkFields_eq (m : List (String × JVal)) :
    K1Spec.walkFields (jvObj m) = (m.flatMap (fun kv => fieldChildren kv.1 kv.2)).flatMap
      (fun x => K1Spec.walkTargets (jv x)) := by
  induction m with
  | nil => simp [jvObj, K1Spec.walkFields]
  | cons kv rest ih =>
    obtain ⟨k, v⟩ := kv
    simp only [jvObj, K1Spec.walkFields, fieldWalk_eq, ih, List.flatMap_cons, List.flatMap_append]

theorem walk_eq (n : JVal) :
    K1Spec.walkTargets (jv n) = (K1Spec.defTarget (jv n)).toList ++ (children n).flatMap (fun x => K1Spec.walkTargets (jv x)) := by
  cases n with
  | obj m => simp only [jv, K1Spec.walkTargets, K1Spec.walkObj, children, walkFields_eq]
  | _ => simp [jv, K1Spec.walkTargets, children]

theorem itemsOk_eq (items : List JVal) : itemsOk items = (items.filter isNode).all treeOk := by
  induction items with
  | nil => simp [itemsOk]
  | cons x xs ih => cases h : isNode x <;> simp [itemsOk, h, ih]

theorem fieldOk_eq (k : String) (v : JVal) : fieldOk k v = (fieldChildren k v).all treeOk := by
  cases v with
  | obj mm =>
    by_cases hk : (k == "_type") = true
    · simp only [fieldOk, fieldChildren, hk, ↓reduceIte, List.all_nil]
    · simp only [fieldOk, fieldChildren, hk, Bool.false_eq_true, ↓reduceIte]
      cases isNode (.obj mm) <;> simp [treeOk]
  | arr items =>
    by_cases hk : (k == "_type") = true
    · simp only [fieldOk, fieldChildren, hk, ↓reduceIte, List.all_nil]
    · simp only [fieldOk, fieldChildren, hk, Bool.false_eq_true, ↓reduceIte, itemsOk_eq]
  | _ => simp [fieldOk, fieldChildren]

theorem fieldsOk_eq (m : List (String × JVal)) :
    fieldsOk m = (m.flatMap (fun kv => fieldChildren kv.1 kv.2)).all treeOk := by
  induction m with
  | nil => simp [fieldsOk]
  | cons kv rest ih =>
    obtain ⟨k, v⟩ := kv
    simp only [fieldsOk, fieldOk_eq, ih, List.flatMap_cons, List.all_append]

theorem treeOk_eq (n : JVal) : treeOk n = (stepOk n && (children n).all treeOk) := by
  cases n with
  | obj m => simp only [treeOk, treeObj, children, fieldsOk_eq]
  | _ => simp [treeOk, children]

theorem nodeStep_isSome (n : JVal) : (nodeStep n).isSome = stepOk n := by
  unfold nodeStep stepOk intOk
  by_cases hd : (isDef (typeOf n) || typeOf n == "ClassDef") = true
  · simp only [hd, ↓reduceIte]
    cases K1Parse.valueGet n "name" with
    | none => rfl
    | some v =>
      cases v with
      | str s =>
        cases intField n "lineno" <;> cases intField n "end_lineno" <;> rfl
      | _ => rfl
  · simp only [hd, Bool.false_eq_true, ↓reduceIte]; rfl

theorem nodeStep_eq (n : JVal) (o : Option K1Spec.Target) (h : nodeStep n = some o) : o = K1Spec.defTarget (jv n) := by
  unfold nodeStep at h
  unfold K1Spec.defTarget K1Spec.nameOf
  dsimp only
  rw [← typeOf_eq, ← isDef_eq, nodeGet_jv]
  by_cases hd : (isDef (typeOf n) || typeOf n == "ClassDef") = true
  · simp only [hd, ↓reduceIte] at h
    cases hg : K1Parse.valueGet n "name" with
    | none => simp [hg] at h
    | some v =>
      cases v with
      | str s =>
        simp only [hg] at h
        cases hl : intField n "lineno" with
        | none => simp [hl] at h
        | some l =>
          cases he : intField n "end_lineno" with
          | none => simp [hl, he] at h
          | some e =>
            simp only [hl, he, Option.some.injEq] at h
            subst h
            rw [intField_eq n "lineno" l hl, intField_eq n "end_lineno" e he]
            cases hi : isDef (typeOf n)
            · have : (typeOf n == "ClassDef") = true := by simpa [hi] using hd
              simp [this, jv]
            · simp [jv]
      | _ => simp [hg] at h
  · simp only [hd, Bool.false_eq_true, ↓reduceIte, Option.some.injEq] at h
    subst h
    simp only [Bool.or_eq_true, not_or] at hd
    simp [hd.1, hd.2]

/-- A queue's size. -/
def qsize (q : List JVal) : Nat := (q.map nsize).sum

theorem nsize_pos (n : JVal) : 1 ≤ nsize n := by
  cases n <;> simp [nsize] <;> omega

theorem qsize_filter (items : List JVal) : qsize (items.filter isNode) ≤ isize items := by
  induction items with
  | nil => simp [qsize, isize]
  | cons x xs ih =>
    simp only [qsize] at ih ⊢
    cases h : isNode x <;> simp [h, isize] <;> omega

theorem qsize_field (k : String) (v : JVal) : qsize (fieldChildren k v) ≤ nsize v := by
  cases v with
  | obj mm =>
    by_cases hk : (k == "_type") = true
    · simp [fieldChildren, hk, qsize]
    · simp only [fieldChildren, hk, Bool.false_eq_true, ↓reduceIte]
      cases isNode (.obj mm) <;> simp [qsize]
  | arr items =>
    have := qsize_filter items
    by_cases hk : (k == "_type") = true
    · simp [fieldChildren, hk, qsize]
    · simp only [fieldChildren, hk, Bool.false_eq_true, ↓reduceIte, nsize]; omega
  | _ => simp [fieldChildren, qsize]

theorem qsize_fields (m : List (String × JVal)) : qsize (m.flatMap (fun kv => fieldChildren kv.1 kv.2)) ≤ fsize m := by
  induction m with
  | nil => simp [qsize, fsize]
  | cons kv rest ih =>
    obtain ⟨k, v⟩ := kv
    have hf := qsize_field k v
    simp only [qsize, List.flatMap_cons, List.map_append, List.sum_append, fsize] at ih hf ⊢
    omega

theorem qsize_children (n : JVal) : qsize (children n) < nsize n := by
  cases n with
  | obj m => have := qsize_fields m; simp only [children, nsize]; omega
  | _ => simp [children, qsize, nsize] <;> omega

/-- **The breadth-first walk is K1Spec's walk, up to order**: given more fuel than the queue's size, it returns
exactly when every node under the queue is one `nodeStep` reads, and its targets are a permutation of K1Spec's walk of
the queue (so spans.rs:49-81's loop never runs out of the transcription's fuel). -/
theorem bfs_perm : ∀ (fuel : Nat) (q : List JVal), qsize q < fuel →
    (bfs fuel q).isSome = q.all treeOk ∧
      ∀ L, bfs fuel q = some L → L.Perm (q.flatMap (fun x => K1Spec.walkTargets (jv x)))
  | 0, _, h => by simp at h
  | _ + 1, [], _ => by simp [bfs]
  | f + 1, n :: q, h => by
    have hc := qsize_children n
    have hsz : qsize (q ++ children n) < f := by
      simp only [qsize, List.map_cons, List.sum_cons, List.map_append, List.sum_append] at h hc ⊢
      omega
    obtain ⟨ih1, ih2⟩ := bfs_perm f (q ++ children n) hsz
    have ht := treeOk_eq n
    have hs := nodeStep_isSome n
    rw [List.all_append] at ih1
    rw [List.all_cons, ht]
    cases hn : nodeStep n with
    | none =>
      rw [hn, Option.isSome_none] at hs
      rw [← hs]
      refine ⟨?_, ?_⟩
      · simp [bfs, hn]
      · intro L hL; simp [bfs, hn] at hL
    | some o =>
      rw [hn, Option.isSome_some] at hs
      rw [← hs, Bool.true_and]
      cases hb : bfs f (q ++ children n) with
      | none =>
        rw [hb, Option.isSome_none] at ih1
        refine ⟨?_, ?_⟩
        · simp only [bfs, hn, hb, Option.isSome_none]
          rw [ih1, Bool.and_comm]
        · intro L hL; simp [bfs, hn, hb] at hL
      | some ts =>
        rw [hb, Option.isSome_some] at ih1
        refine ⟨?_, ?_⟩
        · simp only [bfs, hn, hb, Option.isSome_some]
          rw [ih1, Bool.and_comm]
        · intro L hL
          simp only [bfs, hn, hb, Option.some.injEq] at hL
          subst hL
          have hp := ih2 ts hb
          rw [List.flatMap_append] at hp
          rw [List.flatMap_cons, walk_eq n, ← nodeStep_eq n o hn, List.append_assoc]
          refine List.Perm.append_left _ ?_
          exact hp.trans List.perm_append_comm

/-! ## The sort: one sorted order for every permutation -/

theorem str_trichotomy (a b : String) : a < b ∨ a = b ∨ b < a := by
  by_cases h : a < b
  · exact Or.inl h
  · by_cases h' : b < a
    · exact Or.inr (Or.inr h')
    · exact Or.inr (Or.inl (String.le_antisymm (String.not_lt.1 h') (String.not_lt.1 h)))

theorem targetLT_irrefl (a : K1Spec.Target) : ¬ K1Spec.targetLT a a := by
  unfold K1Spec.targetLT
  intro h
  rcases h with h | ⟨_, h | ⟨_, h | ⟨_, h⟩⟩⟩
  · omega
  · omega
  · exact String.lt_irrefl _ h
  · exact String.lt_irrefl _ h

theorem targetLT_trans {a b c : K1Spec.Target} (h1 : K1Spec.targetLT a b) (h2 : K1Spec.targetLT b c) :
    K1Spec.targetLT a c := by
  unfold K1Spec.targetLT at *
  rcases h1 with h1 | ⟨e1, h1⟩
  · rcases h2 with h2 | ⟨e2, _⟩
    · exact Or.inl (by omega)
    · exact Or.inl (by omega)
  · rcases h2 with h2 | ⟨e2, h2⟩
    · exact Or.inl (by omega)
    · refine Or.inr ⟨by omega, ?_⟩
      rcases h1 with h1 | ⟨f1, h1⟩
      · rcases h2 with h2 | ⟨f2, _⟩
        · exact Or.inl (by omega)
        · exact Or.inl (by omega)
      · rcases h2 with h2 | ⟨f2, h2⟩
        · exact Or.inl (by omega)
        · refine Or.inr ⟨by omega, ?_⟩
          rcases h1 with h1 | ⟨g1, h1⟩
          · rcases h2 with h2 | ⟨g2, _⟩
            · exact Or.inl (String.lt_trans h1 h2)
            · exact Or.inl (by rw [← g2]; exact h1)
          · rcases h2 with h2 | ⟨g2, h2⟩
            · exact Or.inl (by rw [g1]; exact h2)
            · exact Or.inr ⟨g1.trans g2, String.lt_trans h1 h2⟩

theorem targetLT_asymm {a b : K1Spec.Target} (h : K1Spec.targetLT a b) : ¬ K1Spec.targetLT b a :=
  fun h' => targetLT_irrefl a (targetLT_trans h h')

theorem targetLT_trichotomy (a b : K1Spec.Target) : a = b ∨ K1Spec.targetLT a b ∨ K1Spec.targetLT b a := by
  obtain ⟨ak, an, al, ae⟩ := a
  obtain ⟨bk, bn, bl, be⟩ := b
  unfold K1Spec.targetLT
  simp only
  rcases Int.lt_trichotomy al bl with h | h | h
  · exact Or.inr (Or.inl (Or.inl h))
  · subst h
    rcases Int.lt_trichotomy ae be with h' | h' | h'
    · exact Or.inr (Or.inl (Or.inr ⟨rfl, Or.inl h'⟩))
    · subst h'
      rcases str_trichotomy ak bk with g | g | g
      · exact Or.inr (Or.inl (Or.inr ⟨rfl, Or.inr ⟨rfl, Or.inl g⟩⟩))
      · subst g
        rcases str_trichotomy an bn with g' | g' | g'
        · exact Or.inr (Or.inl (Or.inr ⟨rfl, Or.inr ⟨rfl, Or.inr ⟨rfl, g'⟩⟩⟩))
        · subst g'; exact Or.inl rfl
        · exact Or.inr (Or.inr (Or.inr ⟨rfl, Or.inr ⟨rfl, Or.inr ⟨rfl, g'⟩⟩⟩))
      · exact Or.inr (Or.inr (Or.inr ⟨rfl, Or.inr ⟨rfl, Or.inl g⟩⟩))
    · exact Or.inr (Or.inr (Or.inr ⟨rfl, Or.inl h'⟩))
  · exact Or.inr (Or.inr (Or.inl h))

/-- Not greater: the order the sorted list holds. -/
def tle (a b : K1Spec.Target) : Prop := ¬ K1Spec.targetLT b a

theorem insertTarget_perm (t : K1Spec.Target) (l : List K1Spec.Target) : (K1Spec.insertTarget t l).Perm (t :: l) := by
  induction l with
  | nil => simp [K1Spec.insertTarget]
  | cons u us ih =>
    unfold K1Spec.insertTarget
    by_cases h : K1Spec.targetLT t u
    · simp [h]
    · simp only [h, decide_false, Bool.false_eq_true, ↓reduceIte]
      exact (ih.cons u).trans (List.Perm.swap t u us)

theorem sortTargets_perm (l : List K1Spec.Target) : (K1Spec.sortTargets l).Perm l := by
  induction l with
  | nil => simp [K1Spec.sortTargets]
  | cons t ts ih => exact (insertTarget_perm t _).trans (ih.cons t)

theorem insertTarget_sorted (t : K1Spec.Target) (l : List K1Spec.Target) (hl : l.Pairwise tle) :
    (K1Spec.insertTarget t l).Pairwise tle := by
  induction l with
  | nil => simp [K1Spec.insertTarget]
  | cons u us ih =>
    rw [List.pairwise_cons] at hl
    unfold K1Spec.insertTarget
    by_cases h : K1Spec.targetLT t u
    · simp only [h, decide_true, ↓reduceIte]
      refine List.Pairwise.cons ?_ (List.Pairwise.cons hl.1 hl.2)
      intro x hx
      rcases List.mem_cons.1 hx with rfl | hx
      · exact targetLT_asymm h
      · exact fun hxt => hl.1 x hx (targetLT_trans hxt h)
    · simp only [h, decide_false, Bool.false_eq_true, ↓reduceIte]
      refine List.Pairwise.cons ?_ (ih hl.2)
      intro y hy
      rcases List.mem_cons.1 ((insertTarget_perm t us).mem_iff.1 hy) with rfl | hy
      · exact h
      · exact hl.1 y hy

theorem sortTargets_sorted (l : List K1Spec.Target) : (K1Spec.sortTargets l).Pairwise tle := by
  induction l with
  | nil => simp [K1Spec.sortTargets]
  | cons t ts ih => exact insertTarget_sorted t _ ih

theorem tle_antisymm (a b : K1Spec.Target) (h1 : tle a b) (h2 : tle b a) : a = b := by
  rcases targetLT_trichotomy a b with h | h | h
  · exact h
  · exact absurd h h2
  · exact absurd h h1

/-- **The sort depends only on the targets, not their order** (the key is the whole target): so the breadth-first
walk's order and K1Spec's walk order sort alike. -/
theorem sortTargets_perm_eq {l₁ l₂ : List K1Spec.Target} (h : l₁.Perm l₂) :
    K1Spec.sortTargets l₁ = K1Spec.sortTargets l₂ :=
  List.Perm.eq_of_pairwise (le := tle) (fun a b _ _ h1 h2 => tle_antisymm a b h1 h2) (sortTargets_sorted l₁)
    (sortTargets_sorted l₂) ((sortTargets_perm l₁).trans (h.trans (sortTargets_perm l₂).symm))

/-! ## The module-level statements and the targets -/

theorem stmtStep_isSome (stmt : JVal) : (stmtStep stmt).isSome = stmtOk stmt := by
  unfold stmtStep stmtOk intOk
  by_cases hd : (!isDef (typeOf stmt) && typeOf stmt != "ClassDef") = true
  · simp only [hd, ↓reduceIte]
    cases intField stmt "lineno" <;> cases intField stmt "end_lineno" <;> rfl
  · simp only [hd, Bool.false_eq_true, ↓reduceIte]; rfl

theorem stmtStep_eq (stmt : JVal) (o : Option K1Spec.Target) (h : stmtStep stmt = some o) :
    o = K1Spec.stmtTarget (jv stmt) := by
  unfold stmtStep at h
  unfold K1Spec.stmtTarget
  dsimp only
  rw [← typeOf_eq, ← isDef_eq]
  by_cases hd : (!isDef (typeOf stmt) && typeOf stmt != "ClassDef") = true
  · simp only [hd, ↓reduceIte] at h
    cases hl : intField stmt "lineno" with
    | none => simp [hl] at h
    | some l =>
      cases he : intField stmt "end_lineno" with
      | none => simp [hl, he] at h
      | some e =>
        simp only [hl, he, Option.some.injEq] at h
        subst h
        rw [intField_eq stmt "lineno" l hl, intField_eq stmt "end_lineno" e he]
        have : (isDef (typeOf stmt) || typeOf stmt == "ClassDef") = false := by
          simp only [Bool.and_eq_true, Bool.not_eq_true', bne_iff_ne, ne_eq] at hd
          simp [hd.1, hd.2]
        simp [this]
  · simp only [hd, Bool.false_eq_true, ↓reduceIte, Option.some.injEq] at h
    subst h
    have : (isDef (typeOf stmt) || typeOf stmt == "ClassDef") = true := by
      cases h1 : isDef (typeOf stmt) <;> cases h2 : (typeOf stmt == "ClassDef") <;> simp_all
    simp [this]

theorem bodyLoop_isSome (body : List JVal) : (bodyLoop body).isSome = body.all stmtOk := by
  induction body with
  | nil => rfl
  | cons s rest ih =>
    simp only [bodyLoop, List.all_cons, ← stmtStep_isSome, ← ih]
    cases stmtStep s <;> cases bodyLoop rest <;> rfl

theorem bodyLoop_eq (body : List JVal) (ts : List K1Spec.Target) (h : bodyLoop body = some ts) :
    ts = (jvList body).filterMap K1Spec.stmtTarget := by
  induction body generalizing ts with
  | nil => simp [bodyLoop] at h; subst h; simp [jvList]
  | cons s rest ih =>
    simp only [bodyLoop] at h
    cases hs : stmtStep s with
    | none => simp [hs] at h
    | some o =>
      cases hl : bodyLoop rest with
      | none => simp [hs, hl] at h
      | some r =>
        simp only [hs, hl, Option.some.injEq] at h
        subst h
        rw [ih r hl, stmtStep_eq s o hs]
        cases hst : K1Spec.stmtTarget (jv s) <;> simp [jvList, hst]

theorem bodyTargets_isSome (tree : JVal) : (bodyTargets tree).isSome = bodyOk tree := by
  unfold bodyTargets bodyOk
  cases K1Parse.valueGet tree "body" with
  | none => rfl
  | some v => cases v <;> simp [bodyLoop_isSome]

theorem targets_isSome (tree : JVal) : (targets tree).isSome = (bodyOk tree && treeOk tree) := by
  have hb := bodyTargets_isSome tree
  have hw := (bfs_perm (nsize tree + 1) [tree] (by simp [qsize])).1
  unfold targets
  cases h1 : bodyTargets tree with
  | none => rw [h1] at hb; simp [← hb]
  | some b =>
    rw [h1] at hb
    cases h2 : bfs (nsize tree + 1) [tree] with
    | none => rw [h2] at hw; simp at hw; simp [← hb, ← hw]
    | some w => rw [h2] at hw; simp at hw; simp [← hb, ← hw]

theorem targets_eq (tree : JVal) (ts : List K1Spec.Target) (h : targets tree = some ts) :
    ts = K1Spec.spanTargets (jv tree) := by
  unfold targets at h
  cases h1 : bodyTargets tree with
  | none => simp [h1] at h
  | some b =>
    cases h2 : bfs (nsize tree + 1) [tree] with
    | none => simp [h1, h2] at h
    | some w =>
      simp only [h1, h2, Option.some.injEq] at h
      subst h
      have hp := (bfs_perm (nsize tree + 1) [tree] (by simp [qsize])).2 w h2
      simp only [List.flatMap_cons, List.flatMap_nil, List.append_nil] at hp
      unfold K1Spec.spanTargets
      dsimp only
      rw [sortTargets_perm_eq (hp.append_left b)]
      congr 2
      unfold bodyTargets at h1
      rw [nodeGet_jv]
      cases hg : K1Parse.valueGet tree "body" with
      | none => simp [hg] at h1; subst h1; rfl
      | some v =>
        cases v with
        | arr body => simp only [hg] at h1; rw [bodyLoop_eq body b h1]; rfl
        | _ => simp [hg] at h1; subst h1; rfl

/-! ## The rows and the theorems -/

theorem norm_nonneg (x n : Int) (hn : 0 ≤ n) : 0 ≤ (if x < 0 then max (x + n) 0 else min x n) := by
  split <;> omega

theorem slice_core {α : Type} (l : List α) (s e : Int) (h0 : 0 ≤ s) (h1 : 0 ≤ e) :
    (l.drop (if e ≤ s then ((0 : Nat), (0 : Nat)) else (s.toNat, e.toNat)).1).take
        ((if e ≤ s then ((0 : Nat), (0 : Nat)) else (s.toNat, e.toNat)).2 -
          (if e ≤ s then ((0 : Nat), (0 : Nat)) else (s.toNat, e.toNat)).1) =
      (l.drop s.toNat).take (e.toNat - s.toNat) := by
  by_cases h : e ≤ s
  · have : e.toNat - s.toNat = 0 := by omega
    simp [h, this]
  · simp [h]

theorem slice_eq {α : Type} (l : List α) (a b : Int) :
    (l.drop (pySliceBounds l.length a b).1).take ((pySliceBounds l.length a b).2 - (pySliceBounds l.length a b).1) =
      K1Spec.pySlice l a b := by
  unfold pySliceBounds K1Spec.pySlice
  dsimp only
  have hn : (0 : Int) ≤ (l.length : Int) := by omega
  exact slice_core l _ _ (norm_nonneg a _ hn) (norm_nonneg b _ hn)

theorem rowOf_eq (sha : ByteArray → String) (lines : List (List Char)) (t : K1Spec.Target)
    (ht : t.line ≠ -(2 ^ 63)) : jv (rowOf sha lines t) = K1Spec.spanRow sha lines t := by
  have hw : wrapSub1 t.line = t.line - 1 := by simp only [wrapSub1, ht, ↓reduceIte]
  unfold rowOf K1Spec.spanRow
  dsimp only
  rw [hw, slice_eq]
  simp [jv, jvObj]

/-- **Exit 2 is exactly off the domain**: the transcription returns if and only if the input is in `inSpansDomain`. -/
theorem spans_isSome_iff (sha : ByteArray → String) (tree : JVal) (d : ByteArray) :
    (spans sha tree d).isSome = inSpansDomain tree d := by
  have ht := targets_isSome tree
  unfold spans inSpansDomain
  cases hf : String.fromUTF8? d with
  | none => simp
  | some text =>
    cases htt : targets tree with
    | none => rw [htt] at ht; simp [← ht]
    | some ts => rw [htt] at ht; simp [← ht]

/-- **The transcription agrees with K1Spec on its whole domain.** For every input in `inSpansDomain` whose targets'
`lineno` is not i64::MIN (`noMinLine`, P-PY-AST-SNAPSHOT), the transcription returns, and its rows, read as K1Spec's
value, are `K1Spec.spans` of the same tree (read as K1Spec's) and bytes, for every hash function. -/
theorem spans_agree_on_domain (sha : ByteArray → String) (tree : JVal) (d : ByteArray)
    (hdom : inSpansDomain tree d = true) (hmin : noMinLine tree) :
    (spans sha tree d).map jv = some (K1Spec.spans sha (jv tree) d) := by
  have hs := spans_isSome_iff sha tree d
  rw [hdom] at hs
  unfold spans at hs ⊢
  cases hf : String.fromUTF8? d with
  | none => rw [hf] at hs; simp at hs
  | some text =>
    rw [hf] at hs
    cases htt : targets tree with
    | none => rw [htt] at hs; simp at hs
    | some ts =>
      have he := targets_eq tree ts htt
      subst he
      simp only [Option.map_some, Option.some.injEq]
      unfold K1Spec.spans K1Spec.textOf K1Spec.splitLines
      rw [hf, Option.getD_some, ← splitLoop_eq]
      simp only [jv, K1Output.jvList_eq, List.map_map]
      congr 1
      apply List.map_congr_left
      intro t hmem
      exact rowOf_eq sha _ t (hmin t hmem)

/-- The agreement in the shape PREM-K1-003a's `artifact_agree_on_domain` takes as its hypothesis: wherever the kernel's
spans return, they are K1Spec's `spans sha` of the same tree and bytes (given `noMinLine`). -/
theorem spans_agree (sha : ByteArray → String) (tree : JVal) (d : ByteArray) (hmin : noMinLine tree)
    (h : (spans sha tree d).isSome) : (spans sha tree d).map jv = some (K1Spec.spans sha (jv tree) d) :=
  spans_agree_on_domain sha tree d (by rw [← spans_isSome_iff sha tree d]; exact h) hmin

/-- The theorems are not vacuous: a module with an empty body and an empty file is in the domain, and the
transcription returns no rows on it. -/
theorem spans_returns_on_empty_module (sha : ByteArray → String) :
    inSpansDomain (.obj [("_type", .str "Module"), ("body", .arr [])]) ByteArray.empty = true ∧
      spans sha (.obj [("_type", .str "Module"), ("body", .arr [])]) ByteArray.empty = some (.arr []) := by
  have hf : String.fromUTF8? ByteArray.empty = some "" := rfl
  constructor
  · simp [inSpansDomain, hf, bodyOk, treeOk, treeObj, stepOk, typeOf, isDef, fieldsOk, fieldOk, itemsOk,
      K1Parse.valueGet, K1Ingest.get, K1Ingest.asStr]
  · simp [spans, hf, targets, bodyTargets, bodyLoop, bfs, nodeStep, typeOf, isDef, children, fieldChildren,
      isNode, K1Parse.valueGet, K1Ingest.get, K1Ingest.asStr, nsize, fsize, isize]
    rfl

end Assure.K1Spans
