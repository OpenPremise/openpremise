/-
M-PATH-TO-REGEXP-PARSE: path-to-regexp 8.4.2, the exported function parse of package/dist/index.js (lines 53-141),
which match and pathToRegexp reach first for a pattern that is a string: when it raises PathError, which of its five
refusals and at which index, and the marks it returns otherwise.

A pattern is the list of its code points. The two tests of lines 11 and 12 on one code point are parameters.
Code points are written by number: 92 the backslash, 58 the colon, 42 the asterisk, 34 the double quote, 123 and 125
the braces, 40 and 41 the parentheses, 91 and 93 the square brackets, 43 the plus sign, 63 the question mark and 33
the exclamation mark.
-/

namespace Assure.PathToRegexpParse

/-- One mark of the parse's output, in the output's order: a group is its open mark, its own marks, and its
    close mark. -/
inductive Mark where
  | text (value : List Nat)      -- clause 2: a text part, its code points
  | param (name : List Nat)      -- clauses 4 and 5: a part a colon names
  | wildcard (name : List Nat)   -- clauses 4 and 5: a part an asterisk names
  | groupOpen                    -- clause 8: a group begins
  | groupClose                   -- clauses 1 and 8: that group ends
  deriving Repr, DecidableEq

structure Params where
  idStart : Nat → Bool       -- the test of line 11 on one code point, asked at line 85
  idContinue : Nat → Bool    -- the test of line 12 on one code point, asked at line 88

structure Asks where
  idStart : Nat → Option Bool
  idContinue : Nat → Option Bool

inductive Outcome where
  | endAfterEscape (index : Nat)        -- clause 3
  | unterminatedQuote (index : Nat)     -- clause 6
  | missingName (index : Nat)           -- clause 7
  | unexpected (c index : Nat)          -- clause 9
  | unexpectedEnd (index : Nat)         -- clause 11: the pattern ends inside a group
  | parsed (marks : List Mark)          -- clause 11: the result returned, with its parts
  deriving Repr, DecidableEq

/-- Clause 9: the eight code points refused where clause 1 does not end a group on them: the close brace,
    the two parentheses, the two square brackets, the plus sign, the question mark and the exclamation mark. -/
def refused (c : Nat) : Bool :=
  c == 125 || c == 40 || c == 41 || c == 91 || c == 93 || c == 43 || c == 63 || c == 33

/-- The code points with a meaning of their own at the top level: the backslash, the colon, the asterisk,
    the open brace, and the eight of clause 9. -/
def special (c : Nat) : Bool :=
  c == 92 || c == 58 || c == 42 || c == 123 || refused c

/-- Clause 2, the flush of lines 60-68: a pending text that is not empty becomes a text mark after the marks so
    far; an empty one adds nothing. Shared by the Prop and the program. -/
def flush (pending : List Nat) (marks : List Mark) : List Mark :=
  if pending = [] then marks else marks ++ [Mark.text pending]

/-! ## The Prop, written from the statement's clauses -/

/-- Clause 4: `IdTail P r n r'` says that the name's code points after its first are `n`, each passing the test of
    line 12 in turn, and that `r'` is left, beginning with the first code point that fails it, or empty. -/
inductive IdTail (P : Params) : List Nat → List Nat → List Nat → Prop
  /-- Clause 4: the pattern ends; no test is made past it. -/
  | atEnd : IdTail P [] [] []
  /-- Clause 4: the next code point fails the test of line 12 and the name ends before it. -/
  | stop (c : Nat) (r : List Nat) (h : P.idContinue c = false) : IdTail P (c :: r) [] (c :: r)
  /-- Clause 4: the next code point passes the test of line 12 and joins the name. -/
  | take (c : Nat) (r n r' : List Nat) (h : P.idContinue c = true) (t : IdTail P r n r') :
      IdTail P (c :: r) (c :: n) r'

/-- Clause 5: `Quoted r n k r'` says that the code points `r` after an opening quote hold the quoted name `n` and
    its closing quote in their first `k`, and `r'` is left after the closing quote. -/
inductive Quoted : List Nat → List Nat → Nat → List Nat → Prop
  /-- Clause 5: a double quote read in its turn closes the name. -/
  | close (r : List Nat) : Quoted (34 :: r) [] 1 r
  /-- Clause 5: a backslash read in its turn is dropped and the code point after it is added untested. -/
  | escape (e : Nat) (r n : List Nat) (k : Nat) (r' : List Nat) (t : Quoted r n k r') :
      Quoted (92 :: e :: r) (e :: n) (k + 2) r'
  /-- Clause 5: any other code point read in its turn is added to the name. -/
  | plain (c : Nat) (r n : List Nat) (k : Nat) (r' : List Nat) (h1 : c ≠ 34) (h2 : c ≠ 92)
      (t : Quoted r n k r') : Quoted (c :: r) (c :: n) (k + 1) r'

/-- Clause 6: `Unclosed r` says that the code points `r` after an opening quote end before a closing quote. -/
inductive Unclosed : List Nat → Prop
  /-- Clause 6: the pattern ends. -/
  | atEnd : Unclosed []
  /-- Clause 6: a backslash read in its turn is the pattern's last code point. -/
  | escapeLast : Unclosed [92]
  /-- Clause 6: an escaped code point, then no closing quote. -/
  | escape (e : Nat) (r : List Nat) (t : Unclosed r) : Unclosed (92 :: e :: r)
  /-- Clause 6: a code point that is neither a double quote nor a backslash, then no closing quote. -/
  | plain (c : Nat) (r : List Nat) (h1 : c ≠ 34) (h2 : c ≠ 92) (t : Unclosed r) : Unclosed (c :: r)

/-- One reading of clauses 1 to 11. `Reads P g r i pend ms res`: a reading whose end is the close brace when `g`
    holds (a group's reading, clause 8) and none otherwise (the top-level reading), with the code points `r` left,
    the shared index `i` pointing at the first of them, the pending text `pend` and the marks `ms` so far, ends in
    `res`: a refusal on the left, or on the right the code points left, the index and the marks when it ends. -/
inductive Reads (P : Params) : Bool → List Nat → Nat → List Nat → List Mark →
    Sum Outcome (List Nat × Nat × List Mark) → Prop
  /-- Clauses 1 and 2: a group's reading takes the close brace and ends, its pending text flushed and the group's
      close mark added. -/
  | groupEnd (r : List Nat) (i : Nat) (pend : List Nat) (ms : List Mark) :
      Reads P true (125 :: r) i pend ms (Sum.inr (r, i + 1, flush pend ms ++ [Mark.groupClose]))
  /-- Clauses 11 and 2: the top-level reading reaches the pattern's end and ends, its pending text flushed. -/
  | topEnd (i : Nat) (pend : List Nat) (ms : List Mark) :
      Reads P false [] i pend ms (Sum.inr ([], i, flush pend ms))
  /-- Clause 11: a group's reading reaches the pattern's end and refuses at the index. -/
  | groupUnclosed (i : Nat) (pend : List Nat) (ms : List Mark) :
      Reads P true [] i pend ms (Sum.inl (Outcome.unexpectedEnd i))
  /-- Clause 3: a backslash, not the reading's end, as the pattern's last code point. -/
  | escapeLast (g : Bool) (c i : Nat) (pend : List Nat) (ms : List Mark)
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c = 92) :
      Reads P g [c] i pend ms (Sum.inl (Outcome.endAfterEscape (i + 1)))
  /-- Clause 3: a backslash, not the reading's end, adds the code point after it to the pending text. -/
  | escape (g : Bool) (c e : Nat) (r : List Nat) (i : Nat) (pend : List Nat) (ms : List Mark)
      (res : Sum Outcome (List Nat × Nat × List Mark))
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c = 92) (t : Reads P g r (i + 2) (pend ++ [e]) ms res) :
      Reads P g (c :: e :: r) i pend ms res
  /-- Clauses 4, 7 and 2: a marker followed by a code point that passes the test of line 11 adds a named part
      whose name is that code point and its tail, after the flush. -/
  | named (g : Bool) (c d : Nat) (r n r' : List Nat) (i : Nat) (pend : List Nat) (ms : List Mark) (m : Mark)
      (res : Sum Outcome (List Nat × Nat × List Mark))
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c ≠ 92) (h4 : P.idStart d = true) (hn : IdTail P r n r')
      (hm : (c = 58 ∧ m = Mark.param (d :: n)) ∨ (c = 42 ∧ m = Mark.wildcard (d :: n)))
      (t : Reads P g r' (i + 2 + n.length) [] (flush pend ms ++ [m]) res) :
      Reads P g (c :: d :: r) i pend ms res
  /-- Clauses 5, 7 and 2: a marker followed by a double quote that fails the test of line 11 adds a named part
      whose name is the quoted name, when it is not empty, after the flush. -/
  | quoted (g : Bool) (c d : Nat) (r n : List Nat) (k : Nat) (r' : List Nat) (i : Nat) (pend : List Nat)
      (ms : List Mark) (m : Mark) (res : Sum Outcome (List Nat × Nat × List Mark))
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c ≠ 92) (h4 : P.idStart d = false) (h5 : d = 34)
      (hq : Quoted r n k r') (hne : n ≠ [])
      (hm : (c = 58 ∧ m = Mark.param n) ∨ (c = 42 ∧ m = Mark.wildcard n))
      (t : Reads P g r' (i + 2 + k) [] (flush pend ms ++ [m]) res) :
      Reads P g (c :: d :: r) i pend ms res
  /-- Clause 6: a marker followed by a double quote that fails the test of line 11, with no closing quote: the
      refusal names the opening quote's index. -/
  | unclosedQuote (g : Bool) (c d : Nat) (r : List Nat) (i : Nat) (pend : List Nat) (ms : List Mark)
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c ≠ 92) (hc : c = 58 ∨ c = 42) (h4 : P.idStart d = false)
      (h5 : d = 34) (hq : Unclosed r) :
      Reads P g (c :: d :: r) i pend ms (Sum.inl (Outcome.unterminatedQuote (i + 1)))
  /-- Clause 7: two quotes enclosing nothing after a marker: the refusal names the index past the closing
      quote. -/
  | emptyQuoted (g : Bool) (c d : Nat) (r : List Nat) (k : Nat) (r' : List Nat) (i : Nat) (pend : List Nat)
      (ms : List Mark)
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c ≠ 92) (hc : c = 58 ∨ c = 42) (h4 : P.idStart d = false)
      (h5 : d = 34) (hq : Quoted r [] k r') :
      Reads P g (c :: d :: r) i pend ms (Sum.inl (Outcome.missingName (i + 2 + k)))
  /-- Clause 7: a marker as the pattern's last code point: the refusal names the pattern's length. -/
  | markerLast (g : Bool) (c i : Nat) (pend : List Nat) (ms : List Mark)
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c ≠ 92) (hc : c = 58 ∨ c = 42) :
      Reads P g [c] i pend ms (Sum.inl (Outcome.missingName (i + 1)))
  /-- Clause 7: a marker followed by a code point that fails the test of line 11 and is no double quote: the
      refusal names the index past the marker. -/
  | noName (g : Bool) (c d : Nat) (r : List Nat) (i : Nat) (pend : List Nat) (ms : List Mark)
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c ≠ 92) (hc : c = 58 ∨ c = 42) (h4 : P.idStart d = false)
      (h5 : d ≠ 34) :
      Reads P g (c :: d :: r) i pend ms (Sum.inl (Outcome.missingName (i + 1)))
  /-- Clauses 8 and 2: an open brace adds a group: the flush and the open mark, a reading of its own that ends on
      the close brace, and the enclosing reading goes on from where that one ended. -/
  | group (g : Bool) (c : Nat) (r r' : List Nat) (i i' : Nat) (pend : List Nat) (ms ms' : List Mark)
      (res : Sum Outcome (List Nat × Nat × List Mark))
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c ≠ 92) (h4 : c ≠ 58 ∧ c ≠ 42) (h8 : c = 123)
      (t1 : Reads P true r (i + 1) [] (flush pend ms ++ [Mark.groupOpen]) (Sum.inr (r', i', ms')))
      (t2 : Reads P g r' i' [] ms' res) :
      Reads P g (c :: r) i pend ms res
  /-- Clause 8: an open brace whose group's reading refuses: the call refuses the same way. -/
  | groupRefused (g : Bool) (c : Nat) (r : List Nat) (i : Nat) (pend : List Nat) (ms : List Mark) (o : Outcome)
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c ≠ 92) (h4 : c ≠ 58 ∧ c ≠ 42) (h8 : c = 123)
      (t1 : Reads P true r (i + 1) [] (flush pend ms ++ [Mark.groupOpen]) (Sum.inl o)) :
      Reads P g (c :: r) i pend ms (Sum.inl o)
  /-- Clause 9: one of the eight refused code points, not the reading's end, refused at its own index. -/
  | refuse (g : Bool) (c : Nat) (r : List Nat) (i : Nat) (pend : List Nat) (ms : List Mark)
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c ≠ 92) (h4 : c ≠ 58 ∧ c ≠ 42) (h8 : c ≠ 123)
      (h9 : refused c = true) :
      Reads P g (c :: r) i pend ms (Sum.inl (Outcome.unexpected c i))
  /-- Clause 10: every other code point joins the pending text. -/
  | text (g : Bool) (c : Nat) (r : List Nat) (i : Nat) (pend : List Nat) (ms : List Mark)
      (res : Sum Outcome (List Nat × Nat × List Mark))
      (h0 : ¬ (g = true ∧ c = 125)) (h3 : c ≠ 92) (h4 : c ≠ 58 ∧ c ≠ 42) (h8 : c ≠ 123)
      (h9 : refused c = false) (t : Reads P g r (i + 1) (pend ++ [c]) ms res) :
      Reads P g (c :: r) i pend ms res

/-- Clauses 0 and 11: the call `parse(str)` on the pattern's code points: the top-level reading begins at index 0
    with no pending text and no marks; a refusal of any reading is the call's refusal, and otherwise the call
    returns the marks. -/
inductive Parses (P : Params) (chars : List Nat) : Outcome → Prop
  /-- Clauses 3, 6, 7, 9 and 11: a refusal. -/
  | refusal (o : Outcome) (h : Reads P false chars 0 [] [] (Sum.inl o)) : Parses P chars o
  /-- Clause 11: the top-level reading ends and the call returns its marks. -/
  | returned (r : List Nat) (i : Nat) (ms : List Mark) (h : Reads P false chars 0 [] [] (Sum.inr (r, i, ms))) :
      Parses P chars (Outcome.parsed ms)

/-! ## The program, written from lines 55-140 -/

/-- Lines 86-88: after the name's first code point, take each code point while it passes the test of line 12;
    hand back the taken code points and those left. -/
def nameTail (P : Params) : List Nat → List Nat × List Nat
  | [] => ([], [])
  | c :: r =>
    if P.idContinue c = true then
      match nameTail P r with
      | (n, r') => (c :: n, r')
    else ([], c :: r)

/-- Lines 91-102: after the opening quote, read up to the closing quote, dropping each backslash and taking the
    code point after it untested; hand back the name, the count of code points read (the closing quote included)
    and those left, or nothing when the pattern ends first. -/
def quoteTail : List Nat → Option (List Nat × Nat × List Nat)
  | [] => none
  | c :: r =>
    if c = 34 then some ([], 1, r)
    else if c = 92 then
      match r with
      | [] => none
      | e :: r' =>
        match quoteTail r' with
        | none => none
        | some (n, k, r'') => some (e :: n, k + 2, r'')
    else
      match quoteTail r with
      | none => none
      | some (n, k, r'') => some (c :: n, k + 1, r'')

/-- Line 83: 58, a colon, gives a param; every other natural, 42 (an asterisk) among them, gives a wildcard. -/
def markFor (c : Nat) (name : List Nat) : Mark :=
  if c = 58 then Mark.param name else Mark.wildcard name

/-- Lines 57-139, `consumeUntil`: one reading, with fuel. Arguments: whether the reading's end is the close brace,
    the code points left, the index, the pending text and the marks so far. A group's reading hands back the code
    points left, the index and the marks. -/
def reading (P : Params) : Nat → Bool → List Nat → Nat → List Nat → List Mark →
    Sum Outcome (List Nat × Nat × List Mark)
  | 0, _, _, i, _, _ => Sum.inl (Outcome.unexpectedEnd i)
  | _ + 1, g, [], i, pend, ms =>
    if g = true then Sum.inl (Outcome.unexpectedEnd i) else Sum.inr ([], i, flush pend ms)
  | fuel + 1, g, c :: r, i, pend, ms =>
    if g = true ∧ c = 125 then Sum.inr (r, i + 1, flush pend ms ++ [Mark.groupClose])
    else if c = 92 then
      match r with
      | [] => Sum.inl (Outcome.endAfterEscape (i + 1))
      | e :: r' => reading P fuel g r' (i + 2) (pend ++ [e]) ms
    else if c = 58 ∨ c = 42 then
      match r with
      | [] => Sum.inl (Outcome.missingName (i + 1))
      | d :: r' =>
        if P.idStart d = true then
          match nameTail P r' with
          | (n, r'') => reading P fuel g r'' (i + 2 + n.length) [] (flush pend ms ++ [markFor c (d :: n)])
        else if d = 34 then
          match quoteTail r' with
          | none => Sum.inl (Outcome.unterminatedQuote (i + 1))
          | some (n, k, r'') =>
            if n = [] then Sum.inl (Outcome.missingName (i + 2 + k))
            else reading P fuel g r'' (i + 2 + k) [] (flush pend ms ++ [markFor c n])
        else Sum.inl (Outcome.missingName (i + 1))
    else if c = 123 then
      match reading P fuel true r (i + 1) [] (flush pend ms ++ [Mark.groupOpen]) with
      | Sum.inl o => Sum.inl o
      | Sum.inr (r', i', ms') => reading P fuel g r' i' [] ms'
    else if refused c = true then Sum.inl (Outcome.unexpected c i)
    else reading P fuel g r (i + 1) (pend ++ [c]) ms

/-- How the top-level reading's end becomes the call's outcome (line 140). -/
def finish : Sum Outcome (List Nat × Nat × List Mark) → Outcome
  | Sum.inl o => o
  | Sum.inr (_, _, ms) => Outcome.parsed ms

/-- Line 140: the call, with fuel one more than the pattern's length. -/
def parse (P : Params) (chars : List Nat) : Outcome :=
  finish (reading P (chars.length + 1) false chars 0 [] [])

/-! ## The asked program: the same control flow over answers that may be absent -/

/-- `nameTail` over answers that may be absent: no answer, no outcome. -/
def nameTailAsked (Q : Asks) : List Nat → Option (List Nat × List Nat)
  | [] => some ([], [])
  | c :: r =>
    match Q.idContinue c with
    | none => none
    | some true =>
      match nameTailAsked Q r with
      | none => none
      | some (n, r') => some (c :: n, r')
    | some false => some ([], c :: r)

/-- `reading` over answers that may be absent: no answer, no outcome. -/
def readingAsked (Q : Asks) : Nat → Bool → List Nat → Nat → List Nat → List Mark →
    Option (Sum Outcome (List Nat × Nat × List Mark))
  | 0, _, _, i, _, _ => some (Sum.inl (Outcome.unexpectedEnd i))
  | _ + 1, g, [], i, pend, ms =>
    if g = true then some (Sum.inl (Outcome.unexpectedEnd i)) else some (Sum.inr ([], i, flush pend ms))
  | fuel + 1, g, c :: r, i, pend, ms =>
    if g = true ∧ c = 125 then some (Sum.inr (r, i + 1, flush pend ms ++ [Mark.groupClose]))
    else if c = 92 then
      match r with
      | [] => some (Sum.inl (Outcome.endAfterEscape (i + 1)))
      | e :: r' => readingAsked Q fuel g r' (i + 2) (pend ++ [e]) ms
    else if c = 58 ∨ c = 42 then
      match r with
      | [] => some (Sum.inl (Outcome.missingName (i + 1)))
      | d :: r' =>
        match Q.idStart d with
        | none => none
        | some true =>
          match nameTailAsked Q r' with
          | none => none
          | some (n, r'') =>
            readingAsked Q fuel g r'' (i + 2 + n.length) [] (flush pend ms ++ [markFor c (d :: n)])
        | some false =>
          if d = 34 then
            match quoteTail r' with
            | none => some (Sum.inl (Outcome.unterminatedQuote (i + 1)))
            | some (n, k, r'') =>
              if n = [] then some (Sum.inl (Outcome.missingName (i + 2 + k)))
              else readingAsked Q fuel g r'' (i + 2 + k) [] (flush pend ms ++ [markFor c n])
          else some (Sum.inl (Outcome.missingName (i + 1)))
    else if c = 123 then
      match readingAsked Q fuel true r (i + 1) [] (flush pend ms ++ [Mark.groupOpen]) with
      | none => none
      | some (Sum.inl o) => some (Sum.inl o)
      | some (Sum.inr (r', i', ms')) => readingAsked Q fuel g r' i' [] ms'
    else if refused c = true then some (Sum.inl (Outcome.unexpected c i))
    else readingAsked Q fuel g r (i + 1) (pend ++ [c]) ms

def parseAsked (Q : Asks) (chars : List Nat) : Option Outcome :=
  match readingAsked Q (chars.length + 1) false chars 0 [] [] with
  | none => none
  | some res => some (finish res)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ c a, Q.idStart c = some a → P.idStart c = a) ∧ (∀ c a, Q.idContinue c = some a → P.idContinue c = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { idStart := fun c => some (P.idStart c), idContinue := fun c => some (P.idContinue c) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def parseRun (chars : List Nat) (idStart idContinue : List (Nat × Bool)) : Option Outcome :=
  parseAsked { idStart := ask idStart, idContinue := ask idContinue } chars

/-- P gives each row's answer. -/
def Covers (idStart idContinue : List (Nat × Bool)) (P : Params) : Prop :=
  (∀ c a, (c, a) ∈ idStart → P.idStart c = a) ∧ (∀ c a, (c, a) ∈ idContinue → P.idContinue c = a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The pattern has at most 256 code points; each is at most 1114111, the last code
    point; and none is a surrogate (55296 to 57343). -/
def inDomain (chars : List Nat) : Bool :=
  decide (chars.length ≤ 256) &&
  chars.all (fun c => decide (c ≤ 1114111) && !(decide (55296 ≤ c) && decide (c ≤ 57343)))


/-! ## The join -/

theorem nameTail_spec (P : Params) : ∀ r : List Nat, IdTail P r (nameTail P r).1 (nameTail P r).2 := by
  intro r
  induction r with
  | nil => exact IdTail.atEnd
  | cons c r ih =>
    by_cases h : P.idContinue c = true
    · simp only [nameTail, h, ite_true]
      exact IdTail.take c r _ _ h ih
    · have h' : P.idContinue c = false := by simpa using h
      simp only [nameTail, h', Bool.false_eq_true, ite_false]
      exact IdTail.stop c r h'

theorem nameTail_of (P : Params) {r n r' : List Nat} (h : IdTail P r n r') : nameTail P r = (n, r') := by
  induction h with
  | atEnd => rfl
  | stop c r h => simp [nameTail, h]
  | take c r n r' h t ih => simp [nameTail, h, ih]

theorem quoteTail_some : ∀ (r n : List Nat) (k : Nat) (r' : List Nat),
    quoteTail r = some (n, k, r') → Quoted r n k r' := by
  intro r
  induction r using quoteTail.induct with
  | case1 => intro n k r' h; rw [quoteTail.eq_def] at h; simp at h
  | case2 r =>
    intro n k r' h; rw [quoteTail.eq_def] at h; simp at h
    obtain ⟨rfl, rfl, rfl⟩ := h; exact Quoted.close r
  | case3 => intro n k r' h; rw [quoteTail.eq_def] at h; simp at h
  | case4 c r hn _ _ => intro n k r' h; rw [quoteTail.eq_def] at h; simp [hn] at h
  | case5 c r n0 k0 r0 hs _ ih =>
    intro n k r' h; rw [quoteTail.eq_def] at h; simp [hs] at h
    obtain ⟨rfl, rfl, rfl⟩ := h; exact Quoted.escape c r n0 k0 r0 (ih n0 k0 r0 hs)
  | case6 c r h1 h2 hn _ => intro n k r' h; rw [quoteTail.eq_def] at h; simp [h1, h2, hn] at h
  | case7 c r h1 h2 n0 k0 r0 hs ih =>
    intro n k r' h; rw [quoteTail.eq_def] at h; simp [h1, h2, hs] at h
    obtain ⟨rfl, rfl, rfl⟩ := h; exact Quoted.plain c r n0 k0 r0 h1 h2 (ih n0 k0 r0 hs)

theorem quoteTail_none : ∀ r : List Nat, quoteTail r = none → Unclosed r := by
  intro r
  induction r using quoteTail.induct with
  | case1 => intro _; exact Unclosed.atEnd
  | case2 r => intro h; rw [quoteTail.eq_def] at h; simp at h
  | case3 => intro _; exact Unclosed.escapeLast
  | case4 c r hn _ ih => intro _; exact Unclosed.escape c r (ih hn)
  | case5 c r n0 k0 r0 hs _ _ => intro h; rw [quoteTail.eq_def] at h; simp [hs] at h
  | case6 c r h1 h2 hn ih => intro _; exact Unclosed.plain c r h1 h2 (ih hn)
  | case7 c r h1 h2 n0 k0 r0 hs _ => intro h; rw [quoteTail.eq_def] at h; simp [h1, h2, hs] at h

theorem quoteTail_of_quoted {r n : List Nat} {k : Nat} {r' : List Nat} (h : Quoted r n k r') :
    quoteTail r = some (n, k, r') := by
  induction h with
  | close r => rw [quoteTail.eq_def]; simp
  | escape e r n k r' t ih => rw [quoteTail.eq_def]; simp [ih]
  | plain c r n k r' h1 h2 t ih => rw [quoteTail.eq_def]; simp [h1, h2, ih]

theorem quoteTail_of_unclosed {r : List Nat} (h : Unclosed r) : quoteTail r = none := by
  induction h with
  | atEnd => rfl
  | escapeLast => rw [quoteTail.eq_def]; simp
  | escape e r t ih => rw [quoteTail.eq_def]; simp [ih]
  | plain c r h1 h2 t ih => rw [quoteTail.eq_def]; simp [h1, h2, ih]

theorem idTail_suffix {P : Params} {r n r' : List Nat} (h : IdTail P r n r') : r = n ++ r' := by
  induction h with
  | atEnd => rfl
  | stop c r h => rfl
  | take c r n r' h t ih => simp [ih]

theorem quoted_suffix {r n : List Nat} {k : Nat} {r' : List Nat} (h : Quoted r n k r') :
    ∃ p, r = p ++ r' ∧ p.length = k := by
  induction h with
  | close r => exact ⟨[34], rfl, rfl⟩
  | escape e r n k r' t ih =>
    obtain ⟨p, hp, hk⟩ := ih
    exact ⟨92 :: e :: p, by simp [hp], by simp [hk]⟩
  | plain c r n k r' h1 h2 t ih =>
    obtain ⟨p, hp, hk⟩ := ih
    exact ⟨c :: p, by simp [hp], by simp [hk]⟩

theorem reads_suffix {P : Params} {g : Bool} {x : List Nat} {i : Nat} {pend : List Nat} {ms : List Mark}
    {res : Sum Outcome (List Nat × Nat × List Mark)} (h : Reads P g x i pend ms res) :
    ∀ r' i' ms', res = Sum.inr (r', i', ms') → ∃ p, x = p ++ r' := by
  induction h with
  | groupEnd r i pend ms => intro r' i' ms' he; simp at he; exact ⟨[125], by simp [he.1]⟩
  | topEnd i pend ms => intro r' i' ms' he; simp at he; exact ⟨[], by simp [he.1]⟩
  | groupUnclosed => intro r' i' ms' he; simp at he
  | escapeLast => intro r' i' ms' he; simp at he
  | escape g c e r i pend ms res h0 h3 t ih =>
    intro r' i' ms' he; obtain ⟨p, hp⟩ := ih r' i' ms' he; exact ⟨c :: e :: p, by simp [hp]⟩
  | named g c d r n r1 i pend ms m res h0 h3 h4 hn hm t ih =>
    intro r' i' ms' he; obtain ⟨p, hp⟩ := ih r' i' ms' he
    exact ⟨c :: d :: (n ++ p), by simp [idTail_suffix hn, hp]⟩
  | quoted g c d r n k r1 i pend ms m res h0 h3 h4 h5 hq hne hm t ih =>
    intro r' i' ms' he; obtain ⟨p, hp⟩ := ih r' i' ms' he
    obtain ⟨q, hq', _⟩ := quoted_suffix hq
    exact ⟨c :: d :: (q ++ p), by simp [hq', hp]⟩
  | unclosedQuote => intro r' i' ms' he; simp at he
  | emptyQuoted => intro r' i' ms' he; simp at he
  | markerLast => intro r' i' ms' he; simp at he
  | noName => intro r' i' ms' he; simp at he
  | group g c r r1 i i1 pend ms ms1 res h0 h3 h4 h8 t1 t2 ih1 ih2 =>
    intro r' i' ms' he
    obtain ⟨p1, hp1⟩ := ih1 r1 i1 ms1 rfl
    obtain ⟨p2, hp2⟩ := ih2 r' i' ms' he
    exact ⟨c :: (p1 ++ p2), by simp [hp1, hp2]⟩
  | groupRefused => intro r' i' ms' he; simp at he
  | refuse => intro r' i' ms' he; simp at he
  | text g c r i pend ms res h0 h3 h4 h8 h9 t ih =>
    intro r' i' ms' he; obtain ⟨p, hp⟩ := ih r' i' ms' he; exact ⟨c :: p, by simp [hp]⟩

theorem markFor_cases {c : Nat} (hc : c = 58 ∨ c = 42) (n : List Nat) :
    (c = 58 ∧ markFor c n = Mark.param n) ∨ (c = 42 ∧ markFor c n = Mark.wildcard n) := by
  rcases hc with rfl | rfl
  · left; simp [markFor]
  · right; simp [markFor]

theorem reading_sound (P : Params) : ∀ (fuel : Nat) (g : Bool) (x : List Nat) (i : Nat) (pend : List Nat)
    (ms : List Mark), x.length < fuel → Reads P g x i pend ms (reading P fuel g x i pend ms) := by
  intro fuel g x i pend ms
  induction fuel, g, x, i, pend, ms using reading.induct (P := P) with
  | case1 g x i pend ms => intro h; exact absurd h (Nat.not_lt_zero _)
  | case2 n i pend ms =>
    intro _; rw [reading.eq_def]; simp; exact Reads.groupUnclosed i pend ms
  | case3 n g i pend ms hg =>
    intro _; have : g = false := by simpa using hg
    subst this; rw [reading.eq_def]; simp; exact Reads.topEnd i pend ms
  | case4 fuel g c r i pend ms h0 =>
    intro _; obtain ⟨rfl, rfl⟩ := h0; rw [reading.eq_def]; simp; exact Reads.groupEnd r i pend ms
  | case5 fuel g i pend ms h0 =>
    intro _; rw [reading.eq_def]; simp
    exact Reads.escapeLast g 92 i pend ms h0 rfl
  | case6 fuel g i pend ms e r h0 ih =>
    intro hl; rw [reading.eq_def]; simp
    exact Reads.escape g 92 e r i pend ms _ h0 rfl (ih (by simp at hl ⊢; omega))
  | case7 fuel g c i pend ms h0 h3 hc =>
    intro _; rw [reading.eq_def]; simp [h0, h3, hc]
    exact Reads.markerLast g c i pend ms h0 h3 hc
  | case8 fuel g c i pend ms h0 h3 hc d r h4 n r' hnt ih =>
    intro hl; rw [reading.eq_def]; simp [h0, h3, hc, h4, hnt]
    have hn : IdTail P r n r' := by have := nameTail_spec P r; rw [hnt] at this; exact this
    have hs := idTail_suffix hn
    exact Reads.named g c d r n r' i pend ms _ _ h0 h3 h4 hn (markFor_cases hc _)
      (ih (by subst hs; simp at hl ⊢; omega))
  | case9 fuel g c i pend ms h0 h3 hc r hq h4 =>
    intro _; have h4' : P.idStart 34 = false := by simpa using h4
    rw [reading.eq_def]; simp [h0, h3, hc, h4', hq]
    exact Reads.unclosedQuote g c 34 r i pend ms h0 h3 hc h4' rfl (quoteTail_none r hq)
  | case10 fuel g c i pend ms h0 h3 hc r k r' h4 hq =>
    intro _; have h4' : P.idStart 34 = false := by simpa using h4
    rw [reading.eq_def]; simp [h0, h3, hc, h4', hq]
    exact Reads.emptyQuoted g c 34 r k r' i pend ms h0 h3 hc h4' rfl (quoteTail_some r [] k r' hq)
  | case11 fuel g c i pend ms h0 h3 hc r n k r' hq hne h4 ih =>
    intro hl; have h4' : P.idStart 34 = false := by simpa using h4
    rw [reading.eq_def]; simp [h0, h3, hc, h4', hq, hne]
    have hQ := quoteTail_some r n k r' hq
    obtain ⟨p, hp, _⟩ := quoted_suffix hQ
    exact Reads.quoted g c 34 r n k r' i pend ms _ _ h0 h3 h4' rfl hQ hne (markFor_cases hc _)
      (ih (by subst hp; simp at hl ⊢; omega))
  | case12 fuel g c i pend ms h0 h3 hc d r h4 h5 =>
    intro _; have h4' : P.idStart d = false := by simpa using h4
    rw [reading.eq_def]; simp [h0, h3, hc, h4', h5]
    exact Reads.noName g c d r i pend ms h0 h3 hc h4' h5
  | case13 fuel g r i pend ms o hin h0 h3 h4 ih =>
    intro hl; rw [reading.eq_def]; simp [hin]
    have t1 := ih (by simp at hl ⊢; omega)
    rw [hin] at t1
    exact Reads.groupRefused g 123 r i pend ms o h0 (by decide) (by decide) rfl t1
  | case14 fuel g r i pend ms r' i' ms' hin h0 h3 h4 ih1 ih2 =>
    intro hl; rw [reading.eq_def]; simp [hin]
    have t1 := ih1 (by simp at hl ⊢; omega)
    rw [hin] at t1
    obtain ⟨p, hp⟩ := reads_suffix t1 r' i' ms' rfl
    exact Reads.group g 123 r r' i i' pend ms ms' _ h0 (by decide) (by decide) rfl t1
      (ih2 (by subst hp; simp at hl ⊢; omega))
  | case15 fuel g c r i pend ms h0 h3 hc h8 h9 =>
    intro _; rw [reading.eq_def]; simp [h0, h3, hc, h8, h9]
    exact Reads.refuse g c r i pend ms h0 h3 (by omega) h8 h9
  | case16 fuel g c r i pend ms h0 h3 hc h8 h9 ih =>
    intro hl; have h9' : refused c = false := by simpa using h9
    rw [reading.eq_def]; simp [h0, h3, hc, h8, h9']
    exact Reads.text g c r i pend ms _ h0 h3 (by omega) h8 h9' (ih (by simp at hl ⊢; omega))

theorem reading_complete {P : Params} {g : Bool} {x : List Nat} {i : Nat} {pend : List Nat} {ms : List Mark}
    {res : Sum Outcome (List Nat × Nat × List Mark)} (h : Reads P g x i pend ms res) :
    ∀ fuel, x.length < fuel → reading P fuel g x i pend ms = res := by
  induction h with
  | groupEnd r i pend ms =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel => rw [reading.eq_def]; simp
  | topEnd i pend ms =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel => rw [reading.eq_def]; simp
  | groupUnclosed i pend ms =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel => rw [reading.eq_def]; simp
  | escapeLast g c i pend ms h0 h3 =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel => subst h3; rw [reading.eq_def]; simp
  | escape g c e r i pend ms res h0 h3 t ih =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel =>
      subst h3; rw [reading.eq_def]; simp
      exact ih fuel (by simp at hl; omega)
  | named g c d r n r' i pend ms m res h0 h3 h4 hn hm t ih =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel =>
      have hc : c = 58 ∨ c = 42 := by rcases hm with ⟨h, _⟩ | ⟨h, _⟩ <;> simp [h]
      have hmk : m = markFor c (d :: n) := by
        rcases hm with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> simp [markFor]
      have hs := idTail_suffix hn
      rw [reading.eq_def]; simp [h0, h3, hc, h4, nameTail_of P hn]
      rw [← hmk]; exact ih fuel (by subst hs; simp at hl ⊢; omega)
  | quoted g c d r n k r' i pend ms m res h0 h3 h4 h5 hq hne hm t ih =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel =>
      subst h5
      have hc : c = 58 ∨ c = 42 := by rcases hm with ⟨h, _⟩ | ⟨h, _⟩ <;> simp [h]
      have hmk : m = markFor c n := by
        rcases hm with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> simp [markFor]
      obtain ⟨p, hp, _⟩ := quoted_suffix hq
      rw [reading.eq_def]; simp [h0, h3, hc, h4, quoteTail_of_quoted hq, hne]
      rw [← hmk]; exact ih fuel (by subst hp; simp at hl ⊢; omega)
  | unclosedQuote g c d r i pend ms h0 h3 hc h4 h5 hq =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel =>
      subst h5; rw [reading.eq_def]; simp [h0, h3, hc, h4, quoteTail_of_unclosed hq]
  | emptyQuoted g c d r k r' i pend ms h0 h3 hc h4 h5 hq =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel =>
      subst h5; rw [reading.eq_def]; simp [h0, h3, hc, h4, quoteTail_of_quoted hq]
  | markerLast g c i pend ms h0 h3 hc =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel => rw [reading.eq_def]; simp [h0, h3, hc]
  | noName g c d r i pend ms h0 h3 hc h4 h5 =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel => rw [reading.eq_def]; simp [h0, h3, hc, h4, h5]
  | group g c r r' i i' pend ms ms' res h0 h3 h4 h8 t1 t2 ih1 ih2 =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel =>
      subst h8
      obtain ⟨p, hp⟩ := reads_suffix t1 r' i' ms' rfl
      rw [reading.eq_def]; simp [ih1 fuel (by simp at hl; omega)]
      exact ih2 fuel (by subst hp; simp at hl ⊢; omega)
  | groupRefused g c r i pend ms o h0 h3 h4 h8 t1 ih1 =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel =>
      subst h8
      rw [reading.eq_def]; simp [ih1 fuel (by simp at hl; omega)]
  | refuse g c r i pend ms h0 h3 h4 h8 h9 =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel => rw [reading.eq_def]; simp [h0, h3, h4, h8, h9]
  | text g c r i pend ms res h0 h3 h4 h8 h9 t ih =>
    intro fuel hl; cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel =>
      rw [reading.eq_def]; simp [h0, h3, h4, h8, h9]
      exact ih fuel (by simp at hl; omega)

theorem parse_iff (P : Params) (chars : List Nat) (o : Outcome) : parse P chars = o ↔ Parses P chars o := by
  constructor
  · intro h
    have hs := reading_sound P (chars.length + 1) false chars 0 [] [] (Nat.lt_succ_self _)
    unfold parse at h
    revert hs h
    generalize reading P (chars.length + 1) false chars 0 [] [] = res
    intro h hs
    cases res with
    | inl o' => have h' : o' = o := h; subst h'; exact Parses.refusal o' hs
    | inr t =>
      obtain ⟨r, i, ms⟩ := t
      have h' : Outcome.parsed ms = o := h; subst h'; exact Parses.returned r i ms hs
  · intro h
    cases h with
    | refusal o h => unfold parse; rw [reading_complete h _ (Nat.lt_succ_self _)]; rfl
    | returned r i ms h => unfold parse; rw [reading_complete h _ (Nat.lt_succ_self _)]; rfl

theorem nameTailAsked_sound (P : Params) (Q : Asks) (hA : Agrees Q P) :
    ∀ (r : List Nat) (x : List Nat × List Nat), nameTailAsked Q r = some x → nameTail P r = x := by
  intro r
  induction r with
  | nil => intro x h; simp [nameTailAsked] at h; subst h; rfl
  | cons c r ih =>
    intro x h
    simp only [nameTailAsked] at h
    split at h
    · simp at h
    · rename_i hq
      have hp : P.idContinue c = true := hA.2 c true hq
      split at h
      · simp at h
      · rename_i n r' hr
        simp at h; subst h
        simp [nameTail, hp, ih (n, r') hr]
    · rename_i hq
      have hp : P.idContinue c = false := hA.2 c false hq
      simp at h; subst h
      simp [nameTail, hp]

theorem nameTailAsked_total (P : Params) : ∀ r : List Nat, nameTailAsked P.asks r = some (nameTail P r) := by
  intro r
  induction r with
  | nil => rfl
  | cons c r ih =>
    have hq : P.asks.idContinue c = some (P.idContinue c) := rfl
    cases hc : P.idContinue c
    · simp [nameTailAsked, hq, hc, nameTail]
    · simp [nameTailAsked, hq, hc, nameTail, ih]

theorem readingAsked_sound (P : Params) (Q : Asks) (hA : Agrees Q P) :
    ∀ (fuel : Nat) (g : Bool) (x : List Nat) (i : Nat) (pend : List Nat) (ms : List Mark)
      (res : Sum Outcome (List Nat × Nat × List Mark)),
      readingAsked Q fuel g x i pend ms = some res → reading P fuel g x i pend ms = res := by
  intro fuel g x i pend ms
  induction fuel, g, x, i, pend, ms using readingAsked.induct (Q := Q)
  all_goals (intro res h; rw [readingAsked.eq_def] at h; rw [reading.eq_def])
  case case7 fuel g c i pend ms h0 h3 hc =>
    simp [h0, h3, hc] at h ⊢; exact h
  case case10 fuel g c i pend ms h0 h3 hc d r hS n r' hnt ih =>
    have hP : P.idStart d = true := hA.1 d true hS
    have hnt' : nameTail P r = (n, r') := nameTailAsked_sound P Q hA r (n, r') hnt
    simp [h0, h3, hc, hS, hnt] at h
    simp [h0, h3, hc, hP, hnt']
    exact ih res h
  case case11 fuel g c i pend ms h0 h3 hc r hq hS =>
    have hP : P.idStart 34 = false := hA.1 34 false hS
    simp [h0, h3, hc, hS, hq] at h
    simp [h0, h3, hc, hP, hq]; exact h
  case case12 fuel g c i pend ms h0 h3 hc r k r' hS hq =>
    have hP : P.idStart 34 = false := hA.1 34 false hS
    simp [h0, h3, hc, hS, hq] at h
    simp [h0, h3, hc, hP, hq]; exact h
  case case13 fuel g c i pend ms h0 h3 hc r n k r' hq hne hS ih =>
    have hP : P.idStart 34 = false := hA.1 34 false hS
    simp [h0, h3, hc, hS, hq, hne] at h
    simp [h0, h3, hc, hP, hq, hne]; exact ih res h
  case case14 fuel g c i pend ms h0 h3 hc d r hS h5 =>
    have hP : P.idStart d = false := hA.1 d false hS
    simp [h0, h3, hc, hS, h5] at h
    simp [h0, h3, hc, hP, h5]; exact h
  case case16 fuel g r i pend ms o hin h0 h3 h4 ih =>
    simp [hin] at h
    simp [ih (Sum.inl o) hin]; exact h
  case case18 fuel g c r i pend ms h0 h3 hc h8 h9 =>
    simp [h0, h3, hc, h8, h9] at h
    simp [h0, h3, hc, h8, h9]; exact h
  case case19 fuel g c r i pend ms h0 h3 hc h8 h9 ih =>
    have h9' : refused c = false := by simpa using h9
    simp [h0, h3, hc, h8, h9'] at h
    simp [h0, h3, hc, h8, h9']; exact ih res h
  all_goals simp_all

theorem readingAsked_total (P : Params) :
    ∀ (fuel : Nat) (g : Bool) (x : List Nat) (i : Nat) (pend : List Nat) (ms : List Mark),
      readingAsked P.asks fuel g x i pend ms = some (reading P fuel g x i pend ms) := by
  intro fuel g x i pend ms
  induction fuel, g, x, i, pend, ms using reading.induct (P := P)
  all_goals (rw [readingAsked.eq_def, reading.eq_def])
  case case7 fuel g c i pend ms h0 h3 hc =>
    simp [h0, h3, hc]
  case case8 fuel g c i pend ms h0 h3 hc d r h4 n r' hnt ih =>
    have hq : P.asks.idStart d = some true := by rw [← h4]; rfl
    simp [h0, h3, hc, h4, hq, nameTailAsked_total, hnt, ih]
  case case9 fuel g c i pend ms h0 h3 hc r hq h4 =>
    have h4' : P.idStart 34 = false := by simpa using h4
    have hs : P.asks.idStart 34 = some false := by rw [← h4']; rfl
    simp [h0, h3, hc, h4', hs, hq]
  case case10 fuel g c i pend ms h0 h3 hc r k r' h4 hq =>
    have h4' : P.idStart 34 = false := by simpa using h4
    have hs : P.asks.idStart 34 = some false := by rw [← h4']; rfl
    simp [h0, h3, hc, h4', hs, hq]
  case case11 fuel g c i pend ms h0 h3 hc r n k r' hq hne h4 ih =>
    have h4' : P.idStart 34 = false := by simpa using h4
    have hs : P.asks.idStart 34 = some false := by rw [← h4']; rfl
    simp [h0, h3, hc, h4', hs, hq, hne, ih]
  case case12 fuel g c i pend ms h0 h3 hc d r h4 h5 =>
    have h4' : P.idStart d = false := by simpa using h4
    have hs : P.asks.idStart d = some false := by rw [← h4']; rfl
    simp [h0, h3, hc, h4', hs, h5]
  case case15 fuel g c r i pend ms h0 h3 hc h8 h9 =>
    simp [h0, h3, hc, h8, h9]
  case case16 fuel g c r i pend ms h0 h3 hc h8 h9 ih =>
    have h9' : refused c = false := by simpa using h9
    simp [h0, h3, hc, h8, h9', ih]
  all_goals simp_all [Params.asks]

/-! ## The asked program and the entry point -/

section Named

variable (P : Params) (Q : Asks) (chars : List Nat)

theorem parseAsked_sound (o : Outcome) (h : parseAsked Q chars = some o) (hA : Agrees Q P) :
    parse P chars = o := by
  unfold parseAsked at h
  unfold parse
  split at h
  · simp at h
  · rename_i res hr
    simp at h
    rw [readingAsked_sound P Q hA _ _ _ _ _ _ res hr]
    exact h

theorem parseAsked_total : parseAsked P.asks chars = some (parse P chars) := by
  unfold parseAsked parse
  rw [readingAsked_total P]

-- a helper for parseRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    by_cases hk : k' = k
    · subst hk; simp [ask] at h; subst h; simp
    · simp [ask, hk] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem parseRun_sound (idStart idContinue : List (Nat × Bool)) (o : Outcome)
    (h : parseRun chars idStart idContinue = some o) (hC : Covers idStart idContinue P) :
    parse P chars = o := by
  unfold parseRun at h
  apply parseAsked_sound P _ chars o h
  constructor
  · intro c a hq; exact hC.1 c a (ask_mem idStart c a hq)
  · intro c a hq; exact hC.2 c a (ask_mem idContinue c a hq)

theorem special_false {c : Nat} (h : special c = false) :
    c ≠ 92 ∧ c ≠ 58 ∧ c ≠ 42 ∧ c ≠ 123 ∧ c ≠ 125 ∧ refused c = false := by
  simp [special, refused] at h
  simp [refused]
  omega

theorem reading_plain (P : Params) : ∀ (x : List Nat) (fuel i : Nat) (pend : List Nat) (ms : List Mark),
    x.length < fuel → (∀ c ∈ x, special c = false) →
    reading P fuel false x i pend ms = Sum.inr ([], i + x.length, flush (pend ++ x) ms) := by
  intro x
  induction x with
  | nil =>
    intro fuel i pend ms hl _
    cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel => rw [reading.eq_def]; simp
  | cons c r ih =>
    intro fuel i pend ms hl hs
    cases fuel with
    | zero => exact absurd hl (Nat.not_lt_zero _)
    | succ fuel =>
      obtain ⟨h92, h58, h42, h123, _, h9⟩ := special_false (hs c (by simp))
      rw [reading.eq_def]
      simp [h92, h58, h42, h123, h9]
      rw [ih fuel (i + 1) (pend ++ [c]) ms (by simp at hl; omega) (fun d hd => hs d (by simp [hd]))]
      simp [Nat.add_assoc, Nat.add_comm 1]

theorem plain_parsed (h : ∀ c ∈ chars, special c = false) :
    parse P chars = Outcome.parsed (if chars = [] then [] else [Mark.text chars]) := by
  unfold parse
  rw [reading_plain P chars (chars.length + 1) 0 [] [] (Nat.lt_succ_self _) h]
  simp [finish, flush]

end Named

/-! ## The two further theorems -/

theorem readingAsked_markerless (P : Params) (Q : Asks) :
    ∀ (fuel : Nat) (g : Bool) (x : List Nat) (i : Nat) (pend : List Nat) (ms : List Mark),
      (∀ c ∈ x, c ≠ 58 ∧ c ≠ 42) → x.length < fuel →
      readingAsked Q fuel g x i pend ms = some (reading P fuel g x i pend ms) := by
  intro fuel g x i pend ms
  induction fuel, g, x, i, pend, ms using reading.induct (P := P)
  case case7 fuel g c i pend ms h0 h3 hc =>
    intro hm _; have := hm c (by simp); omega
  case case8 fuel g c i pend ms h0 h3 hc d r h4 n r' hnt ih =>
    intro hm _; have := hm c (by simp); omega
  case case9 fuel g c i pend ms h0 h3 hc r hq h4 =>
    intro hm _; have := hm c (by simp); omega
  case case10 fuel g c i pend ms h0 h3 hc r k r' h4 hq =>
    intro hm _; have := hm c (by simp); omega
  case case11 fuel g c i pend ms h0 h3 hc r n k r' hq hne h4 ih =>
    intro hm _; have := hm c (by simp); omega
  case case12 fuel g c i pend ms h0 h3 hc d r h4 h5 =>
    intro hm _; have := hm c (by simp); omega
  case case13 fuel g r i pend ms o hin h0 h3 h4 ih =>
    intro hm hl
    rw [readingAsked.eq_def, reading.eq_def]
    simp [ih (fun d hd => hm d (by simp [hd])) (by simp at hl; omega), hin]
  case case14 fuel g r i pend ms r' i' ms' hin h0 h3 h4 ih1 ih2 =>
    intro hm hl
    have t1 := reading_sound P fuel true r (i + 1) [] (flush pend ms ++ [Mark.groupOpen]) (by simp at hl; omega)
    rw [hin] at t1
    obtain ⟨p, hp⟩ := reads_suffix t1 r' i' ms' rfl
    rw [readingAsked.eq_def, reading.eq_def]
    simp [ih1 (fun d hd => hm d (by simp [hd])) (by simp at hl; omega), hin]
    exact ih2 (fun d hd => hm d (by simp [hp, hd])) (by subst hp; simp at hl ⊢; omega)
  case case16 fuel g c r i pend ms h0 h3 hc h8 h9 ih =>
    intro hm hl
    have h9' : refused c = false := by simpa using h9
    rw [readingAsked.eq_def, reading.eq_def]
    simp [h0, h3, hc, h8, h9']
    exact ih (fun d hd => hm d (by simp [hd])) (by simp at hl; omega)
  case case15 fuel g c r i pend ms h0 h3 hc h8 h9 =>
    intro _ _
    rw [readingAsked.eq_def, reading.eq_def]
    simp [h0, h3, hc, h8, h9]
  case case6 fuel g i pend ms e r h0 ih =>
    intro hm hl
    rw [readingAsked.eq_def, reading.eq_def]
    simp
    exact ih (fun d hd => hm d (by simp [hd])) (by simp at hl; omega)
  all_goals (intro _ _; rw [readingAsked.eq_def, reading.eq_def]; try simp_all)

theorem markerless_asks_nothing (P : Params) (chars : List Nat) (h : 58 ∉ chars ∧ 42 ∉ chars) :
    parseRun chars [] [] = some (parse P chars) := by
  unfold parseRun parseAsked parse
  rw [readingAsked_markerless P _ _ _ _ _ _ _
    (fun c hc => ⟨fun e => h.1 (e ▸ hc), fun e => h.2 (e ▸ hc)⟩) (Nat.lt_succ_self _)]

theorem reads_inr {P : Params} {g : Bool} {x : List Nat} {i : Nat} {pend : List Nat} {ms : List Mark}
    {res : Sum Outcome (List Nat × Nat × List Mark)} (h : Reads P g x i pend ms res) :
    ∀ r' i' ms', res = Sum.inr (r', i', ms') → ∃ p, x = p ++ r' ∧ i' = i + p.length := by
  induction h with
  | groupEnd r i pend ms => intro r' i' ms' he; simp at he; exact ⟨[125], by simp [he.1], by simp [he.2.1]⟩
  | topEnd i pend ms => intro r' i' ms' he; simp at he; exact ⟨[], by simp [he.1], by simp [he.2.1]⟩
  | groupUnclosed => intro r' i' ms' he; simp at he
  | escapeLast => intro r' i' ms' he; simp at he
  | escape g c e r i pend ms res h0 h3 t ih =>
    intro r' i' ms' he; obtain ⟨p, hp, hi⟩ := ih r' i' ms' he
    exact ⟨c :: e :: p, by simp [hp], by simp [hi]; omega⟩
  | named g c d r n r1 i pend ms m res h0 h3 h4 hn hm t ih =>
    intro r' i' ms' he; obtain ⟨p, hp, hi⟩ := ih r' i' ms' he
    exact ⟨c :: d :: (n ++ p), by simp [idTail_suffix hn, hp], by simp [hi]; omega⟩
  | quoted g c d r n k r1 i pend ms m res h0 h3 h4 h5 hq hne hm t ih =>
    intro r' i' ms' he; obtain ⟨p, hp, hi⟩ := ih r' i' ms' he
    obtain ⟨q, hq', hk⟩ := quoted_suffix hq
    exact ⟨c :: d :: (q ++ p), by simp [hq', hp], by simp [hi, hk]; omega⟩
  | unclosedQuote => intro r' i' ms' he; simp at he
  | emptyQuoted => intro r' i' ms' he; simp at he
  | markerLast => intro r' i' ms' he; simp at he
  | noName => intro r' i' ms' he; simp at he
  | group g c r r1 i i1 pend ms ms1 res h0 h3 h4 h8 t1 t2 ih1 ih2 =>
    intro r' i' ms' he
    obtain ⟨p1, hp1, hi1⟩ := ih1 r1 i1 ms1 rfl
    obtain ⟨p2, hp2, hi2⟩ := ih2 r' i' ms' he
    exact ⟨c :: (p1 ++ p2), by simp [hp1, hp2], by simp [hi1, hi2]; omega⟩
  | groupRefused => intro r' i' ms' he; simp at he
  | refuse => intro r' i' ms' he; simp at he
  | text g c r i pend ms res h0 h3 h4 h8 h9 t ih =>
    intro r' i' ms' he; obtain ⟨p, hp, hi⟩ := ih r' i' ms' he
    exact ⟨c :: p, by simp [hp], by simp [hi]; omega⟩

/-- Where each refusal of the statement puts its index, read against the pattern. -/
def RefusalAt (chars : List Nat) : Outcome → Prop
  | Outcome.endAfterEscape n => n = chars.length
  | Outcome.unterminatedQuote n => chars[n]? = some 34
  | Outcome.missingName n =>
    ∃ m, n = m + 1 ∧ (chars[m]? = some 58 ∨ chars[m]? = some 42 ∨ chars[m]? = some 34)
  | Outcome.unexpected c n => chars[n]? = some c ∧ refused c = true
  | Outcome.unexpectedEnd n => n = chars.length
  | Outcome.parsed _ => True

theorem drop_step {chars p x : List Nat} {i : Nat} (h1 : chars.drop i = p ++ x)
    (h2 : i + (p ++ x).length = chars.length) :
    chars.drop (i + p.length) = x ∧ i + p.length + x.length = chars.length := by
  constructor
  · rw [← List.drop_drop, h1]; simp
  · simp at h2; omega

theorem drop_get {chars x : List Nat} {i : Nat} (h : chars.drop i = x) (j : Nat) : chars[i + j]? = x[j]? := by
  rw [← h]; simp

theorem quoted_empty {r : List Nat} {k : Nat} {r' : List Nat} (h : Quoted r [] k r') : k = 1 ∧ r = 34 :: r' := by
  cases h; exact ⟨rfl, rfl⟩

theorem reads_refusal {P : Params} {g : Bool} {x : List Nat} {i : Nat} {pend : List Nat} {ms : List Mark}
    {res : Sum Outcome (List Nat × Nat × List Mark)} (h : Reads P g x i pend ms res) :
    ∀ (o : Outcome) (chars : List Nat), res = Sum.inl o → chars.drop i = x → i + x.length = chars.length →
      RefusalAt chars o := by
  induction h with
  | groupEnd => intro o chars he; simp at he
  | topEnd => intro o chars he; simp at he
  | groupUnclosed i pend ms =>
    intro o chars he _ hl; simp at he; subst he; simp [RefusalAt]; simp at hl; omega
  | escapeLast g c i pend ms h0 h3 =>
    intro o chars he _ hl; simp at he; subst he; simp [RefusalAt]; simp at hl; omega
  | escape g c e r i pend ms res h0 h3 t ih =>
    intro o chars he hd hl
    have hs := drop_step (p := [c, e]) (x := r) hd hl
    exact ih o chars he hs.1 hs.2
  | named g c d r n r1 i pend ms m res h0 h3 h4 hn hm t ih =>
    intro o chars he hd hl
    have hx : c :: d :: r = (c :: d :: n) ++ r1 := by simp [idTail_suffix hn]
    rw [hx] at hd hl
    have hs := drop_step hd hl
    simp at hs
    exact ih o chars he (by rw [← hs.1]; congr 1; omega) (by omega)
  | quoted g c d r n k r1 i pend ms m res h0 h3 h4 h5 hq hne hm t ih =>
    intro o chars he hd hl
    obtain ⟨q, hq', hk⟩ := quoted_suffix hq
    have hx : c :: d :: r = (c :: d :: q) ++ r1 := by simp [hq']
    rw [hx] at hd hl
    have hs := drop_step hd hl
    simp at hs
    exact ih o chars he (by rw [← hs.1]; congr 1; omega) (by omega)
  | unclosedQuote g c d r i pend ms h0 h3 hc h4 h5 hq =>
    intro o chars he hd _; simp at he; subst he; subst h5
    simp only [RefusalAt]; rw [drop_get hd 1]; rfl
  | emptyQuoted g c d r k r' i pend ms h0 h3 hc h4 h5 hq =>
    intro o chars he hd _; simp at he; subst he; subst h5
    obtain ⟨rfl, rfl⟩ := quoted_empty hq
    simp only [RefusalAt]
    refine ⟨i + 2, rfl, Or.inr (Or.inr ?_)⟩
    rw [drop_get hd 2]; rfl
  | markerLast g c i pend ms h0 h3 hc =>
    intro o chars he hd _; simp at he; subst he
    simp only [RefusalAt]
    refine ⟨i, rfl, ?_⟩
    have := drop_get hd 0; simp at this; rw [this]
    rcases hc with rfl | rfl <;> simp
  | noName g c d r i pend ms h0 h3 hc h4 h5 =>
    intro o chars he hd _; simp at he; subst he
    simp only [RefusalAt]
    refine ⟨i, rfl, ?_⟩
    have := drop_get hd 0; simp at this; rw [this]
    rcases hc with rfl | rfl <;> simp
  | group g c r r1 i i1 pend ms ms1 res h0 h3 h4 h8 t1 t2 ih1 ih2 =>
    intro o chars he hd hl
    obtain ⟨p, hp, hi⟩ := reads_inr t1 r1 i1 ms1 rfl
    have hx : c :: r = (c :: p) ++ r1 := by simp [hp]
    rw [hx] at hd hl
    have hs := drop_step hd hl
    simp at hs
    exact ih2 o chars he (by rw [hi, ← hs.1]; congr 1; omega) (by omega)
  | groupRefused g c r i pend ms o' h0 h3 h4 h8 t1 ih1 =>
    intro o chars he hd hl
    have hs := drop_step (p := [c]) (x := r) hd hl
    exact ih1 o chars he hs.1 hs.2
  | refuse g c r i pend ms h0 h3 h4 h8 h9 =>
    intro o chars he hd _; simp at he; subst he
    simp only [RefusalAt]
    have := drop_get hd 0; simp at this
    exact ⟨this, h9⟩
  | text g c r i pend ms res h0 h3 h4 h8 h9 t ih =>
    intro o chars he hd hl
    have hs := drop_step (p := [c]) (x := r) hd hl
    exact ih o chars he hs.1 hs.2

theorem parse_refusalAt (P : Params) (chars : List Nat) : RefusalAt chars (parse P chars) := by
  have h := (parse_iff P chars (parse P chars)).1 rfl
  revert h
  generalize parse P chars = o
  intro h
  cases h with
  | refusal o h => exact reads_refusal h o chars rfl (by simp) (by simp)
  | returned r i ms h => simp [RefusalAt]

theorem refusal_index (P : Params) (chars : List Nat) (n : Nat) :
    (parse P chars = Outcome.endAfterEscape n → n = chars.length) ∧
    (parse P chars = Outcome.unterminatedQuote n → chars[n]? = some 34) ∧
    (parse P chars = Outcome.missingName n →
      ∃ m, n = m + 1 ∧ (chars[m]? = some 58 ∨ chars[m]? = some 42 ∨ chars[m]? = some 34)) ∧
    (∀ c, parse P chars = Outcome.unexpected c n → chars[n]? = some c ∧ refused c = true) ∧
    (parse P chars = Outcome.unexpectedEnd n → n = chars.length) := by
  have h := parse_refusalAt P chars
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro he; rw [he] at h; exact h
  · intro he; rw [he] at h; exact h
  · intro he; rw [he] at h; exact h
  · intro c he; rw [he] at h; exact h
  · intro he; rw [he] at h; exact h

end Assure.PathToRegexpParse
