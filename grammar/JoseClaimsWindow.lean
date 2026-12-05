/-
M-JOSE-CLAIMS-WINDOW: the time window of the claims-set validator that jwtVerify of the npm package jose calls
once the signature has verified, at the releases 5.10.0 and 6.2.12. The statement, its clauses and their cited
lines are in premises/nodes/M-JOSE-CLAIMS-WINDOW/ (CITATION.json and NOTES.md).

The surface reads three members of the decoded payload, iat, nbf and exp, each by its kind (absent, a number,
or present and not a number), the clock tolerance option by its kind, and one clock reading. The reading is the
one parameter: the model takes it as given, and the run records it.
-/

namespace Assure.JoseClaimsWindow

/-- One time claim of the decoded payload by its JavaScript kind. -/
inductive Claim where
  | absent             -- the member is not in the payload
  | num (n : Int)      -- present and of type number, an integer
  | other              -- present and not a number: a string, a boolean, null, an array or an object
  deriving Repr, DecidableEq

/-- The clock tolerance option by its JavaScript kind. -/
inductive Tol where
  | absent             -- the option is undefined
  | num (n : Int)      -- of type number, an integer
  | other              -- of a type that is neither string, number nor undefined
  deriving Repr, DecidableEq

/-- Which of the three time claims. -/
inductive Key where
  | iat                -- issued at
  | nbf                -- not before
  | exp                -- expiry
  deriving Repr, DecidableEq

/-- Clause 1: the tolerance in seconds the option gives, or none where the option's type is refused. -/
def Tol.val : Tol → Option Int
  | Tol.absent => some 0
  | Tol.num n => some n
  | Tol.other => none

structure Params where
  now : Int            -- the one clock reading, in whole seconds
  deriving Repr, DecidableEq

structure Asks where
  now : Option Int     -- the reading, or none where it was not recorded
  deriving Repr, DecidableEq

inductive Outcome where
  | badTolerance          -- clause 1: TypeError for the option's type
  | invalid (key : Key)   -- clauses 3, 4 and 6: the claim is present and not a number
  | notYet                -- clause 5: the not-before claim is later than the reading plus the tolerance
  | expired               -- clause 7: the expiry claim is at or before the reading minus the tolerance
  | returned              -- clause 8: the payload is returned
  deriving Repr, DecidableEq

/-! ## The program, from the cited lines' control flow -/

/-- The expiry step, reached once the not-before step has passed: its kind test, then its comparison against
    the reading minus the tolerance, then the return. -/
def expStep (P : Params) (t : Int) (exp : Claim) : Outcome :=
  match exp with
  | Claim.absent => Outcome.returned
  | Claim.other => Outcome.invalid Key.exp
  | Claim.num e => if e ≤ P.now - t then Outcome.expired else Outcome.returned

/-- The program: the tolerance's type, the kind of iat, the kind of nbf and its comparison, then the expiry
    step, in the order the cited lines run them. -/
def claimsWindow (P : Params) (iat nbf exp : Claim) (tol : Tol) : Outcome :=
  match tol.val with
  | none => Outcome.badTolerance
  | some t =>
    match iat with
    | Claim.other => Outcome.invalid Key.iat
    | _ =>
      match nbf with
      | Claim.other => Outcome.invalid Key.nbf
      | Claim.absent => expStep P t exp
      | Claim.num n => if n > P.now + t then Outcome.notYet else expStep P t exp

/-! ## The Prop, from the statement's clauses -/

/-- How the clock tolerance option reads as a number of seconds, where its type is accepted. -/
inductive TolReads : Tol → Int → Prop where
  /-- Clause 1: an undefined option reads as the tolerance 0. -/
  | absent : TolReads Tol.absent 0
  /-- Clause 1: an option of type number reads as itself. -/
  | num (n : Int) : TolReads (Tol.num n) n

/-- Clause 5 passed: the not-before claim is absent, or a number at most the reading plus the tolerance. -/
def NbfPasses (P : Params) (t : Int) (nbf : Claim) : Prop :=
  nbf = Claim.absent ∨ ∃ n, nbf = Claim.num n ∧ n ≤ P.now + t

/-- The relation between the inputs and the outcome the statement gives, one case per exit, each carrying its
    own test and the passing of every earlier test. -/
inductive ClaimsWindow (P : Params) (iat nbf exp : Claim) (tol : Tol) : Outcome → Prop where
  /-- Clause 1: an option of a type that is none of string, number and undefined is refused. -/
  | tolRefused : tol = Tol.other → ClaimsWindow P iat nbf exp tol Outcome.badTolerance
  /-- Clause 3: the tolerance is accepted, and iat is present and not a number. -/
  | iatNotNumber (t : Int) : TolReads tol t → iat = Claim.other →
      ClaimsWindow P iat nbf exp tol (Outcome.invalid Key.iat)
  /-- Clause 4: iat passed, and nbf is present and not a number. -/
  | nbfNotNumber (t : Int) : TolReads tol t → iat ≠ Claim.other → nbf = Claim.other →
      ClaimsWindow P iat nbf exp tol (Outcome.invalid Key.nbf)
  /-- Clause 5, with clause 2's one reading `P.now`: nbf is a number strictly above the reading plus the
      tolerance. -/
  | nbfLate (t n : Int) : TolReads tol t → iat ≠ Claim.other → nbf = Claim.num n → P.now + t < n →
      ClaimsWindow P iat nbf exp tol Outcome.notYet
  /-- Clause 6: the not-before step passed, and exp is present and not a number. -/
  | expNotNumber (t : Int) : TolReads tol t → iat ≠ Claim.other → NbfPasses P t nbf → exp = Claim.other →
      ClaimsWindow P iat nbf exp tol (Outcome.invalid Key.exp)
  /-- Clause 7, with clause 2's same reading `P.now`: exp is a number at most the reading minus the
      tolerance. -/
  | expPast (t e : Int) : TolReads tol t → iat ≠ Claim.other → NbfPasses P t nbf → exp = Claim.num e →
      e ≤ P.now - t → ClaimsWindow P iat nbf exp tol Outcome.expired
  /-- Clause 8: every test passed; exp is absent or above the reading minus the tolerance, and the payload is
      returned. -/
  | passes (t : Int) : TolReads tol t → iat ≠ Claim.other → NbfPasses P t nbf →
      (exp = Claim.absent ∨ ∃ e, exp = Claim.num e ∧ P.now - t < e) →
      ClaimsWindow P iat nbf exp tol Outcome.returned

/-! ## The interface for the run -/

/-- The program over a reading that may be absent. -/
def claimsWindowAsked (Q : Asks) (iat nbf exp : Claim) (tol : Tol) : Option Outcome :=
  match tol.val with   -- clause 1: the option's type is decided before the clock is read
  | none => some Outcome.badTolerance
  | some _ =>
    match Q.now with   -- clause 2: the one reading, taken before any claim is looked at
    | none => none
    | some n => some (claimsWindow { now := n } iat nbf exp tol)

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

/-- The entry point: the unit's tagged kinds and integers, and the recorded reading as an option in place of a
    table (`some n` the one recorded row, `none` that row removed). -/
def claimsWindowRun (iat nbf exp : Claim) (tol : Tol) (now : Option Int) : Option Outcome :=
  claimsWindowAsked { now := now } iat nbf exp tol

/-- P gives the recorded reading. -/
def Covers (now : Option Int) (P : Params) : Prop :=
  ∀ a, now = some a → P.now = a

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A number claim and a number tolerance each lie between minus and plus 2 to the 52.
    An absent claim, a claim that is not a number, an undefined tolerance and a tolerance of another type are not
    bounded. -/
def inDomain (iat nbf exp : Claim) (tol : Tol) : Bool :=
  (match iat with
   | Claim.num n => decide (-(4503599627370496 : Int) ≤ n) && decide (n ≤ 4503599627370496)
   | _ => true) &&
  (match nbf with
   | Claim.num n => decide (-(4503599627370496 : Int) ≤ n) && decide (n ≤ 4503599627370496)
   | _ => true) &&
  (match exp with
   | Claim.num n => decide (-(4503599627370496 : Int) ≤ n) && decide (n ≤ 4503599627370496)
   | _ => true) &&
  (match tol with
   | Tol.num n => decide (-(4503599627370496 : Int) ≤ n) && decide (n ≤ 4503599627370496)
   | _ => true)

/-- The environment: the recorded readings for which agreement with the library is claimed and on which a case
    counts. Read from the recorded reading alone. A recorded reading lies between minus and plus 8640000000000,
    the whole seconds of the largest time value a date holds. With no reading recorded there is none to bound. -/
def readingInRange (now : Option Int) : Bool :=
  match now with
  | some n => decide (-(8640000000000 : Int) ≤ n) && decide (n ≤ 8640000000000)
  | none => true

/-! ## The join -/

theorem tolReads_iff (tol : Tol) (t : Int) : TolReads tol t ↔ tol.val = some t := by
  constructor
  · intro h
    cases h <;> rfl
  · intro h
    cases tol with
    | absent =>
      simp only [Tol.val, Option.some.injEq] at h
      subst h
      exact TolReads.absent
    | num n =>
      simp only [Tol.val, Option.some.injEq] at h
      subst h
      exact TolReads.num n
    | other => simp [Tol.val] at h

theorem tolReads_other (t : Int) : ¬ TolReads Tol.other t := by
  intro h
  cases h

/-- The program's outcome is one the relation gives. -/
theorem claimsWindow_holds (P : Params) (iat nbf exp : Claim) (tol : Tol) :
    ClaimsWindow P iat nbf exp tol (claimsWindow P iat nbf exp tol) := by
  unfold claimsWindow
  cases hv : tol.val with
  | none =>
    cases tol with
    | absent => simp [Tol.val] at hv
    | num n => simp [Tol.val] at hv
    | other => exact ClaimsWindow.tolRefused rfl
  | some t =>
    have ht : TolReads tol t := (tolReads_iff tol t).2 hv
    have hexp : ∀ (hi : iat ≠ Claim.other) (hn : NbfPasses P t nbf),
        ClaimsWindow P iat nbf exp tol (expStep P t exp) := by
      intro hi hn
      unfold expStep
      cases exp with
      | absent => exact ClaimsWindow.passes t ht hi hn (Or.inl rfl)
      | other => exact ClaimsWindow.expNotNumber t ht hi hn rfl
      | num e =>
        by_cases hc : e ≤ P.now - t
        · simp only [hc, ite_true]
          exact ClaimsWindow.expPast t e ht hi hn rfl hc
        · simp only [hc, ite_false]
          exact ClaimsWindow.passes t ht hi hn (Or.inr ⟨e, rfl, by omega⟩)
    cases iat with
    | other => exact ClaimsWindow.iatNotNumber t ht rfl
    | absent =>
      cases nbf with
      | other => exact ClaimsWindow.nbfNotNumber t ht (by simp) rfl
      | absent => exact hexp (by simp) (Or.inl rfl)
      | num n =>
        by_cases hc : n > P.now + t
        · simp only [hc, ite_true]
          exact ClaimsWindow.nbfLate t n ht (by simp) rfl hc
        · simp only [hc, ite_false]
          exact hexp (by simp) (Or.inr ⟨n, rfl, by omega⟩)
    | num i =>
      cases nbf with
      | other => exact ClaimsWindow.nbfNotNumber t ht (by simp) rfl
      | absent => exact hexp (by simp) (Or.inl rfl)
      | num n =>
        by_cases hc : n > P.now + t
        · simp only [hc, ite_true]
          exact ClaimsWindow.nbfLate t n ht (by simp) rfl hc
        · simp only [hc, ite_false]
          exact hexp (by simp) (Or.inr ⟨n, rfl, by omega⟩)

/-- The relation gives one outcome, the program's. -/
theorem claimsWindow_of_holds (P : Params) (iat nbf exp : Claim) (tol : Tol) (o : Outcome)
    (h : ClaimsWindow P iat nbf exp tol o) : claimsWindow P iat nbf exp tol = o := by
  cases h with
  | tolRefused h =>
    subst h
    rfl
  | iatNotNumber t ht hi =>
    have hv := (tolReads_iff tol t).1 ht
    subst hi
    simp [claimsWindow, hv]
  | nbfNotNumber t ht hi hn =>
    have hv := (tolReads_iff tol t).1 ht
    subst hn
    cases iat with
    | other => exact absurd rfl hi
    | absent => simp [claimsWindow, hv]
    | num i => simp [claimsWindow, hv]
  | nbfLate t n ht hi hn hc =>
    have hv := (tolReads_iff tol t).1 ht
    subst hn
    have hc' : n > P.now + t := hc
    cases iat with
    | other => exact absurd rfl hi
    | absent => simp [claimsWindow, hv, hc']
    | num i => simp [claimsWindow, hv, hc']
  | expNotNumber t ht hi hn he =>
    have hv := (tolReads_iff tol t).1 ht
    subst he
    cases iat with
    | other => exact absurd rfl hi
    | absent =>
      rcases hn with hn | ⟨n, hn, hc⟩
      · subst hn
        simp [claimsWindow, hv, expStep]
      · subst hn
        have hc' : ¬ n > P.now + t := by omega
        simp [claimsWindow, hv, hc', expStep]
    | num i =>
      rcases hn with hn | ⟨n, hn, hc⟩
      · subst hn
        simp [claimsWindow, hv, expStep]
      · subst hn
        have hc' : ¬ n > P.now + t := by omega
        simp [claimsWindow, hv, hc', expStep]
  | expPast t e ht hi hn he hc =>
    have hv := (tolReads_iff tol t).1 ht
    subst he
    cases iat with
    | other => exact absurd rfl hi
    | absent =>
      rcases hn with hn | ⟨n, hn, hn'⟩
      · subst hn
        simp [claimsWindow, hv, expStep, hc]
      · subst hn
        have hc' : ¬ n > P.now + t := by omega
        simp [claimsWindow, hv, hc', expStep, hc]
    | num i =>
      rcases hn with hn | ⟨n, hn, hn'⟩
      · subst hn
        simp [claimsWindow, hv, expStep, hc]
      · subst hn
        have hc' : ¬ n > P.now + t := by omega
        simp [claimsWindow, hv, hc', expStep, hc]
  | passes t ht hi hn he =>
    have hv := (tolReads_iff tol t).1 ht
    have hexp : expStep P t exp = Outcome.returned := by
      rcases he with he | ⟨e, he, hc⟩
      · subst he
        rfl
      · subst he
        have hc' : ¬ e ≤ P.now - t := by omega
        simp [expStep, hc']
    cases iat with
    | other => exact absurd rfl hi
    | absent =>
      rcases hn with hn | ⟨n, hn, hn'⟩
      · subst hn
        simp [claimsWindow, hv, hexp]
      · subst hn
        have hc' : ¬ n > P.now + t := by omega
        simp [claimsWindow, hv, hc', hexp]
    | num i =>
      rcases hn with hn | ⟨n, hn, hn'⟩
      · subst hn
        simp [claimsWindow, hv, hexp]
      · subst hn
        have hc' : ¬ n > P.now + t := by omega
        simp [claimsWindow, hv, hc', hexp]

variable (P : Params) (Q : Asks) (iat nbf exp : Claim) (tol : Tol)

/-- The join: the program computes the relation, on every input. -/
theorem claimsWindow_iff (o : Outcome) :
    claimsWindow P iat nbf exp tol = o ↔ ClaimsWindow P iat nbf exp tol o := by
  constructor
  · intro h
    subst h
    exact claimsWindow_holds P iat nbf exp tol
  · exact claimsWindow_of_holds P iat nbf exp tol o

/-! ## The asked program, its soundness and totality, and the entry point -/

theorem claimsWindowAsked_sound (o : Outcome) (h : claimsWindowAsked Q iat nbf exp tol = some o)
    (hA : Agrees Q P) : claimsWindow P iat nbf exp tol = o := by
  unfold claimsWindowAsked at h
  split at h
  · rename_i hv
    simp only [Option.some.injEq] at h
    subst h
    simp [claimsWindow, hv]
  · split at h
    · simp at h
    · rename_i n hq
      simp only [Option.some.injEq] at h
      have hp : P.now = n := hA n hq
      cases P
      simp only at hp
      subst hp
      exact h

theorem claimsWindowAsked_total :
    claimsWindowAsked P.asks iat nbf exp tol = some (claimsWindow P iat nbf exp tol) := by
  unfold claimsWindowAsked Params.asks
  split
  · rename_i hv
    simp [claimsWindow, hv]
  · rfl

theorem claimsWindowRun_sound (now : Option Int) (o : Outcome)
    (h : claimsWindowRun iat nbf exp tol now = some o) (hC : Covers now P) :
    claimsWindow P iat nbf exp tol = o :=
  claimsWindowAsked_sound P { now := now } iat nbf exp tol o h hC

-- clause 2 on the entry point: past an accepted option, with no reading there is no outcome
theorem claimsWindowRun_none (h : tol ≠ Tol.other) : claimsWindowRun iat nbf exp tol none = none := by
  cases tol with
  | absent => rfl
  | num n => rfl
  | other => exact absurd rfl h

-- clause 1 on the entry point: a refused option is refused with no reading, whatever is recorded
theorem claimsWindowRun_other (now : Option Int) :
    claimsWindowRun iat nbf exp Tol.other now = some Outcome.badTolerance := rfl

/-! ## The named theorems -/

theorem returns_iff :
    claimsWindow P iat nbf exp tol = Outcome.returned ↔
    ∃ t, (tol = Tol.absent ∧ t = 0 ∨ tol = Tol.num t) ∧ iat ≠ Claim.other ∧
      (nbf = Claim.absent ∨ ∃ n, nbf = Claim.num n ∧ n ≤ P.now + t) ∧
      (exp = Claim.absent ∨ ∃ e, exp = Claim.num e ∧ P.now - t < e) := by
  rw [claimsWindow_iff]
  constructor
  · intro h
    cases h with
    | passes t ht hi hn he =>
      refine ⟨t, ?_, hi, hn, he⟩
      cases ht with
      | absent => exact Or.inl ⟨rfl, rfl⟩
      | num n => exact Or.inr rfl
  · rintro ⟨t, ht, hi, hn, he⟩
    have ht' : TolReads tol t := by
      rcases ht with ⟨h1, h2⟩ | h1
      · subst h1
        subst h2
        exact TolReads.absent
      · subst h1
        exact TolReads.num t
    exact ClaimsWindow.passes t ht' hi hn he

theorem expired_iff :
    claimsWindow P iat nbf exp tol = Outcome.expired ↔
    ∃ t e, (tol = Tol.absent ∧ t = 0 ∨ tol = Tol.num t) ∧ iat ≠ Claim.other ∧
      (nbf = Claim.absent ∨ ∃ n, nbf = Claim.num n ∧ n ≤ P.now + t) ∧
      exp = Claim.num e ∧ e ≤ P.now - t := by
  rw [claimsWindow_iff]
  constructor
  · intro h
    cases h with
    | expPast t e ht hi hn he hc =>
      refine ⟨t, e, ?_, hi, hn, he, hc⟩
      cases ht with
      | absent => exact Or.inl ⟨rfl, rfl⟩
      | num n => exact Or.inr rfl
  · rintro ⟨t, e, ht, hi, hn, he, hc⟩
    have ht' : TolReads tol t := by
      rcases ht with ⟨h1, h2⟩ | h1
      · subst h1
        subst h2
        exact TolReads.absent
      · subst h1
        exact TolReads.num t
    exact ClaimsWindow.expPast t e ht' hi hn he hc

theorem absent_tolerance :
    claimsWindow P iat nbf exp Tol.absent = claimsWindow P iat nbf exp (Tol.num 0) := rfl

theorem widen_tolerance (t d : Int) (hd : 0 ≤ d)
    (h : claimsWindow P iat nbf exp (Tol.num t) = Outcome.returned) :
    claimsWindow P iat nbf exp (Tol.num (t + d)) = Outcome.returned := by
  rw [returns_iff] at h ⊢
  rcases h with ⟨t', ht, hi, hn, he⟩
  have htt : t' = t := by
    rcases ht with ⟨h1, _⟩ | h1
    · cases h1
    · cases h1
      rfl
  subst htt
  refine ⟨t' + d, Or.inr rfl, hi, ?_, ?_⟩
  · rcases hn with hn | ⟨n, hn, hc⟩
    · exact Or.inl hn
    · exact Or.inr ⟨n, hn, by omega⟩
  · rcases he with he | ⟨e, he, hc⟩
    · exact Or.inl he
    · exact Or.inr ⟨e, he, by omega⟩

-- stretch
theorem invalid_iff (k : Key) :
    claimsWindow P iat nbf exp tol = Outcome.invalid k ↔
    tol ≠ Tol.other ∧
    ((k = Key.iat ∧ iat = Claim.other) ∨ (k = Key.nbf ∧ iat ≠ Claim.other ∧ nbf = Claim.other) ∨
     (k = Key.exp ∧ iat ≠ Claim.other ∧
       (nbf = Claim.absent ∨ ∃ n t, tol.val = some t ∧ nbf = Claim.num n ∧ n ≤ P.now + t) ∧
       exp = Claim.other)) := by
  rw [claimsWindow_iff]
  have hne : ∀ t, TolReads tol t → tol ≠ Tol.other := by
    intro t ht hc
    subst hc
    exact tolReads_other t ht
  constructor
  · intro h
    cases h with
    | iatNotNumber t ht hi => exact ⟨hne t ht, Or.inl ⟨rfl, hi⟩⟩
    | nbfNotNumber t ht hi hn => exact ⟨hne t ht, Or.inr (Or.inl ⟨rfl, hi, hn⟩)⟩
    | expNotNumber t ht hi hn he =>
      refine ⟨hne t ht, Or.inr (Or.inr ⟨rfl, hi, ?_, he⟩)⟩
      rcases hn with hn | ⟨n, hn, hc⟩
      · exact Or.inl hn
      · exact Or.inr ⟨n, t, (tolReads_iff tol t).1 ht, hn, hc⟩
  · rintro ⟨htol, hk⟩
    have hv : ∃ t, tol.val = some t := by
      cases tol with
      | absent => exact ⟨0, rfl⟩
      | num n => exact ⟨n, rfl⟩
      | other => exact absurd rfl htol
    rcases hv with ⟨t, hv⟩
    have ht := (tolReads_iff tol t).2 hv
    rcases hk with ⟨hk, hi⟩ | ⟨hk, hi, hn⟩ | ⟨hk, hi, hn, he⟩
    · subst hk
      exact ClaimsWindow.iatNotNumber t ht hi
    · subst hk
      exact ClaimsWindow.nbfNotNumber t ht hi hn
    · subst hk
      have hn' : NbfPasses P t nbf := by
        rcases hn with hn | ⟨n, t', hv', hn, hc⟩
        · exact Or.inl hn
        · rw [hv] at hv'
          simp only [Option.some.injEq] at hv'
          subst hv'
          exact Or.inr ⟨n, hn, hc⟩
      exact ClaimsWindow.expNotNumber t ht hi hn' he

end Assure.JoseClaimsWindow
