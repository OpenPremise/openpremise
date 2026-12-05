/-
M-GOOGLE-AUTH-JWT-WINDOW: google-auth 2.62.0, the time window of `google.auth.jwt.decode`, that is the
module-private function `_verify_iat_and_exp` of `google/auth/jwt.py` on a decoded payload: one reading of the
clock, the two presence tests, the arithmetic with the caller's clock skew, and the two comparisons.

A claim is taken by its Python kind (`Claim`). The one parameter is the clock's reading (`Params.now`).
`VerifiesIatAndExp` is written from the statement's clauses; `verifyIatAndExp` is written from the source's control
flow; `verifyIatAndExp_iff` joins them.
-/

namespace Assure.GoogleAuthJwtWindow

/-- A numeric claim by its Python kind. -/
inductive Num where
  | int (n : Int)      -- an int that is not a bool
  | bool (b : Bool)    -- True or False
  deriving Repr, DecidableEq

/-- One claim of the decoded payload by its Python kind. -/
inductive Claim where
  | absent             -- the key is not in the payload
  | num (v : Num)      -- present: an int or a bool
  | other              -- present and not a number: a str, None, a list or a dict
  deriving Repr, DecidableEq

/-- Which of the two claims. -/
inductive Key where
  | iat                -- issued at
  | exp                -- expiry
  deriving Repr, DecidableEq

/-- Clause 4: the integer the interpreter's subtraction and addition read from a numeric claim. -/
def Num.val : Num → Int
  | Num.int n => n
  | Num.bool true => 1
  | Num.bool false => 0

structure Params where
  now : Int            -- the one clock reading, in whole seconds
  deriving Repr, DecidableEq

structure Asks where
  now : Option Int     -- the reading, or none where it was not recorded
  deriving Repr, DecidableEq

inductive Outcome where
  | missing (key : Key)                 -- clauses 2 and 3: MalformedError naming that key
  | arithmeticRaised (key : Key)        -- clauses 5 and 7: TypeError from the arithmetic on that claim
  | tooEarly (now : Int) (iat : Num)    -- clause 6: the message shows the reading, then the claim as given
  | expired (latest now : Int)          -- clause 8: the message shows exp plus the skew, then the reading
  | returned                            -- clause 9
  deriving Repr, DecidableEq

/-! ## The program, from lines 204-231 in their order -/

/-- The claim the payload holds under a key: the membership test of line 208 and the subscripts of lines 214 and
    226 read the same member. -/
def claimAt (iat exp : Claim) : Key → Claim
  | Key.iat => iat
  | Key.exp => exp

/-- The loop of lines 207-211: the first key of the list that is not in the payload, if any. -/
def firstAbsent (iat exp : Claim) : List Key → Option Key
  | [] => none
  | k :: ks =>
    match claimAt iat exp k with
    | Claim.absent => some k
    | _ => firstAbsent iat exp ks

/-- The program: the presence loop over the keys in the order iat, exp; then the issued-at claim's subtraction and
    the first comparison; then the expiry claim's addition and the second comparison; then the return. -/
def verifyIatAndExp (P : Params) (iat exp : Claim) (skew : Int) : Outcome :=
  match firstAbsent iat exp [Key.iat, Key.exp] with
  | some k => Outcome.missing k
  | none =>
    match iat with
    | Claim.num i =>
      let earliest := i.val - skew
      if P.now < earliest then Outcome.tooEarly P.now i
      else
        match exp with
        | Claim.num e =>
          let latest := e.val + skew
          if latest < P.now then Outcome.expired latest P.now
          else Outcome.returned
        | _ => Outcome.arithmeticRaised Key.exp
    | _ => Outcome.arithmeticRaised Key.iat

/-! ## The Prop, from the statement's clauses -/

/-- How the interpreter's subtraction and addition count a numeric claim beside an int. -/
inductive Reads : Num → Int → Prop where
  /-- Clause 4: an int claim counts as itself. -/
  | ofInt (n : Int) : Reads (Num.int n) n
  /-- Clause 4: a bool claim of True counts as 1. -/
  | ofTrue : Reads (Num.bool true) 1
  /-- Clause 4: a bool claim of False counts as 0. -/
  | ofFalse : Reads (Num.bool false) 0

/-- The outcomes of a call, one case per exit, each with its own test and the passing of every earlier test. -/
inductive VerifiesIatAndExp (P : Params) (iat exp : Claim) (skew : Int) : Outcome → Prop where
  /-- Clause 2: the key iat is not in the payload, whatever the rest. -/
  | iatMissing (h : iat = Claim.absent) :
      VerifiesIatAndExp P iat exp skew (Outcome.missing Key.iat)
  /-- Clause 3: iat is present and the key exp is not, whatever kind the issued-at claim is. -/
  | expMissing (hi : iat ≠ Claim.absent) (he : exp = Claim.absent) :
      VerifiesIatAndExp P iat exp skew (Outcome.missing Key.exp)
  /-- Clause 5: both present and the issued-at claim not a number: the subtraction raises. -/
  | iatNotNumber (hi : iat = Claim.other) (he : exp ≠ Claim.absent) :
      VerifiesIatAndExp P iat exp skew (Outcome.arithmeticRaised Key.iat)
  /-- Clause 6 (with clauses 1 and 4): the reading strictly below the issued-at claim minus the skew. -/
  | tooEarly (i : Num) (n : Int) (hi : iat = Claim.num i) (he : exp ≠ Claim.absent)
      (hn : Reads i n)
      (hlt : P.now < n - skew) :  -- clause 1: the one reading
      VerifiesIatAndExp P iat exp skew (Outcome.tooEarly P.now i)
  /-- Clause 7: the first comparison passed and the expiry claim is not a number: the addition raises. -/
  | expNotNumber (i : Num) (n : Int) (hi : iat = Claim.num i) (hn : Reads i n) (hge : n - skew ≤ P.now)
      (he : exp = Claim.other) :
      VerifiesIatAndExp P iat exp skew (Outcome.arithmeticRaised Key.exp)
  /-- Clause 8 (with clauses 1 and 4): the expiry claim plus the skew strictly below the reading. -/
  | expired (i e : Num) (n m : Int) (hi : iat = Claim.num i) (hn : Reads i n) (hge : n - skew ≤ P.now)
      (he : exp = Claim.num e) (hm : Reads e m)
      (hlt : m + skew < P.now) :  -- clause 1: the same reading as in clause 6
      VerifiesIatAndExp P iat exp skew (Outcome.expired (m + skew) P.now)
  /-- Clause 9 (with clauses 1 and 4): both comparisons passed, and the function returns None. -/
  | returned (i e : Num) (n m : Int) (hi : iat = Claim.num i) (hn : Reads i n) (hge : n - skew ≤ P.now)
      (he : exp = Claim.num e) (hm : Reads e m)
      (hle : P.now ≤ m + skew) :  -- clause 1: the same reading as in clause 6
      VerifiesIatAndExp P iat exp skew Outcome.returned

/-! ## The asked program, the table lookup and the entry point -/

/-- The program over a reading that may be absent. -/
def verifyIatAndExpAsked (Q : Asks) (iat exp : Claim) (skew : Int) : Option Outcome :=
  match Q.now with     -- clause 1: the reading is asked for first, before either claim is looked at
  | none => none
  | some n => some (verifyIatAndExp { now := n } iat exp skew)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  ∀ a, Q.now = some a → P.now = a

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { now := some P.now }

/-- A table: the first row whose key equals the question; no row, no answer. This node has no table and
    calls it nowhere. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def verifyIatAndExpRun (iat exp : Claim) (skew : Int) (now : Option Int) : Option Outcome :=
  verifyIatAndExpAsked { now := now } iat exp skew

/-- P gives the recorded reading. -/
def Covers (now : Option Int) (P : Params) : Prop :=
  ∀ a, now = some a → P.now = a

/-! ## The domain and the environment -/

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. An int claim and the clock skew each lie between minus and plus 2 to the 63. An
    absent claim, a bool claim and a claim that is not a number are not bounded. -/
def inDomain (iat exp : Claim) (skew : Int) : Bool :=
  (match iat with
   | Claim.num (Num.int n) => decide (-(9223372036854775808 : Int) ≤ n) && decide (n ≤ 9223372036854775808)
   | _ => true) &&
  (match exp with
   | Claim.num (Num.int n) => decide (-(9223372036854775808 : Int) ≤ n) && decide (n ≤ 9223372036854775808)
   | _ => true) &&
  decide (-(9223372036854775808 : Int) ≤ skew) && decide (skew ≤ 9223372036854775808)

/-- The environment: the recorded readings for which agreement with the library is claimed and on which a case
    counts. Read from the recorded reading alone. A recorded reading lies between minus and plus 2 to the 63.
    With no reading recorded there is none to bound. -/
def readingInRange (now : Option Int) : Bool :=
  match now with
  | some n => decide (-(9223372036854775808 : Int) ≤ n) && decide (n ≤ 9223372036854775808)
  | none => true

/-! ## The join -/

variable (P : Params) (Q : Asks) (iat exp : Claim) (skew : Int)

/-- Clause 4's relation and the program's `Num.val` agree. -/
theorem reads_iff (v : Num) (n : Int) : Reads v n ↔ n = v.val := by
  constructor
  · intro h
    cases h <;> rfl
  · intro h
    subst h
    cases v with
    | int k => exact Reads.ofInt k
    | bool b => cases b
                · exact Reads.ofFalse
                · exact Reads.ofTrue

theorem verifyIatAndExp_iff (o : Outcome) :
    verifyIatAndExp P iat exp skew = o ↔ VerifiesIatAndExp P iat exp skew o := by
  constructor
  · intro h
    subst h
    cases iat with
    | absent => exact VerifiesIatAndExp.iatMissing rfl
    | other =>
      cases exp with
      | absent => exact VerifiesIatAndExp.expMissing (by simp) rfl
      | num e => exact VerifiesIatAndExp.iatNotNumber rfl (by simp)
      | other => exact VerifiesIatAndExp.iatNotNumber rfl (by simp)
    | num i =>
      cases exp with
      | absent => exact VerifiesIatAndExp.expMissing (by simp) rfl
      | other =>
        by_cases h1 : P.now < i.val - skew
        · simp only [verifyIatAndExp, firstAbsent, claimAt, h1, ite_true]
          exact VerifiesIatAndExp.tooEarly i i.val rfl (by simp) ((reads_iff i i.val).2 rfl) h1
        · simp only [verifyIatAndExp, firstAbsent, claimAt, h1, ite_false]
          exact VerifiesIatAndExp.expNotNumber i i.val rfl ((reads_iff i i.val).2 rfl) (by omega) rfl
      | num e =>
        by_cases h1 : P.now < i.val - skew
        · simp only [verifyIatAndExp, firstAbsent, claimAt, h1, ite_true]
          exact VerifiesIatAndExp.tooEarly i i.val rfl (by simp) ((reads_iff i i.val).2 rfl) h1
        · by_cases h2 : e.val + skew < P.now
          · simp only [verifyIatAndExp, firstAbsent, claimAt, h1, h2, ite_true, ite_false]
            exact VerifiesIatAndExp.expired i e i.val e.val rfl ((reads_iff i i.val).2 rfl) (by omega) rfl
              ((reads_iff e e.val).2 rfl) h2
          · simp only [verifyIatAndExp, firstAbsent, claimAt, h1, h2, ite_false]
            exact VerifiesIatAndExp.returned i e i.val e.val rfl ((reads_iff i i.val).2 rfl) (by omega) rfl
              ((reads_iff e e.val).2 rfl) (by omega)
  · intro h
    cases h with
    | iatMissing hi => subst hi; rfl
    | expMissing hi he =>
      subst he
      cases iat with
      | absent => exact absurd rfl hi
      | num i => rfl
      | other => rfl
    | iatNotNumber hi he =>
      subst hi
      cases exp with
      | absent => exact absurd rfl he
      | num e => rfl
      | other => rfl
    | tooEarly i n hi he hn hlt =>
      subst hi
      have hv := (reads_iff i n).1 hn
      subst hv
      cases exp with
      | absent => exact absurd rfl he
      | num e => simp [verifyIatAndExp, firstAbsent, claimAt, hlt]
      | other => simp [verifyIatAndExp, firstAbsent, claimAt, hlt]
    | expNotNumber i n hi hn hge he =>
      subst hi he
      have hv := (reads_iff i n).1 hn
      subst hv
      have h1 : ¬ P.now < i.val - skew := by omega
      simp [verifyIatAndExp, firstAbsent, claimAt, h1]
    | expired i e n m hi hn hge he hm hlt =>
      subst hi he
      have hv := (reads_iff i n).1 hn
      have hw := (reads_iff e m).1 hm
      subst hv hw
      have h1 : ¬ P.now < i.val - skew := by omega
      simp [verifyIatAndExp, firstAbsent, claimAt, h1, hlt]
    | returned i e n m hi hn hge he hm hle =>
      subst hi he
      have hv := (reads_iff i n).1 hn
      have hw := (reads_iff e m).1 hm
      subst hv hw
      have h1 : ¬ P.now < i.val - skew := by omega
      have h2 : ¬ e.val + skew < P.now := by omega
      simp [verifyIatAndExp, firstAbsent, claimAt, h1, h2]

/-! ## The asked program against the program -/

theorem verifyIatAndExpAsked_sound (o : Outcome) (h : verifyIatAndExpAsked Q iat exp skew = some o)
    (hA : Agrees Q P) : verifyIatAndExp P iat exp skew = o := by
  unfold verifyIatAndExpAsked at h
  split at h
  · cases h
  · rename_i n hq
    have hp : P.now = n := hA n hq
    cases P
    simp only at hp
    subst hp
    cases h
    rfl

theorem verifyIatAndExpAsked_total :
    verifyIatAndExpAsked P.asks iat exp skew = some (verifyIatAndExp P iat exp skew) := by
  cases P
  rfl

theorem verifyIatAndExpRun_sound (now : Option Int) (o : Outcome)
    (h : verifyIatAndExpRun iat exp skew now = some o) (hC : Covers now P) :
    verifyIatAndExp P iat exp skew = o :=
  verifyIatAndExpAsked_sound P { now := now } iat exp skew o h hC

-- clause 1 on the entry point: with no reading there is no outcome, on every input
theorem verifyIatAndExpRun_none : verifyIatAndExpRun iat exp skew none = none := rfl

/-! ## The named theorems -/

theorem returns_iff :
    verifyIatAndExp P iat exp skew = Outcome.returned ↔
    ∃ i e, iat = Claim.num i ∧ exp = Claim.num e ∧ i.val - skew ≤ P.now ∧ P.now ≤ e.val + skew := by
  cases iat with
  | absent => simp [verifyIatAndExp, firstAbsent, claimAt]
  | other =>
    cases exp <;> simp [verifyIatAndExp, firstAbsent, claimAt]
  | num i =>
    cases exp with
    | absent => simp [verifyIatAndExp, firstAbsent, claimAt]
    | other =>
      by_cases h1 : P.now < i.val - skew
      · simp [verifyIatAndExp, firstAbsent, claimAt, h1]
      · simp [verifyIatAndExp, firstAbsent, claimAt, h1]
    | num e =>
      by_cases h1 : P.now < i.val - skew
      · simp [verifyIatAndExp, firstAbsent, claimAt, h1]
        omega
      · by_cases h2 : e.val + skew < P.now
        · simp [verifyIatAndExp, firstAbsent, claimAt, h1, h2]
        · simp [verifyIatAndExp, firstAbsent, claimAt, h1, h2]
          omega

theorem missing_iff (k : Key) :
    verifyIatAndExp P iat exp skew = Outcome.missing k ↔
    (k = Key.iat ∧ iat = Claim.absent) ∨ (k = Key.exp ∧ iat ≠ Claim.absent ∧ exp = Claim.absent) := by
  cases iat with
  | absent => cases k <;> simp [verifyIatAndExp, firstAbsent, claimAt]
  | other =>
    cases exp <;> cases k <;> simp [verifyIatAndExp, firstAbsent, claimAt]
  | num i =>
    cases exp with
    | absent => cases k <;> simp [verifyIatAndExp, firstAbsent, claimAt]
    | other =>
      by_cases h1 : P.now < i.val - skew <;> cases k <;> simp [verifyIatAndExp, firstAbsent, claimAt, h1]
    | num e =>
      by_cases h1 : P.now < i.val - skew <;> by_cases h2 : e.val + skew < P.now <;> cases k <;>
        simp [verifyIatAndExp, firstAbsent, claimAt, h1, h2]

theorem widen_skew (d : Int) (hd : 0 ≤ d) (h : verifyIatAndExp P iat exp skew = Outcome.returned) :
    verifyIatAndExp P iat exp (skew + d) = Outcome.returned := by
  obtain ⟨i, e, hi, he, h1, h2⟩ := (returns_iff P iat exp skew).1 h
  exact (returns_iff P iat exp (skew + d)).2 ⟨i, e, hi, he, by omega, by omega⟩

-- stretch
theorem arithmeticRaised_iff (k : Key) :
    verifyIatAndExp P iat exp skew = Outcome.arithmeticRaised k ↔
    (k = Key.iat ∧ iat = Claim.other ∧ exp ≠ Claim.absent) ∨
    (k = Key.exp ∧ exp = Claim.other ∧ ∃ i, iat = Claim.num i ∧ i.val - skew ≤ P.now) := by
  cases iat with
  | absent => cases k <;> simp [verifyIatAndExp, firstAbsent, claimAt]
  | other =>
    cases exp <;> cases k <;> simp [verifyIatAndExp, firstAbsent, claimAt]
  | num i =>
    cases exp with
    | absent => cases k <;> simp [verifyIatAndExp, firstAbsent, claimAt]
    | other =>
      by_cases h1 : P.now < i.val - skew <;> cases k <;> simp [verifyIatAndExp, firstAbsent, claimAt, h1] <;>
        omega
    | num e =>
      by_cases h1 : P.now < i.val - skew <;> by_cases h2 : e.val + skew < P.now <;> cases k <;>
        simp [verifyIatAndExp, firstAbsent, claimAt, h1, h2]

end Assure.GoogleAuthJwtWindow
