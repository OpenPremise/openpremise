/-
M-PYJWT-CLAIMS-TIME: the time checks of PyJWT 2.15.1 on a decoded payload, made by the private method
PyJWT._validate_claims through its helpers _validate_iat, _validate_nbf and _validate_exp.

The statement is premises/nodes/M-PYJWT-CLAIMS-TIME/NOTES.md, clauses 0 to 10. The clock's one reading and the
interpreter's conversion int of a present value that is not an int are parameters (Params), taken as given.
-/

namespace Assure.PyJwtClaimsTime

/-- One time claim of the payload by its Python kind. -/
inductive Claim where
  | absent              -- the key is not in the payload
  | int (n : Int)       -- present: an int that is not a bool
  | other (i : Nat)     -- present, of another kind: the number the case gives that value
  deriving Repr, DecidableEq

/-- What the conversion did for a present value that is not an int. -/
inductive Conv where
  | int (n : Int)       -- it returned n
  | refused             -- it raised ValueError, TypeError or OverflowError, or a subclass of one of them
  deriving Repr, DecidableEq

/-- The clock's one reading: the rational num/den the float stands for. The type takes den = 0;
    `readingInForm` holds 1 ≤ den of a recorded reading. -/
structure Reading where
  num : Int
  den : Nat
  deriving Repr, DecidableEq

structure Params where
  now  : Reading        -- the one clock reading
  conv : Nat → Conv     -- the conversion of the value with that number

structure Asks where
  now  : Option Reading
  conv : Nat → Option Conv

inductive Outcome where
  | iatNotInt           -- clause 4: InvalidIssuedAtError
  | iatNotYet           -- clause 5: ImmatureSignatureError for the issued-at claim (iat)
  | nbfNotInt           -- clause 6: DecodeError for the not-before claim (nbf)
  | nbfNotYet           -- clause 7: ImmatureSignatureError for the not-before claim (nbf)
  | expNotInt           -- clause 8: DecodeError for the expiry claim (exp)
  | expired             -- clause 9: ExpiredSignatureError
  | passed              -- clause 10: no exception; the issuer check is reached
  deriving Repr, DecidableEq

/-! ## The Prop, written from the statement's clauses -/

/-- The claim c is present and its conversion gave the integer n: an int claim is itself, and a value of
    another kind is what the conversion answered for it. -/
def Converts (P : Params) (c : Claim) (n : Int) : Prop :=
  c = Claim.int n ∨ ∃ i, c = Claim.other i ∧ P.conv i = Conv.int n

/-- Clause 2: a check runs exactly when its claim is present and its flag is true. -/
def CheckRuns (c : Claim) (v : Bool) : Prop :=
  c ≠ Claim.absent ∧ v = true

/-- Clauses 4, 6 and 8: the check runs and the conversion of its claim raised one of the three classes. -/
def CheckRefusesConv (P : Params) (c : Claim) (v : Bool) : Prop :=
  CheckRuns c v ∧ ∃ i, c = Claim.other i ∧ P.conv i = Conv.refused

/-- Clauses 5, 7 and 9: the check runs, its claim converts to n (clause 3), and the check's test T holds of n. -/
def CheckMeets (P : Params) (c : Claim) (v : Bool) (T : Int → Prop) : Prop :=
  CheckRuns c v ∧ ∃ n, Converts P c n ∧ T n

/-- Clause 2 and clause 3: the check passes when it does not run, or when its claim converts to an integer
    for which the check's test T is false. -/
def CheckPasses (P : Params) (c : Claim) (v : Bool) (T : Int → Prop) : Prop :=
  c = Claim.absent ∨ v = false ∨ ∃ n, Converts P c n ∧ ¬ T n

/-- The time checks of one call end in the outcome o. Each case carries its own exit's test and the passing
    of every earlier check (clauses 0 and 2). The tests are clause 0's, on integers, with the one reading
    P.now in every case (clause 1): n is greater than the reading plus the leeway when
    num + leeway * den < n * den, and n is at most the reading minus the leeway when
    n * den ≤ num - leeway * den. -/
def ValidatesTime (P : Params) (iat nbf exp : Claim) (vIat vNbf vExp : Bool) (leeway : Int) :
    Outcome → Prop
  -- clause 4
  | Outcome.iatNotInt => CheckRefusesConv P iat vIat
  -- clause 5, with clause 1's reading
  | Outcome.iatNotYet =>
      CheckMeets P iat vIat (fun n => P.now.num + leeway * P.now.den < n * P.now.den)
  -- clause 6, after clauses 4 and 5 passed
  | Outcome.nbfNotInt =>
      CheckPasses P iat vIat (fun n => P.now.num + leeway * P.now.den < n * P.now.den) ∧
      CheckRefusesConv P nbf vNbf
  -- clause 7, with clause 1's reading, after clauses 4 and 5 passed
  | Outcome.nbfNotYet =>
      CheckPasses P iat vIat (fun n => P.now.num + leeway * P.now.den < n * P.now.den) ∧
      CheckMeets P nbf vNbf (fun n => P.now.num + leeway * P.now.den < n * P.now.den)
  -- clause 8, after clauses 4 to 7 passed
  | Outcome.expNotInt =>
      CheckPasses P iat vIat (fun n => P.now.num + leeway * P.now.den < n * P.now.den) ∧
      CheckPasses P nbf vNbf (fun n => P.now.num + leeway * P.now.den < n * P.now.den) ∧
      CheckRefusesConv P exp vExp
  -- clause 9, with clause 1's reading, after clauses 4 to 7 passed
  | Outcome.expired =>
      CheckPasses P iat vIat (fun n => P.now.num + leeway * P.now.den < n * P.now.den) ∧
      CheckPasses P nbf vNbf (fun n => P.now.num + leeway * P.now.den < n * P.now.den) ∧
      CheckMeets P exp vExp (fun n => n * P.now.den ≤ P.now.num - leeway * P.now.den)
  -- clause 10: every check passed
  | Outcome.passed =>
      CheckPasses P iat vIat (fun n => P.now.num + leeway * P.now.den < n * P.now.den) ∧
      CheckPasses P nbf vNbf (fun n => P.now.num + leeway * P.now.den < n * P.now.den) ∧
      CheckPasses P exp vExp (fun n => n * P.now.den ≤ P.now.num - leeway * P.now.den)

/-! ## The program, written from the source text's control flow -/

/-- One gated call and its helper: the gate tests the key and then the flag; the helper converts the claim
    (an int is itself, another value is the conversion's answer), and refuses with notInt where the
    conversion raised and with bad where the comparison is true; otherwise it returns. -/
def check (conv : Nat → Conv) (c : Claim) (v : Bool) (test : Int → Bool) (notInt bad : Outcome) :
    Outcome :=
  match c, v with
  | Claim.absent, _ => Outcome.passed
  | _, false => Outcome.passed
  | Claim.int n, true => if test n then bad else Outcome.passed
  | Claim.other i, true =>
      match conv i with
      | Conv.refused => notInt
      | Conv.int n => if test n then bad else Outcome.passed

/-- The reading, then the issued-at, the not-before and the expiry call in that order; the first refusal
    ends the call, and with none the issuer check is reached. The thresholds are now + leeway and
    now - leeway, each as a numerator over the reading's denominator, compared by cross-multiplication. -/
def validateTime (P : Params) (iat nbf exp : Claim) (vIat vNbf vExp : Bool) (leeway : Int) : Outcome :=
  match check P.conv iat vIat (fun n => decide (P.now.num + leeway * P.now.den < n * P.now.den))
      Outcome.iatNotInt Outcome.iatNotYet with
  | Outcome.passed =>
      match check P.conv nbf vNbf (fun n => decide (P.now.num + leeway * P.now.den < n * P.now.den))
          Outcome.nbfNotInt Outcome.nbfNotYet with
      | Outcome.passed =>
          check P.conv exp vExp (fun n => decide (n * P.now.den ≤ P.now.num - leeway * P.now.den))
            Outcome.expNotInt Outcome.expired
      | r => r
  | r => r

variable (P : Params) (Q : Asks) (iat nbf exp : Claim) (vIat vNbf vExp : Bool) (leeway : Int)

/-! ## The program over answers that may be absent -/

/-- One check over an answer that may be absent: the conversion is asked only for a claim of another kind
    whose check runs, and an absent answer gives no outcome. -/
def checkAsked (conv : Nat → Option Conv) (c : Claim) (v : Bool) (test : Int → Bool)
    (notInt bad : Outcome) : Option Outcome :=
  match c, v with
  | Claim.absent, _ => some Outcome.passed
  | _, false => some Outcome.passed
  | Claim.int n, true => some (if test n then bad else Outcome.passed)
  | Claim.other i, true =>
      match conv i with
      | none => none
      | some Conv.refused => some notInt
      | some (Conv.int n) => some (if test n then bad else Outcome.passed)

/-- The program over answers that may be absent: the reading first, whether or not a check runs (clause 1),
    then the three checks as the program makes them. -/
def validateTimeAsked (Q : Asks) (iat nbf exp : Claim) (vIat vNbf vExp : Bool) (leeway : Int) :
    Option Outcome :=
  match Q.now with  -- clause 1: the one reading, taken first
  | none => none
  | some now =>
      match checkAsked Q.conv iat vIat (fun n => decide (now.num + leeway * now.den < n * now.den))
          Outcome.iatNotInt Outcome.iatNotYet with
      | none => none
      | some Outcome.passed =>
          match checkAsked Q.conv nbf vNbf (fun n => decide (now.num + leeway * now.den < n * now.den))
              Outcome.nbfNotInt Outcome.nbfNotYet with
          | none => none
          | some Outcome.passed =>
              checkAsked Q.conv exp vExp (fun n => decide (n * now.den ≤ now.num - leeway * now.den))
                Outcome.expNotInt Outcome.expired
          | some r => some r
      | some r => some r

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ a, Q.now = some a → P.now = a) ∧ (∀ i a, Q.conv i = some a → P.conv i = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { now := some P.now, conv := fun i => some (P.conv i) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def validateTimeRun (iat nbf exp : Claim) (vIat vNbf vExp : Bool) (leeway : Int)
    (now : Option Reading) (conv : List (Nat × Conv)) : Option Outcome :=
  validateTimeAsked { now := now, conv := ask conv } iat nbf exp vIat vNbf vExp leeway

/-- P gives the recorded reading and each row's answer. -/
def Covers (now : Option Reading) (conv : List (Nat × Conv)) (P : Params) : Prop :=
  (∀ a, now = some a → P.now = a) ∧ (∀ i a, (i, a) ∈ conv → P.conv i = a)

/-- The earlier result where it is a refusal, and the later result where the earlier one is the pass. -/
def Outcome.thenCheck : Outcome → Outcome → Outcome
  | Outcome.passed, later => later
  | refusal, _ => refusal

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts,
    in a call whose two float sums are exact (clause 0). Read from the input alone, so it does not carry that
    condition, which is on the clock's reading and the leeway together: readingInForm holds a form sufficient
    for it. An int claim lies between minus and plus 2 to the 63; the number given to a claim of another kind
    is at most 2; the leeway lies between minus and plus 2 to the 53. An absent claim and the three flags are
    not bounded. -/
def inDomain (iat nbf exp : Claim) (_vIat _vNbf _vExp : Bool) (leeway : Int) : Bool :=
  (match iat with
   | Claim.absent => true
   | Claim.int n => decide (-(9223372036854775808 : Int) ≤ n) && decide (n ≤ 9223372036854775808)
   | Claim.other i => decide (i ≤ 2)) &&
  (match nbf with
   | Claim.absent => true
   | Claim.int n => decide (-(9223372036854775808 : Int) ≤ n) && decide (n ≤ 9223372036854775808)
   | Claim.other i => decide (i ≤ 2)) &&
  (match exp with
   | Claim.absent => true
   | Claim.int n => decide (-(9223372036854775808 : Int) ≤ n) && decide (n ≤ 9223372036854775808)
   | Claim.other i => decide (i ≤ 2)) &&
  decide (-(9007199254740992 : Int) ≤ leeway) && decide (leeway ≤ 9007199254740992)

/-- The environment: the recorded reading and the leeway for which agreement with the library is claimed and on
    which a case counts. Read from the recorded reading and the leeway alone. The reading's denominator is a
    power of two from 1 to 2 to the 53: it is at least 1 and it divides 2 to the 53. Each of the two exact
    sums, the reading plus the leeway and the reading minus the leeway, written over that denominator, has a
    numerator between minus and plus 2 to the 53. So the reading, the leeway and both sums are values a
    binary64 float holds exactly, a form under which correctly rounded binary64 sums are exact; it is
    sufficient and not necessary. With no reading recorded there is none to hold to it. -/
def readingInForm (now : Option Reading) (leeway : Int) : Bool :=
  match now with
  | some r =>
      decide (1 ≤ r.den) && decide (9007199254740992 % r.den = 0) &&
      decide (-(9007199254740992 : Int) ≤ r.num + leeway * r.den) &&
      decide (r.num + leeway * r.den ≤ 9007199254740992) &&
      decide (-(9007199254740992 : Int) ≤ r.num - leeway * r.den) &&
      decide (r.num - leeway * r.den ≤ 9007199254740992)
  | none => true

/-! ## Lemmas on one check -/

theorem check_range (conv : Nat → Conv) (c : Claim) (v : Bool) (t : Int → Bool) (a b : Outcome) :
    check conv c v t a b = Outcome.passed ∨ check conv c v t a b = a ∨ check conv c v t a b = b := by
  unfold check
  split
  · exact Or.inl rfl
  · exact Or.inl rfl
  · split
    · exact Or.inr (Or.inr rfl)
    · exact Or.inl rfl
  · split
    · exact Or.inr (Or.inl rfl)
    · split
      · exact Or.inr (Or.inr rfl)
      · exact Or.inl rfl

theorem check_off (conv : Nat → Conv) (c : Claim) (t : Int → Bool) (a b : Outcome) :
    check conv c false t a b = Outcome.passed := by
  cases c <;> rfl

theorem check_passes_iff (P : Params) (c : Claim) (v : Bool) (T : Int → Prop) [DecidablePred T]
    (a b : Outcome) (ha : a ≠ Outcome.passed) (hb : b ≠ Outcome.passed) :
    CheckPasses P c v T ↔ check P.conv c v (fun n => decide (T n)) a b = Outcome.passed := by
  unfold CheckPasses Converts
  cases v with
  | false => simp [check_off]
  | true =>
    cases c with
    | absent => simp [check]
    | int m =>
      by_cases hm : T m
      · simp [check, hm, hb]
      · simp [check, hm]
    | other i =>
      cases hc : P.conv i with
      | refused => simp [check, hc, ha]
      | int m =>
        by_cases hm : T m
        · simp [check, hc, hm, hb]
        · simp [check, hc, hm]

theorem check_refuses_iff (P : Params) (c : Claim) (v : Bool) (T : Int → Prop) [DecidablePred T]
    (a b : Outcome) (ha : a ≠ Outcome.passed) (hab : a ≠ b) :
    CheckRefusesConv P c v ↔ check P.conv c v (fun n => decide (T n)) a b = a := by
  unfold CheckRefusesConv CheckRuns
  cases v with
  | false => simp [check_off, Ne.symm ha]
  | true =>
    cases c with
    | absent => simp [check, Ne.symm ha]
    | int m =>
      by_cases hm : T m
      · simp [check, hm, Ne.symm hab]
      · simp [check, hm, Ne.symm ha]
    | other i =>
      cases hc : P.conv i with
      | refused => simp [check, hc]
      | int m =>
        by_cases hm : T m
        · simp [check, hc, hm, Ne.symm hab]
        · simp [check, hc, hm, Ne.symm ha]

theorem check_meets_iff (P : Params) (c : Claim) (v : Bool) (T : Int → Prop) [DecidablePred T]
    (a b : Outcome) (hb : b ≠ Outcome.passed) (hab : a ≠ b) :
    CheckMeets P c v T ↔ check P.conv c v (fun n => decide (T n)) a b = b := by
  unfold CheckMeets CheckRuns Converts
  cases v with
  | false => simp [check_off, Ne.symm hb]
  | true =>
    cases c with
    | absent => simp [check, Ne.symm hb]
    | int m =>
      by_cases hm : T m
      · simp [check, hm]
      · simp [check, hm, Ne.symm hb]
    | other i =>
      cases hc : P.conv i with
      | refused => simp [check, hc, hab]
      | int m =>
        by_cases hm : T m
        · simp [check, hc, hm]
        · simp [check, hc, hm, Ne.symm hb]

/-! ## The join -/

theorem validateTime_iff (o : Outcome) :
    validateTime P iat nbf exp vIat vNbf vExp leeway = o ↔ ValidatesTime P iat nbf exp vIat vNbf vExp leeway o := by
  have p1 := check_passes_iff P iat vIat (fun n => P.now.num + leeway * P.now.den < n * P.now.den)
    Outcome.iatNotInt Outcome.iatNotYet (by decide) (by decide)
  have a1 := check_refuses_iff P iat vIat (fun n => P.now.num + leeway * P.now.den < n * P.now.den)
    Outcome.iatNotInt Outcome.iatNotYet (by decide) (by decide)
  have b1 := check_meets_iff P iat vIat (fun n => P.now.num + leeway * P.now.den < n * P.now.den)
    Outcome.iatNotInt Outcome.iatNotYet (by decide) (by decide)
  have p2 := check_passes_iff P nbf vNbf (fun n => P.now.num + leeway * P.now.den < n * P.now.den)
    Outcome.nbfNotInt Outcome.nbfNotYet (by decide) (by decide)
  have a2 := check_refuses_iff P nbf vNbf (fun n => P.now.num + leeway * P.now.den < n * P.now.den)
    Outcome.nbfNotInt Outcome.nbfNotYet (by decide) (by decide)
  have b2 := check_meets_iff P nbf vNbf (fun n => P.now.num + leeway * P.now.den < n * P.now.den)
    Outcome.nbfNotInt Outcome.nbfNotYet (by decide) (by decide)
  have p3 := check_passes_iff P exp vExp (fun n => n * P.now.den ≤ P.now.num - leeway * P.now.den)
    Outcome.expNotInt Outcome.expired (by decide) (by decide)
  have a3 := check_refuses_iff P exp vExp (fun n => n * P.now.den ≤ P.now.num - leeway * P.now.den)
    Outcome.expNotInt Outcome.expired (by decide) (by decide)
  have b3 := check_meets_iff P exp vExp (fun n => n * P.now.den ≤ P.now.num - leeway * P.now.den)
    Outcome.expNotInt Outcome.expired (by decide) (by decide)
  have r1 := check_range P.conv iat vIat (fun n => decide (P.now.num + leeway * P.now.den < n * P.now.den))
    Outcome.iatNotInt Outcome.iatNotYet
  have r2 := check_range P.conv nbf vNbf (fun n => decide (P.now.num + leeway * P.now.den < n * P.now.den))
    Outcome.nbfNotInt Outcome.nbfNotYet
  have r3 := check_range P.conv exp vExp (fun n => decide (n * P.now.den ≤ P.now.num - leeway * P.now.den))
    Outcome.expNotInt Outcome.expired
  unfold validateTime
  cases o <;> simp only [ValidatesTime, p1, a1, b1, p2, a2, b2, p3, a3, b3] <;>
    rcases r1 with h1 | h1 | h1 <;> rcases r2 with h2 | h2 | h2 <;> rcases r3 with h3 | h3 | h3 <;>
    simp [h1, h2, h3]

/-! ## The interface for the conformance run -/

theorem checkAsked_sound (C : Nat → Option Conv) (D : Nat → Conv) (c : Claim) (v : Bool) (t : Int → Bool)
    (a b o : Outcome) (h : checkAsked C c v t a b = some o) (hA : ∀ i x, C i = some x → D i = x) :
    check D c v t a b = o := by
  cases c with
  | absent =>
    simp only [checkAsked, Option.some.injEq] at h
    exact h
  | int m =>
    cases v <;> simp only [checkAsked, Option.some.injEq] at h <;> exact h
  | other i =>
    cases v with
    | false =>
      simp only [checkAsked, Option.some.injEq] at h
      exact h
    | true =>
      cases hc : C i with
      | none => simp [checkAsked, hc] at h
      | some x =>
        have hd := hA i x hc
        cases x <;> simp only [checkAsked, hc, Option.some.injEq] at h <;> simp only [check, hd] <;> exact h

theorem checkAsked_total (D : Nat → Conv) (c : Claim) (v : Bool) (t : Int → Bool) (a b : Outcome) :
    checkAsked (fun i => some (D i)) c v t a b = some (check D c v t a b) := by
  cases c with
  | absent => rfl
  | int m => cases v <;> rfl
  | other i =>
    cases v with
    | false => rfl
    | true => cases hd : D i <;> simp [checkAsked, check, hd]

theorem validateTimeAsked_sound (o : Outcome)
    (h : validateTimeAsked Q iat nbf exp vIat vNbf vExp leeway = some o) (hA : Agrees Q P) :
    validateTime P iat nbf exp vIat vNbf vExp leeway = o := by
  obtain ⟨hN, hC⟩ := hA
  unfold validateTimeAsked at h
  cases hq : Q.now with
  | none =>
    rw [hq] at h
    exact absurd h (by simp)
  | some now =>
    rw [hq] at h
    dsimp only at h
    have hp : P.now = now := hN now hq
    unfold validateTime
    rw [hp]
    cases h1 : checkAsked Q.conv iat vIat (fun n => decide (now.num + leeway * now.den < n * now.den))
        Outcome.iatNotInt Outcome.iatNotYet with
    | none =>
      rw [h1] at h
      exact absurd h (by simp)
    | some r1 =>
      rw [h1] at h
      rw [checkAsked_sound _ _ _ _ _ _ _ _ h1 hC]
      cases r1 <;> simp only [Option.some.injEq] at h ⊢ <;> try exact h
      cases h2 : checkAsked Q.conv nbf vNbf (fun n => decide (now.num + leeway * now.den < n * now.den))
          Outcome.nbfNotInt Outcome.nbfNotYet with
      | none =>
        rw [h2] at h
        exact absurd h (by simp)
      | some r2 =>
        rw [h2] at h
        rw [checkAsked_sound _ _ _ _ _ _ _ _ h2 hC]
        cases r2 <;> simp only [Option.some.injEq] at h ⊢ <;> try exact h
        exact checkAsked_sound _ _ _ _ _ _ _ _ h hC

theorem validateTimeAsked_total :
    validateTimeAsked P.asks iat nbf exp vIat vNbf vExp leeway =
    some (validateTime P iat nbf exp vIat vNbf vExp leeway) := by
  simp only [validateTimeAsked, Params.asks, checkAsked_total, validateTime]
  cases check P.conv iat vIat (fun n => decide (P.now.num + leeway * P.now.den < n * P.now.den))
      Outcome.iatNotInt Outcome.iatNotYet <;> simp only []
  cases check P.conv nbf vNbf (fun n => decide (P.now.num + leeway * P.now.den < n * P.now.den))
      Outcome.nbfNotInt Outcome.nbfNotYet <;> simp only []

-- a helper for validateTimeRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons x r ih =>
    obtain ⟨k', a'⟩ := x
    simp only [ask] at h
    split at h
    · next hk =>
      simp only [Option.some.injEq] at h
      subst hk
      subst h
      exact List.Mem.head _
    · exact List.Mem.tail _ (ih h)

theorem validateTimeRun_sound (now : Option Reading) (conv : List (Nat × Conv)) (o : Outcome)
    (h : validateTimeRun iat nbf exp vIat vNbf vExp leeway now conv = some o) (hC : Covers now conv P) :
    validateTime P iat nbf exp vIat vNbf vExp leeway = o :=
  validateTimeAsked_sound P { now := now, conv := ask conv } iat nbf exp vIat vNbf vExp leeway o h
    ⟨hC.1, fun i a hi => hC.2 i a (ask_mem conv i a hi)⟩

-- clause 1 on the entry point: with no reading there is no outcome, on every input and every table
theorem validateTimeRun_none (conv : List (Nat × Conv)) :
    validateTimeRun iat nbf exp vIat vNbf vExp leeway none conv = none := by
  rfl

/-! ## The named theorems -/

theorem unchecked_passes :
    validateTime P Claim.absent Claim.absent Claim.absent vIat vNbf vExp leeway = Outcome.passed ∧
    validateTime P iat nbf exp false false false leeway = Outcome.passed := by
  constructor
  · rfl
  · simp only [validateTime, check_off]

theorem boundaries (n : Int) :
    (n * P.now.den = P.now.num + leeway * P.now.den →
      validateTime P (Claim.int n) (Claim.int n) Claim.absent true true vExp leeway = Outcome.passed) ∧
    (n * P.now.den = P.now.num - leeway * P.now.den →
      validateTime P Claim.absent Claim.absent (Claim.int n) vIat vNbf true leeway = Outcome.expired) := by
  constructor
  · intro he
    have h1 : ¬ (P.now.num + leeway * P.now.den < n * P.now.den) := by omega
    simp [validateTime, check, h1]
  · intro he
    have h1 : n * P.now.den ≤ P.now.num - leeway * P.now.den := by omega
    simp [validateTime, check, h1]

theorem passes_iff :
    validateTime P iat nbf exp vIat vNbf vExp leeway = Outcome.passed ↔
    (iat = Claim.absent ∨ vIat = false ∨
      ∃ n, Converts P iat n ∧ n * P.now.den ≤ P.now.num + leeway * P.now.den) ∧
    (nbf = Claim.absent ∨ vNbf = false ∨
      ∃ n, Converts P nbf n ∧ n * P.now.den ≤ P.now.num + leeway * P.now.den) ∧
    (exp = Claim.absent ∨ vExp = false ∨
      ∃ n, Converts P exp n ∧ P.now.num - leeway * P.now.den < n * P.now.den) := by
  rw [validateTime_iff]
  simp only [ValidatesTime, CheckPasses, Int.not_lt, Int.not_le]

theorem first_refusal_wins :
    validateTime P iat nbf exp vIat vNbf vExp leeway =
    (validateTime P iat Claim.absent Claim.absent vIat false false leeway).thenCheck
      ((validateTime P Claim.absent nbf Claim.absent false vNbf false leeway).thenCheck
        (validateTime P Claim.absent Claim.absent exp false false vExp leeway)) := by
  have r1 := check_range P.conv iat vIat (fun n => decide (P.now.num + leeway * P.now.den < n * P.now.den))
    Outcome.iatNotInt Outcome.iatNotYet
  have r2 := check_range P.conv nbf vNbf (fun n => decide (P.now.num + leeway * P.now.den < n * P.now.den))
    Outcome.nbfNotInt Outcome.nbfNotYet
  have r3 := check_range P.conv exp vExp (fun n => decide (n * P.now.den ≤ P.now.num - leeway * P.now.den))
    Outcome.expNotInt Outcome.expired
  simp only [validateTime, check_off]
  rcases r1 with h1 | h1 | h1 <;> rcases r2 with h2 | h2 | h2 <;> rcases r3 with h3 | h3 | h3 <;>
    simp [h1, h2, h3, Outcome.thenCheck]

theorem checkAsked_congr (C D : Nat → Option Conv) (c : Claim) (v : Bool)
    (h : ∀ i, c = Claim.other i ∧ v = true → C i = D i) :
    ∀ (t : Int → Bool) (a b : Outcome), checkAsked C c v t a b = checkAsked D c v t a b := by
  intro t a b
  cases c with
  | absent => rfl
  | int m => cases v <;> rfl
  | other i =>
    cases v with
    | false => rfl
    | true =>
      simp only [checkAsked]
      rw [h i ⟨rfl, rfl⟩]

theorem conversion_read_only_where_checked (C : Nat → Option Conv)
    (h : ∀ i, (iat = Claim.other i ∧ vIat = true) ∨ (nbf = Claim.other i ∧ vNbf = true) ∨
      (exp = Claim.other i ∧ vExp = true) → C i = Q.conv i) :
    validateTimeAsked { Q with conv := C } iat nbf exp vIat vNbf vExp leeway =
    validateTimeAsked Q iat nbf exp vIat vNbf vExp leeway := by
  unfold validateTimeAsked
  dsimp only
  simp only [checkAsked_congr C Q.conv iat vIat (fun i hi => h i (Or.inl hi)),
    checkAsked_congr C Q.conv nbf vNbf (fun i hi => h i (Or.inr (Or.inl hi))),
    checkAsked_congr C Q.conv exp vExp (fun i hi => h i (Or.inr (Or.inr hi)))]

end Assure.PyJwtClaimsTime
