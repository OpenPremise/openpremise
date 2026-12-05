/-
M-WERKZEUG-CHECKPW: Werkzeug `check_password_hash` (releases 3.1.9 and 3.1.8), the outcome of a password check for
each stored hash string and password, both of type str.

A str is a list of code points (`Text`), since a str may hold a lone surrogate. The five functions the cited lines
hand a decision to (the strict encoder, the integer parser, the two key derivations with their hex, the comparison)
are the fields of `Params`. `Checks` is written from the statement's clauses; `check` is written from the source's
control flow; `check_iff` joins them.
-/

namespace Assure.WerkzeugCheckPw

/-- A str as code points: each below 0x110000, surrogates allowed. -/
abbrev Text  := List Nat
abbrev Bytes := List UInt8
/-- An integer as plain data: (negative, magnitude). -/
abbrev SInt  := Bool × Nat
def toInt (x : SInt) : Int := if x.1 then -(Int.ofNat x.2) else Int.ofNat x.2

/-- `toInt`, stated apart from its definition: the pair (false, m) is the integer m. The Prop, the program and the
    table lookup all pass through `toInt`, so the join holds for any definition of it; these two theorems fix it. -/
theorem toInt_nonneg (m : Nat) : toInt (false, m) = Int.ofNat m := rfl

/-- `toInt`, stated apart from its definition: the pair (true, m) is the integer minus m. -/
theorem toInt_neg (m : Nat) : toInt (true, m) = -(Int.ofNat m) := rfl

/-- What the integer parser (`int` on a str) answers. -/
inductive IntAnswer where
  /-- the parser returned this integer -/
  | value (i : SInt)
  /-- the parser raised a ValueError, subclasses included -/
  | valueError
  /-- the parser raised an exception that is not a ValueError -/
  | otherError
  deriving Repr, DecidableEq

/-- The five parameters. `none` is the function raising. -/
structure Params where
  /-- the strict encoder, `str.encode()` -/
  utf8     : Text → Option Bytes
  /-- the integer parser, `int` on a str -/
  parseInt : Text → IntAnswer
  /-- `hashlib.scrypt(...).hex()`: password, salt, n, r, p, memory limit -/
  scrypt   : Bytes → Bytes → Int → Int → Int → Int → Option Text
  /-- `hashlib.pbkdf2_hmac(...).hex()`: hash name, password, salt, iterations -/
  pbkdf2   : Text → Bytes → Bytes → Int → Option Text
  /-- `hmac.compare_digest`: derived text, stored hash -/
  compare  : Text → Text → Option Bool

/-- The outcome of one check. -/
inductive Outcome where
  /-- clause 1: returns False -/
  | noSplit
  /-- clause 6: returns the comparison's answer -/
  | answer (b : Bool)
  /-- clause 2a: the encoder's exception -/
  | encodeError
  /-- clause 3: Werkzeug's own ValueError for the scrypt arguments -/
  | scryptArgsError
  /-- clause 4a: the integer parser's exception -/
  | parserError
  /-- clause 4: Werkzeug's own ValueError for the pbkdf2 arguments -/
  | pbkdf2ArgsError
  /-- clause 5: Werkzeug's own ValueError for an unknown method -/
  | unknownMethodError
  /-- clause 7: the key derivation's exception -/
  | deriveError
  /-- clause 6: the comparison's exception -/
  | compareError
  deriving Repr, DecidableEq

/-- What the caller of the real function is returned, when it is returned a value. -/
def returned : Outcome → Option Bool
  | .noSplit => some false
  | .answer b => some b
  | _ => none

/-- `scrypt` -/
def scryptName : Text := [115, 99, 114, 121, 112, 116]
/-- `pbkdf2` -/
def pbkdf2Name : Text := [112, 98, 107, 100, 102, 50]
/-- `sha256` -/
def sha256Name : Text := [115, 104, 97, 50, 53, 54]

/-! ## The two splits -/

/-- A split of `s` at its first two dollar signs (36): the method and the salt hold none, the hash keeps the rest. -/
def SplitsDollar (s m salt h : Text) : Prop :=
  s = m ++ [36] ++ salt ++ [36] ++ h ∧ 36 ∉ m ∧ 36 ∉ salt

/-- The part before the first `c`, and the part after it. -/
def breakAt (c : Nat) : Text → Option (Text × Text)
  | [] => none
  | x :: xs =>
    if x = c then some ([], xs)
    else match breakAt c xs with
      | none => none
      | some (a, b) => some (x :: a, b)

/-- `str.split("$", 2)` unpacked into three names: `none` when it yields fewer than three parts. -/
def splitDollar (s : Text) : Option (Text × Text × Text) :=
  match breakAt 36 s with
  | none => none
  | some (m, rest) =>
    match breakAt 36 rest with
    | none => none
    | some (salt, h) => some (m, salt, h)

theorem breakAt_eq_none (c : Nat) (s : Text) : breakAt c s = none ↔ c ∉ s := by
  induction s with
  | nil => simp [breakAt]
  | cons x xs ih =>
    by_cases hx : x = c
    · subst hx; simp [breakAt]
    · have hx' : c ≠ x := Ne.symm hx
      cases h : breakAt c xs with
      | none => simp [breakAt, hx, h, hx', ih.mp h]
      | some p =>
        have : c ∈ xs := Classical.byContradiction fun hn => by rw [ih.mpr hn] at h; cases h
        simp [breakAt, hx, h, this]

theorem breakAt_eq_some (c : Nat) (s a b : Text) :
    breakAt c s = some (a, b) ↔ (s = a ++ c :: b ∧ c ∉ a) := by
  induction s generalizing a b with
  | nil => simp [breakAt]
  | cons x xs ih =>
    by_cases hx : x = c
    · subst hx
      cases a with
      | nil => simp [breakAt]
      | cons y ys =>
        simp [breakAt]
        intro h1 _ h3
        exact absurd h1 h3
    · have hx' : c ≠ x := Ne.symm hx
      cases h : breakAt c xs with
      | none =>
        have hn := (breakAt_eq_none c xs).mp h
        cases a with
        | nil => simp [breakAt, hx, h]
        | cons y ys =>
          simp only [breakAt, hx, h]
          simp
          intro _ h2 _
          exact absurd (by rw [h2]; simp) hn
      | some p =>
        obtain ⟨a', b'⟩ := p
        have hp := (ih a' b').mp h
        cases a with
        | nil => simp [breakAt, hx, h]
        | cons y ys =>
          simp only [breakAt, hx, h]
          simp only [ite_false, Option.some.injEq, Prod.mk.injEq, List.cons.injEq, List.cons_append,
            List.mem_cons, not_or]
          constructor
          · rintro ⟨⟨rfl, rfl⟩, rfl⟩
            exact ⟨⟨rfl, hp.1⟩, hx', hp.2⟩
          · rintro ⟨⟨rfl, h1⟩, _, h3⟩
            have := (ih ys b).mpr ⟨h1, h3⟩
            rw [h] at this
            simp only [Option.some.injEq, Prod.mk.injEq] at this
            exact ⟨⟨rfl, this.1⟩, this.2⟩

theorem splitDollar_iff (s m salt h : Text) :
    splitDollar s = some (m, salt, h) ↔ SplitsDollar s m salt h := by
  unfold splitDollar SplitsDollar
  constructor
  · intro e
    split at e
    · cases e
    · rename_i m' rest h1
      split at e
      · cases e
      · rename_i salt' h' h2
        simp only [Option.some.injEq, Prod.mk.injEq] at e
        obtain ⟨rfl, rfl, rfl⟩ := e
        have a1 := (breakAt_eq_some _ _ _ _).mp h1
        have a2 := (breakAt_eq_some _ _ _ _).mp h2
        refine ⟨?_, a1.2, a2.2⟩
        rw [a1.1, a2.1]; simp
  · rintro ⟨e, h1, h2⟩
    have b1 : breakAt 36 s = some (m, salt ++ 36 :: h) :=
      (breakAt_eq_some _ _ _ _).mpr ⟨by rw [e]; simp, h1⟩
    have b2 : breakAt 36 (salt ++ 36 :: h) = some (salt, h) :=
      (breakAt_eq_some _ _ _ _).mpr ⟨rfl, h2⟩
    rw [b1]; simp only; rw [b2]

theorem count_eq_of_break (s a b : Text) (h : breakAt 36 s = some (a, b)) :
    s.count 36 = b.count 36 + 1 := by
  have ⟨e, ha⟩ := (breakAt_eq_some _ _ _ _).mp h
  rw [e, List.count_append, List.count_eq_zero.mpr ha, List.count_cons]
  simp

theorem splitDollar_eq_none_iff (s : Text) : splitDollar s = none ↔ s.count 36 < 2 := by
  unfold splitDollar
  split
  · rename_i h
    have := List.count_eq_zero.mpr ((breakAt_eq_none _ _).mp h)
    simp [this]
  · rename_i m rest h1
    rw [count_eq_of_break _ _ _ h1]
    split
    · rename_i h2
      have := List.count_eq_zero.mpr ((breakAt_eq_none _ _).mp h2)
      simp [this]
    · rename_i salt hh h2
      rw [count_eq_of_break _ _ _ h2]
      simp

/-- A split of `s` at every colon (58): the parts hold no colon and joined by colons they are `s`. -/
def SplitsColon (s : Text) (parts : List Text) : Prop :=
  parts ≠ [] ∧ (∀ p ∈ parts, 58 ∉ p) ∧ [58].intercalate parts = s

/-- `str.split(":")`. -/
def splitColon (s : Text) : List Text := s.splitOn 58

theorem splitOnPPrepend_no_sep (q : Nat → Bool) (s acc : List Nat) (hacc : ∀ x ∈ acc, q x = false) :
    ∀ part ∈ List.splitOnPPrepend q s acc, ∀ x ∈ part, q x = false := by
  induction s generalizing acc with
  | nil =>
    intro part hp x hx
    simp only [List.splitOnPPrepend, List.mem_singleton] at hp
    subst hp
    exact hacc x (List.mem_reverse.mp hx)
  | cons y ys ih =>
    intro part hp x hx
    simp only [List.splitOnPPrepend] at hp
    split at hp
    · rename_i hy
      simp only [List.mem_cons] at hp
      rcases hp with rfl | hp
      · exact hacc x (List.mem_reverse.mp hx)
      · exact ih [] (by simp) part hp x hx
    · rename_i hy
      refine ih (y :: acc) ?_ part hp x hx
      intro z hz
      simp only [List.mem_cons] at hz
      rcases hz with rfl | hz
      · simpa using hy
      · exact hacc z hz

theorem splitColon_no_sep (s : Text) : ∀ p ∈ splitColon s, 58 ∉ p := by
  intro p hp h58
  have := splitOnPPrepend_no_sep (fun x => x == 58) s [] (by simp) p hp 58 h58
  simp at this

theorem splitColon_iff (s : Text) (parts : List Text) : splitColon s = parts ↔ SplitsColon s parts := by
  unfold SplitsColon
  constructor
  · rintro rfl
    exact ⟨List.splitOn_ne_nil _ _, splitColon_no_sep s, List.intercalate_splitOn _⟩
  · rintro ⟨hne, hno, rfl⟩
    exact List.splitOn_intercalate 58 hno hne

theorem splitColon_ne_nil (s : Text) : splitColon s ≠ [] := List.splitOn_ne_nil _ _

/-! ## The program, from the source's control flow -/

/-- One answer of the integer parser inside `n, r, p = map(int, args)`: a ValueError is Werkzeug's own
scrypt-arguments error (the handler names ValueError); any other exception leaves unchanged. -/
def pullInt {α : Type} (parse : Text → IntAnswer) (a : Text) (k : Int → Except Outcome α) : Except Outcome α :=
  match parse a with
  | .value i => k (toInt i)
  | .valueError => .error .scryptArgsError
  | .otherError => .error .parserError

/-- `n, r, p = map(int, args)`: the first three items in order, and then one past the third. -/
def unpack3 (parse : Text → IntAnswer) : List Text → Except Outcome (Int × Int × Int)
  | a :: b :: c :: rest =>
    pullInt parse a fun n => pullInt parse b fun r => pullInt parse c fun p =>
      match rest with
      | [] => .ok (n, r, p)
      | d :: _ => pullInt parse d fun _ => .error .scryptArgsError
  | [a, b] => pullInt parse a fun _ => pullInt parse b fun _ => .error .scryptArgsError
  | [a] => pullInt parse a fun _ => .error .scryptArgsError
  | [] => .error .scryptArgsError

/-- A key derivation's answer: the text, or its exception. -/
def kdf (r : Option Text) : Except Outcome Text :=
  match r with
  | none => .error .deriveError
  | some t => .ok t

/-- The scrypt branch's `n`, `r`, `p`: the defaults when `args` is empty, else the unpacking. -/
def scryptInput (parse : Text → IntAnswer) (args : List Text) : Except Outcome (Int × Int × Int) :=
  if args.isEmpty then .ok (2 ^ 15, 8, 1) else unpack3 parse args

/-- The pbkdf2 branch's `hash_name` and `iterations`, by `len(args)`. -/
def pbkdf2Input (parse : Text → IntAnswer) (args : List Text) : Except Outcome (Text × Int) :=
  match args with
  | [] => .ok (sha256Name, 1000000)
  | [hn] => .ok (hn, 1000000)
  | [hn, it] =>
    match parse it with
    | .value i => .ok (hn, toInt i)
    | .valueError => .error .parserError
    | .otherError => .error .parserError
  | _ :: _ :: _ :: _ => .error .pbkdf2ArgsError

/-- The branch of `_hash_internal` on the method name, after both encodings returned. -/
def methodBranch (P : Params) (name : Text) (args : List Text) (saltB pwB : Bytes) : Except Outcome Text :=
  if name = scryptName then
    match scryptInput P.parseInt args with
    | .error o => .error o
    | .ok (n, r, p) => kdf (P.scrypt pwB saltB n r p (132 * n * r * p))
  else if name = pbkdf2Name then
    match pbkdf2Input P.parseInt args with
    | .error o => .error o
    | .ok (hn, it) => kdf (P.pbkdf2 hn pwB saltB it)
  else .error .unknownMethodError

/-- `_hash_internal(method, salt, password)[0]`. -/
def hashInternal (P : Params) (method salt password : Text) : Except Outcome Text :=
  match splitColon method with
  | [] => .error .unknownMethodError
  | name :: args =>
    match P.utf8 salt with
    | none => .error .encodeError
    | some saltB =>
      match P.utf8 password with
      | none => .error .encodeError
      | some pwB => methodBranch P name args saltB pwB

/-- `check_password_hash(pwhash, password)`. -/
def check (P : Params) (stored password : Text) : Outcome :=
  match splitDollar stored with
  | none => .noSplit
  | some (m, salt, h) =>
    match hashInternal P m salt password with
    | .error o => o
    | .ok t =>
      match P.compare t h with
      | none => .compareError
      | some b => .answer b

/-! ## The Prop, from the statement's clauses -/

/-- The answer is a value of the parser. -/
def IsValue (x : IntAnswer) : Prop := ∃ i, x = IntAnswer.value i

/-- `x` is the first answer in `l` that is not a value. -/
def FirstNonValue (l : List IntAnswer) (x : IntAnswer) : Prop :=
  ∃ pre post, l = pre ++ x :: post ∧ (∀ y ∈ pre, IsValue y) ∧ ¬ IsValue x

/-- Clause 3: the scrypt parameters, or the error the arguments give. The `otherError` constructor is the
Not established item on the integer parser: no str is known to make it raise anything but a ValueError. -/
inductive ScryptArgs (parse : Text → IntAnswer) : List Text → Except Outcome (Int × Int × Int) → Prop where
  /-- clause 3: no argument gives n = 2^15, r = 8, p = 1 -/
  | default : ScryptArgs parse [] (.ok (2 ^ 15, 8, 1))
  /-- clause 3: exactly three arguments, each answered by a value, are n, r and p -/
  | three (a b c : Text) (n r p : SInt) :
      parse a = .value n → parse b = .value r → parse c = .value p →
      ScryptArgs parse [a, b, c] (.ok (toInt n, toInt r, toInt p))
  /-- clause 3: any other count of arguments, the first four at most all answered by values -/
  | count (args : List Text) : args ≠ [] → args.length ≠ 3 →
      (∀ x ∈ args.take 4, IsValue (parse x)) → ScryptArgs parse args (.error .scryptArgsError)
  /-- clause 3: a ValueError among the first four answers, before any other non-value -/
  | valueError (args : List Text) : FirstNonValue ((args.take 4).map parse) .valueError →
      ScryptArgs parse args (.error .scryptArgsError)
  /-- Not established (the parser's third answer): another exception leaves unchanged -/
  | otherError (args : List Text) : FirstNonValue ((args.take 4).map parse) .otherError →
      ScryptArgs parse args (.error .parserError)

/-- Clause 4 and the first half of 4a: the pbkdf2 hash name and iteration count, or the error the arguments give. -/
inductive Pbkdf2Args (parse : Text → IntAnswer) : List Text → Except Outcome (Text × Int) → Prop where
  /-- clause 4: no argument, `sha256` and 1,000,000 -/
  | zero : Pbkdf2Args parse [] (.ok (sha256Name, 1000000))
  /-- clause 4: one argument, it and 1,000,000 -/
  | one (hn : Text) : Pbkdf2Args parse [hn] (.ok (hn, 1000000))
  /-- clause 4: two arguments, the first and the parser's reading of the second -/
  | two (hn it : Text) (i : SInt) : parse it = .value i → Pbkdf2Args parse [hn, it] (.ok (hn, toInt i))
  /-- clause 4a: two arguments, the parser raising (any class) -/
  | twoErr (hn it : Text) : ¬ IsValue (parse it) → Pbkdf2Args parse [hn, it] (.error .parserError)
  /-- clause 4: three or more -/
  | many (args : List Text) : 3 ≤ args.length → Pbkdf2Args parse args (.error .pbkdf2ArgsError)

/-- Clause 7: a key derivation's answer is the derived text, or the derivation error. -/
inductive Derived : Option Text → Except Outcome Text → Prop where
  /-- clause 6: the derived text -/
  | ok (t : Text) : Derived (some t) (.ok t)
  /-- clause 7: the derivation raised -/
  | raised : Derived none (.error .deriveError)

/-- Clauses 3 to 7: what the method name and the arguments give, once both encodings returned. -/
inductive Derives (P : Params) (name : Text) (args : List Text) (saltB pwB : Bytes) : Except Outcome Text → Prop where
  /-- clause 3: the scrypt arguments' error -/
  | scryptArgs (o : Outcome) : name = scryptName → ScryptArgs P.parseInt args (.error o) →
      Derives P name args saltB pwB (.error o)
  /-- clauses 3a and 7: the scrypt call with the memory limit 132 * n * r * p -/
  | scryptCall (n r p : Int) (res : Except Outcome Text) : name = scryptName →
      ScryptArgs P.parseInt args (.ok (n, r, p)) → Derived (P.scrypt pwB saltB n r p (132 * n * r * p)) res →
      Derives P name args saltB pwB res
  /-- clauses 4 and 4a: the pbkdf2 arguments' error or the parser's -/
  | pbkdf2Args (o : Outcome) : name = pbkdf2Name → Pbkdf2Args P.parseInt args (.error o) →
      Derives P name args saltB pwB (.error o)
  /-- clauses 4a and 7: the pbkdf2 call -/
  | pbkdf2Call (hn : Text) (it : Int) (res : Except Outcome Text) : name = pbkdf2Name →
      Pbkdf2Args P.parseInt args (.ok (hn, it)) → Derived (P.pbkdf2 hn pwB saltB it) res →
      Derives P name args saltB pwB res
  /-- clause 5: any other name -/
  | unknown : name ≠ scryptName → name ≠ pbkdf2Name → Derives P name args saltB pwB (.error .unknownMethodError)

/-- Clauses 1 to 7: the outcome of a check. -/
inductive Checks (P : Params) (stored password : Text) : Outcome → Prop where
  /-- clause 1: fewer than two dollar signs gives false -/
  | noSplit : stored.count 36 < 2 → Checks P stored password .noSplit
  /-- clauses 1, 2 and 2a: the salt's encoding raised -/
  | saltEncode (m salt h name : Text) (args : List Text) : SplitsDollar stored m salt h →
      SplitsColon m (name :: args) → P.utf8 salt = none → Checks P stored password .encodeError
  /-- clauses 1, 2 and 2a: the password's encoding raised -/
  | passwordEncode (m salt h name : Text) (args : List Text) (saltB : Bytes) : SplitsDollar stored m salt h →
      SplitsColon m (name :: args) → P.utf8 salt = some saltB → P.utf8 password = none →
      Checks P stored password .encodeError
  /-- clauses 3 to 5 and 7: the method's error -/
  | early (m salt h name : Text) (args : List Text) (saltB pwB : Bytes) (o : Outcome) :
      SplitsDollar stored m salt h → SplitsColon m (name :: args) → P.utf8 salt = some saltB →
      P.utf8 password = some pwB → Derives P name args saltB pwB (.error o) → Checks P stored password o
  /-- clause 6: the comparison's answer on the derived text and the stored hash -/
  | compared (m salt h name : Text) (args : List Text) (saltB pwB : Bytes) (t : Text) (b : Bool) :
      SplitsDollar stored m salt h → SplitsColon m (name :: args) → P.utf8 salt = some saltB →
      P.utf8 password = some pwB → Derives P name args saltB pwB (.ok t) → P.compare t h = some b →
      Checks P stored password (.answer b)
  /-- clause 6: the comparison raised -/
  | compareRaised (m salt h name : Text) (args : List Text) (saltB pwB : Bytes) (t : Text) :
      SplitsDollar stored m salt h → SplitsColon m (name :: args) → P.utf8 salt = some saltB →
      P.utf8 password = some pwB → Derives P name args saltB pwB (.ok t) → P.compare t h = none →
      Checks P stored password .compareError

/-! ## The entry point over tables -/

/-- The value of the first row whose key matches, or the default. -/
def lookupBy {κ β : Type} (hit : κ → Bool) (d : β) : List (κ × β) → β
  | [] => d
  | (k, v) :: rest => if hit k then v else lookupBy hit d rest

/-- The parameters read from finite tables; an absent key takes the raising answer. -/
def tableParams
    (utf8T    : List (Text × Option Bytes))
    (intT     : List (Text × IntAnswer))
    (scryptT  : List ((Bytes × Bytes × SInt × SInt × SInt × SInt) × Option Text))
    (pbkdf2T  : List ((Text × Bytes × Bytes × SInt) × Option Text))
    (compareT : List ((Text × Text) × Option Bool)) : Params where
  utf8 t := lookupBy (fun k => decide (k = t)) none utf8T
  parseInt t := lookupBy (fun k => decide (k = t)) IntAnswer.otherError intT
  scrypt pw salt n r p mx := lookupBy (fun k => decide (k.1 = pw ∧ k.2.1 = salt ∧ toInt k.2.2.1 = n ∧
    toInt k.2.2.2.1 = r ∧ toInt k.2.2.2.2.1 = p ∧ toInt k.2.2.2.2.2 = mx)) none scryptT
  pbkdf2 hn pw salt it := lookupBy (fun k => decide (k.1 = hn ∧ k.2.1 = pw ∧ k.2.2.1 = salt ∧
    toInt k.2.2.2 = it)) none pbkdf2T
  compare a b := lookupBy (fun k => decide (k.1 = a ∧ k.2 = b)) none compareT

/-- `check` with each parameter read from its table. -/
def checkTable
    (utf8T    : List (Text × Option Bytes))
    (intT     : List (Text × IntAnswer))
    (scryptT  : List ((Bytes × Bytes × SInt × SInt × SInt × SInt) × Option Text))
    (pbkdf2T  : List ((Text × Bytes × Bytes × SInt) × Option Text))
    (compareT : List ((Text × Text) × Option Bool))
    (stored password : Text) : Outcome :=
  check (tableParams utf8T intT scryptT pbkdf2T compareT) stored password

/-! ## Theorems over `check` alone -/

theorem methodBranch_limit (P : Params) (scrypt' : Bytes → Bytes → Int → Int → Int → Int → Option Text)
    (h : ∀ pw salt n r p, P.scrypt pw salt n r p (132 * n * r * p) = scrypt' pw salt n r p (132 * n * r * p))
    (name : Text) (args : List Text) (saltB pwB : Bytes) :
    methodBranch P name args saltB pwB = methodBranch { P with scrypt := scrypt' } name args saltB pwB := by
  unfold methodBranch
  split
  · split <;> simp_all
  · rfl

theorem hashInternal_limit (P : Params) (scrypt' : Bytes → Bytes → Int → Int → Int → Int → Option Text)
    (h : ∀ pw salt n r p, P.scrypt pw salt n r p (132 * n * r * p) = scrypt' pw salt n r p (132 * n * r * p))
    (m salt password : Text) :
    hashInternal P m salt password = hashInternal { P with scrypt := scrypt' } m salt password := by
  simp only [hashInternal]
  cases splitColon m with
  | nil => rfl
  | cons name args =>
    cases P.utf8 salt with
    | none => rfl
    | some sb =>
      cases P.utf8 password with
      | none => rfl
      | some pb => exact methodBranch_limit P scrypt' h name args sb pb

theorem scrypt_limit (P : Params) (scrypt' : Bytes → Bytes → Int → Int → Int → Int → Option Text)
    (h : ∀ pw salt n r p, P.scrypt pw salt n r p (132 * n * r * p) = scrypt' pw salt n r p (132 * n * r * p))
    (stored password : Text) :
    check P stored password = check { P with scrypt := scrypt' } stored password := by
  unfold check
  cases splitDollar stored with
  | none => rfl
  | some x =>
    obtain ⟨m, salt, hh⟩ := x
    simp only
    rw [hashInternal_limit P scrypt' h]

theorem unknown_method_not_false (P : Params) (stored password m salt h name : Text) (args : List Text)
    (hs : splitDollar stored = some (m, salt, h)) (hc : splitColon m = name :: args)
    (h1 : name ≠ scryptName) (h2 : name ≠ pbkdf2Name) :
    check P stored password =
      if (P.utf8 salt).isSome && (P.utf8 password).isSome then Outcome.unknownMethodError
      else Outcome.encodeError := by
  simp only [check, hs, hashInternal, hc]
  cases P.utf8 salt <;> cases P.utf8 password <;> simp [methodBranch, h1, h2]

theorem pullInt_ne {α : Type} (parse : Text → IntAnswer) (a : Text) (k : Int → Except Outcome α)
    (hk : ∀ i, k i ≠ .error .noSplit) : pullInt parse a k ≠ .error .noSplit := by
  unfold pullInt
  split
  · exact hk _
  · simp
  · simp

theorem unpack3_ne (parse : Text → IntAnswer) (args : List Text) : unpack3 parse args ≠ .error .noSplit := by
  rcases args with _ | ⟨a, _ | ⟨b, _ | ⟨c, _ | ⟨d, rest⟩⟩⟩⟩ <;> simp only [unpack3] <;>
    repeat (first | (apply pullInt_ne; intro _) | simp)

theorem kdf_ne (r : Option Text) : kdf r ≠ .error .noSplit := by
  cases r <;> simp [kdf]

theorem methodBranch_ne (P : Params) (name : Text) (args : List Text) (saltB pwB : Bytes) :
    methodBranch P name args saltB pwB ≠ .error .noSplit := by
  unfold methodBranch
  split
  · have := unpack3_ne P.parseInt args
    split
    · rename_i o ho
      intro e
      cases e
      unfold scryptInput at ho
      split at ho
      · cases ho
      · exact this ho
    · exact kdf_ne _
  · split
    · split
      · rename_i o ho
        intro e
        cases e
        unfold pbkdf2Input at ho
        split at ho <;> (try split at ho) <;> cases ho
      · exact kdf_ne _
    · simp

theorem hashInternal_ne (P : Params) (m salt password : Text) :
    hashInternal P m salt password ≠ .error .noSplit := by
  unfold hashInternal
  split
  · simp
  · split
    · simp
    · split
      · simp
      · exact methodBranch_ne _ _ _ _ _

theorem check_ne_noSplit (P : Params) (stored password m salt h : Text)
    (hs : splitDollar stored = some (m, salt, h)) : check P stored password ≠ .noSplit := by
  simp only [check, hs]
  split
  · rename_i o ho
    intro e; subst e
    exact hashInternal_ne _ _ _ _ ho
  · split <;> simp

theorem false_iff (P : Params) (stored password : Text) :
    check P stored password = Outcome.noSplit ↔ stored.count 36 < 2 := by
  rw [← splitDollar_eq_none_iff]
  cases hs : splitDollar stored with
  | none => simp [check, hs]
  | some x =>
    obtain ⟨m, salt, h⟩ := x
    simp only [reduceCtorEq, iff_false]
    exact check_ne_noSplit P stored password m salt h hs

theorem returned_false_iff (P : Params) (stored password : Text) :
    returned (check P stored password) = some false ↔
      (stored.count 36 < 2 ∨ check P stored password = Outcome.answer false) := by
  rw [← false_iff P stored password]
  cases check P stored password <;> simp [returned]

/-! ## The join -/

/-- The first answer that is not a value (a proof device for `FirstNonValue`). -/
def firstBad : List IntAnswer → Option IntAnswer
  | [] => none
  | .value _ :: l => firstBad l
  | .valueError :: _ => some .valueError
  | .otherError :: _ => some .otherError

theorem firstNonValue_iff (l : List IntAnswer) (x : IntAnswer) :
    FirstNonValue l x ↔ firstBad l = some x := by
  induction l with
  | nil => simp [FirstNonValue, firstBad]
  | cons y l ih =>
    constructor
    · rintro ⟨pre, post, e, hpre, hx⟩
      cases pre with
      | nil =>
        simp only [List.nil_append, List.cons.injEq] at e
        obtain ⟨rfl, rfl⟩ := e
        cases y with
        | value i => exact absurd ⟨i, rfl⟩ hx
        | valueError => rfl
        | otherError => rfl
      | cons z pre' =>
        simp only [List.cons_append, List.cons.injEq] at e
        obtain ⟨rfl, rfl⟩ := e
        obtain ⟨i, hi⟩ := hpre y (by simp)
        subst hi
        simp only [firstBad]
        exact ih.mp ⟨pre', post, rfl, fun w hw => hpre w (by simp [hw]), hx⟩
    · intro h
      cases y with
      | value i =>
        simp only [firstBad] at h
        obtain ⟨pre, post, e, hpre, hx⟩ := ih.mpr h
        refine ⟨.value i :: pre, post, by simp [e], ?_, hx⟩
        intro w hw
        simp only [List.mem_cons] at hw
        rcases hw with rfl | hw
        · exact ⟨i, rfl⟩
        · exact hpre w hw
      | valueError =>
        simp only [firstBad, Option.some.injEq] at h
        subst h
        exact ⟨[], l, rfl, by simp, by simp [IsValue]⟩
      | otherError =>
        simp only [firstBad, Option.some.injEq] at h
        subst h
        exact ⟨[], l, rfl, by simp, by simp [IsValue]⟩

theorem firstBad_none (l : List IntAnswer) : firstBad l = none ↔ ∀ y ∈ l, IsValue y := by
  induction l with
  | nil => simp [firstBad]
  | cons y l ih =>
    cases y with
    | value i =>
      simp only [firstBad, ih, List.mem_cons, forall_eq_or_imp]
      exact ⟨fun h => ⟨⟨i, rfl⟩, h⟩, fun h => h.2⟩
    | valueError => simp [firstBad, IsValue]
    | otherError => simp [firstBad, IsValue]

theorem scryptInput_bad (parse : Text → IntAnswer) (args : List Text) (x : IntAnswer) (hne : args ≠ [])
    (h : firstBad ((args.take 4).map parse) = some x) :
    scryptInput parse args = .error (if x = .valueError then .scryptArgsError else .parserError) := by
  rcases args with _ | ⟨a, _ | ⟨b, _ | ⟨c, _ | ⟨d, rest⟩⟩⟩⟩
  · exact absurd rfl hne
  · cases x <;> cases ha : parse a <;> simp_all [firstBad, scryptInput, unpack3, pullInt]
  · cases x <;> cases ha : parse a <;> cases hb : parse b <;> simp_all [firstBad, scryptInput, unpack3, pullInt]
  · cases x <;> cases ha : parse a <;> cases hb : parse b <;> cases hc : parse c <;>
      simp_all [firstBad, scryptInput, unpack3, pullInt]
  · cases x <;> cases ha : parse a <;> cases hb : parse b <;> cases hc : parse c <;> cases hd : parse d <;>
      simp_all [firstBad, scryptInput, unpack3, pullInt]

theorem scryptInput_count (parse : Text → IntAnswer) (args : List Text) (hne : args ≠ [])
    (hl : args.length ≠ 3) (h : firstBad ((args.take 4).map parse) = none) :
    scryptInput parse args = .error .scryptArgsError := by
  rcases args with _ | ⟨a, _ | ⟨b, _ | ⟨c, _ | ⟨d, rest⟩⟩⟩⟩
  · exact absurd rfl hne
  · cases ha : parse a <;> simp_all [firstBad, scryptInput, unpack3, pullInt]
  · cases ha : parse a <;> cases hb : parse b <;> simp_all [firstBad, scryptInput, unpack3, pullInt]
  · simp at hl
  · cases ha : parse a <;> cases hb : parse b <;> cases hc : parse c <;> cases hd : parse d <;>
      simp_all [firstBad, scryptInput, unpack3, pullInt]

theorem firstBad_not_value (l : List IntAnswer) (x : IntAnswer) (h : firstBad l = some x) : ¬ IsValue x := by
  obtain ⟨_, _, _, _, hx⟩ := (firstNonValue_iff l x).mpr h
  exact hx

theorem scryptInput_sound (parse : Text → IntAnswer) (args : List Text) :
    ScryptArgs parse args (scryptInput parse args) := by
  by_cases hne : args = []
  · subst hne
    exact ScryptArgs.default
  · cases hfb : firstBad ((args.take 4).map parse) with
    | some x =>
      rw [scryptInput_bad parse args x hne hfb]
      have hx := firstBad_not_value _ _ hfb
      cases x with
      | value i => exact absurd ⟨i, rfl⟩ hx
      | valueError => exact ScryptArgs.valueError _ ((firstNonValue_iff _ _).mpr hfb)
      | otherError => exact ScryptArgs.otherError _ ((firstNonValue_iff _ _).mpr hfb)
    | none =>
      have hall := (firstBad_none _).mp hfb
      by_cases hl : args.length = 3
      · rcases args with _ | ⟨a, _ | ⟨b, _ | ⟨c, _ | ⟨d, rest⟩⟩⟩⟩ <;> simp at hl
        obtain ⟨n, hn⟩ := hall (parse a) (by simp)
        obtain ⟨r, hr⟩ := hall (parse b) (by simp)
        obtain ⟨p, hp⟩ := hall (parse c) (by simp)
        have : scryptInput parse [a, b, c] = .ok (toInt n, toInt r, toInt p) := by
          simp [scryptInput, unpack3, pullInt, hn, hr, hp]
        rw [this]
        exact ScryptArgs.three a b c n r p hn hr hp
      · rw [scryptInput_count parse args hne hl hfb]
        exact ScryptArgs.count args hne hl fun x hx => hall _ (List.mem_map_of_mem hx)

theorem scryptInput_complete (parse : Text → IntAnswer) (args : List Text) (r : Except Outcome (Int × Int × Int))
    (h : ScryptArgs parse args r) : scryptInput parse args = r := by
  cases h with
  | default => simp [scryptInput]
  | three a b c n r p hn hr hp => simp [scryptInput, unpack3, pullInt, hn, hr, hp]
  | count args hne hl hall =>
    exact scryptInput_count parse args hne hl
      ((firstBad_none _).mpr fun y hy => by
        obtain ⟨x, hx, rfl⟩ := List.mem_map.mp hy
        exact hall x hx)
  | valueError args hf =>
    have hne : args ≠ [] := by rintro rfl; obtain ⟨pre, post, e, _⟩ := hf; simp at e
    rw [scryptInput_bad parse args _ hne ((firstNonValue_iff _ _).mp hf)]
    simp
  | otherError args hf =>
    have hne : args ≠ [] := by rintro rfl; obtain ⟨pre, post, e, _⟩ := hf; simp at e
    rw [scryptInput_bad parse args _ hne ((firstNonValue_iff _ _).mp hf)]
    simp

theorem scryptInput_iff (parse : Text → IntAnswer) (args : List Text) (r : Except Outcome (Int × Int × Int)) :
    scryptInput parse args = r ↔ ScryptArgs parse args r :=
  ⟨fun e => e ▸ scryptInput_sound parse args, scryptInput_complete parse args r⟩

theorem pbkdf2Input_sound (parse : Text → IntAnswer) (args : List Text) :
    Pbkdf2Args parse args (pbkdf2Input parse args) := by
  rcases args with _ | ⟨hn, _ | ⟨it, _ | ⟨c, rest⟩⟩⟩
  · exact Pbkdf2Args.zero
  · exact Pbkdf2Args.one hn
  · cases h : parse it with
    | value i => simp only [pbkdf2Input, h]; exact Pbkdf2Args.two hn it i h
    | valueError => simp only [pbkdf2Input, h]; exact Pbkdf2Args.twoErr hn it (by simp [IsValue, h])
    | otherError => simp only [pbkdf2Input, h]; exact Pbkdf2Args.twoErr hn it (by simp [IsValue, h])
  · exact Pbkdf2Args.many _ (by simp)

theorem pbkdf2Input_complete (parse : Text → IntAnswer) (args : List Text) (r : Except Outcome (Text × Int))
    (h : Pbkdf2Args parse args r) : pbkdf2Input parse args = r := by
  cases h with
  | zero => rfl
  | one hn => rfl
  | two hn it i hi => simp [pbkdf2Input, hi]
  | twoErr hn it hi =>
    cases h : parse it with
    | value i => exact absurd ⟨i, h⟩ hi
    | valueError => simp [pbkdf2Input, h]
    | otherError => simp [pbkdf2Input, h]
  | many args hl =>
    rcases args with _ | ⟨hn, _ | ⟨it, _ | ⟨c, rest⟩⟩⟩
    · simp at hl
    · simp at hl
    · simp at hl
    · rfl

theorem pbkdf2Input_iff (parse : Text → IntAnswer) (args : List Text) (r : Except Outcome (Text × Int)) :
    pbkdf2Input parse args = r ↔ Pbkdf2Args parse args r :=
  ⟨fun e => e ▸ pbkdf2Input_sound parse args, pbkdf2Input_complete parse args r⟩

theorem kdf_iff (x : Option Text) (r : Except Outcome Text) : kdf x = r ↔ Derived x r := by
  cases x with
  | none =>
    constructor
    · rintro rfl; exact Derived.raised
    · intro h; cases h; rfl
  | some t =>
    constructor
    · rintro rfl; exact Derived.ok t
    · intro h; cases h; rfl

theorem scryptName_ne_pbkdf2Name : scryptName ≠ pbkdf2Name := by
  simp [scryptName, pbkdf2Name]

theorem methodBranch_sound (P : Params) (name : Text) (args : List Text) (saltB pwB : Bytes) :
    Derives P name args saltB pwB (methodBranch P name args saltB pwB) := by
  unfold methodBranch
  split
  · rename_i hn
    have hs := scryptInput_sound P.parseInt args
    cases hq : scryptInput P.parseInt args with
    | error o =>
      rw [hq] at hs
      exact Derives.scryptArgs o hn hs
    | ok v =>
      obtain ⟨n, r, p⟩ := v
      rw [hq] at hs
      exact Derives.scryptCall n r p _ hn hs ((kdf_iff _ _).mp rfl)
  · split
    · rename_i _ hn
      have hs := pbkdf2Input_sound P.parseInt args
      cases hq : pbkdf2Input P.parseInt args with
      | error o =>
        rw [hq] at hs
        exact Derives.pbkdf2Args o hn hs
      | ok v =>
        obtain ⟨hn', it⟩ := v
        rw [hq] at hs
        exact Derives.pbkdf2Call hn' it _ hn hs ((kdf_iff _ _).mp rfl)
    · rename_i h1 h2
      exact Derives.unknown h1 h2

theorem methodBranch_complete (P : Params) (name : Text) (args : List Text) (saltB pwB : Bytes)
    (res : Except Outcome Text) (h : Derives P name args saltB pwB res) :
    methodBranch P name args saltB pwB = res := by
  have hne : pbkdf2Name ≠ scryptName := Ne.symm scryptName_ne_pbkdf2Name
  cases h with
  | scryptArgs o hn hs =>
    subst hn
    simp only [methodBranch, ↓reduceIte, (scryptInput_iff _ _ _).mpr hs]
  | scryptCall n r p res hn hs hd =>
    subst hn
    simp only [methodBranch, ↓reduceIte, (scryptInput_iff _ _ _).mpr hs]
    exact (kdf_iff _ _).mpr hd
  | pbkdf2Args o hn hs =>
    subst hn
    simp only [methodBranch, hne, ↓reduceIte, (pbkdf2Input_iff _ _ _).mpr hs]
  | pbkdf2Call hn' it res hn hs hd =>
    subst hn
    simp only [methodBranch, hne, ↓reduceIte, (pbkdf2Input_iff _ _ _).mpr hs]
    exact (kdf_iff _ _).mpr hd
  | unknown h1 h2 =>
    simp only [methodBranch, h1, h2, ↓reduceIte]

theorem check_sound (P : Params) (stored password : Text) : Checks P stored password (check P stored password) := by
  cases hs : splitDollar stored with
  | none =>
    simp only [check, hs]
    exact Checks.noSplit ((splitDollar_eq_none_iff _).mp hs)
  | some x =>
    obtain ⟨m, salt, h⟩ := x
    have hS := (splitDollar_iff _ _ _ _).mp hs
    cases hc : splitColon m with
    | nil => exact absurd hc (splitColon_ne_nil m)
    | cons name args =>
      have hC := (splitColon_iff _ _).mp hc
      cases hu : P.utf8 salt with
      | none =>
        simp only [check, hs, hashInternal, hc, hu]
        exact Checks.saltEncode m salt h name args hS hC hu
      | some sb =>
        cases hp : P.utf8 password with
        | none =>
          simp only [check, hs, hashInternal, hc, hu, hp]
          exact Checks.passwordEncode m salt h name args sb hS hC hu hp
        | some pb =>
          have hD := methodBranch_sound P name args sb pb
          cases hm : methodBranch P name args sb pb with
          | error o =>
            rw [hm] at hD
            simp only [check, hs, hashInternal, hc, hu, hp, hm]
            exact Checks.early m salt h name args sb pb o hS hC hu hp hD
          | ok t =>
            rw [hm] at hD
            cases hk : P.compare t h with
            | none =>
              simp only [check, hs, hashInternal, hc, hu, hp, hm, hk]
              exact Checks.compareRaised m salt h name args sb pb t hS hC hu hp hD hk
            | some b =>
              simp only [check, hs, hashInternal, hc, hu, hp, hm, hk]
              exact Checks.compared m salt h name args sb pb t b hS hC hu hp hD hk

theorem check_complete (P : Params) (stored password : Text) (o : Outcome) (h : Checks P stored password o) :
    check P stored password = o := by
  cases h with
  | noSplit hc =>
    simp [check, (splitDollar_eq_none_iff _).mpr hc]
  | saltEncode m salt h name args hS hC hu =>
    simp only [check, (splitDollar_iff _ _ _ _).mpr hS, hashInternal, (splitColon_iff _ _).mpr hC, hu]
  | passwordEncode m salt h name args sb hS hC hu hp =>
    simp only [check, (splitDollar_iff _ _ _ _).mpr hS, hashInternal, (splitColon_iff _ _).mpr hC, hu, hp]
  | early m salt h name args sb pb o hS hC hu hp hD =>
    simp only [check, (splitDollar_iff _ _ _ _).mpr hS, hashInternal, (splitColon_iff _ _).mpr hC, hu, hp,
      methodBranch_complete P name args sb pb _ hD]
  | compared m salt h name args sb pb t b hS hC hu hp hD hk =>
    simp only [check, (splitDollar_iff _ _ _ _).mpr hS, hashInternal, (splitColon_iff _ _).mpr hC, hu, hp,
      methodBranch_complete P name args sb pb _ hD, hk]
  | compareRaised m salt h name args sb pb t hS hC hu hp hD hk =>
    simp only [check, (splitDollar_iff _ _ _ _).mpr hS, hashInternal, (splitColon_iff _ _).mpr hC, hu, hp,
      methodBranch_complete P name args sb pb _ hD, hk]

theorem check_iff (P : Params) (stored password : Text) (o : Outcome) :
    check P stored password = o ↔ Checks P stored password o :=
  ⟨fun e => e ▸ check_sound P stored password, check_complete P stored password o⟩

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The stored value and the password are each at most 1024 code points, each below
    1114112 (a lone surrogate is inside the domain). -/
def inDomain (stored password : Text) : Bool :=
  decide (stored.length ≤ 1024) && stored.all (fun c => decide (c < 1114112)) &&
  decide (password.length ≤ 1024) && password.all (fun c => decide (c < 1114112))

end Assure.WerkzeugCheckPw
