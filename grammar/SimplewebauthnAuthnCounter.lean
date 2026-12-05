/-
M-SIMPLEWEBAUTHN-AUTHN-COUNTER: @simplewebauthn/server 13.3.3, `verifyAuthenticationResponse`, the part of it that
decides what a caller acts on: whether the call resolves, with which `verified` and which `newCounter`, or what it
rejects with. It runs from the parse of the device data (`authenticatorData`) to the return: the parse, the RP ID
match, the user presence and user verification tests under the two rule sets, the counter rule against the stored
counter, the backup-flags test and the signature check.

Texts are JavaScript strings taken as their UTF-16 code units (`List Nat`); bytes are `List UInt8`; the two counters
are `Nat`. The parse, the RP ID match and the signature check are the fields of `Params`. `VerifiesResponse` is
written from the statement's clauses; `verifyResponse` is written from the source's control flow;
`verifyResponse_iff` joins them. `verifyResponseAsked` and `verifyResponseRun` are the program over answers that may
be absent and over finite tables, for the conformance run.
-/

namespace Assure.SimplewebauthnAuthnCounter

/-- What the parse of the device data did (clause 1). -/
inductive Parsed where
  | raised                                                              -- it raised
  | parsed (rpIdHash : List UInt8) (up uv be bs : Bool) (counter : Nat)  -- it returned these fields
  deriving Repr, DecidableEq

/-- What the RP ID match did (clause 3). -/
inductive Matched where
  | raised                     -- it raised
  | matched (rpID : List Nat)  -- it resolved to this RP ID, as UTF-16 code units
  deriving Repr, DecidableEq

/-- What the signature check did (clauses 10 and 11). -/
inductive Checked where
  | raised                     -- it raised
  | returned (verified : Bool) -- it resolved to this boolean
  deriving Repr, DecidableEq

/-- The value of advancedFIDOConfig.userVerification (clauses 4 and 5). -/
inductive FidoUV where
  | required
  | preferred
  | discouraged
  | other                      -- any other value, absent included
  deriving Repr, DecidableEq

/-- The expectedRPID argument by its kind (clause 2). -/
inductive RPIDArg where
  | one (rpID : List Nat)             -- a string
  | many (rpIDs : List (List Nat))    -- an array of strings
  deriving Repr, DecidableEq

/-- The inputs of a call that the scope leaves free. Texts are UTF-16 code units. -/
structure Call where
  authData : List Nat        -- response.response.authenticatorData
  signature : List Nat       -- response.response.signature
  rpID : RPIDArg             -- expectedRPID
  requireUV : Bool           -- requireUserVerification; true where the call leaves it out
  fido : Option FidoUV       -- advancedFIDOConfig: none where left out
  storedCounter : Nat        -- credential.counter
  publicKey : List UInt8     -- credential.publicKey
  deriving Repr, DecidableEq

/-- The question the signature check is asked: the signature text, the device data text, the public key. -/
abbrev CheckKey := List Nat × List Nat × List UInt8

def Call.checkKey (c : Call) : CheckKey := (c.signature, c.authData, c.publicKey)

/-- Clause 2 as a function: a string becomes the list of that one string; an array is taken as it is. -/
def RPIDArg.list : RPIDArg → List (List Nat)
  | RPIDArg.one s => [s]
  | RPIDArg.many l => l

structure Params where
  parse : List Nat → Parsed                          -- clause 1, keyed by the device data text
  rpMatch : List UInt8 → List (List Nat) → Matched   -- clause 3, keyed by the hash and the list
  check : CheckKey → Checked                         -- clauses 10 and 11

structure Asks where
  parse : List Nat → Option Parsed
  rpMatch : List UInt8 → List (List Nat) → Option Matched
  check : CheckKey → Option Checked

inductive Outcome where
  | parseRaised                                  -- clause 1: the parse's own exception
  | rpIDRaised                                   -- clause 3: the match's own exception
  | userVerificationRequired                     -- clauses 4 and 7: one class, one message
  | userNotPresent                               -- clause 6
  | counterRejected (counter stored : Nat)       -- clause 8: the message shows counter, then the stored one
  | backupFlagsInvalid                           -- clause 9: InvalidBackupFlags
  | checkRaised                                  -- clause 10: the check's own exception
  | returned (verified : Bool) (newCounter : Nat) (userVerified : Bool) (rpID : List Nat)  -- clause 11
  deriving Repr, DecidableEq

/-! ## The program, from the source's control flow -/

/-- The flag tests, in the source's order: with a FIDO setting, only the value `required` tests a flag, and it
    tests `uv` alone; with none, `up` is tested first and then, when the flag holds, `uv`. The result is the
    rejection, or `none` where the tests pass. -/
def flagStop (c : Call) (up uv : Bool) : Option Outcome :=
  match c.fido with
  | some FidoUV.required => if !uv then some Outcome.userVerificationRequired else none
  | some FidoUV.preferred => none
  | some FidoUV.discouraged => none
  | some FidoUV.other => none
  | none =>
    if !up then some Outcome.userNotPresent
    else if c.requireUV && !uv then some Outcome.userVerificationRequired
    else none

/-- After the flag tests: the counter rule, the backup-flags test, the check and the return. -/
def afterFlags (P : Params) (c : Call) (n : Nat) (uv be bs : Bool) (r : List Nat) : Outcome :=
  if (0 < n ∨ 0 < c.storedCounter) ∧ n ≤ c.storedCounter then Outcome.counterRejected n c.storedCounter
  else if be = false ∧ bs = true then Outcome.backupFlagsInvalid
  else
    match P.check c.checkKey with
    | Checked.raised => Outcome.checkRaised
    | Checked.returned v => Outcome.returned v n uv r

/-- The program: the parse, the match on the list, the flag tests, then `afterFlags`. -/
def verifyResponse (P : Params) (c : Call) : Outcome :=
  match P.parse c.authData with
  | Parsed.raised => Outcome.parseRaised
  | Parsed.parsed hh up uv be bs n =>
    match P.rpMatch hh c.rpID.list with
    | Matched.raised => Outcome.rpIDRaised
    | Matched.matched r =>
      match flagStop c up uv with
      | some o => o
      | none => afterFlags P c n uv be bs r

/-! ## The Prop, from the statement's clauses -/

/-- How the list of expected RP IDs is formed. -/
inductive ExpectedList : RPIDArg → List (List Nat) → Prop where
  /-- Clause 2: a string gives the list of that one string. -/
  | one (s : List Nat) : ExpectedList (RPIDArg.one s) [s]
  /-- Clause 2: an array gives itself. -/
  | many (l : List (List Nat)) : ExpectedList (RPIDArg.many l) l

theorem expectedList_iff (a : RPIDArg) (l : List (List Nat)) : ExpectedList a l ↔ a.list = l := by
  constructor
  · intro h
    cases h <;> rfl
  · intro h
    subst h
    cases a with
    | one s => exact ExpectedList.one s
    | many l => exact ExpectedList.many l

/-- The flag tests that pass: clause 4's test under the setting `required`, clauses 6 and 7's with no setting;
    under the other three values no flag is tested (clause 5). -/
def FlagsPass (c : Call) (up uv : Bool) : Prop :=
  (c.fido = some FidoUV.required → uv = true) ∧               -- clause 4
  (c.fido = none → up = true ∧ (c.requireUV = true → uv = true))  -- clauses 6 and 7

/-- The outcome of a call, one case per exit, each carrying its own test and the passing of every earlier one. -/
inductive VerifiesResponse (P : Params) (c : Call) : Outcome → Prop where
  /-- Clause 1: the parse raised. -/
  | parseRaised (hp : P.parse c.authData = Parsed.raised) : VerifiesResponse P c Outcome.parseRaised
  /-- Clauses 1, 2 and 3: the parse returned; the match on the expected list raised. -/
  | rpIDRaised (hh : List UInt8) (up uv be bs : Bool) (n : Nat) (l : List (List Nat))
      (hp : P.parse c.authData = Parsed.parsed hh up uv be bs n) (hl : ExpectedList c.rpID l)
      (hm : P.rpMatch hh l = Matched.raised) : VerifiesResponse P c Outcome.rpIDRaised
  /-- Clause 4: the match resolved, the setting is `required` and `uv` is false. -/
  | fidoUVRequired (hh : List UInt8) (up uv be bs : Bool) (n : Nat) (l : List (List Nat)) (r : List Nat)
      (hp : P.parse c.authData = Parsed.parsed hh up uv be bs n) (hl : ExpectedList c.rpID l)
      (hm : P.rpMatch hh l = Matched.matched r) (hf : c.fido = some FidoUV.required) (hv : uv = false) :
      VerifiesResponse P c Outcome.userVerificationRequired
  /-- Clause 6: the match resolved, there is no setting and `up` is false. -/
  | notPresent (hh : List UInt8) (up uv be bs : Bool) (n : Nat) (l : List (List Nat)) (r : List Nat)
      (hp : P.parse c.authData = Parsed.parsed hh up uv be bs n) (hl : ExpectedList c.rpID l)
      (hm : P.rpMatch hh l = Matched.matched r) (hf : c.fido = none) (hu : up = false) :
      VerifiesResponse P c Outcome.userNotPresent
  /-- Clause 7: no setting, `up` true, the flag true and `uv` false. -/
  | uvRequired (hh : List UInt8) (up uv be bs : Bool) (n : Nat) (l : List (List Nat)) (r : List Nat)
      (hp : P.parse c.authData = Parsed.parsed hh up uv be bs n) (hl : ExpectedList c.rpID l)
      (hm : P.rpMatch hh l = Matched.matched r) (hf : c.fido = none) (hu : up = true)
      (hq : c.requireUV = true) (hv : uv = false) :
      VerifiesResponse P c Outcome.userVerificationRequired
  /-- Clause 8: the flag tests passed and the counter rule rejects. -/
  | counter (hh : List UInt8) (up uv be bs : Bool) (n : Nat) (l : List (List Nat)) (r : List Nat)
      (hp : P.parse c.authData = Parsed.parsed hh up uv be bs n) (hl : ExpectedList c.rpID l)
      (hm : P.rpMatch hh l = Matched.matched r) (hg : FlagsPass c up uv)
      (hn : (0 < n ∨ 0 < c.storedCounter) ∧ n ≤ c.storedCounter) :
      VerifiesResponse P c (Outcome.counterRejected n c.storedCounter)
  /-- Clause 9: the counter rule passed and the backup flags are the false-true pair. -/
  | backup (hh : List UInt8) (up uv be bs : Bool) (n : Nat) (l : List (List Nat)) (r : List Nat)
      (hp : P.parse c.authData = Parsed.parsed hh up uv be bs n) (hl : ExpectedList c.rpID l)
      (hm : P.rpMatch hh l = Matched.matched r) (hg : FlagsPass c up uv)
      (hn : ¬ ((0 < n ∨ 0 < c.storedCounter) ∧ n ≤ c.storedCounter)) (hb : be = false ∧ bs = true) :
      VerifiesResponse P c Outcome.backupFlagsInvalid
  /-- Clause 10: the backup flags passed and the check, on the signature, the device data and the key, raised. -/
  | checkRaised (hh : List UInt8) (up uv be bs : Bool) (n : Nat) (l : List (List Nat)) (r : List Nat)
      (hp : P.parse c.authData = Parsed.parsed hh up uv be bs n) (hl : ExpectedList c.rpID l)
      (hm : P.rpMatch hh l = Matched.matched r) (hg : FlagsPass c up uv)
      (hn : ¬ ((0 < n ∨ 0 < c.storedCounter) ∧ n ≤ c.storedCounter)) (hb : ¬ (be = false ∧ bs = true))
      (hk : P.check (c.signature, c.authData, c.publicKey) = Checked.raised) :
      VerifiesResponse P c Outcome.checkRaised
  /-- Clause 11: the check resolved to v; the call resolves with v, the parsed counter, `uv` and the RP ID. -/
  | returned (hh : List UInt8) (up uv be bs : Bool) (n : Nat) (l : List (List Nat)) (r : List Nat) (v : Bool)
      (hp : P.parse c.authData = Parsed.parsed hh up uv be bs n) (hl : ExpectedList c.rpID l)
      (hm : P.rpMatch hh l = Matched.matched r) (hg : FlagsPass c up uv)
      (hn : ¬ ((0 < n ∨ 0 < c.storedCounter) ∧ n ≤ c.storedCounter)) (hb : ¬ (be = false ∧ bs = true))
      (hk : P.check (c.signature, c.authData, c.publicKey) = Checked.returned v) :
      VerifiesResponse P c (Outcome.returned v n uv r)

/-! ## The join -/

theorem flagStop_none (c : Call) (up uv : Bool) : flagStop c up uv = none ↔ FlagsPass c up uv := by
  unfold flagStop FlagsPass
  cases hf : c.fido with
  | none => cases up <;> cases uv <;> cases c.requireUV <;> simp
  | some k => cases k <;> cases uv <;> simp

theorem flagStop_some (c : Call) (up uv : Bool) (o : Outcome) (h : flagStop c up uv = some o) :
    (c.fido = some FidoUV.required ∧ uv = false ∧ o = Outcome.userVerificationRequired) ∨
    (c.fido = none ∧ up = false ∧ o = Outcome.userNotPresent) ∨
    (c.fido = none ∧ up = true ∧ c.requireUV = true ∧ uv = false ∧ o = Outcome.userVerificationRequired) := by
  unfold flagStop at h
  cases hf : c.fido with
  | none =>
    rw [hf] at h
    cases up <;> cases uv <;> cases hq : c.requireUV <;> simp_all
  | some k =>
    rw [hf] at h
    cases k <;> cases uv <;> simp_all

theorem verifyResponse_holds (P : Params) (c : Call) : VerifiesResponse P c (verifyResponse P c) := by
  unfold verifyResponse
  split
  · next hp => exact VerifiesResponse.parseRaised hp
  · next hh up uv be bs n hp =>
    have hl : ExpectedList c.rpID c.rpID.list := (expectedList_iff _ _).2 rfl
    split
    · next hm => exact VerifiesResponse.rpIDRaised hh up uv be bs n _ hp hl hm
    · next r hm =>
      split
      · next o hs =>
        rcases flagStop_some c up uv o hs with ⟨hf, hv, ho⟩ | ⟨hf, hu, ho⟩ | ⟨hf, hu, hq, hv, ho⟩
        · subst ho; exact VerifiesResponse.fidoUVRequired hh up uv be bs n _ r hp hl hm hf hv
        · subst ho; exact VerifiesResponse.notPresent hh up uv be bs n _ r hp hl hm hf hu
        · subst ho; exact VerifiesResponse.uvRequired hh up uv be bs n _ r hp hl hm hf hu hq hv
      · next hs =>
        have hg := (flagStop_none c up uv).1 hs
        unfold afterFlags
        by_cases hn : (0 < n ∨ 0 < c.storedCounter) ∧ n ≤ c.storedCounter
        · simp only [hn, and_self, ite_true]
          exact VerifiesResponse.counter hh up uv be bs n _ r hp hl hm hg hn
        · simp only [hn, ite_false]
          by_cases hb : be = false ∧ bs = true
          · simp only [hb, and_self, ite_true]
            exact VerifiesResponse.backup hh up uv be bs n _ r hp hl hm hg hn hb
          · simp only [hb, ite_false]
            split
            · next hk => exact VerifiesResponse.checkRaised hh up uv be bs n _ r hp hl hm hg hn hb hk
            · next v hk => exact VerifiesResponse.returned hh up uv be bs n _ r v hp hl hm hg hn hb hk

theorem verifyResponse_unique (P : Params) (c : Call) (o : Outcome) (h : VerifiesResponse P c o) :
    verifyResponse P c = o := by
  cases h with
  | parseRaised hp => simp only [verifyResponse, hp]
  | rpIDRaised hh up uv be bs n l hp hl hm =>
    rw [← (expectedList_iff _ _).1 hl] at hm
    simp only [verifyResponse, hp, hm]
  | fidoUVRequired hh up uv be bs n l r hp hl hm hf hv =>
    rw [← (expectedList_iff _ _).1 hl] at hm
    simp only [verifyResponse, hp, hm, flagStop, hf, hv]
    rfl
  | notPresent hh up uv be bs n l r hp hl hm hf hu =>
    rw [← (expectedList_iff _ _).1 hl] at hm
    simp only [verifyResponse, hp, hm, flagStop, hf, hu]
    rfl
  | uvRequired hh up uv be bs n l r hp hl hm hf hu hq hv =>
    rw [← (expectedList_iff _ _).1 hl] at hm
    simp only [verifyResponse, hp, hm, flagStop, hf, hu, hq, hv]
    rfl
  | counter hh up uv be bs n l r hp hl hm hg hn =>
    rw [← (expectedList_iff _ _).1 hl] at hm
    simp only [verifyResponse, hp, hm, (flagStop_none c up uv).2 hg, afterFlags, hn, and_self, ite_true]
  | backup hh up uv be bs n l r hp hl hm hg hn hb =>
    rw [← (expectedList_iff _ _).1 hl] at hm
    simp only [verifyResponse, hp, hm, (flagStop_none c up uv).2 hg, afterFlags, hn, hb, and_self, ite_true,
      ite_false]
  | checkRaised hh up uv be bs n l r hp hl hm hg hn hb hk =>
    rw [← (expectedList_iff _ _).1 hl] at hm
    simp only [verifyResponse, hp, hm, (flagStop_none c up uv).2 hg, afterFlags, hn, hb, ite_false,
      Call.checkKey, hk]
  | returned hh up uv be bs n l r v hp hl hm hg hn hb hk =>
    rw [← (expectedList_iff _ _).1 hl] at hm
    simp only [verifyResponse, hp, hm, (flagStop_none c up uv).2 hg, afterFlags, hn, hb, ite_false,
      Call.checkKey, hk]

variable (P : Params) (Q : Asks) (c : Call)

/-- The join: the program's outcome is the outcome the Prop relates the call to, for every call and parameters. -/
theorem verifyResponse_iff (o : Outcome) : verifyResponse P c = o ↔ VerifiesResponse P c o := by
  constructor
  · intro h
    subst h
    exact verifyResponse_holds P c
  · exact verifyResponse_unique P c o

/-! ## The program over answers that may be absent, and the entry point for the conformance run -/

/-- `afterFlags` over answers that may be absent: the check is read last, and only where the program reads it. -/
def afterFlagsAsked (Q : Asks) (c : Call) (n : Nat) (uv be bs : Bool) (r : List Nat) : Option Outcome :=
  if (0 < n ∨ 0 < c.storedCounter) ∧ n ≤ c.storedCounter then some (Outcome.counterRejected n c.storedCounter)
  else if be = false ∧ bs = true then some Outcome.backupFlagsInvalid
  else
    match Q.check c.checkKey with
    | none => none
    | some Checked.raised => some Outcome.checkRaised
    | some (Checked.returned v) => some (Outcome.returned v n uv r)

/-- The program over answers that may be absent: the same reads in the same order; an absent answer it reads
    gives `none`. -/
def verifyResponseAsked (Q : Asks) (c : Call) : Option Outcome :=
  match Q.parse c.authData with
  | none => none
  | some Parsed.raised => some Outcome.parseRaised
  | some (Parsed.parsed hh up uv be bs n) =>
    match Q.rpMatch hh c.rpID.list with
    | none => none
    | some Matched.raised => some Outcome.rpIDRaised
    | some (Matched.matched r) =>
      match flagStop c up uv with
      | some o => some o
      | none => afterFlagsAsked Q c n uv be bs r

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ s a, Q.parse s = some a → P.parse s = a) ∧
  (∀ h l a, Q.rpMatch h l = some a → P.rpMatch h l = a) ∧
  (∀ k a, Q.check k = some a → P.check k = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { parse := fun s => some (P.parse s), rpMatch := fun h l => some (P.rpMatch h l),
    check := fun k => some (P.check k) }

theorem verifyResponseAsked_sound (o : Outcome) (h : verifyResponseAsked Q c = some o) (hA : Agrees Q P) :
    verifyResponse P c = o := by
  rcases hA with ⟨hAp, hAm, hAk⟩
  unfold verifyResponseAsked at h
  unfold verifyResponse
  split at h
  · simp at h
  · next hp =>
    rw [hAp _ _ hp]
    simp only [Option.some.injEq] at h
    exact h
  · next hh up uv be bs n hp =>
    rw [hAp _ _ hp]
    simp only
    split at h
    · simp at h
    · next hm =>
      rw [hAm _ _ _ hm]
      simp only [Option.some.injEq] at h
      exact h
    · next r hm =>
      rw [hAm _ _ _ hm]
      simp only
      split at h
      · next o' hs =>
        simp only [Option.some.injEq] at h
        exact h
      · next hs =>
        unfold afterFlagsAsked at h
        unfold afterFlags
        by_cases hn : (0 < n ∨ 0 < c.storedCounter) ∧ n ≤ c.storedCounter
        · simp only [hn, and_self, ite_true, Option.some.injEq] at h ⊢
          exact h
        · simp only [hn, ite_false] at h ⊢
          by_cases hb : be = false ∧ bs = true
          · simp only [hb, and_self, ite_true, Option.some.injEq] at h ⊢
            exact h
          · simp only [hb, ite_false] at h ⊢
            split at h
            · simp at h
            · next hk =>
              rw [hAk _ _ hk]
              simp only [Option.some.injEq] at h
              exact h
            · next v hk =>
              rw [hAk _ _ hk]
              simp only [Option.some.injEq] at h
              exact h

theorem verifyResponseAsked_total : verifyResponseAsked P.asks c = some (verifyResponse P c) := by
  unfold verifyResponseAsked verifyResponse Params.asks
  simp only
  cases hp : P.parse c.authData with
  | raised => rfl
  | parsed hh up uv be bs n =>
    simp only
    cases hm : P.rpMatch hh c.rpID.list with
    | raised => rfl
    | matched r =>
      simp only
      cases hs : flagStop c up uv with
      | some o => rfl
      | none =>
        simp only
        unfold afterFlagsAsked afterFlags
        by_cases hn : (0 < n ∨ 0 < c.storedCounter) ∧ n ≤ c.storedCounter
        · simp only [hn, and_self, ite_true]
        · simp only [hn, ite_false]
          by_cases hb : be = false ∧ bs = true
          · simp only [hb, and_self, ite_true]
          · simp only [hb, ite_false]
            cases hk : P.check c.checkKey with
            | raised => rfl
            | returned v => rfl

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

-- a helper for verifyResponseRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons p r ih =>
    rcases p with ⟨k', a'⟩
    by_cases hk : k' = k
    · subst hk
      simp only [ask, ite_true, Option.some.injEq] at h
      subst h
      exact List.Mem.head _
    · simp only [ask, hk, ite_false] at h
      exact List.Mem.tail _ (ih h)

def verifyResponseRun (c : Call) (parse : List (List Nat × Parsed))
    (rpMatch : List ((List UInt8 × List (List Nat)) × Matched)) (check : List (CheckKey × Checked)) :
    Option Outcome :=
  verifyResponseAsked { parse := ask parse, rpMatch := fun h l => ask rpMatch (h, l), check := ask check } c

/-- P gives each row's answer. -/
def Covers (parse : List (List Nat × Parsed)) (rpMatch : List ((List UInt8 × List (List Nat)) × Matched))
    (check : List (CheckKey × Checked)) (P : Params) : Prop :=
  (∀ s a, (s, a) ∈ parse → P.parse s = a) ∧
  (∀ h l a, ((h, l), a) ∈ rpMatch → P.rpMatch h l = a) ∧
  (∀ k a, (k, a) ∈ check → P.check k = a)

theorem verifyResponseRun_sound (parse : List (List Nat × Parsed))
    (rpMatch : List ((List UInt8 × List (List Nat)) × Matched)) (check : List (CheckKey × Checked))
    (o : Outcome) (h : verifyResponseRun c parse rpMatch check = some o) (hC : Covers parse rpMatch check P) :
    verifyResponse P c = o := by
  rcases hC with ⟨hp, hm, hk⟩
  refine verifyResponseAsked_sound P _ c o h ⟨?_, ?_, ?_⟩
  · intro s a hs
    exact hp s a (ask_mem parse s a hs)
  · intro hh l a hs
    exact hm hh l a (ask_mem rpMatch (hh, l) a hs)
  · intro k a hs
    exact hk k a (ask_mem check k a hs)

/-! ## The named theorems -/

theorem returned_iff (v : Bool) (n : Nat) (u : Bool) (r : List Nat) :
    verifyResponse P c = Outcome.returned v n u r ↔
    ∃ hh up be bs, P.parse c.authData = Parsed.parsed hh up u be bs n ∧
      P.rpMatch hh c.rpID.list = Matched.matched r ∧
      (c.fido = some FidoUV.required → u = true) ∧
      (c.fido = none → up = true ∧ (c.requireUV = true → u = true)) ∧
      ((n = 0 ∧ c.storedCounter = 0) ∨ c.storedCounter < n) ∧
      (be = true ∨ bs = false) ∧
      P.check c.checkKey = Checked.returned v := by
  rw [verifyResponse_iff]
  constructor
  · intro h
    cases h with
    | returned hh up uv be bs n' l r' v' hp hl hm hg hn hb hk =>
      rw [← (expectedList_iff _ _).1 hl] at hm
      refine ⟨hh, up, be, bs, hp, hm, hg.1, hg.2, ?_, ?_, hk⟩
      · omega
      · cases be <;> cases bs <;> simp_all
  · rintro ⟨hh, up, be, bs, hp, hm, hf, hg, hn, hb, hk⟩
    refine VerifiesResponse.returned hh up u be bs n _ r v hp ((expectedList_iff _ _).2 rfl) hm ⟨hf, hg⟩
      ?_ ?_ hk
    · omega
    · cases be <;> cases bs <;> simp_all

theorem returned_counter (v : Bool) (n : Nat) (u : Bool) (r : List Nat)
    (h : verifyResponse P c = Outcome.returned v n u r) :
    (n = 0 ∧ c.storedCounter = 0) ∨ c.storedCounter < n := by
  rcases (returned_iff P c v n u r).1 h with ⟨_, _, _, _, _, _, _, _, hn, _, _⟩
  exact hn

theorem fido_not_required_tests_no_flag (k : FidoUV) (hk : k ≠ FidoUV.required) (hf : c.fido = some k) :
    verifyResponse P c ≠ Outcome.userNotPresent ∧ verifyResponse P c ≠ Outcome.userVerificationRequired := by
  constructor
  · intro h
    rw [verifyResponse_iff] at h
    cases h with
    | notPresent _ _ _ _ _ _ _ _ _ _ _ hf' _ => rw [hf] at hf'; cases hf'
  · intro h
    rw [verifyResponse_iff] at h
    cases h with
    | fidoUVRequired _ _ _ _ _ _ _ _ _ _ _ hf' _ =>
      rw [hf] at hf'
      exact hk (Option.some.inj hf')
    | uvRequired _ _ _ _ _ _ _ _ _ _ _ hf' _ _ _ => rw [hf] at hf'; cases hf'

-- stretch
theorem counterRejected_iff (n s : Nat) :
    verifyResponse P c = Outcome.counterRejected n s ↔
    ∃ hh up uv be bs r, P.parse c.authData = Parsed.parsed hh up uv be bs n ∧
      P.rpMatch hh c.rpID.list = Matched.matched r ∧
      (c.fido = some FidoUV.required → uv = true) ∧
      (c.fido = none → up = true ∧ (c.requireUV = true → uv = true)) ∧
      s = c.storedCounter ∧ (0 < n ∨ 0 < s) ∧ n ≤ s := by
  rw [verifyResponse_iff]
  constructor
  · intro h
    cases h with
    | counter hh up uv be bs n' l r hp hl hm hg hn =>
      rw [← (expectedList_iff _ _).1 hl] at hm
      exact ⟨hh, up, uv, be, bs, r, hp, hm, hg.1, hg.2, rfl, hn.1, hn.2⟩
  · rintro ⟨hh, up, uv, be, bs, r, hp, hm, hf, hg, hs, hn, hle⟩
    subst hs
    exact VerifiesResponse.counter hh up uv be bs n _ r hp ((expectedList_iff _ _).2 rfl) hm ⟨hf, hg⟩ ⟨hn, hle⟩

/-! ## The domain -/

/-- A base64url text in the domain: 1 to 4096 code units, a length that is not one more than a multiple of
    four, and every unit a letter A to Z or a to z, a digit, the hyphen or the underscore. -/
def b64urlText (t : List Nat) : Bool :=
  decide (0 < t.length) && decide (t.length % 4 ≠ 1) && decide (t.length ≤ 4096) &&
  t.all (fun u => decide (65 ≤ u ∧ u ≤ 90) || decide (97 ≤ u ∧ u ≤ 122) || decide (48 ≤ u ∧ u ≤ 57) ||
    decide (u = 45) || decide (u = 95))

/-- An RP ID in the domain: at most 255 code units, each below 65536. -/
def rpIDText (s : List Nat) : Bool :=
  decide (s.length ≤ 255) && s.all (fun u => decide (u < 65536))

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The two texts are base64url texts as b64urlText says; an RP ID is as rpIDText
    says, and an array holds at most 16; the stored counter is at most 2 to the 53 minus 1; the public key is
    at most 1024 bytes. The flag and the FIDO setting are not bounded. -/
def inDomain (c : Call) : Bool :=
  b64urlText c.authData && b64urlText c.signature &&
  (match c.rpID with
   | RPIDArg.one s => rpIDText s
   | RPIDArg.many l => decide (l.length ≤ 16) && l.all rpIDText) &&
  decide (c.storedCounter ≤ 9007199254740991) && decide (c.publicKey.length ≤ 1024)

end Assure.SimplewebauthnAuthnCounter
