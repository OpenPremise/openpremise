/-
M-MSAL-AUTH-CODE-FLOW: the checks msal makes on the callback of a sign-in, in
ConfidentialClientApplication.acquire_token_by_auth_code_flow (inherited from ClientApplication), at the releases
1.39.0 and 1.37.0. The statement, its clauses and the cited lines are in premises/nodes/M-MSAL-AUTH-CODE-FLOW.

The redemption of the code and the hash of the nonce are parameters. The Prop is written from the statement's
clauses; the program is written from the control flow of the cited source; the join ties the two. The program over
answers that may be absent, its two theorems, the table lookup and the entry point serve the conformance run.
-/

namespace Assure.MsalAuthCodeFlow

/-- A Python str, by its code points. -/
abbrev Str := List Nat

/-- The member nonce of the claims dict, by its Python kind. -/
inductive NonceClaim where
  | absent           -- no member nonce, or the member is None
  | str (s : Str)    -- a str
  | other            -- any other value: a number, a bool, a list or a dict
  deriving Repr, DecidableEq

/-- The member id_token_claims of the returned dict, by its kind. -/
inductive IdClaims where
  | absent                     -- the key is not in the dict
  | notDict                    -- present and not a dict
  | dict (nonce : NonceClaim)  -- present and a dict, with its member nonce
  deriving Repr, DecidableEq

/-- What the model reads of the dict the redemption returned. -/
structure Resp where
  accessToken : Bool   -- the key access_token is in the dict
  claims : IdClaims      -- the member id_token_claims
  refreshIn : Bool     -- the key refresh_in is in the dict
  deriving Repr, DecidableEq

/-- What the redemption did. -/
inductive Redeem where
  | raised                 -- it raised
  | returned (r : Resp)    -- it returned a dict
  deriving Repr, DecidableEq

/-- What the model reads of auth_code_flow. -/
structure Flow where
  state : Option Str            -- the member state
  nonce : Option Str            -- the member nonce: none where the key is absent
  codeVerifier : Option Str     -- the member code_verifier: none where the key is absent
  redirectUri : Option Str      -- the member redirect_uri: none where it is absent or None
  scope : Option (List Str)     -- the member scope, a list of strs: none where it is absent or None
  claimsChallenge : Option Str  -- the member claims_challenge: none where it is absent or None
  deriving Repr, DecidableEq

/-- What the model reads of auth_response. -/
structure Callback where
  state : Option Str
  code : Option Str
  error : Option Str
  errorDescription : Option Str   -- the member error_description
  errorUri : Option Str           -- the member error_uri
  deriving Repr, DecidableEq

/-- The question to the redemption: the arguments the call hands it, each as the call passes it. The model
    compares none of them and only hands them on in the key. The headers are not in it. -/
structure RedeemKey where
  code : Str                  -- the callback's code
  redirectUri : Option Str    -- redirect_uri: the flow's member
  scope : Option (List Str)   -- scope: the flow's member
  codeVerifier : Str          -- code_verifier in data: the flow's member
  claims : Option Str         -- claims in data: the flow's popped claims_challenge
  deriving Repr, DecidableEq

structure Params where
  redeem : RedeemKey → Redeem   -- the redemption, under the arguments it is handed
  nonceHash : Str → Str         -- the hash of a nonce

structure Asks where
  redeem : RedeemKey → Option Redeem
  nonceHash : Str → Option Str

inductive Outcome where
  | stateMissing                                                          -- clause 2
  | stateMismatch                                                         -- clause 3
  | redeemRaised                                                          -- clause 4
  | errorReturned (error : Str) (errorDescription errorUri : Option Str)  -- clause 5
  | neither                                                               -- clause 6
  | claimsNotDict                                                         -- clause 8
  | nonceMismatch (expected : Str)                                        -- clause 9: the hash the message shows
  | returned (accessToken : Bool)                                         -- clauses 7 and 10
  deriving Repr, DecidableEq

/-- Clause 0: a member is true when it is a str that is not empty. -/
def truthy : Option Str → Bool
  | some (_ :: _) => true
  | _ => false

/-- Clause 5: a member is kept only where it is true. -/
def keep : Option Str → Option Str
  | some (x :: xs) => some (x :: xs)
  | _ => none

/-! ## The program, from the control flow of the cited source -/

/-- The program: lines 601-639 of msal/oauth2cli/oauth2.py, then lines 302-329 of msal/oauth2cli/oidc.py, in
    their order (1.39.0's line numbers). -/
def acquireTokenByAuthCodeFlow (P : Params) (f : Flow) (c : Callback) : Outcome :=
  -- clause 1: the chain hands both dicts down to the state test, which comes first
  if truthy f.state then
    if f.state = c.state then
      match c.code with
      | some (x :: xs) =>
        -- the code is true: the redemption, under the arguments the call passes
        match P.redeem
            { code := x :: xs, redirectUri := f.redirectUri, scope := f.scope,
              codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } with
        | Redeem.raised => Outcome.redeemRaised
        | Redeem.returned r =>
          match r.claims with
          | IdClaims.absent => Outcome.returned r.accessToken
          | IdClaims.notDict => Outcome.claimsNotDict
          | IdClaims.dict n =>
            if n = NonceClaim.str (P.nonceHash (f.nonce.getD [])) then Outcome.returned r.accessToken
            else Outcome.nonceMismatch (P.nonceHash (f.nonce.getD []))
      | _ =>
        match c.error with
        | some (y :: ys) => Outcome.errorReturned (y :: ys) (keep c.errorDescription) (keep c.errorUri)
        | _ => Outcome.neither
    else Outcome.stateMismatch
  else Outcome.stateMissing

/-! ## The Prop, from the statement's clauses -/

/-- Clause 0: a member is true when it holds a str that is not empty. -/
def Truthy (o : Option Str) : Prop := ∃ s, o = some s ∧ s ≠ []

/-- Clause 5: the member d of the error dict is kept from o: d holds a str exactly when o holds that str and it
    is not empty. -/
def Keeps (o d : Option Str) : Prop := ∀ s, d = some s ↔ (o = some s ∧ s ≠ [])

/-- The behaviour, one case per exit, each with its own test and the passing of every earlier test. -/
inductive AcquiresTokenByAuthCodeFlow (P : Params) (f : Flow) (c : Callback) : Outcome → Prop where
  /-- Clauses 1 and 2: the flow's state is false. -/
  | stateMissing (hs : ¬ Truthy f.state) : AcquiresTokenByAuthCodeFlow P f c Outcome.stateMissing
  /-- Clause 3: the flow's state is true and not equal to the callback's. -/
  | stateMismatch (hs : Truthy f.state) (he : f.state ≠ c.state) :
      AcquiresTokenByAuthCodeFlow P f c Outcome.stateMismatch
  /-- Clause 4: the states are equal, the code is true, and the redemption under the key raised. -/
  | redeemRaised (hs : Truthy f.state) (he : f.state = c.state) (code : Str) (hc : c.code = some code)
      (hn : code ≠ [])
      (hr : P.redeem
          { code := code, redirectUri := f.redirectUri, scope := f.scope,
            codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } = Redeem.raised) :
      AcquiresTokenByAuthCodeFlow P f c Outcome.redeemRaised
  /-- Clause 5: the states are equal, the code is false and the error is true; the dict holds the error and the
      two members kept from the callback. -/
  | errorReturned (hs : Truthy f.state) (he : f.state = c.state) (hc : ¬ Truthy c.code) (e : Str)
      (her : c.error = some e) (hne : e ≠ []) (d u : Option Str) (hd : Keeps c.errorDescription d)
      (hu : Keeps c.errorUri u) :
      AcquiresTokenByAuthCodeFlow P f c (Outcome.errorReturned e d u)
  /-- Clause 6: the states are equal and both the code and the error are false. -/
  | neither (hs : Truthy f.state) (he : f.state = c.state) (hc : ¬ Truthy c.code) (her : ¬ Truthy c.error) :
      AcquiresTokenByAuthCodeFlow P f c Outcome.neither
  /-- Clause 8: the redemption returned a dict whose id_token_claims is present and not a dict. -/
  | claimsNotDict (hs : Truthy f.state) (he : f.state = c.state) (code : Str) (hc : c.code = some code)
      (hn : code ≠ []) (r : Resp)
      (hr : P.redeem
          { code := code, redirectUri := f.redirectUri, scope := f.scope,
            codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } = Redeem.returned r)
      (hk : r.claims = IdClaims.notDict) :
      AcquiresTokenByAuthCodeFlow P f c Outcome.claimsNotDict
  /-- Clause 9: the claims are a dict whose nonce claim is not the str the hash gives for the flow's nonce; the
      message shows that hash. -/
  | nonceMismatch (hs : Truthy f.state) (he : f.state = c.state) (code : Str) (hc : c.code = some code)
      (hn : code ≠ []) (r : Resp)
      (hr : P.redeem
          { code := code, redirectUri := f.redirectUri, scope := f.scope,
            codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } = Redeem.returned r)
      (n : NonceClaim) (hk : r.claims = IdClaims.dict n)
      (hm : n ≠ NonceClaim.str (P.nonceHash (f.nonce.getD []))) :
      AcquiresTokenByAuthCodeFlow P f c (Outcome.nonceMismatch (P.nonceHash (f.nonce.getD [])))
  /-- Clauses 7, 9 and 10: the claims are absent, or a dict whose nonce claim is the str the hash gives; the
      returned dict holds access_token exactly when the redemption's did. -/
  | returned (hs : Truthy f.state) (he : f.state = c.state) (code : Str) (hc : c.code = some code)
      (hn : code ≠ []) (r : Resp)
      (hr : P.redeem
          { code := code, redirectUri := f.redirectUri, scope := f.scope,
            codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } = Redeem.returned r)
      (hk : r.claims = IdClaims.absent ∨
        r.claims = IdClaims.dict (NonceClaim.str (P.nonceHash (f.nonce.getD [])))) :
      AcquiresTokenByAuthCodeFlow P f c (Outcome.returned r.accessToken)

/-! ## The program over answers that may be absent, the table and the entry point -/

/-- The program over answers that may be absent: the same control flow, the redemption read once under the key
    of clause 4 and the hash once for the flow's nonce, each only where the program reads it; an absent answer
    gives no outcome. -/
def acquireTokenByAuthCodeFlowAsked (Q : Asks) (f : Flow) (c : Callback) : Option Outcome :=
  -- clause 1: the state test comes first
  if truthy f.state then
    if f.state = c.state then
      match c.code with
      | some (x :: xs) =>
        match Q.redeem
            { code := x :: xs, redirectUri := f.redirectUri, scope := f.scope,
              codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } with
        | none => none
        | some Redeem.raised => some Outcome.redeemRaised
        | some (Redeem.returned r) =>
          match r.claims with
          | IdClaims.absent => some (Outcome.returned r.accessToken)
          | IdClaims.notDict => some Outcome.claimsNotDict
          | IdClaims.dict n =>
            match Q.nonceHash (f.nonce.getD []) with
            | none => none
            | some h =>
              if n = NonceClaim.str h then some (Outcome.returned r.accessToken)
              else some (Outcome.nonceMismatch h)
      | _ =>
        match c.error with
        | some (y :: ys) => some (Outcome.errorReturned (y :: ys) (keep c.errorDescription) (keep c.errorUri))
        | _ => some Outcome.neither
    else some Outcome.stateMismatch
  else some Outcome.stateMissing

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ k a, Q.redeem k = some a → P.redeem k = a) ∧ (∀ k a, Q.nonceHash k = some a → P.nonceHash k = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { redeem := fun k => some (P.redeem k), nonceHash := fun k => some (P.nonceHash k) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the program over the two recorded tables. -/
def acquireTokenByAuthCodeFlowRun (f : Flow) (c : Callback) (redeem : List (RedeemKey × Redeem))
    (nonceHash : List (Str × Str)) : Option Outcome :=
  acquireTokenByAuthCodeFlowAsked { redeem := ask redeem, nonceHash := ask nonceHash } f c

/-- P gives each row's answer. -/
def Covers (redeem : List (RedeemKey × Redeem)) (nonceHash : List (Str × Str)) (P : Params) : Prop :=
  (∀ k a, (k, a) ∈ redeem → P.redeem k = a) ∧ (∀ k a, (k, a) ∈ nonceHash → P.nonceHash k = a)

/-! ## The domain and the environment -/

/-- A str whose every code point is at most 1114111. -/
def strInRange (s : Str) : Bool := s.all (fun n => decide (n ≤ 1114111))

/-- An absent member, or a str in range. -/
def optInRange : Option Str → Bool
  | none => true
  | some s => strInRange s

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. Every code point of a member, and of each str of the flow's scope, is at most
    1114111, and every code point of the flow's nonce is below 128. A flow whose state is true and equal to the
    callback's holds a nonce and holds code_verifier. No length is bounded. -/
def inDomain (f : Flow) (c : Callback) : Bool :=
  optInRange f.state && f.nonce.all (fun s => s.all (fun n => decide (n < 128))) && optInRange c.state &&
  optInRange c.code && optInRange c.error && optInRange c.errorDescription && optInRange c.errorUri &&
  optInRange f.codeVerifier && optInRange f.redirectUri && f.scope.all (fun l => l.all strInRange) &&
  optInRange f.claimsChallenge &&
  (!(truthy f.state && decide (f.state = c.state)) || f.nonce.isSome) &&
  (!(truthy f.state && decide (f.state = c.state)) || f.codeVerifier.isSome)

/-- The environment: the recorded redemptions for which agreement with the library is claimed and on which a
    case counts. Read from the recorded table alone. No recorded dict holds the key refresh_in. A raise passes. -/
def redemptionInScope (redeem : List (RedeemKey × Redeem)) : Bool :=
  redeem.all (fun row =>
    match row.2 with
    | Redeem.raised => true
    | Redeem.returned r => !r.refreshIn)

/-! ## The two readings of the truth test and of the kept member -/

theorem truthy_iff (o : Option Str) : truthy o = true ↔ Truthy o := by
  cases o with
  | none => simp [truthy, Truthy]
  | some s =>
    cases s with
    | nil => simp [truthy, Truthy]
    | cons x xs => simp [truthy, Truthy]

theorem truthy_false_iff (o : Option Str) : truthy o = false ↔ ¬ Truthy o := by
  rw [← truthy_iff]; cases truthy o <;> simp

theorem keeps_iff (o d : Option Str) : Keeps o d ↔ d = keep o := by
  constructor
  · intro h
    cases o with
    | none =>
      cases d with
      | none => rfl
      | some s => exact absurd ((h s).mp rfl).1 (by simp)
    | some s =>
      cases s with
      | nil =>
        cases d with
        | none => rfl
        | some t =>
          have h1 := ((h t).mp rfl)
          exact absurd (Option.some.inj h1.1) (fun e => h1.2 e.symm)
      | cons x xs =>
        have h1 := (h (x :: xs)).mpr ⟨rfl, by simp⟩
        simp [keep, h1]
  · intro h s
    subst h
    cases o with
    | none => simp [keep]
    | some t =>
      cases t with
      | nil => simp [keep]
      | cons x xs => simp [keep]; intro e; subst e; simp

theorem keeps_keep (o : Option Str) : Keeps o (keep o) := (keeps_iff o (keep o)).mpr rfl

/-! ## The join -/

section
variable (P : Params) (Q : Asks) (f : Flow) (c : Callback)

theorem program_sat : AcquiresTokenByAuthCodeFlow P f c (acquireTokenByAuthCodeFlow P f c) := by
  unfold acquireTokenByAuthCodeFlow
  split
  · rename_i hs
    have hs' := (truthy_iff _).mp hs
    split
    · rename_i he
      split
      · rename_i x xs hc
        split
        · rename_i hr
          exact AcquiresTokenByAuthCodeFlow.redeemRaised hs' he (x :: xs) hc (by simp) hr
        · rename_i r hr
          split
          · rename_i hk
            exact AcquiresTokenByAuthCodeFlow.returned hs' he (x :: xs) hc (by simp) r hr (Or.inl hk)
          · rename_i hk
            exact AcquiresTokenByAuthCodeFlow.claimsNotDict hs' he (x :: xs) hc (by simp) r hr hk
          · rename_i n hk
            split
            · rename_i hm
              subst hm
              exact AcquiresTokenByAuthCodeFlow.returned hs' he (x :: xs) hc (by simp) r hr (Or.inr hk)
            · rename_i hm
              exact AcquiresTokenByAuthCodeFlow.nonceMismatch hs' he (x :: xs) hc (by simp) r hr n hk hm
      · rename_i hc
        have hc' : ¬ Truthy c.code := by
          intro ⟨s, h1, h2⟩
          cases s with
          | nil => exact h2 rfl
          | cons x xs => exact hc x xs h1
        split
        · rename_i y ys her
          exact AcquiresTokenByAuthCodeFlow.errorReturned hs' he hc' (y :: ys) her (by simp) _ _
            (keeps_keep _) (keeps_keep _)
        · rename_i her
          have her' : ¬ Truthy c.error := by
            intro ⟨s, h1, h2⟩
            cases s with
            | nil => exact h2 rfl
            | cons y ys => exact her y ys h1
          exact AcquiresTokenByAuthCodeFlow.neither hs' he hc' her'
    · rename_i he
      exact AcquiresTokenByAuthCodeFlow.stateMismatch hs' he
  · rename_i hs
    exact AcquiresTokenByAuthCodeFlow.stateMissing (fun h => hs ((truthy_iff _).mpr h))

theorem prop_program (o : Outcome) (h : AcquiresTokenByAuthCodeFlow P f c o) :
    acquireTokenByAuthCodeFlow P f c = o := by
  cases h with
  | stateMissing hs =>
    have hs' := (truthy_false_iff _).mpr hs
    simp [acquireTokenByAuthCodeFlow, hs']
  | stateMismatch hs he =>
    have hs' := (truthy_iff _).mpr hs
    simp [acquireTokenByAuthCodeFlow, hs', he]
  | redeemRaised hs he code hc hn hr =>
    have hs' := (truthy_iff _).mpr hs
    have hs2 : truthy c.state = true := he ▸ hs'
    cases code with
    | nil => exact absurd rfl hn
    | cons x xs => simp [acquireTokenByAuthCodeFlow, hs2, he, hc, hr]
  | errorReturned hs he hc e her hne d u hd hu =>
    have hs' := (truthy_iff _).mpr hs
    have hs2 : truthy c.state = true := he ▸ hs'
    rw [keeps_iff] at hd hu
    subst hd hu
    cases e with
    | nil => exact absurd rfl hne
    | cons y ys =>
      cases hcc : c.code with
      | none => simp [acquireTokenByAuthCodeFlow, hs2, he, hcc, her]
      | some s =>
        cases s with
        | nil => simp [acquireTokenByAuthCodeFlow, hs2, he, hcc, her]
        | cons x xs => exact absurd ⟨x :: xs, hcc, by simp⟩ hc
  | neither hs he hc her =>
    have hs' := (truthy_iff _).mpr hs
    have hs2 : truthy c.state = true := he ▸ hs'
    have hcode : c.code = none ∨ c.code = some [] := by
      cases hcc : c.code with
      | none => exact Or.inl rfl
      | some s =>
        cases s with
        | nil => exact Or.inr rfl
        | cons x xs => exact absurd ⟨x :: xs, hcc, by simp⟩ hc
    have herr : c.error = none ∨ c.error = some [] := by
      cases hce : c.error with
      | none => exact Or.inl rfl
      | some s =>
        cases s with
        | nil => exact Or.inr rfl
        | cons y ys => exact absurd ⟨y :: ys, hce, by simp⟩ her
    rcases hcode with hcode | hcode <;> rcases herr with herr | herr <;>
      simp [acquireTokenByAuthCodeFlow, hs2, he, hcode, herr]
  | claimsNotDict hs he code hc hn r hr hk =>
    have hs' := (truthy_iff _).mpr hs
    have hs2 : truthy c.state = true := he ▸ hs'
    cases code with
    | nil => exact absurd rfl hn
    | cons x xs => simp [acquireTokenByAuthCodeFlow, hs2, he, hc, hr, hk]
  | nonceMismatch hs he code hc hn r hr n hk hm =>
    have hs' := (truthy_iff _).mpr hs
    have hs2 : truthy c.state = true := he ▸ hs'
    cases code with
    | nil => exact absurd rfl hn
    | cons x xs => simp [acquireTokenByAuthCodeFlow, hs2, he, hc, hr, hk, hm]
  | returned hs he code hc hn r hr hk =>
    have hs' := (truthy_iff _).mpr hs
    have hs2 : truthy c.state = true := he ▸ hs'
    cases code with
    | nil => exact absurd rfl hn
    | cons x xs =>
      cases hk with
      | inl hk => simp [acquireTokenByAuthCodeFlow, hs2, he, hc, hr, hk]
      | inr hk => simp [acquireTokenByAuthCodeFlow, hs2, he, hc, hr, hk]

/-- The join: the program computes the Prop, for every parameter and every input. -/
theorem acquireTokenByAuthCodeFlow_iff (o : Outcome) :
    acquireTokenByAuthCodeFlow P f c = o ↔ AcquiresTokenByAuthCodeFlow P f c o := by
  constructor
  · intro h; subst h; exact program_sat P f c
  · exact prop_program P f c o

end

/-! ## The program over answers that may be absent, against the program -/

section
variable (P : Params) (Q : Asks) (f : Flow) (c : Callback)

theorem acquireTokenByAuthCodeFlowAsked_sound (o : Outcome)
    (h : acquireTokenByAuthCodeFlowAsked Q f c = some o) (hA : Agrees Q P) :
    acquireTokenByAuthCodeFlow P f c = o := by
  cases hs : truthy f.state with
  | false =>
    simp [acquireTokenByAuthCodeFlowAsked, hs] at h
    subst h
    simp [acquireTokenByAuthCodeFlow, hs]
  | true =>
    by_cases he : f.state = c.state
    · have hs2 : truthy c.state = true := he ▸ hs
      rcases hcc : c.code with _ | _ | ⟨x, xs⟩
      · rcases herr : c.error with _ | _ | ⟨y, ys⟩ <;>
          simp [acquireTokenByAuthCodeFlowAsked, hs2, he, hcc, herr] at h <;> subst h <;>
          simp [acquireTokenByAuthCodeFlow, hs2, he, hcc, herr]
      · rcases herr : c.error with _ | _ | ⟨y, ys⟩ <;>
          simp [acquireTokenByAuthCodeFlowAsked, hs2, he, hcc, herr] at h <;> subst h <;>
          simp [acquireTokenByAuthCodeFlow, hs2, he, hcc, herr]
      · cases hq : Q.redeem
            { code := x :: xs, redirectUri := f.redirectUri, scope := f.scope,
              codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } with
        | none => simp [acquireTokenByAuthCodeFlowAsked, hs2, he, hcc, hq] at h
        | some a =>
          have hp := hA.1 _ _ hq
          cases a with
          | raised =>
            simp [acquireTokenByAuthCodeFlowAsked, hs2, he, hcc, hq] at h
            subst h
            simp [acquireTokenByAuthCodeFlow, hs2, he, hcc, hp]
          | returned r =>
            rcases hk : r.claims with _ | _ | n
            · simp [acquireTokenByAuthCodeFlowAsked, hs2, he, hcc, hq, hk] at h
              subst h
              simp [acquireTokenByAuthCodeFlow, hs2, he, hcc, hp, hk]
            · simp [acquireTokenByAuthCodeFlowAsked, hs2, he, hcc, hq, hk] at h
              subst h
              simp [acquireTokenByAuthCodeFlow, hs2, he, hcc, hp, hk]
            · cases hq2 : Q.nonceHash (f.nonce.getD []) with
              | none => simp [acquireTokenByAuthCodeFlowAsked, hs2, he, hcc, hq, hk, hq2] at h
              | some hh =>
                have hp2 := hA.2 _ _ hq2
                by_cases hm : n = NonceClaim.str hh
                · simp [acquireTokenByAuthCodeFlowAsked, hs2, he, hcc, hq, hk, hq2, hm] at h
                  subst h
                  simp [acquireTokenByAuthCodeFlow, hs2, he, hcc, hp, hk, hp2, hm]
                · simp [acquireTokenByAuthCodeFlowAsked, hs2, he, hcc, hq, hk, hq2, hm] at h
                  subst h
                  simp [acquireTokenByAuthCodeFlow, hs2, he, hcc, hp, hk, hp2, hm]
    · simp [acquireTokenByAuthCodeFlowAsked, hs, he] at h
      subst h
      simp [acquireTokenByAuthCodeFlow, hs, he]

theorem acquireTokenByAuthCodeFlowAsked_total :
    acquireTokenByAuthCodeFlowAsked P.asks f c = some (acquireTokenByAuthCodeFlow P f c) := by
  cases hs : truthy f.state with
  | false => simp [acquireTokenByAuthCodeFlowAsked, acquireTokenByAuthCodeFlow, hs]
  | true =>
    by_cases he : f.state = c.state
    · have hs2 : truthy c.state = true := he ▸ hs
      rcases hcc : c.code with _ | _ | ⟨x, xs⟩
      · rcases herr : c.error with _ | _ | ⟨y, ys⟩ <;>
          simp [acquireTokenByAuthCodeFlowAsked, acquireTokenByAuthCodeFlow, hs2, he, hcc, herr]
      · rcases herr : c.error with _ | _ | ⟨y, ys⟩ <;>
          simp [acquireTokenByAuthCodeFlowAsked, acquireTokenByAuthCodeFlow, hs2, he, hcc, herr]
      · cases hp : P.redeem
            { code := x :: xs, redirectUri := f.redirectUri, scope := f.scope,
              codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } with
        | raised => simp [acquireTokenByAuthCodeFlowAsked, acquireTokenByAuthCodeFlow, Params.asks, hs2, he, hcc, hp]
        | returned r =>
          rcases hk : r.claims with _ | _ | n
          · simp [acquireTokenByAuthCodeFlowAsked, acquireTokenByAuthCodeFlow, Params.asks, hs2, he, hcc, hp, hk]
          · simp [acquireTokenByAuthCodeFlowAsked, acquireTokenByAuthCodeFlow, Params.asks, hs2, he, hcc, hp, hk]
          · by_cases hm : n = NonceClaim.str (P.nonceHash (f.nonce.getD []))
            · simp [acquireTokenByAuthCodeFlowAsked, acquireTokenByAuthCodeFlow, Params.asks, hs2, he, hcc, hp,
                hk, hm]
            · simp [acquireTokenByAuthCodeFlowAsked, acquireTokenByAuthCodeFlow, Params.asks, hs2, he, hcc, hp,
                hk, hm]
    · simp [acquireTokenByAuthCodeFlowAsked, acquireTokenByAuthCodeFlow, hs, he]

/-- A helper for the entry point's soundness: an answer the table gives is one of its rows. -/
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    simp only [ask] at h
    split at h
    · rename_i hk
      subst hk
      cases h
      exact List.Mem.head _
    · exact List.Mem.tail _ (ih h)

theorem acquireTokenByAuthCodeFlowRun_sound (redeem : List (RedeemKey × Redeem)) (nonceHash : List (Str × Str))
    (o : Outcome) (h : acquireTokenByAuthCodeFlowRun f c redeem nonceHash = some o)
    (hC : Covers redeem nonceHash P) : acquireTokenByAuthCodeFlow P f c = o :=
  acquireTokenByAuthCodeFlowAsked_sound P _ f c o h
    ⟨fun k a hk => hC.1 k a (ask_mem redeem k a hk), fun k a hk => hC.2 k a (ask_mem nonceHash k a hk)⟩

/-! ## The named theorems -/

theorem stateMissing_iff :
    acquireTokenByAuthCodeFlow P f c = Outcome.stateMissing ↔ truthy f.state = false := by
  rw [acquireTokenByAuthCodeFlow_iff, truthy_false_iff]
  constructor
  · intro h; cases h with
    | stateMissing hs => exact hs
  · intro h; exact AcquiresTokenByAuthCodeFlow.stateMissing h

theorem stateMismatch_iff :
    acquireTokenByAuthCodeFlow P f c = Outcome.stateMismatch ↔ truthy f.state = true ∧ f.state ≠ c.state := by
  rw [acquireTokenByAuthCodeFlow_iff, truthy_iff]
  constructor
  · intro h; cases h with
    | stateMismatch hs he => exact ⟨hs, he⟩
  · intro ⟨hs, he⟩; exact AcquiresTokenByAuthCodeFlow.stateMismatch hs he

-- clauses 2 and 3 on the entry point: a refused state asks nothing, so the empty tables give the outcome
theorem state_refused_asks_nothing (h : truthy f.state = false ∨ f.state ≠ c.state) :
    acquireTokenByAuthCodeFlowRun f c [] [] = some (acquireTokenByAuthCodeFlow P f c) := by
  unfold acquireTokenByAuthCodeFlowRun acquireTokenByAuthCodeFlowAsked acquireTokenByAuthCodeFlow
  cases h with
  | inl hs => simp [hs]
  | inr he =>
    cases hs : truthy f.state with
    | false => rfl
    | true => simp [he]

theorem errorReturned_iff (e : Str) (d u : Option Str) :
    acquireTokenByAuthCodeFlow P f c = Outcome.errorReturned e d u ↔
    truthy f.state = true ∧ f.state = c.state ∧ truthy c.code = false ∧ c.error = some e ∧ e ≠ [] ∧
      d = keep c.errorDescription ∧ u = keep c.errorUri := by
  rw [acquireTokenByAuthCodeFlow_iff, truthy_iff, truthy_false_iff, ← keeps_iff, ← keeps_iff]
  constructor
  · intro h; cases h with
    | errorReturned hs he hc e her hne d u hd hu => exact ⟨hs, he, hc, her, hne, hd, hu⟩
  · intro ⟨hs, he, hc, her, hne, hd, hu⟩
    exact AcquiresTokenByAuthCodeFlow.errorReturned hs he hc e her hne d u hd hu

theorem returns_iff (a : Bool) :
    acquireTokenByAuthCodeFlow P f c = Outcome.returned a ↔
    ∃ code r, truthy f.state = true ∧ f.state = c.state ∧ c.code = some code ∧ code ≠ [] ∧
      P.redeem
          { code := code, redirectUri := f.redirectUri, scope := f.scope,
            codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } = Redeem.returned r ∧
      a = r.accessToken ∧
      (r.claims = IdClaims.absent ∨ r.claims = IdClaims.dict (NonceClaim.str (P.nonceHash (f.nonce.getD [])))) := by
  rw [acquireTokenByAuthCodeFlow_iff]
  constructor
  · intro h; cases h with
    | returned hs he code hc hn r hr hk => exact ⟨code, r, (truthy_iff _).mpr hs, he, hc, hn, hr, rfl, hk⟩
  · intro ⟨code, r, hs, he, hc, hn, hr, ha, hk⟩
    subst ha
    exact AcquiresTokenByAuthCodeFlow.returned ((truthy_iff _).mp hs) he code hc hn r hr hk

theorem nonceMismatch_iff (h : Str) :
    acquireTokenByAuthCodeFlow P f c = Outcome.nonceMismatch h ↔
    ∃ code r n, truthy f.state = true ∧ f.state = c.state ∧ c.code = some code ∧ code ≠ [] ∧
      P.redeem
          { code := code, redirectUri := f.redirectUri, scope := f.scope,
            codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } = Redeem.returned r ∧
      r.claims = IdClaims.dict n ∧
      n ≠ NonceClaim.str (P.nonceHash (f.nonce.getD [])) ∧ h = P.nonceHash (f.nonce.getD []) := by
  rw [acquireTokenByAuthCodeFlow_iff]
  constructor
  · intro hp; cases hp with
    | nonceMismatch hs he code hc hn r hr n hk hm =>
      exact ⟨code, r, n, (truthy_iff _).mpr hs, he, hc, hn, hr, hk, hm, rfl⟩
  · intro ⟨code, r, n, hs, he, hc, hn, hr, hk, hm, hh⟩
    subst hh
    exact AcquiresTokenByAuthCodeFlow.nonceMismatch ((truthy_iff _).mp hs) he code hc hn r hr n hk hm

-- stretch: with no true code, the outcome does not depend on either parameter
theorem no_code_reads_nothing (P' : Params) (h : truthy c.code = false) :
    acquireTokenByAuthCodeFlow P f c = acquireTokenByAuthCodeFlow P' f c := by
  have hcode : c.code = none ∨ c.code = some [] := by
    cases hcc : c.code with
    | none => exact Or.inl rfl
    | some s =>
      cases s with
      | nil => exact Or.inr rfl
      | cons x xs => rw [hcc] at h; simp [truthy] at h
  rcases hcode with hcode | hcode <;> simp [acquireTokenByAuthCodeFlow, hcode]

end

end Assure.MsalAuthCodeFlow
