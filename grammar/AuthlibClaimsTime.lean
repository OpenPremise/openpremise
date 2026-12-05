/-
M-AUTHLIB-CLAIMS-TIME: the three time checks of Authlib's `JWTClaims.validate` (module
`authlib.jose.rfc7519.claims`) on the payload's claims: the default for `now`, the order of the expiry, not-before
and issued-at checks, the helper that says whether a claim counts as a numeric time, and the three comparisons with
the leeway. The clock's one reading is a parameter. The statement, its citations and the limits are in the node's
proposal folder.
-/

namespace Assure.AuthlibClaimsTime

/-- One time claim of the payload's claims by its Python kind. -/
inductive Claim where
  | absent           -- the key is not in the claims
  | int (n : Int)    -- present: an int that is not a bool
  | bool             -- present: True or False
  | other            -- present, of another kind that is not a float: a str, None, a list or a dict
  deriving Repr, DecidableEq

structure Params where
  clock : Int        -- the clock's one reading: the int the source's conversion makes of the clock call's answer
  deriving Repr, DecidableEq

structure Asks where
  clock : Option Int -- the reading, or none where it was not recorded
  deriving Repr, DecidableEq

inductive Outcome where
  | expInvalid        -- clause 4: InvalidClaimError naming exp
  | expired           -- clause 5: ExpiredTokenError, with that class's own description
  | nbfInvalid        -- clause 6: InvalidClaimError naming nbf
  | notYetValid       -- clause 7: InvalidTokenError, with that class's own description
  | iatInvalid        -- clause 8: InvalidClaimError naming iat
  | issuedInFuture    -- clause 9: InvalidTokenError, with the description the issued-at check gives it
  | passed            -- clause 10: no exception; the id check is reached
  deriving Repr, DecidableEq

/-- Clause 1: the instant every comparison uses. -/
def instant (P : Params) (now : Option Int) : Int :=
  match now with
  | some n => n
  | none => P.clock

/-! ## The Prop, written from the statement's clauses -/

/-- Clause 1, in the statement's words: the instant of the comparisons. -/
inductive ReadsInstant (P : Params) : Option Int → Int → Prop where
  /-- Clause 1: a given `now`, zero included, is the instant as given. -/
  | given (n : Int) : ReadsInstant P (some n) n
  /-- Clause 1: with `now` none the instant is the clock's one reading. -/
  | read : ReadsInstant P none P.clock

/-- Clause 3: of the kinds of clause 0, a bool claim and a claim of another kind do not count as a numeric time;
    an int claim does. -/
def NotNumeric (c : Claim) : Prop :=
  c = Claim.bool ∨ c = Claim.other

/-- Clauses 5 and 10: the expiry check is passed by an absent claim and by an int claim not below the instant minus
    the leeway, and by no other. -/
def ExpPassed (t leeway : Int) (exp : Claim) : Prop :=
  exp = Claim.absent ∨ ∃ e, exp = Claim.int e ∧ t - leeway ≤ e

/-- Clauses 7, 9 and 10: the not-before or the issued-at check is passed by an absent claim and by an int claim not
    above the instant plus the leeway, and by no other. -/
def LaterPassed (t leeway : Int) (c : Claim) : Prop :=
  c = Claim.absent ∨ ∃ n, c = Claim.int n ∧ n ≤ t + leeway

/-- The outcome of the three time checks of `validate`, one case for each exit, each carrying its own test and the
    passing of every earlier check, in the order of the statement. -/
def ValidatesTime (P : Params) (exp nbf iat : Claim) (now : Option Int) (leeway : Int) : Outcome → Prop :=
  fun o =>
    ∃ t, ReadsInstant P now t ∧   -- clause 1: the instant is the given `now`, or else the clock's reading
    ( -- clause 4; clause 3 for the test of the kind
      (o = Outcome.expInvalid ∧ NotNumeric exp) ∨
      -- clause 5
      (o = Outcome.expired ∧ ∃ e, exp = Claim.int e ∧ e < t - leeway) ∨
      -- clause 6; clause 2 for the passed expiry check; clause 3 for the test of the kind
      (o = Outcome.nbfInvalid ∧ ExpPassed t leeway exp ∧ NotNumeric nbf) ∨
      -- clause 7; clause 2 for the passed expiry check
      (o = Outcome.notYetValid ∧ ExpPassed t leeway exp ∧ ∃ n, nbf = Claim.int n ∧ t + leeway < n) ∨
      -- clause 8; clause 2 for the two passed checks; clause 3 for the test of the kind
      (o = Outcome.iatInvalid ∧ ExpPassed t leeway exp ∧ LaterPassed t leeway nbf ∧ NotNumeric iat) ∨
      -- clause 9; clause 2 for the two passed checks
      (o = Outcome.issuedInFuture ∧ ExpPassed t leeway exp ∧ LaterPassed t leeway nbf ∧
        ∃ i, iat = Claim.int i ∧ t + leeway < i) ∨
      -- clause 10; clause 2 for the three passed checks
      (o = Outcome.passed ∧ ExpPassed t leeway exp ∧ LaterPassed t leeway nbf ∧ LaterPassed t leeway iat))

/-! ## The program, written from the source's control flow -/

/-- The three time checks at a given instant, in their order. -/
def checkTimes (t : Int) (exp nbf iat : Claim) (leeway : Int) : Outcome :=
  -- the not-before check and then the issued-at check, run once the expiry check has returned
  let afterExp : Outcome :=
    -- the issued-at check, run once the not-before check has returned
    let afterNbf : Outcome :=
      match iat with
      | Claim.absent => Outcome.passed
      | Claim.int i => if i > t + leeway then Outcome.issuedInFuture else Outcome.passed
      | Claim.bool => Outcome.iatInvalid
      | Claim.other => Outcome.iatInvalid
    match nbf with
    | Claim.absent => afterNbf
    | Claim.int n => if n > t + leeway then Outcome.notYetValid else afterNbf
    | Claim.bool => Outcome.nbfInvalid
    | Claim.other => Outcome.nbfInvalid
  match exp with
  | Claim.absent => afterExp
  | Claim.int e => if e < t - leeway then Outcome.expired else afterExp
  | Claim.bool => Outcome.expInvalid
  | Claim.other => Outcome.expInvalid

def validateTime (P : Params) (exp nbf iat : Claim) (now : Option Int) (leeway : Int) : Outcome :=
  checkTimes (instant P now) exp nbf iat leeway

/-- The program over a reading that may be absent. -/
def validateTimeAsked (Q : Asks) (exp nbf iat : Claim) (now : Option Int) (leeway : Int) : Option Outcome :=
  match now with
  | some n => some (checkTimes n exp nbf iat leeway)    -- clause 1: a given `now` is the instant; the clock is not read
  | none =>
    match Q.clock with    -- clause 1: the clock is read once, before the first time check
    | none => none
    | some r => some (checkTimes r exp nbf iat leeway)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  ∀ a, Q.clock = some a → P.clock = a

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { clock := some P.clock }

/-- A table: the first row whose key equals the question; no row, no answer. This node's one parameter is carried
    as an option, so nothing here calls it. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def validateTimeRun (exp nbf iat : Claim) (now : Option Int) (leeway : Int) (clock : Option Int) : Option Outcome :=
  validateTimeAsked { clock := clock } exp nbf iat now leeway

/-- P gives the recorded reading. -/
def Covers (clock : Option Int) (P : Params) : Prop :=
  ∀ a, clock = some a → P.clock = a

/-- The earlier result where it is a refusal, and the later result where the earlier one is the pass. -/
def Outcome.thenCheck : Outcome → Outcome → Outcome
  | Outcome.passed, later => later
  | refusal, _ => refusal

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. An int claim, a given `now` and the leeway each lie between minus and plus 2 to the
    63. An absent claim, a bool claim, a claim of another kind and a `now` of none are not bounded. -/
def inDomain (exp nbf iat : Claim) (now : Option Int) (leeway : Int) : Bool :=
  (match exp with
   | Claim.int n => decide (-(9223372036854775808 : Int) ≤ n) && decide (n ≤ 9223372036854775808)
   | _ => true) &&
  (match nbf with
   | Claim.int n => decide (-(9223372036854775808 : Int) ≤ n) && decide (n ≤ 9223372036854775808)
   | _ => true) &&
  (match iat with
   | Claim.int n => decide (-(9223372036854775808 : Int) ≤ n) && decide (n ≤ 9223372036854775808)
   | _ => true) &&
  (match now with
   | none => true
   | some n => decide (-(9223372036854775808 : Int) ≤ n) && decide (n ≤ 9223372036854775808)) &&
  decide (-(9223372036854775808 : Int) ≤ leeway) && decide (leeway ≤ 9223372036854775808)

/-! ## The join and the named theorems -/

variable (P : Params) (Q : Asks) (exp nbf iat : Claim) (now : Option Int) (leeway : Int)

/-- The Prop's reading of clause 1 is the program's instant. -/
theorem readsInstant_iff (t : Int) : ReadsInstant P now t ↔ t = instant P now := by
  cases now with
  | some n =>
    constructor
    · intro h
      cases h
      rfl
    · intro h
      subst h
      exact ReadsInstant.given _
  | none =>
    constructor
    · intro h
      cases h
      rfl
    · intro h
      subst h
      exact ReadsInstant.read

theorem validateTime_iff (o : Outcome) :
    validateTime P exp nbf iat now leeway = o ↔ ValidatesTime P exp nbf iat now leeway o := by
  unfold ValidatesTime validateTime
  simp only [readsInstant_iff, exists_eq_left]
  generalize instant P now = t
  rcases exp with _ | e | _ | _ <;> rcases nbf with _ | n | _ | _ <;> rcases iat with _ | i | _ | _ <;>
    (try by_cases h1 : e < t - leeway) <;> (try by_cases h2 : n > t + leeway) <;>
    (try by_cases h3 : i > t + leeway) <;> cases o <;>
    simp [checkTimes, NotNumeric, ExpPassed, LaterPassed, *] <;> omega

theorem validateTimeAsked_sound (o : Outcome) (h : validateTimeAsked Q exp nbf iat now leeway = some o)
    (hA : Agrees Q P) : validateTime P exp nbf iat now leeway = o := by
  cases now with
  | some n =>
    simp only [validateTimeAsked] at h
    simp only [validateTime, instant]
    exact Option.some.inj h
  | none =>
    simp only [validateTimeAsked] at h
    split at h
    · contradiction
    · rename_i r hr
      simp only [validateTime, instant]
      rw [hA r hr]
      exact Option.some.inj h

theorem validateTimeAsked_total :
    validateTimeAsked P.asks exp nbf iat now leeway = some (validateTime P exp nbf iat now leeway) := by
  cases now <;> rfl

theorem validateTimeRun_sound (clock : Option Int) (o : Outcome)
    (h : validateTimeRun exp nbf iat now leeway clock = some o) (hC : Covers clock P) :
    validateTime P exp nbf iat now leeway = o :=
  validateTimeAsked_sound P { clock := clock } exp nbf iat now leeway o h hC

-- clause 1 on the entry point: with `now` none and no reading there is no outcome, on every input
theorem validateTimeRun_unread : validateTimeRun exp nbf iat none leeway none = none := by
  rfl

-- clause 1 on the entry point: with `now` given the reading is not asked for, and there is an outcome
theorem validateTimeRun_given (n : Int) (clock : Option Int) :
    validateTimeRun exp nbf iat (some n) leeway clock = some (validateTime P exp nbf iat (some n) leeway) := by
  rfl

theorem passes_iff :
    validateTime P exp nbf iat now leeway = Outcome.passed ↔
    (exp = Claim.absent ∨ ∃ e, exp = Claim.int e ∧ instant P now - leeway ≤ e) ∧
    (nbf = Claim.absent ∨ ∃ n, nbf = Claim.int n ∧ n ≤ instant P now + leeway) ∧
    (iat = Claim.absent ∨ ∃ i, iat = Claim.int i ∧ i ≤ instant P now + leeway) := by
  unfold validateTime
  generalize instant P now = t
  rcases exp with _ | e | _ | _ <;> rcases nbf with _ | n | _ | _ <;> rcases iat with _ | i | _ | _ <;>
    (try by_cases h1 : e < t - leeway) <;> (try by_cases h2 : n > t + leeway) <;>
    (try by_cases h3 : i > t + leeway) <;>
    simp [checkTimes, *] <;> omega

theorem absent_passes :
    validateTime P Claim.absent Claim.absent Claim.absent now leeway = Outcome.passed := by
  simp [validateTime, checkTimes]

theorem boundaries :
    validateTime P (Claim.int (instant P now - leeway)) (Claim.int (instant P now + leeway))
      (Claim.int (instant P now + leeway)) now leeway = Outcome.passed ∧
    validateTime P (Claim.int (instant P now - leeway - 1)) nbf iat now leeway = Outcome.expired ∧
    validateTime P Claim.absent (Claim.int (instant P now + leeway + 1)) iat now leeway = Outcome.notYetValid ∧
    validateTime P Claim.absent Claim.absent (Claim.int (instant P now + leeway + 1)) now leeway =
      Outcome.issuedInFuture := by
  have a1 : ¬ (instant P now - leeway < instant P now - leeway) := by omega
  have a2 : instant P now - leeway - 1 < instant P now - leeway := by omega
  have a3 : ¬ (instant P now + leeway > instant P now + leeway) := by omega
  have a4 : instant P now + leeway + 1 > instant P now + leeway := by omega
  simp [validateTime, checkTimes, a1, a2, a3, a4]

-- stretch
theorem first_refusal_wins :
    validateTime P exp nbf iat now leeway =
    (validateTime P exp Claim.absent Claim.absent now leeway).thenCheck
      ((validateTime P Claim.absent nbf Claim.absent now leeway).thenCheck
        (validateTime P Claim.absent Claim.absent iat now leeway)) := by
  unfold validateTime
  generalize instant P now = t
  rcases exp with _ | e | _ | _ <;> rcases nbf with _ | n | _ | _ <;> rcases iat with _ | i | _ | _ <;>
    (try by_cases h1 : e < t - leeway) <;> (try by_cases h2 : n > t + leeway) <;>
    (try by_cases h3 : i > t + leeway) <;>
    simp [checkTimes, Outcome.thenCheck, *]

end Assure.AuthlibClaimsTime
