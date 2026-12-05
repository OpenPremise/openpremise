/-!
# next-auth 5.0.0-beta.32: the middleware gate, the inline form

The function `auth` that `NextAuth(config)` returns, called by a middleware as `auth(request, event)`, runs the
module-private function `handleAuth` of `lib/index.js` with no handler. This file states what that call settles to,
clause by clause (the clause numbers are those of the node's statement), as a relation `HandlesAuth`; computes it
by a program `handleAuth` written from the source text's control flow; and joins the two. The session call, the
parse of its response's body, the gate callback and the URL parse of a Location text are parameters.

For the conformance run the program is also written over answers that may be absent (`handleAuthAsked`), with
its soundness and totality, and an entry point over finite tables (`handleAuthRun`) with its soundness.
-/

namespace Assure.NextAuthMiddlewareGate

/-- What the session call answered. -/
inductive Session where
  | raised                                            -- the session call rejected
  | answered (ok : Bool) (cookies : List (List Nat))  -- a response: its ok flag, its set-cookie values in order
  deriving Repr, DecidableEq

/-- The session value the gate callback is handed. -/
inductive Sess where
  | null                -- null
  | value (id : Nat)    -- a value that is not null, by the label the run gives it
  deriving Repr, DecidableEq

/-- What the parse of the session response's body answered. -/
inductive Body where
  | raised              -- the parse rejected
  | parsed (s : Sess)   -- it resolved to this value
  deriving Repr, DecidableEq

/-- What the gate callback answered. -/
inductive Verdict where
  | raised                                              -- it threw or rejected
  | response (id : Nat) (location : Option (List Nat))  -- a Response; its Location header, none where absent
  | other (truthy : Bool)                               -- any value that is not a Response, by its truth value
  deriving Repr, DecidableEq

structure Params where
  session : Session                -- the session call on the request's headers and the config
  body    : Body                   -- the parse of that response's body
  gate    : Sess → Verdict         -- the gate callback on the session value
  parses  : List Nat → Bool        -- the URL parse of a Location text with no base: true where it returns

structure Asks where
  session : Option Session
  body    : Option Body
  gate    : Sess → Option Verdict
  parses  : List Nat → Option Bool

inductive Outcome where
  | sessionRaised                                                        -- clause 1
  | bodyRaised                                                           -- clause 2
  | gateRaised                                                           -- clause 5
  | urlRaised                                                            -- clause 6
  | custom (id : Nat) (cookies : List (List Nat))                        -- clause 7
  | redirect (page callbackUrl : List Nat) (cookies : List (List Nat))   -- clause 9
  | next (cookies : List (List Nat))                                     -- clauses 4, 8 and 9
  deriving Repr, DecidableEq

/-- Clause 9: the sign-in page, the configured page where one is given, else the base path followed by
    the text /signin. -/
def signInPage (signIn : Option (List Nat)) (basePath : List Nat) : List Nat :=
  match signIn with
  | some p => p
  | none => basePath ++ [47, 115, 105, 103, 110, 105, 110]

/-! ## The program, from the source text's control flow -/

/-- The branch on a falsy answer that is no Response (lines 171-180), and the pass on a truthy one: a truthy
    answer passes; a falsy one passes on the sign-in page and is redirected to it elsewhere. -/
def truthStep (signIn : Option (List Nat)) (basePath origin pathname : List Nat) (cs : List (List Nat))
    (b : Bool) : Outcome :=
  match b with
  | true => Outcome.next cs
  | false =>
    if pathname = signInPage signIn basePath then Outcome.next cs
    else Outcome.redirect (signInPage signIn basePath) (origin ++ pathname) cs

/-- Lines 150-185 on the gate's answer: the test against Response, its Location and the parse of it, then the
    truth test; every response carries the session's cookies. -/
def respond (P : Params) (signIn : Option (List Nat)) (basePath origin pathname : List Nat)
    (cs : List (List Nat)) : Verdict → Outcome
  | Verdict.raised => Outcome.gateRaised
  | Verdict.response id loc =>
    match loc with
    | none => Outcome.custom id cs
    | some l =>
      if l = [] then Outcome.custom id cs
      else
        match P.parses l with
        | true => Outcome.custom id cs
        | false => Outcome.urlRaised
  | Verdict.other b => truthStep signIn basePath origin pathname cs b

/-- Lines 146-149: the answer is true unless the config holds a gate, which is then asked with the session
    value. -/
def gateStep (P : Params) (hasGate : Bool) (signIn : Option (List Nat)) (basePath origin pathname : List Nat)
    (cs : List (List Nat)) (s : Sess) : Outcome :=
  match hasGate with
  | false => respond P signIn basePath origin pathname cs (Verdict.other true)
  | true => respond P signIn basePath origin pathname cs (P.gate s)

/-- Lines 144-185: the session call, the ok test and the parse of the body (lines 46-50), then the gate. -/
def handleAuth (P : Params) (hasGate : Bool) (signIn : Option (List Nat)) (basePath origin pathname : List Nat) :
    Outcome :=
  match P.session with
  | Session.raised => Outcome.sessionRaised
  | Session.answered ok cs =>
    match ok with
    | false => gateStep P hasGate signIn basePath origin pathname cs Sess.null
    | true =>
      match P.body with
      | Body.raised => Outcome.bodyRaised
      | Body.parsed s => gateStep P hasGate signIn basePath origin pathname cs s

/-! ## The Prop, from the statement's clauses -/

/-- The session value read from the session call's answer. -/
inductive ReadsAuth (P : Params) (cookies : List (List Nat)) : Sess → Prop where
  /-- Clause 3: a response that is not ok gives null, its body not parsed. -/
  | notOk : P.session = Session.answered false cookies → ReadsAuth P cookies Sess.null
  /-- Clause 3: an ok response gives the value its body parsed to, null included. -/
  | ok {s : Sess} : P.session = Session.answered true cookies → P.body = Body.parsed s → ReadsAuth P cookies s

/-- The sign-in page of clause 9. -/
inductive IsSignInPage : Option (List Nat) → List Nat → List Nat → Prop where
  /-- Clause 9: a configured page, neither undefined nor null, is the page. -/
  | configured (p basePath : List Nat) : IsSignInPage (some p) basePath p
  /-- Clause 9: with none, the page is the base path followed by the seven code points of /signin. -/
  | byDefault (basePath : List Nat) :
      IsSignInPage none basePath (basePath ++ [47, 115, 105, 103, 110, 105, 110])

/-- What the call `auth(request, event)` settles to, one case per exit shape, each with its own test and the
    passing of every earlier test. -/
inductive HandlesAuth (P : Params) (hasGate : Bool) (signIn : Option (List Nat)) (basePath origin pathname : List Nat) :
    Outcome → Prop where
  /-- Clause 1: the session call rejects, and the call rejects with it. -/
  | sessionRaised : P.session = Session.raised → HandlesAuth P hasGate signIn basePath origin pathname Outcome.sessionRaised
  /-- Clause 2: the response is ok and the parse of its body rejects. -/
  | bodyRaised {cs : List (List Nat)} : P.session = Session.answered true cs → P.body = Body.raised →
      HandlesAuth P hasGate signIn basePath origin pathname Outcome.bodyRaised
  /-- Clause 4: no gate (absent or not truthy): the response is the one `NextResponse.next()` returns, with the
      cookies of clause 10. -/
  | nextNoGate {cs : List (List Nat)} {s : Sess} : ReadsAuth P cs s → hasGate = false →
      HandlesAuth P hasGate signIn basePath origin pathname (Outcome.next cs)
  /-- Clause 5: the gate is asked with the session value and throws or rejects. -/
  | gateRaised {cs : List (List Nat)} {s : Sess} : ReadsAuth P cs s → hasGate = true → P.gate s = Verdict.raised →
      HandlesAuth P hasGate signIn basePath origin pathname Outcome.gateRaised
  /-- Clause 6: a Response whose Location is present and not empty, and the parse of it throws. -/
  | urlRaised {cs : List (List Nat)} {s : Sess} {id : Nat} {l : List Nat} : ReadsAuth P cs s → hasGate = true →
      P.gate s = Verdict.response id (some l) → l ≠ [] → P.parses l = false →
      HandlesAuth P hasGate signIn basePath origin pathname Outcome.urlRaised
  /-- Clause 7: a Response with no Location is the response, with the cookies of clause 10. -/
  | customNoLocation {cs : List (List Nat)} {s : Sess} {id : Nat} : ReadsAuth P cs s → hasGate = true →
      P.gate s = Verdict.response id none →
      HandlesAuth P hasGate signIn basePath origin pathname (Outcome.custom id cs)
  /-- Clause 7: a Response with an empty Location is the response, with the cookies of clause 10. -/
  | customEmpty {cs : List (List Nat)} {s : Sess} {id : Nat} : ReadsAuth P cs s → hasGate = true →
      P.gate s = Verdict.response id (some []) →
      HandlesAuth P hasGate signIn basePath origin pathname (Outcome.custom id cs)
  /-- Clause 7: a Response whose Location is a text the parse returned for is the response, whatever the
      same-action test says, with the cookies of clause 10. -/
  | customParsed {cs : List (List Nat)} {s : Sess} {id : Nat} {l : List Nat} : ReadsAuth P cs s → hasGate = true →
      P.gate s = Verdict.response id (some l) → l ≠ [] → P.parses l = true →
      HandlesAuth P hasGate signIn basePath origin pathname (Outcome.custom id cs)
  /-- Clause 8: a truthy answer that is no Response passes, with the cookies of clause 10. -/
  | nextTruthy {cs : List (List Nat)} {s : Sess} : ReadsAuth P cs s → hasGate = true →
      P.gate s = Verdict.other true →
      HandlesAuth P hasGate signIn basePath origin pathname (Outcome.next cs)
  /-- Clause 9: a falsy answer that is no Response, on the sign-in page, passes, with the cookies of clause 10. -/
  | nextOnPage {cs : List (List Nat)} {s : Sess} {page : List Nat} : ReadsAuth P cs s → hasGate = true →
      P.gate s = Verdict.other false → IsSignInPage signIn basePath page → pathname = page →
      HandlesAuth P hasGate signIn basePath origin pathname (Outcome.next cs)
  /-- Clause 9: a falsy answer that is no Response, off the sign-in page, is redirected to the page with the
      request's href as callbackUrl, with the cookies of clause 10. -/
  | redirect {cs : List (List Nat)} {s : Sess} {page : List Nat} : ReadsAuth P cs s → hasGate = true →
      P.gate s = Verdict.other false → IsSignInPage signIn basePath page → pathname ≠ page →
      HandlesAuth P hasGate signIn basePath origin pathname (Outcome.redirect page (origin ++ pathname) cs)

/-! ## The program over answers that may be absent, and the entry point -/

/-- `respond` over answers that may be absent: the URL parse is read only for a non-empty Location. -/
def respondAsked (Q : Asks) (signIn : Option (List Nat)) (basePath origin pathname : List Nat)
    (cs : List (List Nat)) : Verdict → Option Outcome
  | Verdict.raised => some Outcome.gateRaised
  | Verdict.response id loc =>
    match loc with
    | none => some (Outcome.custom id cs)
    | some l =>
      if l = [] then some (Outcome.custom id cs)
      else
        match Q.parses l with
        | none => none
        | some true => some (Outcome.custom id cs)
        | some false => some Outcome.urlRaised
  | Verdict.other b => some (truthStep signIn basePath origin pathname cs b)

/-- `gateStep` over answers that may be absent: the gate is read only where the config holds one. -/
def gateStepAsked (Q : Asks) (hasGate : Bool) (signIn : Option (List Nat)) (basePath origin pathname : List Nat)
    (cs : List (List Nat)) (s : Sess) : Option Outcome :=
  match hasGate with
  | false => respondAsked Q signIn basePath origin pathname cs (Verdict.other true)
  | true =>
    match Q.gate s with
    | none => none
    | some v => respondAsked Q signIn basePath origin pathname cs v

/-- The program over answers that may be absent: the session first and once, the parse only where the response
    is ok, the gate only where the config holds one, the URL parse only for a non-empty Location. -/
def handleAuthAsked (Q : Asks) (hasGate : Bool) (signIn : Option (List Nat)) (basePath origin pathname : List Nat) :
    Option Outcome :=
  match Q.session with
  | none => none
  | some Session.raised => some Outcome.sessionRaised
  | some (Session.answered ok cs) =>
    match ok with
    | false => gateStepAsked Q hasGate signIn basePath origin pathname cs Sess.null
    | true =>
      match Q.body with
      | none => none
      | some Body.raised => some Outcome.bodyRaised
      | some (Body.parsed s) => gateStepAsked Q hasGate signIn basePath origin pathname cs s

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ a, Q.session = some a → P.session = a) ∧ (∀ a, Q.body = some a → P.body = a) ∧
  (∀ s a, Q.gate s = some a → P.gate s = a) ∧ (∀ l a, Q.parses l = some a → P.parses l = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { session := some P.session, body := some P.body, gate := fun s => some (P.gate s),
    parses := fun l => some (P.parses l) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def handleAuthRun (hasGate : Bool) (signIn : Option (List Nat)) (basePath origin pathname : List Nat)
    (session : Option Session) (body : Option Body) (gate : List (Sess × Verdict)) (parses : List (List Nat × Bool)) :
    Option Outcome :=
  handleAuthAsked { session := session, body := body, gate := ask gate, parses := ask parses }
    hasGate signIn basePath origin pathname

/-- P gives each row's answer. -/
def Covers (session : Option Session) (body : Option Body) (gate : List (Sess × Verdict))
    (parses : List (List Nat × Bool)) (P : Params) : Prop :=
  (∀ a, session = some a → P.session = a) ∧ (∀ a, body = some a → P.body = a) ∧
  (∀ s a, (s, a) ∈ gate → P.gate s = a) ∧ (∀ l a, (l, a) ∈ parses → P.parses l = a)

/-- The cookies an outcome carries, where it is a response. -/
def Outcome.cookies : Outcome → Option (List (List Nat))
  | Outcome.custom _ cs => some cs
  | Outcome.redirect _ _ cs => some cs
  | Outcome.next cs => some cs
  | _ => none

/-! ## The domain -/

/-- A character the URL path setter writes as itself: a letter, a digit, or one of - _ ~ and /. -/
def pathChar (c : Nat) : Bool :=
  (decide (65 ≤ c) && decide (c ≤ 90)) || (decide (97 ≤ c) && decide (c ≤ 122)) ||
  (decide (48 ≤ c) && decide (c ≤ 57)) || c == 45 || c == 95 || c == 126 || c == 47

/-- Two path characters / in a row somewhere in the text. -/
def hasDoubleSlash : List Nat → Bool
  | a :: b :: r => (a == 47 && b == 47) || hasDoubleSlash (b :: r)
  | _ => false

/-- A path: it starts with /, holds only path characters, has no empty segment (no // inside it and no / at
    its end, the path / itself excepted) and is at most 256 characters long. -/
def pathOk (p : List Nat) : Bool :=
  decide (p.head? = some 47) && p.all pathChar && decide (p.length ≤ 256) &&
  (decide (p = [47]) || (!hasDoubleSlash p && decide (p.getLast? ≠ some 47)))

/-- An origin: the text http:// followed by a host name of 1 to 63 lower-case letters and digits, the first a
    letter. -/
def originOk (o : List Nat) : Bool :=
  decide (o.take 7 = [104, 116, 116, 112, 58, 47, 47]) && decide (o.drop 7 ≠ []) &&
  decide ((o.drop 7).length ≤ 63) &&
  (match o.drop 7 with
   | c :: _ => decide (97 ≤ c) && decide (c ≤ 122)
   | [] => false) &&
  (o.drop 7).all (fun c => (decide (97 ≤ c) && decide (c ≤ 122)) || (decide (48 ≤ c) && decide (c ≤ 57)))

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The request's path, the configured sign-in page where one is given and the base
    path are each a path as `pathOk` says, and the base path is not / alone; the origin is as `originOk` says.
    The flag for the gate callback is not bounded. -/
def inDomain (_hasGate : Bool) (signIn : Option (List Nat)) (basePath origin pathname : List Nat) : Bool :=
  pathOk pathname &&
  (match signIn with
   | none => true
   | some p => pathOk p) &&
  pathOk basePath && decide (basePath ≠ [47]) && originOk origin

/-! ## The join -/

variable (P : Params) (Q : Asks) (hasGate : Bool) (signIn : Option (List Nat)) (basePath origin pathname : List Nat)

/-- The relation of clause 3 holds exactly when the session answer and the parse give that value. -/
theorem readsAuth_iff (cs : List (List Nat)) (s : Sess) :
    ReadsAuth P cs s ↔ (P.session = Session.answered false cs ∧ s = Sess.null) ∨
      (P.session = Session.answered true cs ∧ P.body = Body.parsed s) := by
  constructor
  · intro h
    cases h with
    | notOk hs => exact Or.inl ⟨hs, rfl⟩
    | ok hs hb => exact Or.inr ⟨hs, hb⟩
  · intro h
    rcases h with ⟨hs, rfl⟩ | ⟨hs, hb⟩
    · exact ReadsAuth.notOk hs
    · exact ReadsAuth.ok hs hb

/-- The relation of clause 9 holds exactly when the program's reading gives that page. -/
theorem isSignInPage_iff (page : List Nat) :
    IsSignInPage signIn basePath page ↔ signInPage signIn basePath = page := by
  constructor
  · intro h
    cases h <;> rfl
  · intro h
    subst h
    cases signIn with
    | some p => exact IsSignInPage.configured p basePath
    | none => exact IsSignInPage.byDefault basePath

theorem respond_sat (cs : List (List Nat)) (s : Sess) (hr : ReadsAuth P cs s) (hg : hasGate = true) :
    HandlesAuth P hasGate signIn basePath origin pathname
      (respond P signIn basePath origin pathname cs (P.gate s)) := by
  cases hv : P.gate s with
  | raised => exact HandlesAuth.gateRaised hr hg hv
  | response id loc =>
    cases loc with
    | none => exact HandlesAuth.customNoLocation hr hg hv
    | some l =>
      by_cases hl : l = []
      · subst hl
        exact HandlesAuth.customEmpty hr hg hv
      · cases hp : P.parses l with
        | true =>
          simp only [respond, hl, ite_false, hp]
          exact HandlesAuth.customParsed hr hg hv hl hp
        | false =>
          simp only [respond, hl, ite_false, hp]
          exact HandlesAuth.urlRaised hr hg hv hl hp
  | other b =>
    cases b with
    | true => exact HandlesAuth.nextTruthy hr hg hv
    | false =>
      have hpg := (isSignInPage_iff signIn basePath (signInPage signIn basePath)).2 rfl
      by_cases he : pathname = signInPage signIn basePath
      · simp only [respond, truthStep, he, ite_true]
        exact HandlesAuth.nextOnPage hr hg hv hpg rfl
      · simp only [respond, truthStep, he, ite_false]
        exact HandlesAuth.redirect hr hg hv hpg he

theorem gateStep_sat (cs : List (List Nat)) (s : Sess) (hr : ReadsAuth P cs s) :
    HandlesAuth P hasGate signIn basePath origin pathname
      (gateStep P hasGate signIn basePath origin pathname cs s) := by
  cases hg : hasGate with
  | false => exact HandlesAuth.nextNoGate hr rfl
  | true => exact respond_sat P true signIn basePath origin pathname cs s hr rfl

/-- The program's outcome satisfies the Prop. -/
theorem handleAuth_sat :
    HandlesAuth P hasGate signIn basePath origin pathname (handleAuth P hasGate signIn basePath origin pathname) := by
  unfold handleAuth
  cases hs : P.session with
  | raised => exact HandlesAuth.sessionRaised hs
  | answered ok cs =>
    cases ok with
    | false => exact gateStep_sat P hasGate signIn basePath origin pathname cs Sess.null (ReadsAuth.notOk hs)
    | true =>
      cases hb : P.body with
      | raised => exact HandlesAuth.bodyRaised hs hb
      | parsed s => exact gateStep_sat P hasGate signIn basePath origin pathname cs s (ReadsAuth.ok hs hb)

/-- The program on a session value the relation of clause 3 reads. -/
theorem handleAuth_of_reads (cs : List (List Nat)) (s : Sess) (hr : ReadsAuth P cs s) :
    handleAuth P hasGate signIn basePath origin pathname = gateStep P hasGate signIn basePath origin pathname cs s := by
  cases hr with
  | notOk hs => simp only [handleAuth, hs]
  | ok hs hb => simp only [handleAuth, hs, hb]

/-- An outcome the Prop holds of is the program's. -/
theorem handleAuth_of_sat (o : Outcome) (h : HandlesAuth P hasGate signIn basePath origin pathname o) :
    handleAuth P hasGate signIn basePath origin pathname = o := by
  cases h with
  | sessionRaised hs => simp only [handleAuth, hs]
  | bodyRaised hs hb => simp only [handleAuth, hs, hb]
  | nextNoGate hr hg =>
    rw [handleAuth_of_reads P hasGate signIn basePath origin pathname _ _ hr]
    subst hg
    rfl
  | gateRaised hr hg hv =>
    rw [handleAuth_of_reads P hasGate signIn basePath origin pathname _ _ hr]
    subst hg
    simp only [gateStep, hv, respond]
  | urlRaised hr hg hv hl hp =>
    rw [handleAuth_of_reads P hasGate signIn basePath origin pathname _ _ hr]
    subst hg
    simp only [gateStep, hv, respond, hl, ite_false, hp]
  | customNoLocation hr hg hv =>
    rw [handleAuth_of_reads P hasGate signIn basePath origin pathname _ _ hr]
    subst hg
    simp only [gateStep, hv, respond]
  | customEmpty hr hg hv =>
    rw [handleAuth_of_reads P hasGate signIn basePath origin pathname _ _ hr]
    subst hg
    simp only [gateStep, hv, respond, ite_true]
  | customParsed hr hg hv hl hp =>
    rw [handleAuth_of_reads P hasGate signIn basePath origin pathname _ _ hr]
    subst hg
    simp only [gateStep, hv, respond, hl, ite_false, hp]
  | nextTruthy hr hg hv =>
    rw [handleAuth_of_reads P hasGate signIn basePath origin pathname _ _ hr]
    subst hg
    simp only [gateStep, hv, respond, truthStep]
  | nextOnPage hr hg hv hpg he =>
    rw [handleAuth_of_reads P hasGate signIn basePath origin pathname _ _ hr]
    subst hg
    have hp := (isSignInPage_iff signIn basePath _).1 hpg
    simp only [gateStep, hv, respond, truthStep, hp, he, ite_true]
  | redirect hr hg hv hpg he =>
    rw [handleAuth_of_reads P hasGate signIn basePath origin pathname _ _ hr]
    subst hg
    have hp := (isSignInPage_iff signIn basePath _).1 hpg
    simp only [gateStep, hv, respond, truthStep, hp, he, ite_false]

/-- The join: the program computes the Prop, on every input. -/
theorem handleAuth_iff (o : Outcome) :
    handleAuth P hasGate signIn basePath origin pathname = o ↔ HandlesAuth P hasGate signIn basePath origin pathname o := by
  constructor
  · intro h
    subst h
    exact handleAuth_sat P hasGate signIn basePath origin pathname
  · exact handleAuth_of_sat P hasGate signIn basePath origin pathname o

/-! ## The program over answers that may be absent: soundness and totality -/

theorem respondAsked_sound (cs : List (List Nat)) (v : Verdict) (o : Outcome)
    (h : respondAsked Q signIn basePath origin pathname cs v = some o)
    (hA : Agrees Q P) : respond P signIn basePath origin pathname cs v = o := by
  obtain ⟨_, _, _, h4⟩ := hA
  cases v with
  | raised =>
    simp only [respondAsked, Option.some.injEq] at h
    simp only [respond, h]
  | response id loc =>
    cases loc with
    | none =>
      simp only [respondAsked, Option.some.injEq] at h
      simp only [respond, h]
    | some l =>
      by_cases hl : l = []
      · subst hl
        simp only [respondAsked, ite_true, Option.some.injEq] at h
        simp only [respond, ite_true, h]
      · simp only [respondAsked, hl, ite_false] at h
        split at h
        · exact absurd h (by simp)
        · rename_i hq
          simp only [Option.some.injEq] at h
          simp only [respond, hl, ite_false, h4 l true hq, h]
        · rename_i hq
          simp only [Option.some.injEq] at h
          simp only [respond, hl, ite_false, h4 l false hq, h]
  | other b =>
    simp only [respondAsked, Option.some.injEq] at h
    simp only [respond, h]

theorem gateStepAsked_sound (cs : List (List Nat)) (s : Sess) (o : Outcome)
    (h : gateStepAsked Q hasGate signIn basePath origin pathname cs s = some o)
    (hA : Agrees Q P) : gateStep P hasGate signIn basePath origin pathname cs s = o := by
  cases hasGate with
  | false =>
    simp only [gateStepAsked] at h
    exact respondAsked_sound P Q signIn basePath origin pathname cs _ o h hA
  | true =>
    simp only [gateStepAsked] at h
    split at h
    · exact absurd h (by simp)
    · rename_i v hq
      simp only [gateStep, hA.2.2.1 s v hq]
      exact respondAsked_sound P Q signIn basePath origin pathname cs v o h hA

/-- Where the program over answers that may be absent gives an outcome, the program gives it on every P that
    gives each answer Q gives. -/
theorem handleAuthAsked_sound (o : Outcome) (h : handleAuthAsked Q hasGate signIn basePath origin pathname = some o)
    (hA : Agrees Q P) : handleAuth P hasGate signIn basePath origin pathname = o := by
  unfold handleAuthAsked at h
  split at h
  · exact absurd h (by simp)
  · rename_i hq
    simp only [Option.some.injEq] at h
    simp only [handleAuth, hA.1 _ hq, h]
  · rename_i ok cs hq
    have hs := hA.1 _ hq
    cases ok with
    | false =>
      simp only at h
      simp only [handleAuth, hs]
      exact gateStepAsked_sound P Q hasGate signIn basePath origin pathname cs Sess.null o h hA
    | true =>
      simp only at h
      split at h
      · exact absurd h (by simp)
      · rename_i hb
        simp only [Option.some.injEq] at h
        simp only [handleAuth, hs, hA.2.1 _ hb, h]
      · rename_i s hb
        simp only [handleAuth, hs, hA.2.1 _ hb]
        exact gateStepAsked_sound P Q hasGate signIn basePath origin pathname cs s o h hA

theorem respondAsked_total (cs : List (List Nat)) (v : Verdict) :
    respondAsked P.asks signIn basePath origin pathname cs v = some (respond P signIn basePath origin pathname cs v) := by
  cases v with
  | raised => rfl
  | response id loc =>
    cases loc with
    | none => rfl
    | some l =>
      by_cases hl : l = []
      · subst hl
        simp only [respondAsked, respond, ite_true]
      · cases hp : P.parses l with
        | true => simp only [respondAsked, respond, Params.asks, hl, ite_false, hp]
        | false => simp only [respondAsked, respond, Params.asks, hl, ite_false, hp]
  | other b => rfl

theorem gateStepAsked_total (cs : List (List Nat)) (s : Sess) :
    gateStepAsked P.asks hasGate signIn basePath origin pathname cs s =
      some (gateStep P hasGate signIn basePath origin pathname cs s) := by
  cases hasGate with
  | false =>
    simp only [gateStepAsked, gateStep]
    exact respondAsked_total P signIn basePath origin pathname cs _
  | true =>
    simp only [gateStepAsked, gateStep, Params.asks]
    exact respondAsked_total P signIn basePath origin pathname cs _

/-- On the parameters that answer every question as P does, the program over answers that may be absent gives
    the program's outcome. -/
theorem handleAuthAsked_total :
    handleAuthAsked P.asks hasGate signIn basePath origin pathname =
      some (handleAuth P hasGate signIn basePath origin pathname) := by
  cases hs : P.session with
  | raised => simp only [handleAuthAsked, handleAuth, Params.asks, hs]
  | answered ok cs =>
    cases ok with
    | false =>
      simp only [handleAuthAsked, handleAuth, Params.asks, hs]
      exact gateStepAsked_total P hasGate signIn basePath origin pathname cs Sess.null
    | true =>
      cases hb : P.body with
      | raised => simp only [handleAuthAsked, handleAuth, Params.asks, hs, hb]
      | parsed s =>
        simp only [handleAuthAsked, handleAuth, Params.asks, hs, hb]
        exact gateStepAsked_total P hasGate signIn basePath origin pathname cs s

/-! ## The entry point -/

-- a helper for handleAuthRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons r t ih =>
    obtain ⟨k', a'⟩ := r
    by_cases hk : k' = k
    · subst hk
      simp only [ask, ite_true, Option.some.injEq] at h
      subst h
      exact List.Mem.head _
    · simp only [ask, hk, ite_false] at h
      exact List.Mem.tail _ (ih h)

/-- Where the entry point gives an outcome on the tables, the program gives it on every P that gives each row's
    answer. -/
theorem handleAuthRun_sound (session : Option Session) (body : Option Body) (gate : List (Sess × Verdict))
    (parses : List (List Nat × Bool)) (o : Outcome)
    (h : handleAuthRun hasGate signIn basePath origin pathname session body gate parses = some o)
    (hC : Covers session body gate parses P) : handleAuth P hasGate signIn basePath origin pathname = o := by
  obtain ⟨h1, h2, h3, h4⟩ := hC
  refine handleAuthAsked_sound P _ hasGate signIn basePath origin pathname o h ⟨h1, h2, ?_, ?_⟩
  · intro s a ha
    exact h3 s a (ask_mem gate s a ha)
  · intro l a ha
    exact h4 l a (ask_mem parses l a ha)

-- clause 1 on the entry point: with no answer of the session call there is no outcome, on every input
theorem handleAuthRun_none (body : Option Body) (gate : List (Sess × Verdict)) (parses : List (List Nat × Bool)) :
    handleAuthRun hasGate signIn basePath origin pathname none body gate parses = none := rfl

/-! ## The named theorems -/

-- clause 3: where the response is not ok the parse is not read: the outcome is the same whatever it would answer
theorem body_unread_when_not_ok (cs : List (List Nat)) (b : Body) (h : P.session = Session.answered false cs) :
    handleAuth { P with body := b } hasGate signIn basePath origin pathname =
      handleAuth P hasGate signIn basePath origin pathname := by
  simp only [handleAuth, h]
  cases hasGate with
  | false => rfl
  | true => rfl

-- clause 3: a response that is not ok is read as null: the outcome is that of an ok response whose body parsed to null
theorem not_ok_reads_null (cs : List (List Nat)) (h : P.session = Session.answered false cs) :
    handleAuth P hasGate signIn basePath origin pathname =
      handleAuth { P with session := Session.answered true cs, body := Body.parsed Sess.null }
        hasGate signIn basePath origin pathname := by
  simp only [handleAuth, h]
  cases hasGate with
  | false => rfl
  | true => rfl

-- clause 4: with no gate callback the request passes, with the session's cookies
theorem no_gate_passes (ok : Bool) (cs : List (List Nat)) (h : P.session = Session.answered ok cs)
    (hb : P.body ≠ Body.raised ∨ ok = false) :
    handleAuth P false signIn basePath origin pathname = Outcome.next cs := by
  cases ok with
  | false => simp only [handleAuth, h, gateStep, respond, truthStep]
  | true =>
    cases hbd : P.body with
    | raised =>
      rcases hb with hb | hb
      · exact absurd hbd hb
      · exact absurd hb (by simp)
    | parsed s => simp only [handleAuth, h, hbd, gateStep, respond, truthStep]

theorem redirect_iff (page callbackUrl : List Nat) (cs : List (List Nat)) :
    handleAuth P hasGate signIn basePath origin pathname = Outcome.redirect page callbackUrl cs ↔
    hasGate = true ∧ ∃ s, ((P.session = Session.answered false cs ∧ s = Sess.null) ∨
      (P.session = Session.answered true cs ∧ P.body = Body.parsed s)) ∧
      P.gate s = Verdict.other false ∧ page = signInPage signIn basePath ∧ pathname ≠ page ∧
      callbackUrl = origin ++ pathname := by
  rw [handleAuth_iff]
  constructor
  · intro h
    cases h with
    | redirect hr hg hv hpg he =>
      exact ⟨hg, _, (readsAuth_iff P _ _).1 hr, hv, ((isSignInPage_iff signIn basePath _).1 hpg).symm, he, rfl⟩
  · intro h
    obtain ⟨hg, s, hr, hv, hp, he, hc⟩ := h
    subst hc
    exact HandlesAuth.redirect ((readsAuth_iff P _ _).2 hr) hg hv ((isSignInPage_iff signIn basePath _).2 hp.symm) he

-- clause 9: the redirect never names the page the request is on
theorem redirect_not_on_page (page callbackUrl : List Nat) (cs : List (List Nat))
    (h : handleAuth P hasGate signIn basePath origin pathname = Outcome.redirect page callbackUrl cs) :
    pathname ≠ page :=
  ((redirect_iff P hasGate signIn basePath origin pathname page callbackUrl cs).1 h).2.elim
    (fun _ hs => hs.2.2.2.1)

-- clause 10: every response carries exactly the session response's cookies
theorem cookies_from_session (cs : List (List Nat))
    (h : (handleAuth P hasGate signIn basePath origin pathname).cookies = some cs) :
    ∃ ok, P.session = Session.answered ok cs := by
  have hs := handleAuth_sat P hasGate signIn basePath origin pathname
  generalize handleAuth P hasGate signIn basePath origin pathname = o at hs h
  have reads : ∀ c s, ReadsAuth P c s → ∃ ok, P.session = Session.answered ok c := by
    intro c s hr
    cases hr with
    | notOk hs => exact ⟨false, hs⟩
    | ok hs _ => exact ⟨true, hs⟩
  cases hs with
  | sessionRaised _ => simp [Outcome.cookies] at h
  | bodyRaised _ _ => simp [Outcome.cookies] at h
  | gateRaised _ _ _ => simp [Outcome.cookies] at h
  | urlRaised _ _ _ _ _ => simp [Outcome.cookies] at h
  | nextNoGate hr _ =>
    simp only [Outcome.cookies, Option.some.injEq] at h
    subst h
    exact reads _ _ hr
  | customNoLocation hr _ _ =>
    simp only [Outcome.cookies, Option.some.injEq] at h
    subst h
    exact reads _ _ hr
  | customEmpty hr _ _ =>
    simp only [Outcome.cookies, Option.some.injEq] at h
    subst h
    exact reads _ _ hr
  | customParsed hr _ _ _ _ =>
    simp only [Outcome.cookies, Option.some.injEq] at h
    subst h
    exact reads _ _ hr
  | nextTruthy hr _ _ =>
    simp only [Outcome.cookies, Option.some.injEq] at h
    subst h
    exact reads _ _ hr
  | nextOnPage hr _ _ _ _ =>
    simp only [Outcome.cookies, Option.some.injEq] at h
    subst h
    exact reads _ _ hr
  | redirect hr _ _ _ _ =>
    simp only [Outcome.cookies, Option.some.injEq] at h
    subst h
    exact reads _ _ hr

-- stretch: exactly when the URL parse ends the call
theorem urlRaised_iff :
    handleAuth P hasGate signIn basePath origin pathname = Outcome.urlRaised ↔
    hasGate = true ∧ ∃ cs s id l, ((P.session = Session.answered false cs ∧ s = Sess.null) ∨
      (P.session = Session.answered true cs ∧ P.body = Body.parsed s)) ∧
      P.gate s = Verdict.response id (some l) ∧ l ≠ [] ∧ P.parses l = false := by
  rw [handleAuth_iff]
  constructor
  · intro h
    cases h with
    | urlRaised hr hg hv hl hp => exact ⟨hg, _, _, _, _, (readsAuth_iff P _ _).1 hr, hv, hl, hp⟩
  · intro h
    obtain ⟨hg, cs, s, id, l, hr, hv, hl, hp⟩ := h
    exact HandlesAuth.urlRaised ((readsAuth_iff P _ _).2 hr) hg hv hl hp

end Assure.NextAuthMiddlewareGate
