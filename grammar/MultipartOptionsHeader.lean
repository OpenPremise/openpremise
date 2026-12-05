/-
M-MULTIPART-OPTIONS-HEADER: python-multipart 0.0.32, `parse_options_header` in
`python_multipart/multipart.py`, with its helper `_parseparam`.

A text is a list of `UInt8`: the code points of a str, each below 256, or the values of bytes. The encode
and the decode with latin-1 map each code point below 256 to the byte of its value and back, so on this
type they are the identity and the model writes neither. The dict is the list of its items in its own order.

The Prop `ParsesOptionsHeader` is written from the statement's clauses (its numbers in the comments). The
program `parseOptionsHeader` is written from the source's control flow. `parseOptionsHeader_iff` joins them.
-/

namespace Assure.MultipartOptionsHeader

/-- The argument `value` by its Python kind. -/
inductive Arg where
  | none                     -- None
  | str (cps : List UInt8)   -- a str of class exactly str, every code point below 256, each as the byte of its value
  | bytes (b : List UInt8)   -- bytes of class exactly bytes
  deriving Repr, DecidableEq

/-- What the call returned: the first member, and the dict's items in the dict's own order. -/
inductive Outcome where
  | returned (ctype : List UInt8) (options : List (List UInt8 × List UInt8))   -- clauses 1, 3 and 11
  deriving Repr, DecidableEq

/-- Clause 2: the text the call reads, one code point per byte. None, which tests false as the empty text does,
    reads as the empty text. -/
def valueText : Arg → List UInt8
  | Arg.none => []
  | Arg.str s => s
  | Arg.bytes b => b

/-- Clause 0: the code points below 256 that `str.strip`, `str.lstrip` and `str.rstrip` remove. -/
def isSpace (c : UInt8) : Bool :=
  (decide (9 ≤ c) && decide (c ≤ 13)) || (decide (28 ≤ c) && decide (c ≤ 32)) || c == 133 || c == 160

/-- Clause 0: `str.lower` on a code point below 256. -/
def lowerByte (c : UInt8) : UInt8 :=
  if (decide (65 ≤ c) && decide (c ≤ 90)) || (decide (192 ≤ c) && decide (c ≤ 222) && c != 215) then c + 32 else c

def lower (s : List UInt8) : List UInt8 := s.map lowerByte
def lstrip (s : List UInt8) : List UInt8 := s.dropWhile isSpace
def rstrip (s : List UInt8) : List UInt8 := (s.reverse.dropWhile isSpace).reverse
def strip (s : List UInt8) : List UInt8 := rstrip (lstrip s)

/-- Clause 10: the key filename, as its code points. -/
def filenameKey : List UInt8 := [102, 105, 108, 101, 110, 97, 109, 101]

/-- The dict, as the list of its items in its own order. -/
abbrev Dict := List (List UInt8 × List UInt8)

/-! ## The Prop, from the statement -/

/-- Clause 4: the count of the two-code-point pairs of a backslash (92) followed by a double quote (34). -/
def pairCount : List UInt8 → Nat
  | [] => 0
  | [_] => 0
  | a :: b :: r => (if a = 92 ∧ b = 34 then 1 else 0) + pairCount (b :: r)

/-- Clause 4: within `q`, the count of double quotes less the count of the pairs 92, 34 is even. -/
def EvenQuotes (q : List UInt8) : Prop :=
  (q.count 34 - pairCount q) % 2 = 0

/-- Clause 4: the text `t` after a semicolon is cut into the part `p`, which ends at the first semicolon
    before which, within the part, the quote count of `EvenQuotes` is even, and the text `r` after that semicolon. -/
def CutAt (t p r : List UInt8) : Prop :=
  t = p ++ 59 :: r ∧ EvenQuotes p ∧ ∀ q s, t = q ++ 59 :: s → EvenQuotes q → p.length ≤ q.length

/-- Clause 4: no semicolon of `t` meets the test, so the part runs to the end of the text. -/
def NoCut (t : List UInt8) : Prop :=
  ∀ q s, t = q ++ 59 :: s → ¬ EvenQuotes q

/-- Clause 4: the parts the text after a semicolon is cut into, in order; the last part ends at the end. -/
inductive Parts : List UInt8 → List (List UInt8) → Prop
  /-- Clause 4: no semicolon meets the test: one part, to the end of the text. -/
  | last (t : List UInt8) : NoCut t → Parts t [t]
  /-- Clause 4: a part ended by a semicolon, and the parts of the text after it. -/
  | cut (t p r : List UInt8) (ps : List (List UInt8)) : CutAt t p r → Parts r ps → Parts t (p :: ps)

/-- Clause 5: how a part is written, around its first `=` (61) where it holds one. -/
def Written (p w : List UInt8) : Prop :=
  (∃ k v, p = k ++ 61 :: v ∧ (61 : UInt8) ∉ k ∧ w = strip (lower (rstrip k) ++ 61 :: lstrip v)) ∨
  ((61 : UInt8) ∉ p ∧ w = strip p)

/-- Clause 5, over a list of parts in order. -/
inductive AllWritten : List (List UInt8) → List (List UInt8) → Prop
  | nil : AllWritten [] []
  | cons (p w : List UInt8) (ps ws : List (List UInt8)) : Written p w → AllWritten ps ws → AllWritten (p :: ps) (w :: ws)

/-- Clause 7: `str.partition` at the first `=`. -/
def Partitioned (o key val : List UInt8) : Prop :=
  (o = key ++ 61 :: val ∧ (61 : UInt8) ∉ key) ∨ ((61 : UInt8) ∉ o ∧ key = o ∧ val = [])

/-- Clause 9: `str.replace` of the pair `a`, `b` by `o`, from left to right and without overlap. -/
inductive Replaced (a b : UInt8) (o : List UInt8) : List UInt8 → List UInt8 → Prop
  | nil : Replaced a b o [] []
  | hit (s t : List UInt8) : Replaced a b o s t → Replaced a b o (a :: b :: s) (o ++ t)
  | keep (c : UInt8) (s t : List UInt8) : (c :: s).take 2 ≠ [a, b] → Replaced a b o s t →
      Replaced a b o (c :: s) (c :: t)

/-- Clause 9: a value quoted at both ends loses the quotes, then two backslashes become one, then a
    backslash and a double quote become a double quote; any other value stays. -/
def Unquoted (v w : List UInt8) : Prop :=
  (∃ m u, v = 34 :: (m ++ [34]) ∧ Replaced 92 92 [92] m u ∧ Replaced 92 34 [34] u w) ∨
  ((¬ ∃ m, v = 34 :: (m ++ [34])) ∧ w = v)

/-- Clause 10: the two path tests on a value. -/
def PathLike (v : List UInt8) : Prop :=
  (v.drop 1).take 2 = [58, 92] ∨ v.take 2 = [92, 92]

/-- Clause 10: a `filename` value that looks like a Windows path becomes its text after its last backslash. -/
def PathCut (key v w : List UInt8) : Prop :=
  (key = filenameKey ∧ PathLike v ∧ ∃ p, v = p ++ 92 :: w ∧ (92 : UInt8) ∉ w) ∨
  (¬ (key = filenameKey ∧ PathLike v) ∧ w = v)

/-- Clause 11: setting the entry for `k` to `v`: a new key is added at the end; a key present keeps its place
    and takes the new value. -/
def SetEntry (d : Dict) (k v : List UInt8) (d' : Dict) : Prop :=
  (k ∉ d.map Prod.fst ∧ d' = d ++ [(k, v)]) ∨
  (∃ x w y, d = x ++ (k, w) :: y ∧ k ∉ x.map Prod.fst ∧ d' = x ++ (k, v) :: y)

/-- Clauses 7 to 11 on one option, taking the dict `d` to `d'`. -/
def OptionStep (d : Dict) (o : List UInt8) (d' : Dict) : Prop :=
  ∃ key val, Partitioned o key val ∧                                   -- clause 7
    (((42 : UInt8) ∈ key ∧ d' = d) ∨                                    -- clause 8
     ((42 : UInt8) ∉ key ∧ ∃ v1 v2, Unquoted val v1 ∧                   -- clause 9
        PathCut key v1 v2 ∧                                             -- clause 10
        SetEntry d key v2 d'))                                          -- clause 11

/-- Clause 6: the options read in their order into a dict. -/
inductive Options : Dict → List (List UInt8) → Dict → Prop
  | done (d : Dict) : Options d [] d
  | step (d : Dict) (o : List UInt8) (os : List (List UInt8)) (d' e : Dict) :
      OptionStep d o d' → Options d' os e → Options d (o :: os) e

/-- The behaviour of `parse_options_header`, clause by clause. -/
inductive ParsesOptionsHeader (a : Arg) : Outcome → Prop
  /-- Clauses 1 and 2: a value that tests false returns the empty bytes and the empty dict. -/
  | empty : valueText a = [] → ParsesOptionsHeader a (Outcome.returned [] [])
  /-- Clauses 2 and 3: no semicolon: the text lowered, then stripped, and the empty dict. -/
  | noSemicolon : valueText a ≠ [] → (59 : UInt8) ∉ valueText a →
      ParsesOptionsHeader a (Outcome.returned (strip (lower (valueText a))) [])
  /-- Clauses 4 to 11: the parts, the media type, the options. -/
  | options (p c : List UInt8) (segs ws : List (List UInt8)) (d : Dict) :
      (59 : UInt8) ∈ valueText a →
      Parts (valueText a) (p :: segs) →      -- clause 4
      Written p c →                           -- clauses 5 and 6
      AllWritten segs ws →                    -- clauses 5 and 6
      Options [] ws d →                       -- clauses 6 to 11
      ParsesOptionsHeader a (Outcome.returned c d)

/-! ## The program, from the source's control flow -/

/-- Lines 167-177, as one scan over the text after the semicolon of line 164. `acc` is the part so far,
    reversed; `odd` is the parity of the quote count of the part so far. A semicolon at an even count ends the
    part; a backslash followed by a double quote is read as one step, which leaves the count as it is. -/
def cutScan : List UInt8 → List UInt8 → Bool → List (List UInt8)
  | [], acc, _ => [acc.reverse]
  | [c], acc, odd =>
      if c = 59 ∧ odd = false then [acc.reverse, []] else [(c :: acc).reverse]
  | c :: d :: r, acc, odd =>
      if c = 59 ∧ odd = false then acc.reverse :: cutScan (d :: r) [] false
      else if c = 92 ∧ d = 34 then cutScan r (34 :: 92 :: acc) odd
      else if c = 34 then cutScan (d :: r) (c :: acc) (!odd)
      else cutScan (d :: r) (c :: acc) odd

/-- `str.find` of `=` in a part, giving the text before and after it. -/
def splitEq : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => Option.none
  | c :: r => if c = 61 then some ([], r) else
      match splitEq r with
      | Option.none => Option.none
      | some (k, v) => some (c :: k, v)

/-- Lines 178-183. -/
def writePart (p : List UInt8) : List UInt8 :=
  match splitEq p with
  | Option.none => strip p
  | some (k, v) => strip (lower (rstrip k) ++ 61 :: lstrip v)

/-- Lines 164-185: `_parseparam`. -/
def parseparam (t : List UInt8) : List (List UInt8) :=
  (cutScan t [] false).map writePart

/-- Line 207: `str.partition` at the first `=`. -/
def partition (o : List UInt8) : List UInt8 × List UInt8 :=
  match splitEq o with
  | Option.none => (o, [])
  | some kv => kv

/-- `str.replace` of the two-code-point text `a`, `b` by `o`. -/
def rep (a b : UInt8) (o : List UInt8) : List UInt8 → List UInt8
  | [] => []
  | [c] => [c]
  | c :: d :: r => if c = a ∧ d = b then o ++ rep a b o r else c :: rep a b o (d :: r)

/-- Lines 214-215. -/
def unquote (v : List UInt8) : List UInt8 :=
  if 2 ≤ v.length ∧ v.head? = some 34 ∧ v.getLast? = some 34 then
    rep 92 34 [34] (rep 92 92 [92] ((v.drop 1).dropLast))
  else v

/-- `val.split(backslash)[-1]`: the text after the last backslash. -/
def afterLast : List UInt8 → List UInt8 → List UInt8
  | [], acc => acc.reverse
  | c :: r, acc => if c = 92 then afterLast r [] else afterLast r (c :: acc)

/-- Lines 218-219. -/
def pathCut (key v : List UInt8) : List UInt8 :=
  if key = filenameKey ∧ ((v.drop 1).take 2 = [58, 92] ∨ v.take 2 = [92, 92]) then afterLast v [] else v

/-- Line 220: the dict's assignment. -/
def setItem (k v : List UInt8) : Dict → Dict
  | [] => [(k, v)]
  | e :: r => if e.1 = k then (k, v) :: r else e :: setItem k v r

/-- Lines 207-220, one turn of the loop. -/
def optionStep (d : Dict) (o : List UInt8) : Dict :=
  match partition o with
  | (key, val) => if (42 : UInt8) ∈ key then d else setItem key (pathCut key (unquote val)) d

/-- Line 206: the loop over the options. -/
def optionLoop : List (List UInt8) → Dict → Dict
  | [], d => d
  | o :: os, d => optionLoop os (optionStep d o)

/-- Lines 188-221: `parse_options_header`. -/
def parseOptionsHeader (a : Arg) : Outcome :=
  let t := valueText a
  if t = [] then Outcome.returned [] []
  else if (59 : UInt8) ∉ t then Outcome.returned (strip (lower t)) []
  else
    match parseparam t with
    | [] => Outcome.returned [] []
    | c :: segs => Outcome.returned c (optionLoop segs [])

/-- A table: the first row whose key equals the question; no row, no answer. This node has no table and
    calls it nowhere. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => Option.none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point. The node has no parameter, so the entry point is `some` of the function. -/
def parseOptionsHeaderRun (a : Arg) : Option Outcome :=
  some (parseOptionsHeader a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The text the call reads holds at most 4224 code points, the default limit the
    library's multipart parser sets on one header line. The kind of the argument is not bounded. -/
def inDomain (a : Arg) : Bool :=
  decide ((valueText a).length ≤ 4224)

/-! ## Lemmas on the program's helpers -/

theorem first_split (x : UInt8) : ∀ (p : List UInt8), x ∈ p → ∃ k v, p = k ++ x :: v ∧ x ∉ k
  | [], h => by simp at h
  | c :: r, h => by
    by_cases hc : c = x
    · exact ⟨[], r, by simp [hc], by simp⟩
    · have hr : x ∈ r := by
        rcases List.mem_cons.mp h with h1 | h1
        · exact absurd h1.symm hc
        · exact h1
      obtain ⟨k, v, h1, h2⟩ := first_split x r hr
      refine ⟨c :: k, v, by simp [h1], ?_⟩
      simp only [List.mem_cons, not_or]
      exact ⟨fun e => hc e.symm, h2⟩

theorem last_split (x : UInt8) : ∀ (p : List UInt8), x ∈ p → ∃ k v, p = k ++ x :: v ∧ x ∉ v
  | [], h => by simp at h
  | c :: r, h => by
    by_cases hr : x ∈ r
    · obtain ⟨k, v, h1, h2⟩ := last_split x r hr
      exact ⟨c :: k, v, by simp [h1], h2⟩
    · have hc : c = x := by
        rcases List.mem_cons.mp h with h1 | h1
        · exact h1.symm
        · exact absurd h1 hr
      exact ⟨[], r, by simp [hc], hr⟩

theorem splitEq_none : ∀ (p : List UInt8), (61 : UInt8) ∉ p → splitEq p = Option.none
  | [], _ => rfl
  | c :: r, h => by
    simp only [List.mem_cons, not_or] at h
    simp only [splitEq, Ne.symm h.1, ite_false, splitEq_none r h.2]

theorem splitEq_some : ∀ (k v : List UInt8), (61 : UInt8) ∉ k → splitEq (k ++ 61 :: v) = some (k, v)
  | [], v, _ => by simp [splitEq]
  | c :: k, v, h => by
    simp only [List.mem_cons, not_or] at h
    simp only [List.cons_append, splitEq, Ne.symm h.1, ite_false, splitEq_some k v h.2]

theorem split_unique (k v k' v' : List UInt8) (h : k ++ 61 :: v = k' ++ 61 :: v')
    (hk : (61 : UInt8) ∉ k) (hk' : (61 : UInt8) ∉ k') : k = k' ∧ v = v' := by
  have e1 := splitEq_some k v hk
  have e2 := splitEq_some k' v' hk'
  rw [h, e2] at e1
  simp only [Option.some.injEq, Prod.mk.injEq] at e1
  exact ⟨e1.1.symm, e1.2.symm⟩

theorem written_iff (p w : List UInt8) : Written p w ↔ w = writePart p := by
  by_cases hp : (61 : UInt8) ∈ p
  · obtain ⟨k, v, h1, h2⟩ := first_split 61 p hp
    have hw : writePart p = strip (lower (rstrip k) ++ 61 :: lstrip v) := by
      simp only [writePart, h1, splitEq_some k v h2]
    rw [hw]
    constructor
    · rintro (⟨k', v', e1, e2, e3⟩ | ⟨e1, _⟩)
      · obtain ⟨rfl, rfl⟩ := split_unique k v k' v' (h1.symm.trans e1) h2 e2
        exact e3
      · exact absurd hp e1
    · intro e
      exact Or.inl ⟨k, v, h1, h2, e⟩
  · have hw : writePart p = strip p := by simp only [writePart, splitEq_none p hp]
    rw [hw]
    constructor
    · rintro (⟨k', v', e1, _, _⟩ | ⟨_, e2⟩)
      · exact absurd (by simp [e1]) hp
      · exact e2
    · intro e
      exact Or.inr ⟨hp, e⟩

theorem allWritten_iff : ∀ (ps ws : List (List UInt8)), AllWritten ps ws ↔ ws = ps.map writePart
  | [], ws => by
    constructor
    · intro h; cases h; rfl
    · intro h; subst h; exact AllWritten.nil
  | p :: ps, ws => by
    constructor
    · intro h
      cases h with
      | cons _ w _ ws' hw hr =>
        rw [(written_iff p w).mp hw, (allWritten_iff ps ws').mp hr]; rfl
    · intro h
      subst h
      exact AllWritten.cons p (writePart p) ps (ps.map writePart) ((written_iff _ _).mpr rfl)
        ((allWritten_iff ps _).mpr rfl)

theorem partitioned_iff (o key val : List UInt8) : Partitioned o key val ↔ (key, val) = partition o := by
  by_cases hp : (61 : UInt8) ∈ o
  · obtain ⟨k, v, h1, h2⟩ := first_split 61 o hp
    have hw : partition o = (k, v) := by simp only [partition, h1, splitEq_some k v h2]
    rw [hw]
    constructor
    · rintro (⟨e1, e2⟩ | ⟨e1, _⟩)
      · obtain ⟨rfl, rfl⟩ := split_unique k v key val (h1.symm.trans e1) h2 e2
        rfl
      · exact absurd hp e1
    · intro e
      simp only [Prod.mk.injEq] at e
      obtain ⟨rfl, rfl⟩ := e
      exact Or.inl ⟨h1, h2⟩
  · have hw : partition o = (o, []) := by simp only [partition, splitEq_none o hp]
    rw [hw]
    constructor
    · rintro (⟨e1, _⟩ | ⟨_, e2, e3⟩)
      · exact absurd (by simp [e1]) hp
      · rw [e2, e3]
    · intro e
      simp only [Prod.mk.injEq] at e
      exact Or.inr ⟨hp, e.1, e.2⟩

theorem replaced_rep (a b : UInt8) (o : List UInt8) :
    ∀ (n : Nat) (s : List UInt8), s.length ≤ n → Replaced a b o s (rep a b o s)
  | _, [], _ => Replaced.nil
  | _, [c], _ => by
    simp only [rep]
    exact Replaced.keep c [] [] (by simp) Replaced.nil
  | 0, _ :: _ :: _, h => by simp at h
  | n + 1, c :: d :: r, h => by
    simp only [List.length_cons] at h
    by_cases hab : c = a ∧ d = b
    · obtain ⟨rfl, rfl⟩ := hab
      simp only [rep, and_self, ite_true]
      exact Replaced.hit r _ (replaced_rep c d o n r (by omega))
    · simp only [rep, hab, ite_false]
      refine Replaced.keep c (d :: r) _ ?_ (replaced_rep a b o n (d :: r) (by simp; omega))
      intro e
      simp only [List.take_succ_cons, List.take_zero, List.cons.injEq, and_true] at e
      exact hab e

theorem replaced_unique (a b : UInt8) (o : List UInt8) (s t : List UInt8) (h : Replaced a b o s t) :
    t = rep a b o s := by
  induction h with
  | nil => simp only [rep]
  | hit s t _ ih => simp only [rep, and_self, ite_true, ih]
  | keep c s t hk _ ih =>
    cases s with
    | nil => rw [ih]; simp only [rep]
    | cons d r =>
      have hn : ¬ (c = a ∧ d = b) := by
        intro e; apply hk; simp [e.1, e.2]
      simp only [rep, hn, ite_false, ih]

theorem replaced_iff (a b : UInt8) (o s t : List UInt8) : Replaced a b o s t ↔ t = rep a b o s :=
  ⟨replaced_unique a b o s t, fun h => h ▸ replaced_rep a b o s.length s (Nat.le_refl _)⟩

theorem dropLast_of_getLast? : ∀ (l : List UInt8) (x : UInt8), l.getLast? = some x → l.dropLast ++ [x] = l
  | [], _, h => by simp at h
  | [y], x, h => by simp at h; simp [h]
  | y :: z :: t, x, h => by
    rw [List.getLast?_cons_cons] at h
    rw [List.dropLast_cons_cons, List.cons_append, dropLast_of_getLast? (z :: t) x h]

theorem first_split_dict (k : List UInt8) : ∀ (d : Dict), k ∈ d.map Prod.fst →
    ∃ x w y, d = x ++ (k, w) :: y ∧ k ∉ x.map Prod.fst
  | [], h => by simp at h
  | e :: r, h => by
    by_cases he : e.1 = k
    · exact ⟨[], e.2, r, by simp [← he], by simp⟩
    · have hr : k ∈ r.map Prod.fst := by
        rcases List.mem_cons.mp h with h1 | h1
        · exact absurd h1.symm he
        · exact h1
      obtain ⟨x, w, y, h1, h2⟩ := first_split_dict k r hr
      refine ⟨e :: x, w, y, by simp [h1], ?_⟩
      simp only [List.map_cons, List.mem_cons, not_or]
      exact ⟨fun q => he q.symm, h2⟩

theorem quoted_iff (v : List UInt8) :
    (2 ≤ v.length ∧ v.head? = some 34 ∧ v.getLast? = some 34) ↔ ∃ m, v = 34 :: (m ++ [34]) := by
  constructor
  · rintro ⟨h1, h2, h3⟩
    cases v with
    | nil => simp at h2
    | cons c rest =>
      simp only [List.head?_cons, Option.some.injEq] at h2
      subst h2
      cases rest with
      | nil => simp at h1
      | cons d r =>
        refine ⟨(d :: r).dropLast, ?_⟩
        have hl : (d :: r).getLast? = some 34 := by
          rw [List.getLast?_cons_cons] at h3
          exact h3
        exact (congrArg (List.cons 34) (dropLast_of_getLast? (d :: r) 34 hl)).symm
  · rintro ⟨m, rfl⟩
    refine ⟨by simp, rfl, ?_⟩
    rw [← List.cons_append, List.getLast?_append]
    rfl

theorem unquoted_iff (v w : List UInt8) : Unquoted v w ↔ w = unquote v := by
  by_cases hq : ∃ m, v = 34 :: (m ++ [34])
  · obtain ⟨m, hm⟩ := hq
    have hu : unquote v = rep 92 34 [34] (rep 92 92 [92] m) := by
      have hc : 2 ≤ v.length ∧ v.head? = some 34 ∧ v.getLast? = some 34 := (quoted_iff v).mpr ⟨m, hm⟩
      simp only [unquote, hc, and_self, ite_true]
      rw [hm]
      simp
    rw [hu]
    constructor
    · rintro (⟨m', u, e1, e2, e3⟩ | ⟨e1, _⟩)
      · have hmm : m' = m := by
          rw [hm] at e1
          simp only [List.cons.injEq, true_and, List.append_cancel_right_eq] at e1
          exact e1.symm
        subst hmm
        rw [(replaced_iff _ _ _ _ _).mp e3, (replaced_iff _ _ _ _ _).mp e2]
      · exact absurd ⟨m, hm⟩ e1
    · intro e
      exact Or.inl ⟨m, rep 92 92 [92] m, hm, (replaced_iff _ _ _ _ _).mpr rfl, (replaced_iff _ _ _ _ _).mpr e⟩
  · have hu : unquote v = v := by
      have hc : ¬ (2 ≤ v.length ∧ v.head? = some 34 ∧ v.getLast? = some 34) := fun h => hq ((quoted_iff v).mp h)
      simp only [unquote, hc, ite_false]
    rw [hu]
    constructor
    · rintro (⟨m', u, e1, _, _⟩ | ⟨_, e2⟩)
      · exact absurd ⟨m', e1⟩ hq
      · exact e2
    · intro e
      exact Or.inr ⟨hq, e⟩

theorem afterLast_none : ∀ (s acc : List UInt8), (92 : UInt8) ∉ s → afterLast s acc = acc.reverse ++ s
  | [], acc, _ => by simp [afterLast]
  | c :: r, acc, h => by
    simp only [List.mem_cons, not_or] at h
    simp only [afterLast, Ne.symm h.1, ite_false, afterLast_none r (c :: acc) h.2]
    simp

theorem afterLast_last : ∀ (p w acc : List UInt8), (92 : UInt8) ∉ w → afterLast (p ++ 92 :: w) acc = w
  | [], w, acc, h => by simp only [List.nil_append, afterLast, ite_true, afterLast_none w [] h]; rfl
  | c :: p, w, acc, h => by
    simp only [List.cons_append, afterLast]
    split
    · exact afterLast_last p w [] h
    · exact afterLast_last p w (c :: acc) h

theorem pathLike_mem (v : List UInt8) (h : PathLike v) : (92 : UInt8) ∈ v := by
  rcases h with h | h
  · have : (92 : UInt8) ∈ (v.drop 1).take 2 := by rw [h]; simp
    exact List.mem_of_mem_drop (List.mem_of_mem_take this)
  · have : (92 : UInt8) ∈ v.take 2 := by rw [h]; simp
    exact List.mem_of_mem_take this

theorem pathCut_iff (key v w : List UInt8) : PathCut key v w ↔ w = pathCut key v := by
  by_cases ht : key = filenameKey ∧ PathLike v
  · obtain ⟨p, u, hp, hu⟩ := last_split 92 v (pathLike_mem v ht.2)
    have hc : pathCut key v = u := by
      have ht' : key = filenameKey ∧ ((v.drop 1).take 2 = [58, 92] ∨ v.take 2 = [92, 92]) := ht
      simp only [pathCut, ht']
      rw [hp]; exact afterLast_last p u [] hu
    rw [hc]
    constructor
    · rintro (⟨_, _, p', e1, e2⟩ | ⟨e1, _⟩)
      · have := afterLast_last p' w [] e2
        rw [← e1, hp, afterLast_last p u [] hu] at this
        exact this.symm
      · exact absurd ht e1
    · intro e
      subst e
      exact Or.inl ⟨ht.1, ht.2, p, hp, hu⟩
  · have hc : pathCut key v = v := by
      have ht' : ¬ (key = filenameKey ∧ ((v.drop 1).take 2 = [58, 92] ∨ v.take 2 = [92, 92])) := ht
      simp only [pathCut, ht', ite_false]
    rw [hc]
    constructor
    · rintro (⟨e1, e2, _⟩ | ⟨_, e2⟩)
      · exact absurd ⟨e1, e2⟩ ht
      · exact e2
    · intro e
      exact Or.inr ⟨ht, e⟩

theorem setItem_absent (k v : List UInt8) : ∀ (d : Dict), k ∉ d.map Prod.fst → setItem k v d = d ++ [(k, v)]
  | [], _ => rfl
  | e :: r, h => by
    simp only [List.map_cons, List.mem_cons, not_or] at h
    simp only [setItem, Ne.symm h.1, ite_false, setItem_absent k v r h.2, List.cons_append]

theorem setItem_present (k v w : List UInt8) (y : Dict) :
    ∀ (x : Dict), k ∉ x.map Prod.fst → setItem k v (x ++ (k, w) :: y) = x ++ (k, v) :: y
  | [], _ => by simp [setItem]
  | e :: x, h => by
    simp only [List.map_cons, List.mem_cons, not_or] at h
    simp only [List.cons_append, setItem, Ne.symm h.1, ite_false, setItem_present k v w y x h.2]

theorem setEntry_iff (d : Dict) (k v : List UInt8) (d' : Dict) : SetEntry d k v d' ↔ d' = setItem k v d := by
  by_cases hk : k ∈ d.map Prod.fst
  · obtain ⟨x, w, y, hd, hx⟩ := first_split_dict k d hk
    have hs : setItem k v d = x ++ (k, v) :: y := by rw [hd]; exact setItem_present k v w y x hx
    rw [hs]
    constructor
    · rintro (⟨e1, _⟩ | ⟨x', w', y', e1, e2, e3⟩)
      · exact absurd hk e1
      · rw [e3, ← setItem_present k v w' y' x' e2, ← e1, hs]
    · intro e
      exact Or.inr ⟨x, w, y, hd, hx, e⟩
  · rw [setItem_absent k v d hk]
    constructor
    · rintro (⟨_, e2⟩ | ⟨x', w', y', e1, _, _⟩)
      · exact e2
      · exact absurd (by rw [e1]; simp) hk
    · intro e
      exact Or.inl ⟨hk, e⟩

theorem optionStep_iff (d : Dict) (o : List UInt8) (d' : Dict) : OptionStep d o d' ↔ d' = optionStep d o := by
  cases hpo : partition o with
  | mk key val =>
    have hs : optionStep d o =
        (if (42 : UInt8) ∈ key then d else setItem key (pathCut key (unquote val)) d) := by
      simp only [optionStep, hpo]
    rw [hs]
    constructor
    · rintro ⟨key', val', h1, h2⟩
      have e := (partitioned_iff _ _ _).mp h1
      rw [hpo, Prod.mk.injEq] at e
      obtain ⟨rfl, rfl⟩ := e
      rcases h2 with ⟨hk, rfl⟩ | ⟨hk, v1, v2, hu, hc, hse⟩
      · rw [ite_eq_left_of_eq_true _ _ (eq_true hk)]
      · rw [ite_eq_right_of_eq_false _ _ (eq_false hk)]
        rw [(unquoted_iff _ _).mp hu] at hc
        rw [(pathCut_iff _ _ _).mp hc] at hse
        exact (setEntry_iff _ _ _ _).mp hse
    · intro e
      refine ⟨key, val, (partitioned_iff _ _ _).mpr hpo.symm, ?_⟩
      by_cases hk : (42 : UInt8) ∈ key
      · rw [ite_eq_left_of_eq_true _ _ (eq_true hk)] at e
        exact Or.inl ⟨hk, e⟩
      · rw [ite_eq_right_of_eq_false _ _ (eq_false hk)] at e
        exact Or.inr ⟨hk, unquote val, pathCut key (unquote val), (unquoted_iff _ _).mpr rfl,
          (pathCut_iff _ _ _).mpr rfl, (setEntry_iff _ _ _ _).mpr e⟩

theorem options_iff : ∀ (os : List (List UInt8)) (d e : Dict), Options d os e ↔ e = optionLoop os d
  | [], d, e => by
    constructor
    · intro h; cases h; rfl
    · intro h; rw [h]; exact Options.done d
  | o :: os, d, e => by
    constructor
    · intro h
      cases h with
      | step _ _ _ d' _ h1 h2 =>
        rw [(options_iff os d' e).mp h2, (optionStep_iff _ o d').mp h1]
        rfl
    · intro h
      exact Options.step d o os (optionStep d o) e ((optionStep_iff _ _ _).mpr rfl)
        ((options_iff os _ e).mpr h)

/-! ## The scan against clause 4's closed rule -/

theorem pairCount_snoc : ∀ (pre : List UInt8) (c : UInt8),
    pairCount (pre ++ [c]) = pairCount pre + (if pre.getLast? = some 92 ∧ c = 34 then 1 else 0)
  | [], c => by simp [pairCount]
  | [x], c => by simp [pairCount]
  | x :: y :: t, c => by
    have ih := pairCount_snoc (y :: t) c
    simp only [List.cons_append] at ih ⊢
    simp only [pairCount, ih, List.getLast?_cons_cons]
    omega

theorem count_snoc (pre : List UInt8) (c : UInt8) :
    pre.count 34 + (if c = 34 then 1 else 0) = (pre ++ [c]).count 34 := by
  rw [List.count_append]
  by_cases h : c = 34
  · subst h; simp
  · simp [h]

theorem pairCount_le_head : ∀ (l : List UInt8),
    pairCount l + (if l.head? = some 34 then 1 else 0) ≤ l.count 34
  | [] => by simp [pairCount]
  | [x] => by
    by_cases h : x = 34
    · subst h; simp [pairCount]
    · simp [pairCount, h]
  | x :: y :: t => by
    have ih := pairCount_le_head (y :: t)
    have e : (x :: y :: t).count 34 = (y :: t).count 34 + (if x = 34 then 1 else 0) := by
      by_cases h : x = 34
      · subst h; simp
      · simp [h]
    rw [e]
    simp only [pairCount, List.head?_cons, Option.some.injEq] at ih ⊢
    by_cases hx : x = 92 ∧ y = 34
    · obtain ⟨rfl, rfl⟩ := hx
      simp at ih ⊢
      omega
    · rw [ite_eq_right_of_eq_false _ _ (eq_false hx)]
      split <;> split at ih <;> omega

theorem pairCount_le (l : List UInt8) : pairCount l ≤ l.count 34 := by
  have := pairCount_le_head l
  omega

theorem even_snoc (pre : List UInt8) (c : UInt8) (hc : c ≠ 34) :
    EvenQuotes (pre ++ [c]) ↔ EvenQuotes pre := by
  unfold EvenQuotes
  rw [pairCount_snoc, ← count_snoc]
  simp only [hc, and_false, ite_false, Nat.add_zero]

theorem even_snoc_quote (pre : List UInt8) (h : pre.getLast? ≠ some 92) :
    EvenQuotes (pre ++ [34]) ↔ ¬ EvenQuotes pre := by
  unfold EvenQuotes
  have hle := pairCount_le pre
  rw [pairCount_snoc, ← count_snoc]
  simp only [h, false_and, ite_false, ite_true, Nat.add_zero]
  omega

theorem even_snoc_pair (pre : List UInt8) : EvenQuotes (pre ++ [92, 34]) ↔ EvenQuotes pre := by
  have e : pre ++ [92, 34] = (pre ++ [92]) ++ [34] := by simp
  unfold EvenQuotes
  have hle := pairCount_le pre
  rw [e, pairCount_snoc, ← count_snoc, pairCount_snoc, ← count_snoc]
  simp

theorem split_cases (pre y q s : List UInt8) (h : pre ++ y = q ++ 59 :: s) :
    (∃ s', pre = q ++ 59 :: s') ∨ (∃ y1, y = y1 ++ 59 :: s ∧ q = pre ++ y1) := by
  rcases List.append_eq_append_iff.mp h with ⟨a', h1, h2⟩ | ⟨c', h1, h2⟩
  · exact Or.inr ⟨a', h2, h1⟩
  · cases c' with
    | nil => exact Or.inr ⟨[], by simp [h2], by simp [h1]⟩
    | cons x c'' =>
      simp only [List.cons_append, List.cons.injEq] at h2
      exact Or.inl ⟨c'', by rw [h1, h2.1]⟩

theorem noCut_append (pre y : List UInt8) (h : NoCut pre) (hy : (59 : UInt8) ∉ y) : NoCut (pre ++ y) := by
  intro q s e
  rcases split_cases pre y q s e with ⟨s', h1⟩ | ⟨y1, h1, _⟩
  · exact h q s' h1
  · exact absurd (by rw [h1]; simp) hy

theorem noCut_semicolon (pre : List UInt8) (h : NoCut pre) (he : ¬ EvenQuotes pre) : NoCut (pre ++ [59]) := by
  intro q s e
  rcases split_cases pre [59] q s e with ⟨s', h1⟩ | ⟨y1, h1, h2⟩
  · exact h q s' h1
  · cases y1 with
    | nil => rw [h2, List.append_nil]; exact he
    | cons z y2 =>
      have := congrArg List.length h1
      simp at this

theorem noCut_nil : NoCut [] := by
  intro q s e
  have := congrArg List.length e
  simp at this

theorem cutAt_of (pre r : List UInt8) (h : NoCut pre) (he : EvenQuotes pre) : CutAt (pre ++ 59 :: r) pre r := by
  refine ⟨rfl, he, ?_⟩
  intro q s e hq
  rcases split_cases pre (59 :: r) q s e with ⟨s', h1⟩ | ⟨y1, _, h2⟩
  · exact absurd hq (h q s' h1)
  · rw [h2, List.length_append]; omega

theorem cutScan_parts : ∀ (n : Nat) (s acc : List UInt8) (odd : Bool), s.length ≤ n →
    (odd = false ↔ EvenQuotes acc.reverse) → NoCut acc.reverse →
    (acc.reverse.getLast? = some 92 → s.head? ≠ some 34) →
    Parts (acc.reverse ++ s) (cutScan s acc odd)
  | _, [], acc, odd, _, _, hn, _ => by
    simp only [cutScan, List.append_nil]
    exact Parts.last _ hn
  | _, [c], acc, odd, _, hp, hn, _ => by
    simp only [cutScan]
    by_cases h : c = 59 ∧ odd = false
    · rw [ite_eq_left_of_eq_true _ _ (eq_true h)]
      obtain ⟨rfl, rfl⟩ := h
      exact Parts.cut _ _ _ _ (cutAt_of _ [] hn (hp.mp rfl)) (Parts.last [] noCut_nil)
    · rw [ite_eq_right_of_eq_false _ _ (eq_false h)]
      rw [List.reverse_cons]
      refine Parts.last _ ?_
      by_cases hc : c = 59
      · subst hc
        have : odd = true := by cases odd <;> simp_all
        exact noCut_semicolon _ hn (fun e => by have := hp.mpr e; simp_all)
      · exact noCut_append _ _ hn (by simp [Ne.symm hc])
  | 0, _ :: _ :: _, _, _, hl, _, _, _ => by simp at hl
  | n + 1, c :: d :: r, acc, odd, hl, hp, hn, h3 => by
    simp only [List.length_cons] at hl
    rw [cutScan]
    by_cases h1 : c = 59 ∧ odd = false
    · rw [ite_eq_left_of_eq_true _ _ (eq_true h1)]
      obtain ⟨rfl, rfl⟩ := h1
      have ih := cutScan_parts n (d :: r) [] false (by simp; omega) (by simp [EvenQuotes, pairCount])
        (by simpa using noCut_nil) (by simp)
      simp only [List.reverse_nil, List.nil_append] at ih
      exact Parts.cut _ _ _ _ (cutAt_of _ _ hn (hp.mp rfl)) ih
    · rw [ite_eq_right_of_eq_false _ _ (eq_false h1)]
      by_cases h2 : c = 92 ∧ d = 34
      · rw [ite_eq_left_of_eq_true _ _ (eq_true h2)]
        obtain ⟨rfl, rfl⟩ := h2
        have er : (34 :: 92 :: acc).reverse = acc.reverse ++ [92, 34] := by simp
        have ih := cutScan_parts n r (34 :: 92 :: acc) odd (by omega)
          (by rw [er, even_snoc_pair]; exact hp)
          (by rw [er]; exact noCut_append _ _ hn (by decide))
          (by rw [er]; simp)
        rw [er] at ih
        have e2 : acc.reverse ++ 92 :: 34 :: r = (acc.reverse ++ [92, 34]) ++ r := by simp
        rw [e2]; exact ih
      · rw [ite_eq_right_of_eq_false _ _ (eq_false h2)]
        have er : (c :: acc).reverse = acc.reverse ++ [c] := by simp
        have e2 : acc.reverse ++ c :: d :: r = (acc.reverse ++ [c]) ++ (d :: r) := by simp
        have hnc : NoCut (acc.reverse ++ [c]) := by
          by_cases hc : c = 59
          · subst hc
            exact noCut_semicolon _ hn (fun e => h1 ⟨rfl, hp.mpr e⟩)
          · exact noCut_append _ _ hn (by simp [Ne.symm hc])
        have h3' : (acc.reverse ++ [c]).getLast? = some 92 → (d :: r).head? ≠ some 34 := by
          simp only [List.getLast?_append, List.getLast?_singleton, Option.some_or, Option.some.injEq,
            List.head?_cons, ne_eq]
          intro e1 e2; exact h2 ⟨e1, e2⟩
        by_cases hq : c = 34
        · rw [ite_eq_left_of_eq_true _ _ (eq_true hq)]
          subst hq
          have hl92 : acc.reverse.getLast? ≠ some 92 := fun e => h3 e rfl
          have ih := cutScan_parts n (d :: r) (34 :: acc) (!odd) (by simp; omega)
            (by rw [er, even_snoc_quote _ hl92]; cases odd <;> simp_all)
            (by rw [er]; exact hnc) (by rw [er]; exact h3')
          rw [er] at ih; rw [e2]; exact ih
        · rw [ite_eq_right_of_eq_false _ _ (eq_false hq)]
          have ih := cutScan_parts n (d :: r) (c :: acc) odd (by simp; omega)
            (by rw [er, even_snoc _ _ hq]; exact hp)
            (by rw [er]; exact hnc) (by rw [er]; exact h3')
          rw [er] at ih; rw [e2]; exact ih

theorem parts_unique (t : List UInt8) (ps qs : List (List UInt8)) (h1 : Parts t ps) (h2 : Parts t qs) :
    ps = qs := by
  induction h1 generalizing qs with
  | last t hn =>
    cases h2 with
    | last _ _ => rfl
    | cut _ p r _ hc _ => exact absurd hc.2.1 (hn p r hc.1)
  | cut t p r ps hc _ ih =>
    cases h2 with
    | last _ hn => exact absurd hc.2.1 (hn p r hc.1)
    | cut _ p' r' qs' hc' hr' =>
      have l1 := hc.2.2 p' r' hc'.1 hc'.2.1
      have l2 := hc'.2.2 p r hc.1 hc.2.1
      have ⟨e1, e2⟩ := List.append_inj (hc.1.symm.trans hc'.1) (by omega)
      simp only [List.cons.injEq, true_and] at e2
      subst e1; subst e2
      rw [ih qs' hr']

theorem parts_cutScan (t : List UInt8) : Parts t (cutScan t [] false) := by
  have h := cutScan_parts t.length t [] false (Nat.le_refl _) (by simp [EvenQuotes, pairCount])
    (by simpa using noCut_nil) (by simp)
  simpa using h

theorem parts_iff (t : List UInt8) (ps : List (List UInt8)) : Parts t ps ↔ ps = cutScan t [] false :=
  ⟨fun h => parts_unique t ps _ h (parts_cutScan t), fun h => h ▸ parts_cutScan t⟩

/-! ## The join -/

theorem parseparam_cons (t : List UInt8) :
    ∃ p segs, cutScan t [] false = p :: segs ∧ parseparam t = writePart p :: segs.map writePart := by
  cases hc : cutScan t [] false with
  | nil =>
    have h := parts_cutScan t
    rw [hc] at h
    cases h
  | cons p segs => exact ⟨p, segs, rfl, by simp [parseparam, hc]⟩

theorem parseOptionsHeader_spec (a : Arg) : ParsesOptionsHeader a (parseOptionsHeader a) := by
  by_cases h0 : valueText a = []
  · have e : parseOptionsHeader a = Outcome.returned [] [] := by
      simp only [parseOptionsHeader]
      rw [ite_eq_left_of_eq_true _ _ (eq_true h0)]
    rw [e]; exact ParsesOptionsHeader.empty h0
  · by_cases h1 : (59 : UInt8) ∈ valueText a
    · obtain ⟨p, segs, hc, hpp⟩ := parseparam_cons (valueText a)
      have e : parseOptionsHeader a =
          Outcome.returned (writePart p) (optionLoop (segs.map writePart) []) := by
        simp only [parseOptionsHeader]
        rw [ite_eq_right_of_eq_false _ _ (eq_false h0), ite_eq_right_of_eq_false _ _ (eq_false (not_not_intro h1)),
          hpp]
      rw [e]
      have hp := parts_cutScan (valueText a)
      rw [hc] at hp
      exact ParsesOptionsHeader.options p _ segs _ _ h1 hp ((written_iff _ _).mpr rfl)
        ((allWritten_iff _ _).mpr rfl) ((options_iff _ _ _).mpr rfl)
    · have e : parseOptionsHeader a = Outcome.returned (strip (lower (valueText a))) [] := by
        simp only [parseOptionsHeader]
        rw [ite_eq_right_of_eq_false _ _ (eq_false h0), ite_eq_left_of_eq_true _ _ (eq_true h1)]
      rw [e]; exact ParsesOptionsHeader.noSemicolon h0 h1

theorem parseOptionsHeader_unique (a : Arg) (o : Outcome) (h : ParsesOptionsHeader a o) :
    o = parseOptionsHeader a := by
  cases h with
  | empty h0 =>
    simp only [parseOptionsHeader]
    rw [ite_eq_left_of_eq_true _ _ (eq_true h0)]
  | noSemicolon h0 h1 =>
    simp only [parseOptionsHeader]
    rw [ite_eq_right_of_eq_false _ _ (eq_false h0), ite_eq_left_of_eq_true _ _ (eq_true h1)]
  | options p c segs ws d h1 hp hw hws hd =>
    have h0 : valueText a ≠ [] := by intro e; rw [e] at h1; simp at h1
    obtain ⟨p', segs', hc, hpp⟩ := parseparam_cons (valueText a)
    have e1 := (parts_iff _ _).mp hp
    rw [hc, List.cons.injEq] at e1
    obtain ⟨rfl, rfl⟩ := e1
    simp only [parseOptionsHeader]
    rw [ite_eq_right_of_eq_false _ _ (eq_false h0), ite_eq_right_of_eq_false _ _ (eq_false (not_not_intro h1)),
      hpp]
    rw [(written_iff _ _).mp hw, (options_iff _ _ _).mp hd, (allWritten_iff _ _).mp hws]

variable (a : Arg)

theorem parseOptionsHeader_iff (o : Outcome) :
    parseOptionsHeader a = o ↔ ParsesOptionsHeader a o :=
  ⟨fun h => h ▸ parseOptionsHeader_spec a, fun h => (parseOptionsHeader_unique a o h).symm⟩

theorem parseOptionsHeaderRun_sound (o : Outcome) (h : parseOptionsHeaderRun a = some o) :
    parseOptionsHeader a = o := by
  simp only [parseOptionsHeaderRun, Option.some.injEq] at h
  exact h

theorem parse_of_text (b : Arg) (h : valueText a = valueText b) : parseOptionsHeader a = parseOptionsHeader b := by
  simp only [parseOptionsHeader, h]

-- clauses 1 and 2: the kind of the argument matters only through its text
theorem by_text : parseOptionsHeader a = parseOptionsHeader (Arg.str (valueText a)) :=
  parse_of_text a (Arg.str (valueText a)) (by simp only [valueText])

-- clauses 1 and 3: with no semicolon, the lowered and stripped text and no option
theorem no_semicolon (v : List UInt8) (h : (59 : UInt8) ∉ v) :
    parseOptionsHeader (Arg.str v) = Outcome.returned (strip (lower v)) [] := by
  apply Eq.symm
  apply parseOptionsHeader_unique
  by_cases h0 : v = []
  · have e : strip (lower v) = [] := by simp [h0, strip, lower, lstrip, rstrip]
    rw [e]
    exact ParsesOptionsHeader.empty h0
  · exact ParsesOptionsHeader.noSemicolon h0 h

/-! ## The returned dict -/

theorem setItem_mem (k v : List UInt8) : ∀ (d : Dict) (e : List UInt8 × List UInt8),
    e ∈ setItem k v d → e = (k, v) ∨ e ∈ d
  | [], e, h => by simp [setItem] at h; exact Or.inl h
  | x :: r, e, h => by
    simp only [setItem] at h
    split at h
    · rcases List.mem_cons.mp h with h1 | h1
      · exact Or.inl h1
      · exact Or.inr (List.mem_cons_of_mem _ h1)
    · rcases List.mem_cons.mp h with h1 | h1
      · exact Or.inr (by rw [h1]; simp)
      · rcases setItem_mem k v r e h1 with h2 | h2
        · exact Or.inl h2
        · exact Or.inr (List.mem_cons_of_mem _ h2)

theorem setItem_nodup (k v : List UInt8) : ∀ (d : Dict), (d.map Prod.fst).Nodup →
    ((setItem k v d).map Prod.fst).Nodup
  | [], _ => by simp [setItem]
  | x :: r, h => by
    simp only [setItem]
    split
    · rename_i hx
      simp only [List.map_cons] at h ⊢
      rw [← hx]; exact h
    · rename_i hx
      simp only [List.map_cons, List.nodup_cons] at h ⊢
      refine ⟨?_, setItem_nodup k v r h.2⟩
      intro hm
      obtain ⟨e, he, hef⟩ := List.mem_map.mp hm
      rcases setItem_mem k v r e he with h1 | h1
      · rw [h1] at hef; exact hx hef.symm
      · exact h.1 (List.mem_map.mpr ⟨e, h1, hef⟩)

theorem optionStep_mem (d : Dict) (o : List UInt8) (e : List UInt8 × List UInt8) (h : e ∈ optionStep d o) :
    e ∈ d ∨ ∃ key val, partition o = (key, val) ∧ (42 : UInt8) ∉ key ∧ e = (key, pathCut key (unquote val)) := by
  cases hpo : partition o with
  | mk key val =>
    have hs : optionStep d o =
        (if (42 : UInt8) ∈ key then d else setItem key (pathCut key (unquote val)) d) := by
      simp only [optionStep, hpo]
    rw [hs] at h
    by_cases hk : (42 : UInt8) ∈ key
    · rw [ite_eq_left_of_eq_true _ _ (eq_true hk)] at h
      exact Or.inl h
    · rw [ite_eq_right_of_eq_false _ _ (eq_false hk)] at h
      rcases setItem_mem _ _ d e h with h1 | h1
      · exact Or.inr ⟨key, val, rfl, hk, h1⟩
      · exact Or.inl h1

theorem optionStep_nodup (d : Dict) (o : List UInt8) (h : (d.map Prod.fst).Nodup) :
    ((optionStep d o).map Prod.fst).Nodup := by
  cases hpo : partition o with
  | mk key val =>
    have hs : optionStep d o =
        (if (42 : UInt8) ∈ key then d else setItem key (pathCut key (unquote val)) d) := by
      simp only [optionStep, hpo]
    rw [hs]
    split
    · exact h
    · exact setItem_nodup _ _ d h

theorem optionLoop_nodup : ∀ (os : List (List UInt8)) (d : Dict), (d.map Prod.fst).Nodup →
    ((optionLoop os d).map Prod.fst).Nodup
  | [], _, h => h
  | o :: os, d, h => optionLoop_nodup os (optionStep d o) (optionStep_nodup d o h)

theorem optionLoop_inv (Q : List UInt8 × List UInt8 → Prop)
    (hq : ∀ (o key val : List UInt8), partition o = (key, val) → (42 : UInt8) ∉ key →
      Q (key, pathCut key (unquote val))) :
    ∀ (os : List (List UInt8)) (d : Dict), (∀ e ∈ d, Q e) → ∀ e ∈ optionLoop os d, Q e
  | [], _, h => h
  | o :: os, d, h => optionLoop_inv Q hq os (optionStep d o) (by
      intro e he
      rcases optionStep_mem d o e he with h1 | ⟨key, val, h1, h2, h3⟩
      · exact h e h1
      · rw [h3]; exact hq o key val h1 h2)

theorem parse_dict (c : List UInt8) (opts : Dict) (h : parseOptionsHeader a = Outcome.returned c opts) :
    opts = [] ∨ ∃ segs, opts = optionLoop segs [] := by
  simp only [parseOptionsHeader] at h
  split at h
  · simp only [Outcome.returned.injEq] at h; exact Or.inl h.2.symm
  · split at h
    · simp only [Outcome.returned.injEq] at h; exact Or.inl h.2.symm
    · split at h
      · simp only [Outcome.returned.injEq] at h; exact Or.inl h.2.symm
      · simp only [Outcome.returned.injEq] at h; exact Or.inr ⟨_, h.2.symm⟩

-- clause 11: one entry per key
theorem keys_nodup (c : List UInt8) (opts : List (List UInt8 × List UInt8))
    (h : parseOptionsHeader a = Outcome.returned c opts) : (opts.map Prod.fst).Nodup := by
  rcases parse_dict a c opts h with h1 | ⟨segs, h1⟩
  · rw [h1]; exact List.nodup_nil
  · rw [h1]; exact optionLoop_nodup segs [] List.nodup_nil

-- clause 8: no returned key holds an asterisk
theorem no_star_key (c : List UInt8) (opts : List (List UInt8 × List UInt8))
    (h : parseOptionsHeader a = Outcome.returned c opts) (k w : List UInt8) (hm : (k, w) ∈ opts) :
    (42 : UInt8) ∉ k := by
  rcases parse_dict a c opts h with h1 | ⟨segs, h1⟩
  · rw [h1] at hm; simp at hm
  · rw [h1] at hm
    exact optionLoop_inv (fun e => (42 : UInt8) ∉ e.1) (fun _ _ _ _ hk => hk) segs []
      (by simp) (k, w) hm

theorem afterLast_no_backslash : ∀ (s acc : List UInt8), (92 : UInt8) ∉ acc → (92 : UInt8) ∉ afterLast s acc
  | [], acc, h => by simpa [afterLast] using h
  | c :: r, acc, h => by
    simp only [afterLast]
    split
    · exact afterLast_no_backslash r [] (by simp)
    · rename_i hc
      exact afterLast_no_backslash r (c :: acc) (by
        simp only [List.mem_cons, not_or]; exact ⟨fun e => hc e.symm, h⟩)

-- stretch; clause 10: a returned filename that still holds a backslash meets neither of the two path tests
theorem filename_path (c : List UInt8) (opts : List (List UInt8 × List UInt8))
    (h : parseOptionsHeader a = Outcome.returned c opts) (w : List UInt8) (hm : (filenameKey, w) ∈ opts)
    (hb : (92 : UInt8) ∈ w) : (w.drop 1).take 2 ≠ [58, 92] ∧ w.take 2 ≠ [92, 92] := by
  rcases parse_dict a c opts h with h1 | ⟨segs, h1⟩
  · rw [h1] at hm; simp at hm
  · rw [h1] at hm
    have key := optionLoop_inv
      (fun e => e.1 = filenameKey → (92 : UInt8) ∈ e.2 → (e.2.drop 1).take 2 ≠ [58, 92] ∧ e.2.take 2 ≠ [92, 92])
      (by
        intro o key val _ _ hk hv
        simp only at hk hv ⊢
        unfold pathCut at hv ⊢
        split
        · rename_i ht
          rw [ite_eq_left_of_eq_true _ _ (eq_true ht)] at hv
          exact absurd hv (afterLast_no_backslash _ [] (by simp))
        · rename_i ht
          have ht' : ¬ ((unquote val).drop 1).take 2 = [58, 92] ∧ ¬ (unquote val).take 2 = [92, 92] := by
            have := fun e => ht ⟨hk, e⟩
            exact ⟨fun e => this (Or.inl e), fun e => this (Or.inr e)⟩
          exact ht')
      segs [] (by simp) (filenameKey, w) hm
    exact key rfl hb


end Assure.MultipartOptionsHeader
