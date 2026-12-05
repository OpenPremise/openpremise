/-!
# M-COOKIE-PARSE: the header parse of the npm package cookie at 0.7.2

What `parse(str, opt)` of the package's `index.js` returns and what it throws. A JavaScript string is the list of
its UTF-16 code units, each a natural number; every position is a code-unit index from 0. The decoder the call asks
on a value is a parameter (`Params.dec`). The statement's clauses are in `premises/nodes/M-COOKIE-PARSE/NOTES.md`.
-/

namespace Assure.CookieParse

/-- The header argument by its JavaScript kind. -/
inductive Header where
  | str (units : List Nat)   -- a string, as its UTF-16 code units
  | notString                -- a value whose typeof is not 'string'
  deriving Repr, DecidableEq

/-- Which decoder the call takes at line 110. -/
inductive Opt where
  | default   -- opt absent or falsy, or its member decode falsy: the module's own decode
  | custom    -- opt.decode is a function: the caller's decoder
  deriving Repr, DecidableEq

/-- What one call of the decoder asked did. -/
inductive Dec where
  | ok (v : List Nat)   -- it returned a string, as its code units
  | raised              -- it threw
  deriving Repr, DecidableEq

structure Params where
  dec : List Nat → Dec   -- the decoder asked on a value: the caller's, or decodeURIComponent behind the default

structure Asks where
  dec : List Nat → Option Dec

inductive Outcome where
  | typeError                                         -- clause 1
  | returned (entries : List (List Nat × List Nat))   -- clauses 2 to 12: the own properties, keys ascending by keyLt
  deriving Repr, DecidableEq

/-- The one key whose assignment adds no own property: the nine code units of __proto__ (clause 11). -/
def protoName : List Nat := [95, 95, 112, 114, 111, 116, 111, 95, 95]

/-- The order of an outcome's entries: code units compared one by one, a proper prefix first. -/
def keyLt : List Nat → List Nat → Bool
  | [], [] => false
  | [], _ :: _ => true
  | _ :: _, [] => false
  | a :: r, b :: t => if a < b then true else if a = b then keyLt r t else false

/-! ## The Prop, written from the statement's clauses -/

/-- The position `p` is the first position at or after `i` that holds the code unit `c`. -/
def FirstFrom (s : List Nat) (c i p : Nat) : Prop :=
  i ≤ p ∧ s[p]? = some c ∧ ∀ j, i ≤ j → j < p → s[j]? ≠ some c

/-- No position at or after `i` holds the code unit `c`. -/
def NoneFrom (s : List Nat) (c i : Nat) : Prop :=
  ∀ j, i ≤ j → s[j]? ≠ some c

/-- The position `p` is the last position before `e` that holds the code unit `c`. -/
def LastBefore (s : List Nat) (c e p : Nat) : Prop :=
  p < e ∧ s[p]? = some c ∧ ∀ j, p < j → j < e → s[j]? ≠ some c

/-- The position `j` holds a space (32) or a tab (9). -/
def Blank (s : List Nat) (j : Nat) : Prop :=
  s[j]? = some 32 ∨ s[j]? = some 9

/-- The span from `a'` to `b'` is the span from `a` to `b` with every leading and every trailing space and tab
    removed; a span of blanks alone leaves the empty span at `b` (clauses 7 and 9). -/
def Trimmed (s : List Nat) (a b a' b' : Nat) : Prop :=
  a ≤ a' ∧ a' ≤ b' ∧ b' ≤ b ∧
  (∀ j, a ≤ j → j < a' → Blank s j) ∧
  (∀ j, b' ≤ j → j < b → Blank s j) ∧
  (a' < b' → ¬ Blank s a' ∧ ¬ Blank s (b' - 1)) ∧
  (a' = b' → b' = b)

/-- Where the pair that has its `=` at `e` ends: at the end of the string when no `;` stands at or after the start,
    and otherwise at the first such `;`, which stands after the `=` (clause 5). -/
def PairEnd (s : List Nat) (i e en : Nat) : Prop :=
  (NoneFrom s 59 i ∧ en = s.length) ∨ (FirstFrom s 59 i en ∧ e < en)

/-- The object built so far has an own property of the name `k` (clause 8). -/
def Owns (obj : List (List Nat × List Nat)) (k : List Nat) : Prop :=
  ∃ v, (k, v) ∈ obj

/-- The raw value: the trimmed value, or, when its first code unit and its last are both the double quote (34),
    the trimmed value with one code unit removed from each end (clause 9). -/
def Unquote (t : List Nat) : List Nat :=
  if t.head? = some 34 ∧ t.getLast? = some 34 then (t.drop 1).dropLast else t

/-- The value assigned for the raw value `w` is `v` (clauses 3 and 10): the decoder is asked when the caller's
    decoder is in effect or when `w` holds `%` (37), and then `v` is its answer, or `w` when it throws; under the
    module's own decode a raw value with no `%` is kept as it is. -/
def Decoded (P : Params) (opt : Opt) (w v : List Nat) : Prop :=
  ((opt = Opt.custom ∨ 37 ∈ w) ∧ (P.dec w = Dec.ok v ∨ (P.dec w = Dec.raised ∧ v = w))) ∨
  (opt = Opt.default ∧ 37 ∉ w ∧ v = w)

/-- The loop of clauses 4 to 12: from the start `i` and the object built so far `obj` (its own properties in the
    order of their first assignment), the loop leaves the object `r`. -/
inductive Iterates (P : Params) (opt : Opt) (s : List Nat) :
    Nat → List (List Nat × List Nat) → List (List Nat × List Nat) → Prop where
  /-- Clause 4: no `=` at or after the start; the call returns the object built so far. -/
  | noEquals (i : Nat) (obj : List (List Nat × List Nat)) :
      NoneFrom s 61 i → Iterates P opt s i obj obj
  /-- Clauses 4, 5, 6 and 12: the first `;` stands before the first `=`; nothing is assigned and the loop goes on
      one after the last `;` before the `=`, a start always below the length. -/
  | stepBack (i e m q : Nat) (obj r : List (List Nat × List Nat)) :
      FirstFrom s 61 i e → FirstFrom s 59 i m → m < e → LastBefore s 59 e q →
      Iterates P opt s (q + 1) obj r → Iterates P opt s i obj r
  /-- Clauses 4, 5, 7, 8 and 12: the name is already own; nothing is assigned, and the next start is not below
      the length, so the call returns. -/
  | skipEnds (i e en a b : Nat) (obj : List (List Nat × List Nat)) :
      FirstFrom s 61 i e → PairEnd s i e en → Trimmed s i e a b →
      Owns obj ((s.drop a).take (b - a)) → s.length ≤ en + 1 → Iterates P opt s i obj obj
  /-- Clauses 4, 5, 7, 8 and 12: the name is already own; nothing is assigned, and the loop goes on. -/
  | skipGoes (i e en a b : Nat) (obj r : List (List Nat × List Nat)) :
      FirstFrom s 61 i e → PairEnd s i e en → Trimmed s i e a b →
      Owns obj ((s.drop a).take (b - a)) → en + 1 < s.length →
      Iterates P opt s (en + 1) obj r → Iterates P opt s i obj r
  /-- Clauses 4, 5, 7, 8, 9, 10, 11 and 12: a new name other than `__proto__` gains its value as an own property,
      and the call returns. -/
  | assignEnds (i e en a b va vb : Nat) (v : List Nat) (obj : List (List Nat × List Nat)) :
      FirstFrom s 61 i e → PairEnd s i e en → Trimmed s i e a b →
      ¬ Owns obj ((s.drop a).take (b - a)) → (s.drop a).take (b - a) ≠ protoName →
      Trimmed s (e + 1) en va vb → Decoded P opt (Unquote ((s.drop va).take (vb - va))) v →
      s.length ≤ en + 1 → Iterates P opt s i obj (obj ++ [((s.drop a).take (b - a), v)])
  /-- Clauses 4, 5, 7, 8, 9, 10, 11 and 12: a new name other than `__proto__` gains its value as an own property,
      and the loop goes on. -/
  | assignGoes (i e en a b va vb : Nat) (v : List Nat) (obj r : List (List Nat × List Nat)) :
      FirstFrom s 61 i e → PairEnd s i e en → Trimmed s i e a b →
      ¬ Owns obj ((s.drop a).take (b - a)) → (s.drop a).take (b - a) ≠ protoName →
      Trimmed s (e + 1) en va vb → Decoded P opt (Unquote ((s.drop va).take (vb - va))) v →
      en + 1 < s.length → Iterates P opt s (en + 1) (obj ++ [((s.drop a).take (b - a), v)]) r →
      Iterates P opt s i obj r
  /-- Clauses 4, 5, 7, 8, 9, 10, 11 and 12: the name `__proto__`; the decoder is asked, no own property is added,
      and the call returns. -/
  | protoEnds (i e en a b va vb : Nat) (v : List Nat) (obj : List (List Nat × List Nat)) :
      FirstFrom s 61 i e → PairEnd s i e en → Trimmed s i e a b →
      ¬ Owns obj ((s.drop a).take (b - a)) → (s.drop a).take (b - a) = protoName →
      Trimmed s (e + 1) en va vb → Decoded P opt (Unquote ((s.drop va).take (vb - va))) v →
      s.length ≤ en + 1 → Iterates P opt s i obj obj
  /-- Clauses 4, 5, 7, 8, 9, 10, 11 and 12: the name `__proto__`; the decoder is asked, no own property is added,
      and the loop goes on. -/
  | protoGoes (i e en a b va vb : Nat) (v : List Nat) (obj r : List (List Nat × List Nat)) :
      FirstFrom s 61 i e → PairEnd s i e en → Trimmed s i e a b →
      ¬ Owns obj ((s.drop a).take (b - a)) → (s.drop a).take (b - a) = protoName →
      Trimmed s (e + 1) en va vb → Decoded P opt (Unquote ((s.drop va).take (vb - va))) v →
      en + 1 < s.length → Iterates P opt s (en + 1) obj r → Iterates P opt s i obj r

/-- The behaviour of `parse(str, opt)`: one case for each way the call leaves the source. -/
inductive Parses (P : Params) (opt : Opt) (header : Header) : Outcome → Prop where
  /-- Clause 1: a header that is not a string throws the TypeError. -/
  | notString : header = Header.notString → Parses P opt header Outcome.typeError
  /-- Clause 2: a string of fewer than two code units gives the object with no own property. -/
  | short (s : List Nat) : header = Header.str s → s.length < 2 → Parses P opt header (Outcome.returned [])
  /-- Clauses 3 to 12, and clause 0's reading of the object: the loop from the start 0 and the empty object
      leaves `obj`, and the entries are its members with the keys ascending. -/
  | loop (s : List Nat) (obj l : List (List Nat × List Nat)) : header = Header.str s → 2 ≤ s.length →
      Iterates P opt s 0 [] obj → (∀ x, x ∈ l ↔ x ∈ obj) →
      l.Pairwise (fun a b => keyLt a.1 b.1 = true) → Parses P opt header (Outcome.returned l)

/-! ## The program, written from lines 100-167, 304-308 and 329-335 of `index.js` -/

/-- The object under construction, its own properties in the order of their first assignment. -/
abbrev Obj := List (List Nat × List Nat)

/-- The first index of `c` in a list. -/
def idxOf (c : Nat) : List Nat → Option Nat
  | [] => none
  | x :: r => if x = c then some 0 else (idxOf c r).map (· + 1)

/-- `str.indexOf(c, i)`: none stands for -1. -/
def indexOf (s : List Nat) (c i : Nat) : Option Nat :=
  (idxOf c (s.drop i)).map (· + i)

/-- The last index of `c` in a list. -/
def lastIdx (c : Nat) : List Nat → Option Nat
  | [] => none
  | x :: r =>
    match lastIdx c r with
    | some p => some (p + 1)
    | none => if x = c then some 0 else none

/-- `str.lastIndexOf(c, e)`: the last index at or before `e`; none stands for -1. -/
def lastIndexOf (s : List Nat) (c e : Nat) : Option Nat :=
  lastIdx c (s.take (e + 1))

/-- The test of lines 156 and 164: a space or a tab. A position past the end gives NaN, which is neither. -/
def isBlank (o : Option Nat) : Bool :=
  o == some 32 || o == some 9

/-- `startIndex(str, index, max)` of lines 153-159, with a count of steps. -/
def startIndex (s : List Nat) : Nat → Nat → Nat → Nat
  | 0, _, max => max
  | n + 1, index, max =>
    if isBlank s[index]? then (if index + 1 < max then startIndex s n (index + 1) max else max) else index

/-- `endIndex(str, index, min)` of lines 161-167, with a count of steps. -/
def endIndex (s : List Nat) : Nat → Nat → Nat → Nat
  | 0, _, min => min
  | n + 1, index, min =>
    if min < index then (if isBlank s[index - 1]? then endIndex s n (index - 1) min else index) else min

/-- `str.slice(a, b)`. -/
def slice (s : List Nat) (a b : Nat) : List Nat :=
  (s.drop a).take (b - a)

/-- The module's own `decode` of lines 304-308: `decodeURIComponent` is asked only on a value holding `%`. -/
def decode (P : Params) (w : List Nat) : Dec :=
  if w.contains 37 then P.dec w else Dec.ok w

/-- The decoder in effect, line 110. -/
def decoderOf (P : Params) : Opt → List Nat → Dec
  | Opt.custom => P.dec
  | Opt.default => decode P

/-- `tryDecode(str, decode)` of lines 329-335. -/
def tryDecode (w : List Nat) (d : List Nat → Dec) : List Nat :=
  match d w with
  | Dec.ok v => v
  | Dec.raised => w

/-- `__hasOwnProperty.call(obj, key)`. -/
def hasKey : Obj → List Nat → Bool
  | [], _ => false
  | (k', _) :: r, k => k' == k || hasKey r k

/-- `obj[key] = value`: the inherited `__proto__` setter ignores a string. -/
def assign (obj : Obj) (k v : List Nat) : Obj :=
  if k = protoName then obj else obj ++ [(k, v)]

/-- Lines 129-145 for a pair whose `=` is at `e` and that ends at `en`: the object after it. -/
def pair (P : Params) (opt : Opt) (s : List Nat) (index e en : Nat) (obj : Obj) : Obj :=
  let ks := startIndex s (s.length + 1) index e
  let ke := endIndex s (s.length + 1) e ks
  let key := slice s ks ke
  if hasKey obj key then obj
  else
    let vs := startIndex s (s.length + 1) (e + 1) en
    let ve := endIndex s (s.length + 1) en vs
    let val := if s[vs]? == some 34 && s[ve - 1]? == some 34 then slice s (vs + 1) (ve - 1) else slice s vs ve
    assign obj key (tryDecode val (decoderOf P opt))

/-- One pass of the loop body, lines 116-147: none is the break of line 117; otherwise the next index and the
    object, for the loop test of line 148. -/
def iterate (P : Params) (opt : Opt) (s : List Nat) (index : Nat) (obj : Obj) : Option (Nat × Obj) :=
  match indexOf s 61 index with
  | none => none
  | some e =>
    match indexOf s 59 index with
    | none => some (s.length + 1, pair P opt s index e s.length obj)
    | some m =>
      if m < e then
        some ((match lastIndexOf s 59 (e - 1) with
          | some q => q + 1
          | none => 0), obj)
      else some (m + 1, pair P opt s index e m obj)

/-- The do-while loop of lines 115-148, with a count of iterations. -/
def loop (P : Params) (opt : Opt) (s : List Nat) : Nat → Nat → Obj → Obj
  | 0, _, obj => obj
  | n + 1, index, obj =>
    match iterate P opt s index obj with
    | none => obj
    | some (index', obj') => if index' < s.length then loop P opt s n index' obj' else obj'

/-- Insert an entry by its key, ascending by `keyLt`; a key already there keeps its entry. -/
def insertKey (x : List Nat × List Nat) : Obj → Obj
  | [] => [x]
  | y :: r => if keyLt x.1 y.1 then x :: y :: r else if x.1 = y.1 then y :: r else y :: insertKey x r

/-- The own properties with the keys ascending, a key given twice keeping its first value. -/
def sortKeys (obj : Obj) : Obj :=
  obj.foldl (fun acc x => insertKey x acc) []

/-- `parse(str, opt)`, lines 100-151. -/
def parse (P : Params) (opt : Opt) (header : Header) : Outcome :=
  match header with
  | Header.notString => Outcome.typeError
  | Header.str s =>
    if s.length < 2 then Outcome.returned []
    else Outcome.returned (sortKeys (loop P opt s (s.length + 1) 0 []))

/-! ## The program over answers that may be absent -/

/-- The decoder in effect, over answers that may be absent: the same reads as `decoderOf`. -/
def decoderAsked (Q : Asks) : Opt → List Nat → Option Dec
  | Opt.custom => Q.dec
  | Opt.default => fun w => if w.contains 37 then Q.dec w else some (Dec.ok w)

/-- `tryDecode`, over an answer that may be absent. -/
def tryDecodeAsked (w : List Nat) (d : List Nat → Option Dec) : Option (List Nat) :=
  match d w with
  | none => none
  | some (Dec.ok v) => some v
  | some Dec.raised => some w

/-- `pair`, over answers that may be absent. -/
def pairAsked (Q : Asks) (opt : Opt) (s : List Nat) (index e en : Nat) (obj : Obj) : Option Obj :=
  let ks := startIndex s (s.length + 1) index e
  let ke := endIndex s (s.length + 1) e ks
  let key := slice s ks ke
  if hasKey obj key then some obj
  else
    let vs := startIndex s (s.length + 1) (e + 1) en
    let ve := endIndex s (s.length + 1) en vs
    let val := if s[vs]? == some 34 && s[ve - 1]? == some 34 then slice s (vs + 1) (ve - 1) else slice s vs ve
    match tryDecodeAsked val (decoderAsked Q opt) with
    | none => none
    | some v => some (assign obj key v)

/-- `iterate`, over answers that may be absent: the outer none is a missing answer. -/
def iterateAsked (Q : Asks) (opt : Opt) (s : List Nat) (index : Nat) (obj : Obj) : Option (Option (Nat × Obj)) :=
  match indexOf s 61 index with
  | none => some none
  | some e =>
    match indexOf s 59 index with
    | none =>
      match pairAsked Q opt s index e s.length obj with
      | none => none
      | some obj' => some (some (s.length + 1, obj'))
    | some m =>
      if m < e then
        some (some ((match lastIndexOf s 59 (e - 1) with
          | some q => q + 1
          | none => 0), obj))
      else
        match pairAsked Q opt s index e m obj with
        | none => none
        | some obj' => some (some (m + 1, obj'))

/-- `loop`, over answers that may be absent. -/
def loopAsked (Q : Asks) (opt : Opt) (s : List Nat) : Nat → Nat → Obj → Option Obj
  | 0, _, obj => some obj
  | n + 1, index, obj =>
    match iterateAsked Q opt s index obj with
    | none => none
    | some none => some obj
    | some (some (index', obj')) => if index' < s.length then loopAsked Q opt s n index' obj' else some obj'

/-- `parse`, over answers that may be absent. -/
def parseAsked (Q : Asks) (opt : Opt) (header : Header) : Option Outcome :=
  match header with
  | Header.notString => some Outcome.typeError
  | Header.str s =>
    if s.length < 2 then some (Outcome.returned [])
    else
      match loopAsked Q opt s (s.length + 1) 0 [] with
      | none => none
      | some obj => some (Outcome.returned (sortKeys obj))

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  ∀ v a, Q.dec v = some a → P.dec v = a

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { dec := fun v => some (P.dec v) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def parseRun (opt : Opt) (header : Header) (dec : List (List Nat × Dec)) : Option Outcome :=
  parseAsked { dec := ask dec } opt header

/-- P gives each row's answer. -/
def Covers (dec : List (List Nat × Dec)) (P : Params) : Prop :=
  ∀ v a, (v, a) ∈ dec → P.dec v = a

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A string header has at most 8192 code units, each below 65536. A header that is
    not a string is not bounded, and neither is the choice of decoder. -/
def inDomain (_opt : Opt) (header : Header) : Bool :=
  match header with
  | Header.str s => decide (s.length ≤ 8192) && s.all (fun c => decide (c < 65536))
  | Header.notString => true

/-! ## The join of the asked program to the program -/

variable (P : Params) (Q : Asks) (opt : Opt) (header : Header)

theorem decoderAsked_sound (w : List Nat) (d : Dec) (hA : Agrees Q P)
    (h : decoderAsked Q opt w = some d) : decoderOf P opt w = d := by
  cases opt with
  | custom => exact hA w d h
  | default =>
    simp only [decoderAsked, decoderOf, decode] at h ⊢
    split at h
    · simp only [*, ite_true]; exact hA w d h
    · simp only [*]; simpa using h

theorem tryDecodeAsked_sound (w v : List Nat) (hA : Agrees Q P)
    (h : tryDecodeAsked w (decoderAsked Q opt) = some v) : tryDecode w (decoderOf P opt) = v := by
  unfold tryDecodeAsked at h
  unfold tryDecode
  split at h
  · cases h
  · rename_i v' hv
    rw [decoderAsked_sound P Q opt w _ hA hv]; simpa using h
  · rename_i hv
    rw [decoderAsked_sound P Q opt w _ hA hv]; simpa using h

theorem pairAsked_sound (s : List Nat) (index e en : Nat) (obj o : Obj) (hA : Agrees Q P)
    (h : pairAsked Q opt s index e en obj = some o) : pair P opt s index e en obj = o := by
  unfold pairAsked at h
  unfold pair
  simp only at h ⊢
  split at h
  · rename_i hk; simp only [hk, ite_true]; simpa using h
  · rename_i hk
    simp only [hk]
    split at h
    · cases h
    · rename_i v hv
      rw [tryDecodeAsked_sound P Q opt _ _ hA hv]; simpa using h

theorem iterateAsked_sound (s : List Nat) (index : Nat) (obj : Obj) (r : Option (Nat × Obj)) (hA : Agrees Q P)
    (h : iterateAsked Q opt s index obj = some r) : iterate P opt s index obj = r := by
  unfold iterateAsked at h
  unfold iterate
  cases he : indexOf s 61 index with
  | none => simp only [he] at h ⊢; simpa using h
  | some e =>
    simp only [he] at h ⊢
    cases hm : indexOf s 59 index with
    | none =>
      simp only [hm] at h ⊢
      cases ho : pairAsked Q opt s index e s.length obj with
      | none => simp [ho] at h
      | some o =>
        simp only [ho] at h; rw [pairAsked_sound P Q opt s index e _ obj o hA ho]; simpa using h
    | some m =>
      simp only [hm] at h ⊢
      by_cases hme : m < e
      · simp only [hme, ite_true] at h ⊢; simpa using h
      · simp only [hme, ite_false] at h ⊢
        cases ho : pairAsked Q opt s index e m obj with
        | none => simp [ho] at h
        | some o =>
          simp only [ho] at h; rw [pairAsked_sound P Q opt s index e _ obj o hA ho]; simpa using h

theorem loopAsked_sound (s : List Nat) (hA : Agrees Q P) :
    ∀ (n index : Nat) (obj o : Obj), loopAsked Q opt s n index obj = some o → loop P opt s n index obj = o := by
  intro n
  induction n with
  | zero => intro index obj o h; simpa [loopAsked, loop] using h
  | succ n ih =>
    intro index obj o h
    unfold loopAsked at h
    unfold loop
    cases hi : iterateAsked Q opt s index obj with
    | none => simp [hi] at h
    | some r =>
      rw [iterateAsked_sound P Q opt s index obj r hA hi]
      simp only [hi] at h
      cases r with
      | none => simpa using h
      | some p =>
        obtain ⟨i', o'⟩ := p
        simp only at h ⊢
        by_cases hlt : i' < s.length
        · simp only [hlt, ite_true] at h ⊢; exact ih _ _ _ h
        · simp only [hlt, ite_false] at h ⊢; simpa using h

theorem parseAsked_sound (o : Outcome) (hq : parseAsked Q opt header = some o) (hA : Agrees Q P) :
    parse P opt header = o := by
  cases header with
  | notString => simpa [parseAsked, parse] using hq
  | str s =>
    unfold parseAsked at hq
    unfold parse
    by_cases hl : s.length < 2
    · simp only [hl, ite_true] at hq ⊢; simpa using hq
    · simp only [hl, ite_false] at hq ⊢
      cases hobj : loopAsked Q opt s (s.length + 1) 0 [] with
      | none => simp [hobj] at hq
      | some obj =>
        simp only [hobj] at hq
        rw [loopAsked_sound P Q opt s hA _ _ _ _ hobj]; simpa using hq

theorem parseAsked_total : parseAsked P.asks opt header = some (parse P opt header) := by
  have hd : ∀ w, decoderAsked P.asks opt w = some (decoderOf P opt w) := by
    intro w; cases opt <;> simp [decoderAsked, decoderOf, decode, Params.asks]; split <;> simp
  have ht : ∀ w, tryDecodeAsked w (decoderAsked P.asks opt) = some (tryDecode w (decoderOf P opt)) := by
    intro w; unfold tryDecodeAsked tryDecode; rw [hd w]; cases decoderOf P opt w <;> simp
  have hp : ∀ s index e en obj, pairAsked P.asks opt s index e en obj = some (pair P opt s index e en obj) := by
    intro s index e en obj; unfold pairAsked pair; simp only; split <;> simp [ht]
  have hi : ∀ s index obj, iterateAsked P.asks opt s index obj = some (iterate P opt s index obj) := by
    intro s index obj; unfold iterateAsked iterate
    cases indexOf s 61 index with
    | none => rfl
    | some e =>
      simp only
      cases indexOf s 59 index with
      | none => simp [hp]
      | some m => by_cases hme : m < e <;> simp [hme, hp]
  have key : ∀ (n index : Nat) (obj : Obj) (s : List Nat),
      loopAsked P.asks opt s n index obj = some (loop P opt s n index obj) := by
    intro n
    induction n with
    | zero => intro index obj s; rfl
    | succ n ih =>
      intro index obj s
      unfold loopAsked loop
      rw [hi]
      cases iterate P opt s index obj with
      | none => rfl
      | some p =>
        obtain ⟨i', o'⟩ := p
        by_cases hlt : i' < s.length <;> simp [hlt, ih]
  cases header with
  | notString => rfl
  | str s =>
    unfold parseAsked parse
    by_cases hl : s.length < 2
    · simp [hl]
    · simp [hl, key]

-- a helper for parseRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons x r ih =>
    obtain ⟨k', a'⟩ := x
    unfold ask at h
    split at h
    · rename_i hk; subst hk; simp at h; subst h; exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih h)

theorem parseRun_sound (dec : List (List Nat × Dec)) (o : Outcome) (hr : parseRun opt header dec = some o)
    (hC : Covers dec P) : parse P opt header = o :=
  parseAsked_sound P { dec := ask dec } opt header o hr (fun v a h => hC v a (ask_mem dec v a h))

/-! ## Theorems on the program -/

theorem typeError_iff : parse P opt header = Outcome.typeError ↔ header = Header.notString := by
  cases header with
  | notString => simp [parse]
  | str s =>
    simp only [parse, reduceCtorEq, iff_false]
    split <;> simp

theorem short_returns_empty (s : List Nat) (hs : s.length < 2) :
    parse P opt (Header.str s) = Outcome.returned [] := by
  simp [parse, hs]

theorem idxOf_none (c : Nat) (l : List Nat) (h : c ∉ l) : idxOf c l = none := by
  induction l with
  | nil => rfl
  | cons x r ih =>
    simp only [List.mem_cons, not_or] at h
    simp [idxOf, Ne.symm h.1, ih h.2]

theorem no_equals_returns_empty (s : List Nat) (hs : 61 ∉ s) :
    parse P opt (Header.str s) = Outcome.returned [] := by
  unfold parse
  by_cases hl : s.length < 2
  · simp [hl]
  · simp only [hl, ite_false]
    have hi : iterate P opt s 0 [] = none := by
      simp [iterate, indexOf, idxOf_none 61 s hs]
    simp [loop, hi, sortKeys]

/-! ### The order of the entries -/

theorem keyLt_irrefl (a : List Nat) : keyLt a a = false := by
  induction a with
  | nil => rfl
  | cons x r ih => simp [keyLt, ih]

theorem keyLt_total (a b : List Nat) (h : a ≠ b) : keyLt a b = true ∨ keyLt b a = true := by
  induction a generalizing b with
  | nil => cases b with
    | nil => exact absurd rfl h
    | cons y t => simp [keyLt]
  | cons x r ih => cases b with
    | nil => simp [keyLt]
    | cons y t =>
      simp only [keyLt]
      by_cases hxy : x < y
      · simp [hxy]
      · by_cases hyx : y < x
        · simp [hyx]
        · have hxy' : x = y := by omega
          subst hxy'
          have hrt : r ≠ t := by intro h'; exact h (by rw [h'])
          simpa [hxy] using ih t hrt

theorem keyLt_trans (a b c : List Nat) (h1 : keyLt a b = true) (h2 : keyLt b c = true) : keyLt a c = true := by
  induction a generalizing b c with
  | nil => cases b with
    | nil => simp [keyLt] at h1
    | cons y t => cases c with
      | nil => simp [keyLt] at h2
      | cons z u => simp [keyLt]
  | cons x r ih => cases b with
    | nil => simp [keyLt] at h1
    | cons y t => cases c with
      | nil => simp [keyLt] at h2
      | cons z u =>
        simp only [keyLt] at h1 h2 ⊢
        by_cases hxy : x < y
        · by_cases hyz : y < z
          · have : x < z := by omega
            simp [this]
          · by_cases hyz' : y = z
            · subst hyz'; simp [hxy]
            · simp [hyz, hyz'] at h2
        · by_cases hxy' : x = y
          · subst hxy'
            simp only [hxy, ite_true, ite_false] at h1
            by_cases hyz : x < z
            · simp [hyz]
            · by_cases hyz' : x = z
              · subst hyz'; simp [hyz] at h2 ⊢; exact ih t u h1 h2
              · simp [hyz, hyz'] at h2
          · simp [hxy, hxy'] at h1

theorem insertKey_mem (x z : List Nat × List Nat) (r : Obj) (h : z ∈ insertKey x r) : z = x ∨ z ∈ r := by
  induction r with
  | nil => simp [insertKey] at h; exact Or.inl h
  | cons y t ih =>
    unfold insertKey at h
    split at h
    · simp only [List.mem_cons] at h; rcases h with h | h | h
      · exact Or.inl h
      · exact Or.inr (List.mem_cons.2 (Or.inl h))
      · exact Or.inr (List.mem_cons_of_mem _ h)
    · split at h
      · exact Or.inr h
      · simp only [List.mem_cons] at h; rcases h with h | h
        · exact Or.inr (List.mem_cons.2 (Or.inl h))
        · rcases ih h with h' | h'
          · exact Or.inl h'
          · exact Or.inr (List.mem_cons_of_mem _ h')

theorem insertKey_pairwise (x : List Nat × List Nat) (r : Obj)
    (h : r.Pairwise (fun a b => keyLt a.1 b.1 = true)) :
    (insertKey x r).Pairwise (fun a b => keyLt a.1 b.1 = true) := by
  induction r with
  | nil => simp [insertKey]
  | cons y t ih =>
    rw [List.pairwise_cons] at h
    unfold insertKey
    split
    · rename_i hxy
      refine List.Pairwise.cons ?_ (List.Pairwise.cons h.1 h.2)
      intro z hz
      simp only [List.mem_cons] at hz
      rcases hz with hz | hz
      · subst hz; exact hxy
      · exact keyLt_trans _ _ _ hxy (h.1 z hz)
    · split
      · exact List.Pairwise.cons h.1 h.2
      · rename_i hxy hne
        have hyx : keyLt y.1 x.1 = true := by
          rcases keyLt_total x.1 y.1 hne with h' | h'
          · exact absurd h' hxy
          · exact h'
        refine List.Pairwise.cons ?_ (ih h.2)
        intro z hz
        rcases insertKey_mem x z t hz with hz' | hz'
        · subst hz'; exact hyx
        · exact h.1 z hz'

theorem foldl_insert_pairwise (l acc : Obj) (h : acc.Pairwise (fun a b => keyLt a.1 b.1 = true)) :
    (l.foldl (fun acc x => insertKey x acc) acc).Pairwise (fun a b => keyLt a.1 b.1 = true) := by
  induction l generalizing acc with
  | nil => exact h
  | cons x r ih => exact ih _ (insertKey_pairwise x acc h)

theorem foldl_insert_mem (l acc : Obj) (z : List Nat × List Nat)
    (h : z ∈ l.foldl (fun acc x => insertKey x acc) acc) : z ∈ acc ∨ z ∈ l := by
  induction l generalizing acc with
  | nil => exact Or.inl h
  | cons x r ih =>
    rcases ih _ h with h' | h'
    · rcases insertKey_mem x z acc h' with h'' | h''
      · exact Or.inr (List.mem_cons.2 (Or.inl h''))
      · exact Or.inl h''
    · exact Or.inr (List.mem_cons_of_mem _ h')

theorem returned_ascending (l : List (List Nat × List Nat)) (hl : parse P opt header = Outcome.returned l) :
    l.Pairwise (fun a b => keyLt a.1 b.1 = true) := by
  unfold parse at hl
  split at hl
  · cases hl
  · split at hl
    · cases hl; exact List.Pairwise.nil
    · cases hl; exact foldl_insert_pairwise _ _ List.Pairwise.nil

/-- No own property under `__proto__` in the object built so far. -/
def NoProto (obj : Obj) : Prop := ∀ v, (protoName, v) ∉ obj

theorem pair_noProto (s : List Nat) (index e en : Nat) (obj : Obj) (h : NoProto obj) :
    NoProto (pair P opt s index e en obj) := by
  unfold pair
  simp only
  split
  · exact h
  · unfold assign
    split
    · exact h
    · rename_i hk
      intro v hv
      rcases List.mem_append.1 hv with hv | hv
      · exact h v hv
      · simp only [List.mem_singleton, Prod.mk.injEq] at hv; exact hk hv.1.symm

theorem iterate_noProto (s : List Nat) (index : Nat) (obj : Obj) (h : NoProto obj) (i' : Nat) (o' : Obj)
    (hi : iterate P opt s index obj = some (i', o')) : NoProto o' := by
  unfold iterate at hi
  cases he : indexOf s 61 index with
  | none => simp [he] at hi
  | some e =>
    simp only [he] at hi
    cases hm : indexOf s 59 index with
    | none =>
      simp only [hm, Option.some.injEq, Prod.mk.injEq] at hi
      rw [← hi.2]; exact pair_noProto P opt s index e _ obj h
    | some m =>
      simp only [hm] at hi
      by_cases hme : m < e
      · simp only [hme, ite_true, Option.some.injEq, Prod.mk.injEq] at hi; rw [← hi.2]; exact h
      · simp only [hme, ite_false, Option.some.injEq, Prod.mk.injEq] at hi
        rw [← hi.2]; exact pair_noProto P opt s index e _ obj h

theorem loop_noProto (s : List Nat) : ∀ (n index : Nat) (obj : Obj), NoProto obj →
    NoProto (loop P opt s n index obj) := by
  intro n
  induction n with
  | zero => intro index obj h; exact h
  | succ n ih =>
    intro index obj h
    unfold loop
    cases hi : iterate P opt s index obj with
    | none => exact h
    | some p =>
      obtain ⟨i', o'⟩ := p
      have h' := iterate_noProto P opt s index obj h i' o' hi
      simp only
      split
      · exact ih _ _ h'
      · exact h'

theorem proto_never_own (l : List (List Nat × List Nat)) (hl : parse P opt header = Outcome.returned l)
    (v : List Nat) : (protoName, v) ∉ l := by
  unfold parse at hl
  split at hl
  · cases hl
  · split at hl
    · cases hl; simp
    · cases hl
      intro hm
      rcases foldl_insert_mem _ [] _ hm with h | h
      · simp at h
      · exact loop_noProto P opt _ _ 0 [] (by intro v hv; simp at hv) v h

/-! ### Two decoders that keep the same values -/

theorem slice_sub (s : List Nat) (a b : Nat) : ∀ c ∈ slice s a b, c ∈ s := by
  intro c hc
  exact List.mem_of_mem_drop (List.mem_of_mem_take hc)

theorem pair_congr (P' : Params) (opt' : Opt) (s : List Nat)
    (H : ∀ w, (∀ c ∈ w, c ∈ s) → tryDecode w (decoderOf P opt) = tryDecode w (decoderOf P' opt'))
    (index e en : Nat) (obj : Obj) : pair P opt s index e en obj = pair P' opt' s index e en obj := by
  unfold pair
  simp only
  split
  · rfl
  · congr 1
    apply H
    split <;> exact slice_sub _ _ _

theorem iterate_congr (P' : Params) (opt' : Opt) (s : List Nat)
    (H : ∀ w, (∀ c ∈ w, c ∈ s) → tryDecode w (decoderOf P opt) = tryDecode w (decoderOf P' opt'))
    (index : Nat) (obj : Obj) : iterate P opt s index obj = iterate P' opt' s index obj := by
  unfold iterate
  simp only [pair_congr P opt P' opt' s H]

theorem loop_congr (P' : Params) (opt' : Opt) (s : List Nat)
    (H : ∀ w, (∀ c ∈ w, c ∈ s) → tryDecode w (decoderOf P opt) = tryDecode w (decoderOf P' opt')) :
    ∀ (n index : Nat) (obj : Obj), loop P opt s n index obj = loop P' opt' s n index obj := by
  intro n
  induction n with
  | zero => intro index obj; rfl
  | succ n ih =>
    intro index obj
    unfold loop
    rw [iterate_congr P opt P' opt' s H]
    cases iterate P' opt' s index obj with
    | none => rfl
    | some p => obtain ⟨i', o'⟩ := p; simp only [ih]

theorem raised_keeps_value :
    parse { dec := fun _ => Dec.raised } opt header = parse { dec := fun v => Dec.ok v } opt header := by
  cases header with
  | notString => rfl
  | str s =>
    have H : ∀ w, (∀ c ∈ w, c ∈ s) → tryDecode w (decoderOf { dec := fun _ => Dec.raised } opt) =
        tryDecode w (decoderOf { dec := fun v => Dec.ok v } opt) := by
      intro w _
      by_cases h : 37 ∈ w <;> cases opt <;> simp [tryDecode, decoderOf, decode, h]
    unfold parse
    simp only [loop_congr _ opt _ opt s H]

theorem default_without_percent (P' : Params) (s : List Nat) (hs : 37 ∉ s) :
    parse P Opt.default (Header.str s) = parse P' Opt.default (Header.str s) := by
  have H : ∀ w, (∀ c ∈ w, c ∈ s) → tryDecode w (decoderOf P Opt.default) =
      tryDecode w (decoderOf P' Opt.default) := by
    intro w hw
    have h37 : 37 ∉ w := fun h => hs (hw 37 h)
    simp [tryDecode, decoderOf, decode, h37]
  unfold parse
  simp only [loop_congr P Opt.default P' Opt.default s H]

theorem pairAsked_congr (Q' : Asks) (s : List Nat)
    (H : ∀ w, (∀ c ∈ w, c ∈ s) → tryDecodeAsked w (decoderAsked Q opt) = tryDecodeAsked w (decoderAsked Q' opt))
    (index e en : Nat) (obj : Obj) : pairAsked Q opt s index e en obj = pairAsked Q' opt s index e en obj := by
  unfold pairAsked
  simp only
  split
  · rfl
  · rw [H]
    split <;> exact slice_sub _ _ _

theorem loopAsked_congr (Q' : Asks) (s : List Nat)
    (H : ∀ w, (∀ c ∈ w, c ∈ s) → tryDecodeAsked w (decoderAsked Q opt) = tryDecodeAsked w (decoderAsked Q' opt)) :
    ∀ (n index : Nat) (obj : Obj), loopAsked Q opt s n index obj = loopAsked Q' opt s n index obj := by
  have hi : ∀ index obj, iterateAsked Q opt s index obj = iterateAsked Q' opt s index obj := by
    intro index obj
    unfold iterateAsked
    simp only [pairAsked_congr Q opt Q' s H]
  intro n
  induction n with
  | zero => intro index obj; rfl
  | succ n ih =>
    intro index obj
    unfold loopAsked
    rw [hi]
    cases iterateAsked Q' opt s index obj with
    | none => rfl
    | some r =>
      cases r with
      | none => rfl
      | some p => obtain ⟨i', o'⟩ := p; simp only [ih]

theorem default_without_percent_unasked (s : List Nat) (hs : 37 ∉ s) :
    parseRun Opt.default (Header.str s) [] = some (parse P Opt.default (Header.str s)) := by
  rw [← parseAsked_total]
  have H : ∀ w, (∀ c ∈ w, c ∈ s) → tryDecodeAsked w (decoderAsked { dec := ask [] } Opt.default) =
      tryDecodeAsked w (decoderAsked P.asks Opt.default) := by
    intro w hw
    have h37 : 37 ∉ w := fun h => hs (hw 37 h)
    simp [tryDecodeAsked, decoderAsked, h37]
  unfold parseRun parseAsked
  simp only [loopAsked_congr { dec := ask [] } Opt.default P.asks s H]

/-! ## The join: the program's helpers against the Prop's own words -/

theorem idxOf_some (c : Nat) : ∀ (l : List Nat) (p : Nat), idxOf c l = some p →
    l[p]? = some c ∧ ∀ j, j < p → l[j]? ≠ some c := by
  intro l
  induction l with
  | nil => intro p h; simp [idxOf] at h
  | cons x r ih =>
    intro p h
    unfold idxOf at h
    by_cases hx : x = c
    · simp only [hx, ite_true, Option.some.injEq] at h
      subst h; subst hx; exact ⟨rfl, fun j hj => absurd hj (Nat.not_lt_zero _)⟩
    · simp only [hx, ite_false] at h
      cases hr : idxOf c r with
      | none => simp [hr] at h
      | some p' =>
        simp only [hr, Option.map_some, Option.some.injEq] at h
        subst h
        obtain ⟨h1, h2⟩ := ih p' hr
        refine ⟨by simpa using h1, ?_⟩
        intro j hj
        cases j with
        | zero => simpa using hx
        | succ j => simpa using h2 j (by omega)

theorem idxOf_none' (c : Nat) : ∀ (l : List Nat), idxOf c l = none → ∀ j : Nat, l[j]? ≠ some c := by
  intro l
  induction l with
  | nil => intro _ j; simp
  | cons x r ih =>
    intro h j
    unfold idxOf at h
    by_cases hx : x = c
    · simp [hx] at h
    · simp only [hx, ite_false, Option.map_eq_none_iff] at h
      cases j with
      | zero => simpa using hx
      | succ j => simpa using ih h j

theorem indexOf_some (s : List Nat) (c i p : Nat) (h : indexOf s c i = some p) : FirstFrom s c i p := by
  unfold indexOf at h
  cases hd : idxOf c (s.drop i) with
  | none => simp [hd] at h
  | some p' =>
    simp only [hd, Option.map_some, Option.some.injEq] at h
    subst h
    obtain ⟨h1, h2⟩ := idxOf_some c _ p' hd
    refine ⟨by omega, ?_, ?_⟩
    · rw [List.getElem?_drop] at h1; rw [Nat.add_comm]; exact h1
    · intro j hj1 hj2
      have := h2 (j - i) (by omega)
      rw [List.getElem?_drop] at this
      have e : i + (j - i) = j := by omega
      rw [e] at this; exact this

theorem indexOf_none (s : List Nat) (c i : Nat) (h : indexOf s c i = none) : NoneFrom s c i := by
  unfold indexOf at h
  simp only [Option.map_eq_none_iff] at h
  intro j hj
  have := idxOf_none' c _ h (j - i)
  rw [List.getElem?_drop] at this
  have e : i + (j - i) = j := by omega
  rw [e] at this; exact this

theorem firstFrom_unique (s : List Nat) (c i p p' : Nat) (h : FirstFrom s c i p) (h' : FirstFrom s c i p') :
    p = p' := by
  obtain ⟨a1, a2, a3⟩ := h
  obtain ⟨b1, b2, b3⟩ := h'
  by_cases hlt : p < p'
  · exact absurd a2 (b3 p a1 hlt)
  · by_cases hgt : p' < p
    · exact absurd b2 (a3 p' b1 hgt)
    · omega

theorem indexOf_of_first (s : List Nat) (c i p : Nat) (h : FirstFrom s c i p) : indexOf s c i = some p := by
  cases hx : indexOf s c i with
  | none => exact absurd h.2.1 (indexOf_none s c i hx p h.1)
  | some p' => rw [firstFrom_unique s c i p' p (indexOf_some s c i p' hx) h]

theorem indexOf_of_none (s : List Nat) (c i : Nat) (h : NoneFrom s c i) : indexOf s c i = none := by
  cases hx : indexOf s c i with
  | none => rfl
  | some p' => have h2 := indexOf_some s c i p' hx; exact absurd h2.2.1 (h p' h2.1)

theorem lastIdx_none (c : Nat) : ∀ (l : List Nat), lastIdx c l = none → ∀ j : Nat, l[j]? ≠ some c := by
  intro l
  induction l with
  | nil => intro _ j; simp
  | cons x r ih =>
    intro h j
    unfold lastIdx at h
    cases hr : lastIdx c r with
    | some q' => simp [hr] at h
    | none =>
      simp only [hr] at h
      by_cases hx : x = c
      · simp [hx] at h
      · cases j with
        | zero => simpa using hx
        | succ j => simpa using ih hr j

theorem lastIdx_some (c : Nat) : ∀ (l : List Nat) (q : Nat), lastIdx c l = some q →
    l[q]? = some c ∧ ∀ j, q < j → l[j]? ≠ some c := by
  intro l
  induction l with
  | nil => intro q h; simp [lastIdx] at h
  | cons x r ih =>
    intro q h
    unfold lastIdx at h
    cases hr : lastIdx c r with
    | some q' =>
      simp only [hr, Option.some.injEq] at h
      subst h
      obtain ⟨h1, h2⟩ := ih q' hr
      refine ⟨by simpa using h1, ?_⟩
      intro j hj
      cases j with
      | zero => omega
      | succ j => simpa using h2 j (by omega)
    | none =>
      simp only [hr] at h
      by_cases hx : x = c
      · simp only [hx, ite_true, Option.some.injEq] at h
        subst h; subst hx
        refine ⟨rfl, ?_⟩
        intro j hj
        cases j with
        | zero => omega
        | succ j => simpa using lastIdx_none x r hr j
      · simp [hx] at h

theorem lastIndexOf_back (s : List Nat) (e m : Nat) (hm : s[m]? = some 59) (hme : m < e) :
    ∃ q, lastIndexOf s 59 (e - 1) = some q ∧ LastBefore s 59 e q := by
  unfold lastIndexOf
  have he : e - 1 + 1 = e := by omega
  rw [he]
  cases hl : lastIdx 59 (s.take e) with
  | none =>
    have := lastIdx_none 59 _ hl m
    rw [List.getElem?_take] at this
    simp [hme, hm] at this
  | some q =>
    obtain ⟨h1, h2⟩ := lastIdx_some 59 _ q hl
    rw [List.getElem?_take] at h1
    have hqe : q < e := by
      by_cases hq : q < e
      · exact hq
      · simp [hq] at h1
    simp only [hqe, ite_true] at h1
    refine ⟨q, rfl, hqe, h1, ?_⟩
    intro j hj1 hj2
    have := h2 j hj1
    rw [List.getElem?_take] at this
    simpa [hj2] using this

theorem lastBefore_unique (s : List Nat) (c e q q' : Nat) (h : LastBefore s c e q) (h' : LastBefore s c e q') :
    q = q' := by
  obtain ⟨a1, a2, a3⟩ := h
  obtain ⟨b1, b2, b3⟩ := h'
  by_cases hlt : q < q'
  · exact absurd b2 (a3 q' hlt b1)
  · by_cases hgt : q' < q
    · exact absurd a2 (b3 q hgt a1)
    · omega

theorem isBlank_iff (s : List Nat) (j : Nat) : isBlank s[j]? = true ↔ Blank s j := by
  unfold isBlank Blank
  cases s[j]? with
  | none => simp
  | some x => simp

theorem startIndex_spec (s : List Nat) (max : Nat) : ∀ (F i : Nat), i ≤ max → max - i < F →
    i ≤ startIndex s F i max ∧ startIndex s F i max ≤ max ∧
    (∀ j, i ≤ j → j < startIndex s F i max → Blank s j) ∧
    (startIndex s F i max < max → ¬ Blank s (startIndex s F i max)) := by
  intro F
  induction F with
  | zero => intro i _ h; omega
  | succ F ih =>
    intro i hi hF
    unfold startIndex
    by_cases hb : isBlank s[i]? = true
    · simp only [hb, ite_true]
      by_cases hn : i + 1 < max
      · simp only [hn, ite_true]
        obtain ⟨h1, h2, h3, h4⟩ := ih (i + 1) (by omega) (by omega)
        refine ⟨by omega, h2, ?_, h4⟩
        intro j hj1 hj2
        by_cases hji : j = i
        · subst hji; exact (isBlank_iff s j).1 hb
        · exact h3 j (by omega) hj2
      · simp only [hn, ite_false]
        refine ⟨hi, Nat.le_refl _, ?_, fun h => absurd h (Nat.lt_irrefl _)⟩
        intro j hj1 hj2
        have : j = i := by omega
        subst this; exact (isBlank_iff s j).1 hb
    · simp only [hb, Bool.false_eq_true, ite_false]
      refine ⟨Nat.le_refl _, hi, fun j h1 h2 => absurd h2 (by omega), ?_⟩
      intro _ h; exact hb ((isBlank_iff s i).2 h)

theorem endIndex_spec (s : List Nat) (min : Nat) : ∀ (F index : Nat), min ≤ index → index - min < F →
    min ≤ endIndex s F index min ∧ endIndex s F index min ≤ index ∧
    (∀ j, endIndex s F index min ≤ j → j < index → Blank s j) ∧
    (min < endIndex s F index min → ¬ Blank s (endIndex s F index min - 1)) := by
  intro F
  induction F with
  | zero => intro i _ h; omega
  | succ F ih =>
    intro i hi hF
    unfold endIndex
    by_cases hm : min < i
    · simp only [hm, ite_true]
      by_cases hb : isBlank s[i - 1]? = true
      · simp only [hb, ite_true]
        obtain ⟨h1, h2, h3, h4⟩ := ih (i - 1) (by omega) (by omega)
        refine ⟨h1, by omega, ?_, h4⟩
        intro j hj1 hj2
        by_cases hji : j = i - 1
        · subst hji; exact (isBlank_iff s _).1 hb
        · exact h3 j hj1 (by omega)
      · simp only [hb, Bool.false_eq_true, ite_false]
        refine ⟨by omega, Nat.le_refl _, fun j h1 h2 => absurd h2 (by omega), ?_⟩
        intro _ h; exact hb ((isBlank_iff s _).2 h)
    · simp only [hm, ite_false]
      refine ⟨Nat.le_refl _, hi, ?_, fun h => absurd h (Nat.lt_irrefl _)⟩
      intro j h1 h2; omega

theorem trim_spec (s : List Nat) (a b : Nat) (hab : a ≤ b) (hb : b ≤ s.length) :
    Trimmed s a b (startIndex s (s.length + 1) a b)
      (endIndex s (s.length + 1) b (startIndex s (s.length + 1) a b)) := by
  obtain ⟨h1, h2, h3, h4⟩ := startIndex_spec s b (s.length + 1) a hab (by omega)
  have := endIndex_spec s (startIndex s (s.length + 1) a b) (s.length + 1) b h2 (by omega)
  obtain ⟨g1, g2, g3, g4⟩ := this
  refine ⟨h1, g1, g2, h3, g3, ?_, ?_⟩
  · intro hlt
    exact ⟨h4 (by omega), g4 hlt⟩
  · intro heq
    by_cases hx : startIndex s (s.length + 1) a b < b
    · have hbl := g3 (startIndex s (s.length + 1) a b) (by omega) hx
      exact absurd hbl (h4 hx)
    · omega

theorem trimmed_unique (s : List Nat) (a b x y x' y' : Nat) (h : Trimmed s a b x y) (h' : Trimmed s a b x' y') :
    x = x' ∧ y = y' := by
  obtain ⟨a1, a2, a3, a4, a5, a6, a7⟩ := h
  obtain ⟨b1, b2, b3, b4, b5, b6, b7⟩ := h'
  have hx : x = x' := by
    by_cases hlt : x < x'
    · have hbl := b4 x a1 hlt
      by_cases hxy : x < y
      · exact absurd hbl (a6 hxy).1
      · have := a7 (by omega); omega
    · by_cases hgt : x' < x
      · have hbl := a4 x' b1 hgt
        by_cases hxy : x' < y'
        · exact absurd hbl (b6 hxy).1
        · have := b7 (by omega); omega
      · omega
  subst hx
  refine ⟨rfl, ?_⟩
  by_cases hlt : y < y'
  · have hbl := a5 (y' - 1) (by omega) (by omega)
    exact absurd hbl (b6 (by omega)).2
  · by_cases hgt : y' < y
    · have hbl := b5 (y - 1) (by omega) (by omega)
      exact absurd hbl (a6 (by omega)).2
    · omega

theorem unquote_spec (s : List Nat) (vs ve : Nat) (h1 : vs ≤ ve) (h2 : ve ≤ s.length) :
    (if (s[vs]? == some 34 && s[ve - 1]? == some 34) = true then slice s (vs + 1) (ve - 1) else slice s vs ve) =
      Unquote ((s.drop vs).take (ve - vs)) := by
  by_cases heq : vs = ve
  · subst heq
    have e1 : slice s (vs + 1) (vs - 1) = [] := by simp [slice]; omega
    have e2 : slice s vs vs = [] := by simp [slice]
    have e3 : (s.drop vs).take (vs - vs) = [] := by simp
    rw [e3]
    split <;> simp [e1, e2, Unquote]
  · have hlen : ((s.drop vs).take (ve - vs)).length = ve - vs := by
      simp only [List.length_take, List.length_drop]; omega
    have hhead : ((s.drop vs).take (ve - vs)).head? = s[vs]? := by
      rw [List.head?_eq_getElem?, List.getElem?_take, List.getElem?_drop]
      simp only [Nat.add_zero]
      have : 0 < ve - vs := by omega
      simp [this]
    have hlast : ((s.drop vs).take (ve - vs)).getLast? = s[ve - 1]? := by
      rw [List.getLast?_eq_getElem?, hlen, List.getElem?_take, List.getElem?_drop]
      have : ve - vs - 1 < ve - vs := by omega
      simp only [this, ite_true]
      have e : vs + (ve - vs - 1) = ve - 1 := by omega
      rw [e]
    unfold Unquote
    rw [hhead, hlast]
    by_cases hq : s[vs]? = some 34 ∧ s[ve - 1]? = some 34
    · have hb : (s[vs]? == some 34 && s[ve - 1]? == some 34) = true := by simp [hq.1, hq.2]
      have hL : (if (s[vs]? == some 34 && s[ve - 1]? == some 34) = true then slice s (vs + 1) (ve - 1)
          else slice s vs ve) = slice s (vs + 1) (ve - 1) := by simp only [hb, ite_true]
      rw [hL]
      simp only [hq, and_self, ite_true]
      apply List.ext_getElem?
      intro i
      simp only [slice, List.getElem?_dropLast, List.getElem?_drop, List.getElem?_take, List.length_drop,
        List.length_take]
      by_cases hi : i < ve - 1 - (vs + 1)
      · have hi' : i < min (ve - vs) (s.length - vs) - 1 - 1 := by omega
        have hi'' : 1 + i < ve - vs := by omega
        simp only [hi', hi'', ite_true]
        have e : vs + 1 + i = vs + (1 + i) := by omega
        rw [e]
        simp only [hi, ite_true]
      · have hi' : ¬ i < min (ve - vs) (s.length - vs) - 1 - 1 := by omega
        simp only [hi', ite_false]
        simp only [hi, ite_false]
    · have hb : (s[vs]? == some 34 && s[ve - 1]? == some 34) = false := by
        cases h1 : s[vs]? == some 34 <;> cases h2 : s[ve - 1]? == some 34 <;> simp_all
      have hL : (if (s[vs]? == some 34 && s[ve - 1]? == some 34) = true then slice s (vs + 1) (ve - 1)
          else slice s vs ve) = slice s vs ve := by simp only [hb, Bool.false_eq_true, ite_false]
      rw [hL]
      simp only [hq, ite_false]
      rfl

theorem decoded_iff (P : Params) (opt : Opt) (w v : List Nat) :
    Decoded P opt w v ↔ v = tryDecode w (decoderOf P opt) := by
  unfold Decoded tryDecode decoderOf decode
  by_cases h37 : 37 ∈ w <;> cases opt <;> cases hd : P.dec w <;> simp [h37, hd] <;> exact eq_comm

theorem hasKey_iff (obj : Obj) (k : List Nat) : hasKey obj k = true ↔ Owns obj k := by
  induction obj with
  | nil => simp [hasKey, Owns]
  | cons x r ih =>
    obtain ⟨k', v'⟩ := x
    simp only [hasKey, Bool.or_eq_true, beq_iff_eq, ih, Owns, List.mem_cons, Prod.mk.injEq]
    constructor
    · rintro (h | ⟨v, hv⟩)
      · exact ⟨v', Or.inl ⟨h.symm, rfl⟩⟩
      · exact ⟨v, Or.inr hv⟩
    · rintro ⟨v, (⟨h1, _⟩ | hv)⟩
      · exact Or.inl h1.symm
      · exact Or.inr ⟨v, hv⟩

/-! ### The entries: the members of the object, the keys ascending -/

theorem insertKey_mem_iff (x z : List Nat × List Nat) (r : Obj) (hx : ∀ y ∈ r, y.1 ≠ x.1) :
    z ∈ insertKey x r ↔ z = x ∨ z ∈ r := by
  induction r with
  | nil => simp [insertKey]
  | cons y t ih =>
    have hy : y.1 ≠ x.1 := hx y (List.mem_cons_self)
    have ht : ∀ y ∈ t, y.1 ≠ x.1 := fun y' h => hx y' (List.mem_cons_of_mem _ h)
    unfold insertKey
    split
    · simp
    · have hne : ¬ x.1 = y.1 := fun h => hy h.symm
      simp only [hne, ite_false, List.mem_cons, ih ht]
      constructor
      · rintro (h | h | h)
        · exact Or.inr (Or.inl h)
        · exact Or.inl h
        · exact Or.inr (Or.inr h)
      · rintro (h | h | h)
        · exact Or.inr (Or.inl h)
        · exact Or.inl h
        · exact Or.inr (Or.inr h)

theorem foldl_insert_mem_iff (l acc : Obj) (hl : l.Pairwise (fun a b => a.1 ≠ b.1))
    (hd : ∀ a ∈ acc, ∀ b ∈ l, a.1 ≠ b.1) (z : List Nat × List Nat) :
    z ∈ l.foldl (fun acc x => insertKey x acc) acc ↔ z ∈ acc ∨ z ∈ l := by
  induction l generalizing acc with
  | nil => simp
  | cons x r ih =>
    rw [List.pairwise_cons] at hl
    simp only [List.foldl_cons]
    have hx : ∀ y ∈ acc, y.1 ≠ x.1 := fun y hy => hd y hy x List.mem_cons_self
    have hd' : ∀ a ∈ insertKey x acc, ∀ b ∈ r, a.1 ≠ b.1 := by
      intro a ha b hb
      rcases (insertKey_mem_iff x a acc hx).1 ha with h | h
      · subst h; exact hl.1 b hb
      · exact hd a h b (List.mem_cons_of_mem _ hb)
    rw [ih _ hl.2 hd', insertKey_mem_iff x z acc hx, List.mem_cons]
    constructor
    · rintro ((h | h) | h)
      · exact Or.inr (Or.inl h)
      · exact Or.inl h
      · exact Or.inr (Or.inr h)
    · rintro (h | h | h)
      · exact Or.inl (Or.inr h)
      · exact Or.inl (Or.inl h)
      · exact Or.inr h

theorem sorted_unique (l1 l2 : Obj) (h1 : l1.Pairwise (fun a b => keyLt a.1 b.1 = true))
    (h2 : l2.Pairwise (fun a b => keyLt a.1 b.1 = true)) (hm : ∀ x, x ∈ l1 ↔ x ∈ l2) : l1 = l2 := by
  induction l1 generalizing l2 with
  | nil =>
    cases l2 with
    | nil => rfl
    | cons y t => exact absurd ((hm y).2 List.mem_cons_self) (by simp)
  | cons x r ih =>
    cases l2 with
    | nil => exact absurd ((hm x).1 List.mem_cons_self) (by simp)
    | cons y t =>
      rw [List.pairwise_cons] at h1 h2
      have hxy : x = y := by
        rcases List.mem_cons.1 ((hm x).1 List.mem_cons_self) with h | h
        · exact h
        · rcases List.mem_cons.1 ((hm y).2 List.mem_cons_self) with h' | h'
          · exact h'.symm
          · have a1 := h2.1 x h
            have a2 := h1.1 y h'
            have := keyLt_trans _ _ _ a1 a2
            rw [keyLt_irrefl] at this; cases this
      subst hxy
      congr 1
      apply ih t h1.2 h2.2
      intro z
      constructor
      · intro hz
        rcases List.mem_cons.1 ((hm z).1 (List.mem_cons_of_mem _ hz)) with h | h
        · subst h; have := h1.1 z hz; rw [keyLt_irrefl] at this; cases this
        · exact h
      · intro hz
        rcases List.mem_cons.1 ((hm z).2 (List.mem_cons_of_mem _ hz)) with h | h
        · subst h; have := h2.1 z hz; rw [keyLt_irrefl] at this; cases this
        · exact h

/-! ### One pass of the loop -/

theorem first_lt (s : List Nat) (c i p : Nat) (h : FirstFrom s c i p) : p < s.length := by
  by_cases hp : p < s.length
  · exact hp
  · have := h.2.1; rw [List.getElem?_eq_none (by omega)] at this; cases this

theorem iterate_of_pairEnd (P : Params) (opt : Opt) (s : List Nat) (i e en : Nat) (obj : Obj)
    (he : FirstFrom s 61 i e) (hp : PairEnd s i e en) :
    iterate P opt s i obj = some (en + 1, pair P opt s i e en obj) := by
  unfold iterate
  rw [indexOf_of_first s 61 i e he]
  rcases hp with ⟨hn, hen⟩ | ⟨hf, hen⟩
  · rw [indexOf_of_none s 59 i hn]; subst hen; rfl
  · rw [indexOf_of_first s 59 i en hf]
    have : ¬ en < e := by omega
    simp only [this, ite_false]

theorem iterate_of_stepBack (P : Params) (opt : Opt) (s : List Nat) (i e m q : Nat) (obj : Obj)
    (he : FirstFrom s 61 i e) (hm : FirstFrom s 59 i m) (hme : m < e) (hq : LastBefore s 59 e q) :
    iterate P opt s i obj = some (q + 1, obj) := by
  unfold iterate
  rw [indexOf_of_first s 61 i e he, indexOf_of_first s 59 i m hm]
  simp only [hme, ite_true]
  obtain ⟨q', h1, h2⟩ := lastIndexOf_back s e m hm.2.1 hme
  rw [h1, lastBefore_unique s 59 e q' q h2 hq]

theorem iterate_cases (P : Params) (opt : Opt) (s : List Nat) (i : Nat) (obj : Obj) :
    (NoneFrom s 61 i ∧ iterate P opt s i obj = none) ∨
    (∃ e m q, FirstFrom s 61 i e ∧ FirstFrom s 59 i m ∧ m < e ∧ LastBefore s 59 e q ∧
      iterate P opt s i obj = some (q + 1, obj)) ∨
    (∃ e en, FirstFrom s 61 i e ∧ PairEnd s i e en ∧ en ≤ s.length ∧
      iterate P opt s i obj = some (en + 1, pair P opt s i e en obj)) := by
  cases he : indexOf s 61 i with
  | none =>
    refine Or.inl ⟨indexOf_none s 61 i he, ?_⟩
    simp [iterate, he]
  | some e =>
    have hfe := indexOf_some s 61 i e he
    have hel := first_lt s 61 i e hfe
    cases hm : indexOf s 59 i with
    | none =>
      have hp : PairEnd s i e s.length := Or.inl ⟨indexOf_none s 59 i hm, rfl⟩
      exact Or.inr (Or.inr ⟨e, s.length, hfe, hp, Nat.le_refl _, iterate_of_pairEnd P opt s i e _ obj hfe hp⟩)
    | some m =>
      have hfm := indexOf_some s 59 i m hm
      by_cases hme : m < e
      · obtain ⟨q, _, hq⟩ := lastIndexOf_back s e m hfm.2.1 hme
        exact Or.inr (Or.inl ⟨e, m, q, hfe, hfm, hme, hq, iterate_of_stepBack P opt s i e m q obj hfe hfm hme hq⟩)
      · have hne : m ≠ e := by
          intro h; subst h; have := hfe.2.1; rw [hfm.2.1] at this; cases this
        have hp : PairEnd s i e m := Or.inr ⟨hfm, by omega⟩
        exact Or.inr (Or.inr ⟨e, m, hfe, hp, Nat.le_of_lt (first_lt s 59 i m hfm),
          iterate_of_pairEnd P opt s i e m obj hfe hp⟩)

theorem pairEnd_bounds (s : List Nat) (i e en : Nat) (he : FirstFrom s 61 i e) (hp : PairEnd s i e en) :
    e < en ∧ en ≤ s.length := by
  have := first_lt s 61 i e he
  rcases hp with ⟨_, h⟩ | ⟨h, h'⟩
  · omega
  · exact ⟨h', Nat.le_of_lt (first_lt s 59 i en h)⟩

theorem pair_cases (P : Params) (opt : Opt) (s : List Nat) (i e en : Nat) (obj : Obj)
    (he : FirstFrom s 61 i e) (hp : PairEnd s i e en) :
    ∃ a b, Trimmed s i e a b ∧
      ((Owns obj ((s.drop a).take (b - a)) ∧ pair P opt s i e en obj = obj) ∨
       (¬ Owns obj ((s.drop a).take (b - a)) ∧ ∃ va vb v, Trimmed s (e + 1) en va vb ∧
          Decoded P opt (Unquote ((s.drop va).take (vb - va))) v ∧
          (((s.drop a).take (b - a) ≠ protoName ∧
              pair P opt s i e en obj = obj ++ [((s.drop a).take (b - a), v)]) ∨
           ((s.drop a).take (b - a) = protoName ∧ pair P opt s i e en obj = obj)))) := by
  obtain ⟨hen1, hen2⟩ := pairEnd_bounds s i e en he hp
  have hel := first_lt s 61 i e he
  have ht := trim_spec s i e he.1 (Nat.le_of_lt hel)
  refine ⟨_, _, ht, ?_⟩
  unfold pair
  simp only [slice]
  by_cases hk : hasKey obj ((s.drop (startIndex s (s.length + 1) i e)).take
      (endIndex s (s.length + 1) e (startIndex s (s.length + 1) i e) - startIndex s (s.length + 1) i e)) = true
  · exact Or.inl ⟨(hasKey_iff _ _).1 hk, by simp only [hk, ite_true]⟩
  · refine Or.inr ⟨fun h => hk ((hasKey_iff _ _).2 h), ?_⟩
    have hv := trim_spec s (e + 1) en (by omega) hen2
    refine ⟨_, _, _, hv, (decoded_iff P opt _ _).2 rfl, ?_⟩
    simp only [hk, Bool.false_eq_true, ite_false]
    have hq := unquote_spec s (startIndex s (s.length + 1) (e + 1) en)
      (endIndex s (s.length + 1) en (startIndex s (s.length + 1) (e + 1) en)) hv.2.1 (by have := hv.2.2.1; omega)
    simp only [slice] at hq
    rw [hq]
    unfold assign
    by_cases hpn : (s.drop (startIndex s (s.length + 1) i e)).take
        (endIndex s (s.length + 1) e (startIndex s (s.length + 1) i e) - startIndex s (s.length + 1) i e) = protoName
    · exact Or.inr ⟨hpn, by simp only [hpn, ite_true]⟩
    · exact Or.inl ⟨hpn, by simp only [hpn, ite_false]⟩

theorem lastBefore_ge (s : List Nat) (e m q : Nat) (hm : s[m]? = some 59) (hme : m < e) (hq : LastBefore s 59 e q) :
    m ≤ q := by
  by_cases h : m ≤ q
  · exact h
  · exact absurd hm (hq.2.2 m (by omega) hme)

theorem loop_iterates (P : Params) (opt : Opt) (s : List Nat) :
    ∀ (n i : Nat) (obj : Obj), s.length < n + i → Iterates P opt s i obj (loop P opt s n i obj) := by
  intro n
  induction n with
  | zero =>
    intro i obj h
    apply Iterates.noEquals
    intro j hj
    rw [List.getElem?_eq_none (by omega)]; simp
  | succ n ih =>
    intro i obj hn
    unfold loop
    rcases iterate_cases P opt s i obj with ⟨hn0, h⟩ | ⟨e, m, q, he, hm, hme, hq, h⟩ | ⟨e, en, he, hp, _, h⟩
    · rw [h]; exact Iterates.noEquals i obj hn0
    · rw [h]
      have hqe := hq.1
      have hel := first_lt s 61 i e he
      have hlt : q + 1 < s.length := by omega
      simp only [hlt, ite_true]
      have hmq := lastBefore_ge s e m q hm.2.1 hme hq
      exact Iterates.stepBack i e m q obj _ he hm hme hq (ih _ _ (by have := hm.1; omega))
    · rw [h]
      simp only
      obtain ⟨hen1, _⟩ := pairEnd_bounds s i e en he hp
      obtain ⟨a, b, hab, hc⟩ := pair_cases P opt s i e en obj he hp
      by_cases hlt : en + 1 < s.length
      · simp only [hlt, ite_true]
        have ih' := ih (en + 1) (pair P opt s i e en obj) (by have := he.1; omega)
        rcases hc with ⟨ho, hpe⟩ | ⟨ho, va, vb, v, hv, hd, ⟨hk, hpe⟩ | ⟨hk, hpe⟩⟩
        · rw [hpe] at ih' ⊢; exact Iterates.skipGoes i e en a b obj _ he hp hab ho hlt ih'
        · rw [hpe] at ih' ⊢; exact Iterates.assignGoes i e en a b va vb v obj _ he hp hab ho hk hv hd hlt ih'
        · rw [hpe] at ih' ⊢; exact Iterates.protoGoes i e en a b va vb v obj _ he hp hab ho hk hv hd hlt ih'
      · simp only [hlt, ite_false]
        have hle : s.length ≤ en + 1 := by omega
        rcases hc with ⟨ho, hpe⟩ | ⟨ho, va, vb, v, hv, hd, ⟨hk, hpe⟩ | ⟨hk, hpe⟩⟩
        · rw [hpe]; exact Iterates.skipEnds i e en a b obj he hp hab ho hle
        · rw [hpe]; exact Iterates.assignEnds i e en a b va vb v obj he hp hab ho hk hv hd hle
        · rw [hpe]; exact Iterates.protoEnds i e en a b va vb v obj he hp hab ho hk hv hd hle

theorem trim_eq (s : List Nat) (a b a' b' : Nat) (hab : a ≤ b) (hb : b ≤ s.length) (h : Trimmed s a b a' b') :
    startIndex s (s.length + 1) a b = a' ∧ endIndex s (s.length + 1) b (startIndex s (s.length + 1) a b) = b' :=
  trimmed_unique s a b _ _ a' b' (trim_spec s a b hab hb) h

theorem pair_eq (P : Params) (opt : Opt) (s : List Nat) (i e en a b : Nat) (obj : Obj)
    (he : FirstFrom s 61 i e) (hp : PairEnd s i e en) (hab : Trimmed s i e a b) :
    pair P opt s i e en obj =
      if hasKey obj ((s.drop a).take (b - a)) then obj
      else assign obj ((s.drop a).take (b - a))
        (tryDecode (Unquote ((s.drop (startIndex s (s.length + 1) (e + 1) en)).take
          (endIndex s (s.length + 1) en (startIndex s (s.length + 1) (e + 1) en) -
            startIndex s (s.length + 1) (e + 1) en))) (decoderOf P opt)) := by
  obtain ⟨hen1, hen2⟩ := pairEnd_bounds s i e en he hp
  have hel := first_lt s 61 i e he
  obtain ⟨h1, h2⟩ := trim_eq s i e a b he.1 (Nat.le_of_lt hel) hab
  have hv := trim_spec s (e + 1) en (by omega) hen2
  have hq := unquote_spec s (startIndex s (s.length + 1) (e + 1) en)
      (endIndex s (s.length + 1) en (startIndex s (s.length + 1) (e + 1) en)) hv.2.1 (by have := hv.2.2.1; omega)
  unfold pair
  simp only
  rw [h1] at h2
  rw [hq, h1, h2]
  rfl

theorem iterates_loop (P : Params) (opt : Opt) (s : List Nat) (i : Nat) (obj r : Obj)
    (h : Iterates P opt s i obj r) : ∀ n, s.length < n + i → loop P opt s n i obj = r := by
  induction h with
  | noEquals i obj hn =>
    intro n hn'
    cases n with
    | zero => rfl
    | succ n =>
      have h0 := indexOf_of_none s 61 i hn
      simp [loop, iterate, h0]
  | stepBack i e m q obj r he hm hme hq _ ih =>
    intro n hn'
    have hel := first_lt s 61 i e he
    cases n with
    | zero => have := he.1; omega
    | succ n =>
      unfold loop
      rw [iterate_of_stepBack P opt s i e m q obj he hm hme hq]
      have hlt : q + 1 < s.length := by have := hq.1; omega
      simp only [hlt, ite_true]
      have hmq := lastBefore_ge s e m q hm.2.1 hme hq
      exact ih n (by have := hm.1; omega)
  | skipEnds i e en a b obj he hp hab ho hle =>
    intro n hn'
    have hel := first_lt s 61 i e he
    cases n with
    | zero => have := he.1; omega
    | succ n =>
      unfold loop
      rw [iterate_of_pairEnd P opt s i e en obj he hp, pair_eq P opt s i e en a b obj he hp hab]
      have hk : hasKey obj ((s.drop a).take (b - a)) = true := (hasKey_iff _ _).2 ho
      have hlt : ¬ en + 1 < s.length := by omega
      simp only [hk, ite_true, hlt, ite_false]
  | skipGoes i e en a b obj r he hp hab ho hlt _ ih =>
    intro n hn'
    have hel := first_lt s 61 i e he
    cases n with
    | zero => have := he.1; omega
    | succ n =>
      unfold loop
      rw [iterate_of_pairEnd P opt s i e en obj he hp, pair_eq P opt s i e en a b obj he hp hab]
      have hk : hasKey obj ((s.drop a).take (b - a)) = true := (hasKey_iff _ _).2 ho
      simp only [hk, ite_true, hlt]
      exact ih n (by have := he.1; have := (pairEnd_bounds s i e en he hp).1; omega)
  | assignEnds i e en a b va vb v obj he hp hab ho hk hv hd hle =>
    intro n hn'
    have hel := first_lt s 61 i e he
    obtain ⟨hen1, hen2⟩ := pairEnd_bounds s i e en he hp
    cases n with
    | zero => have := he.1; omega
    | succ n =>
      unfold loop
      rw [iterate_of_pairEnd P opt s i e en obj he hp, pair_eq P opt s i e en a b obj he hp hab]
      have hk' : hasKey obj ((s.drop a).take (b - a)) = false := by
        cases h' : hasKey obj ((s.drop a).take (b - a))
        · rfl
        · exact absurd ((hasKey_iff _ _).1 h') ho
      obtain ⟨g1, g2⟩ := trim_eq s (e + 1) en va vb (by omega) hen2 hv
      rw [g1] at g2
      rw [g1, g2, ← (decoded_iff P opt _ _).1 hd]
      have hlt : ¬ en + 1 < s.length := by omega
      simp only [hk', Bool.false_eq_true, ite_false, hlt, assign, hk]
  | assignGoes i e en a b va vb v obj r he hp hab ho hk hv hd hlt _ ih =>
    intro n hn'
    have hel := first_lt s 61 i e he
    obtain ⟨hen1, hen2⟩ := pairEnd_bounds s i e en he hp
    cases n with
    | zero => have := he.1; omega
    | succ n =>
      unfold loop
      rw [iterate_of_pairEnd P opt s i e en obj he hp, pair_eq P opt s i e en a b obj he hp hab]
      have hk' : hasKey obj ((s.drop a).take (b - a)) = false := by
        cases h' : hasKey obj ((s.drop a).take (b - a))
        · rfl
        · exact absurd ((hasKey_iff _ _).1 h') ho
      obtain ⟨g1, g2⟩ := trim_eq s (e + 1) en va vb (by omega) hen2 hv
      rw [g1] at g2
      rw [g1, g2, ← (decoded_iff P opt _ _).1 hd]
      simp only [hk', Bool.false_eq_true, ite_false, hlt, ite_true, assign, hk]
      exact ih n (by have := he.1; have := (pairEnd_bounds s i e en he hp).1; omega)
  | protoEnds i e en a b va vb v obj he hp hab ho hk hv hd hle =>
    intro n hn'
    have hel := first_lt s 61 i e he
    obtain ⟨hen1, hen2⟩ := pairEnd_bounds s i e en he hp
    cases n with
    | zero => have := he.1; omega
    | succ n =>
      unfold loop
      rw [iterate_of_pairEnd P opt s i e en obj he hp, pair_eq P opt s i e en a b obj he hp hab]
      have hk' : hasKey obj ((s.drop a).take (b - a)) = false := by
        cases h' : hasKey obj ((s.drop a).take (b - a))
        · rfl
        · exact absurd ((hasKey_iff _ _).1 h') ho
      have hlt : ¬ en + 1 < s.length := by omega
      simp only [hlt, ite_false, assign, hk, ite_true, ite_self]
  | protoGoes i e en a b va vb v obj r he hp hab ho hk hv hd hlt _ ih =>
    intro n hn'
    have hel := first_lt s 61 i e he
    cases n with
    | zero => have := he.1; omega
    | succ n =>
      unfold loop
      rw [iterate_of_pairEnd P opt s i e en obj he hp, pair_eq P opt s i e en a b obj he hp hab]
      have hk' : hasKey obj ((s.drop a).take (b - a)) = false := by
        cases h' : hasKey obj ((s.drop a).take (b - a))
        · rfl
        · exact absurd ((hasKey_iff _ _).1 h') ho
      simp only [hlt, ite_true, assign, hk, ite_self]
      exact ih n (by have := he.1; have := (pairEnd_bounds s i e en he hp).1; omega)

/-- No key twice in the object built so far. -/
def KeysDistinct (obj : Obj) : Prop := obj.Pairwise (fun a b => a.1 ≠ b.1)

theorem pair_distinct (P : Params) (opt : Opt) (s : List Nat) (index e en : Nat) (obj : Obj) (h : KeysDistinct obj) :
    KeysDistinct (pair P opt s index e en obj) := by
  unfold pair
  simp only
  split
  · exact h
  · rename_i hk
    unfold assign
    split
    · exact h
    · unfold KeysDistinct
      rw [List.pairwise_append]
      refine ⟨h, List.pairwise_singleton _ _, ?_⟩
      intro a ha b hb
      simp only [List.mem_singleton] at hb
      subst hb
      intro hab
      apply hk
      rw [hasKey_iff]
      refine ⟨a.2, ?_⟩
      have e : a = (a.1, a.2) := rfl
      rw [e] at ha; simp only at hab; rw [hab] at ha; exact ha

theorem iterate_distinct (P : Params) (opt : Opt) (s : List Nat) (index : Nat) (obj : Obj) (h : KeysDistinct obj)
    (i' : Nat) (o' : Obj) (hi : iterate P opt s index obj = some (i', o')) : KeysDistinct o' := by
  rcases iterate_cases P opt s index obj with ⟨_, h'⟩ | ⟨e, m, q, _, _, _, _, h'⟩ | ⟨e, en, _, _, _, h'⟩
  · rw [h'] at hi; cases hi
  · rw [h'] at hi; cases hi; exact h
  · rw [h'] at hi; cases hi; exact pair_distinct P opt s index e en obj h

theorem loop_distinct (P : Params) (opt : Opt) (s : List Nat) : ∀ (n index : Nat) (obj : Obj), KeysDistinct obj →
    KeysDistinct (loop P opt s n index obj) := by
  intro n
  induction n with
  | zero => intro index obj h; exact h
  | succ n ih =>
    intro index obj h
    unfold loop
    cases hi : iterate P opt s index obj with
    | none => exact h
    | some p =>
      obtain ⟨i', o'⟩ := p
      have h' := iterate_distinct P opt s index obj h i' o' hi
      simp only
      split
      · exact ih _ _ h'
      · exact h'

theorem sortKeys_mem (obj : Obj) (h : KeysDistinct obj) (x : List Nat × List Nat) :
    x ∈ sortKeys obj ↔ x ∈ obj := by
  unfold sortKeys
  rw [foldl_insert_mem_iff obj [] h (by simp)]
  simp

theorem parse_iff (o : Outcome) : parse P opt header = o ↔ Parses P opt header o := by
  constructor
  · intro h
    subst h
    cases header with
    | notString => exact Parses.notString rfl
    | str s =>
      by_cases hl : s.length < 2
      · simp only [parse, hl, ite_true]; exact Parses.short s rfl hl
      · simp only [parse, hl, ite_false]
        have hd := loop_distinct P opt s (s.length + 1) 0 [] List.Pairwise.nil
        exact Parses.loop s _ _ rfl (by omega) (loop_iterates P opt s (s.length + 1) 0 [] (by omega))
          (sortKeys_mem _ hd) (foldl_insert_pairwise _ _ List.Pairwise.nil)
  · intro h
    cases h with
    | notString hh => subst hh; rfl
    | short s hh hl => subst hh; simp [parse, hl]
    | loop s obj l hh hl hit hm hp =>
      subst hh
      have hn : ¬ s.length < 2 := by omega
      simp only [parse, hn, ite_false]
      have heq := iterates_loop P opt s 0 [] obj hit (s.length + 1) (by omega)
      rw [heq]
      have hd : KeysDistinct obj := by
        rw [← heq]; exact loop_distinct P opt s (s.length + 1) 0 [] List.Pairwise.nil
      congr 1
      apply sorted_unique _ _ (foldl_insert_pairwise _ _ List.Pairwise.nil) hp
      intro x
      have := sortKeys_mem obj hd x
      unfold sortKeys at this
      rw [this, hm x]

/-! ## The stretch theorems -/

theorem firstFrom_app (pre k rest : List Nat) (c : Nat) (hk : c ∉ k) :
    FirstFrom (pre ++ (k ++ c :: rest)) c pre.length (pre.length + k.length) := by
  refine ⟨Nat.le_add_right _ _, ?_, ?_⟩
  · rw [List.getElem?_append_right (by omega), List.getElem?_append_right (by omega)]
    simp
  · intro j hj1 hj2 h
    rw [List.getElem?_append_right hj1, List.getElem?_append_left (by omega)] at h
    exact hk (List.mem_of_getElem? h)

theorem noneFrom_app (pre rest : List Nat) (c : Nat) (hr : c ∉ rest) : NoneFrom (pre ++ rest) c pre.length := by
  intro j hj h
  rw [List.getElem?_append_right hj] at h
  exact hr (List.mem_of_getElem? h)

theorem trimmed_whole (s : List Nat) (a b : Nat) (hab : a ≤ b) (h : a < b → ¬ Blank s a ∧ ¬ Blank s (b - 1)) :
    Trimmed s a b a b :=
  ⟨Nat.le_refl _, hab, Nat.le_refl _, fun _ h1 h2 => absurd h2 (by omega),
    fun _ h1 h2 => absurd h2 (by omega), h, fun _ => rfl⟩

theorem not_blank (s : List Nat) (j x : Nat) (h : s[j]? = some x) (h1 : x ≠ 32) (h2 : x ≠ 9) : ¬ Blank s j := by
  unfold Blank; rw [h]; simp [h1, h2]

theorem quoted_value (k v : List Nat) (hk : ∀ c ∈ k, c ∉ [9, 32, 59, 61]) (hv : 59 ∉ v)
    (hp : k ≠ protoName) :
    parse { dec := fun w => Dec.ok w } opt (Header.str (k ++ [61, 34] ++ v ++ [34])) =
      Outcome.returned [(k, v)] := by
  have hs : k ++ [61, 34] ++ v ++ [34] = [] ++ (k ++ 61 :: (34 :: (v ++ [34]))) := by simp
  rw [hs]
  generalize hS : [] ++ (k ++ 61 :: (34 :: (v ++ [34]))) = s
  have hlen : s.length = k.length + v.length + 3 := by rw [← hS]; simp; omega
  have h61 : 61 ∉ k := fun h => hk 61 h (by simp)
  have h59k : 59 ∉ k := fun h => hk 59 h (by simp)
  have he : FirstFrom s 61 0 k.length := by
    have := firstFrom_app [] k (34 :: (v ++ [34])) 61 h61
    rw [hS] at this; simpa using this
  have hn : NoneFrom s 59 0 := by
    have := noneFrom_app [] s 59 (by
      rw [← hS]; simp only [List.nil_append, List.mem_append, List.mem_cons, not_or]
      exact ⟨h59k, by omega, by omega, hv, by omega, by simp⟩)
    simpa using this
  have hpe : PairEnd s 0 k.length s.length := Or.inl ⟨hn, rfl⟩
  have hkey : (s.drop 0).take (k.length - 0) = k := by rw [← hS]; simp
  have hab : Trimmed s 0 k.length 0 k.length := by
    apply trimmed_whole s 0 k.length (Nat.zero_le _)
    intro hlt
    have g0 : s[0]? = k[0]? := by rw [← hS]; simp [List.getElem?_append_left hlt]
    have g1 : s[k.length - 1]? = k[k.length - 1]? := by
      rw [← hS]; simp [List.getElem?_append_left (show k.length - 1 < k.length by omega)]
    obtain ⟨x, hx⟩ : ∃ x, k[0]? = some x := ⟨k[0], List.getElem?_eq_getElem hlt⟩
    obtain ⟨y, hy⟩ : ∃ y, k[k.length - 1]? = some y :=
      ⟨k[k.length - 1], List.getElem?_eq_getElem (by omega)⟩
    have mx := hk x (List.mem_of_getElem? hx)
    have my := hk y (List.mem_of_getElem? hy)
    simp only [List.mem_cons, List.not_mem_nil, or_false, not_or] at mx my
    exact ⟨not_blank s 0 x (by rw [g0, hx]) mx.2.1 mx.1,
      not_blank s _ y (by rw [g1, hy]) my.2.1 my.1⟩
  have hval : Trimmed s (k.length + 1) s.length (k.length + 1) s.length := by
    apply trimmed_whole s _ _ (by omega)
    intro _
    have g0 : s[k.length + 1]? = some 34 := by
      rw [← hS]; simp
    have g1 : s[s.length - 1]? = some 34 := by
      have e2 : s = (k ++ 61 :: 34 :: v) ++ [34] := by rw [← hS]; simp
      have e3 : s.length - 1 = (k ++ 61 :: 34 :: v).length := by rw [hlen]; simp; omega
      rw [e3, e2]
      simp
    exact ⟨not_blank s _ 34 g0 (by omega) (by omega), not_blank s _ 34 g1 (by omega) (by omega)⟩
  have hraw : Unquote ((s.drop (k.length + 1)).take (s.length - (k.length + 1))) = v := by
    have e2 : s.drop (k.length + 1) = 34 :: (v ++ [34]) := by rw [← hS]; simp
    rw [e2, hlen]
    have e4 : k.length + v.length + 3 - (k.length + 1) = (34 :: (v ++ [34])).length := by simp; omega
    rw [e4, List.take_length]
    have e5 : (34 :: (v ++ [34])).getLast? = some 34 := by
      rw [show 34 :: (v ++ [34]) = (34 :: v) ++ [34] by simp, List.getLast?_concat]
    unfold Unquote
    rw [e5]
    simp
  have hdec : Decoded { dec := fun w => Dec.ok w } opt v v := by
    unfold Decoded; cases opt <;> by_cases h37 : 37 ∈ v <;> simp [h37]
  have hit := Iterates.assignEnds (P := { dec := fun w => Dec.ok w }) (opt := opt) (s := s) 0 k.length s.length
    0 k.length (k.length + 1) s.length v [] he hpe hab (by simp [Owns]) (by rw [hkey]; exact hp) hval
    (by rw [hraw]; exact hdec) (by omega)
  rw [hkey] at hit
  apply (parse_iff _ _ _ _).2
  exact Parses.loop s _ _ rfl (by omega) hit (by intro x; simp) (List.pairwise_singleton _ _)

theorem trim_noBlank (s pre k rest : List Nat) (hs : s = pre ++ (k ++ rest)) (hk : ∀ c ∈ k, c ≠ 32 ∧ c ≠ 9) :
    Trimmed s pre.length (pre.length + k.length) pre.length (pre.length + k.length) ∧
    (s.drop pre.length).take (pre.length + k.length - pre.length) = k := by
  refine ⟨?_, by subst hs; simp⟩
  apply trimmed_whole s _ _ (Nat.le_add_right _ _)
  intro hlt
  have hk0 : 0 < k.length := by omega
  have g0 : s[pre.length]? = k[0]? := by
    subst hs; rw [List.getElem?_append_right (by omega)]; simp [List.getElem?_append_left hk0]
  have g1 : s[pre.length + k.length - 1]? = k[k.length - 1]? := by
    subst hs; rw [List.getElem?_append_right (by omega)]
    rw [show pre.length + k.length - 1 - pre.length = k.length - 1 by omega]
    rw [List.getElem?_append_left (by omega)]
  obtain ⟨x, hx⟩ : ∃ x, k[0]? = some x := ⟨k[0], List.getElem?_eq_getElem hk0⟩
  obtain ⟨y, hy⟩ : ∃ y, k[k.length - 1]? = some y := ⟨k[k.length - 1], List.getElem?_eq_getElem (by omega)⟩
  have mx := hk x (List.mem_of_getElem? hx)
  have my := hk y (List.mem_of_getElem? hy)
  exact ⟨not_blank s _ x (by rw [g0, hx]) mx.1 mx.2, not_blank s _ y (by rw [g1, hy]) my.1 my.2⟩

theorem first_pair_wins (k v w : List Nat) (hk : ∀ c ∈ k, c ∉ [9, 32, 34, 37, 59, 61])
    (hv : ∀ c ∈ v, c ∉ [9, 32, 34, 37, 59, 61]) (hw : 59 ∉ w) (hp : k ≠ protoName) :
    parse P Opt.default (Header.str (k ++ [61] ++ v ++ [59] ++ k ++ [61] ++ w)) =
      Outcome.returned [(k, v)] := by
  generalize hS : k ++ [61] ++ v ++ [59] ++ k ++ [61] ++ w = s
  have hlen : s.length = k.length + v.length + k.length + w.length + 3 := by rw [← hS]; simp; omega
  have nk : ∀ c ∈ k, c ≠ 32 ∧ c ≠ 9 := fun c h => by
    have := hk c h; simp only [List.mem_cons, List.not_mem_nil, or_false, not_or] at this; omega
  have nv : ∀ c ∈ v, c ≠ 32 ∧ c ≠ 9 := fun c h => by
    have := hv c h; simp only [List.mem_cons, List.not_mem_nil, or_false, not_or] at this; omega
  have k61 : 61 ∉ k := fun h => hk 61 h (by simp)
  have k59 : 59 ∉ k := fun h => hk 59 h (by simp)
  have v59 : 59 ∉ v := fun h => hv 59 h (by simp)
  have v34 : 34 ∉ v := fun h => hv 34 h (by simp)
  have v37 : 37 ∉ v := fun h => hv 37 h (by simp)
  -- the first iteration
  have he : FirstFrom s 61 0 k.length := by
    have := firstFrom_app [] k (v ++ [59] ++ k ++ [61] ++ w) 61 k61
    rw [show [] ++ (k ++ 61 :: (v ++ [59] ++ k ++ [61] ++ w)) = s by rw [← hS]; simp] at this
    simpa using this
  have hm : FirstFrom s 59 0 (k.length + 1 + v.length) := by
    have := firstFrom_app [] (k ++ [61] ++ v) (k ++ [61] ++ w) 59 (by simp [k59, v59])
    rw [show [] ++ ((k ++ [61] ++ v) ++ 59 :: (k ++ [61] ++ w)) = s by rw [← hS]; simp] at this
    have e : (k ++ [61] ++ v).length = k.length + 1 + v.length := by simp; omega
    simp only [List.length_nil, Nat.zero_add, e] at this
    exact this
  have hpe : PairEnd s 0 k.length (k.length + 1 + v.length) := Or.inr ⟨hm, by omega⟩
  obtain ⟨hab, hkey⟩ := trim_noBlank s [] k (61 :: (v ++ [59] ++ k ++ [61] ++ w)) (by rw [← hS]; simp) nk
  simp only [List.length_nil, Nat.zero_add] at hab hkey
  obtain ⟨hval, hvs⟩ := trim_noBlank s (k ++ [61]) v (59 :: (k ++ [61] ++ w)) (by rw [← hS]; simp) nv
  simp only [List.length_append, List.length_singleton] at hval hvs
  have hraw : Unquote ((s.drop (k.length + 1)).take (k.length + 1 + v.length - (k.length + 1))) = v := by
    rw [hvs]
    unfold Unquote
    have : ¬ (v.head? = some 34 ∧ v.getLast? = some 34) := by
      intro h
      exact v34 (List.mem_of_getElem? (by rw [← List.head?_eq_getElem?]; exact h.1))
    simp only [this, ite_false]
  have hdec : Decoded P Opt.default v v := Or.inr ⟨rfl, v37, rfl⟩
  -- the second iteration
  have i2 : (k ++ [61] ++ v ++ [59]).length = k.length + 1 + v.length + 1 := by simp; omega
  have he2 : FirstFrom s 61 (k.length + 1 + v.length + 1) (k.length + 1 + v.length + 1 + k.length) := by
    have := firstFrom_app (k ++ [61] ++ v ++ [59]) k w 61 k61
    rw [show (k ++ [61] ++ v ++ [59]) ++ (k ++ 61 :: w) = s by rw [← hS]; simp, i2] at this
    exact this
  have hn2 : NoneFrom s 59 (k.length + 1 + v.length + 1) := by
    have := noneFrom_app (k ++ [61] ++ v ++ [59]) (k ++ [61] ++ w) 59 (by simp [k59, hw])
    rw [show (k ++ [61] ++ v ++ [59]) ++ (k ++ [61] ++ w) = s by rw [← hS]; simp, i2] at this
    exact this
  have hpe2 : PairEnd s (k.length + 1 + v.length + 1) (k.length + 1 + v.length + 1 + k.length) s.length :=
    Or.inl ⟨hn2, rfl⟩
  obtain ⟨hab2, hkey2⟩ := trim_noBlank s (k ++ [61] ++ v ++ [59]) k (61 :: w) (by rw [← hS]; simp) nk
  rw [i2] at hab2 hkey2
  have hskip := Iterates.skipEnds (P := P) (opt := Opt.default) (s := s) _ _ s.length _ _ [(k, v)] he2 hpe2 hab2
    (by rw [hkey2]; exact ⟨v, List.mem_singleton_self _⟩) (by omega)
  have hit := Iterates.assignGoes (P := P) (opt := Opt.default) (s := s) 0 k.length (k.length + 1 + v.length)
    0 k.length (k.length + 1) (k.length + 1 + v.length) v [] [(k, v)] he hpe hab (by simp [Owns])
    (by rw [hkey]; exact hp) hval (by rw [hraw]; exact hdec) (by omega) (by rw [hkey]; exact hskip)
  apply (parse_iff _ _ _ _).2
  exact Parses.loop s _ _ rfl (by omega) hit (by intro x; simp) (List.pairwise_singleton _ _)

end Assure.CookieParse
