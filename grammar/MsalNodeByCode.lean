/-
M-MSAL-NODE-BY-CODE: the checks that msal-node 5.6.0 makes on a code exchange,
`ConfidentialClientApplication.acquireTokenByCode` (which runs the method of `ClientApplication`),
from the call to the state parse, and the payload it hands on to the steps after it.

A string is a list of naturals, its UTF-16 code units. A member that is absent or a string is
`Option (List Nat)`. The claims extraction of an id token text and the library-state decode are
parameters. Line numbers in comments are those of `package/lib/msal-node.cjs` in the release tarball.
-/

namespace Assure.MsalNodeByCode

/-- The kind of the claims' nonce member. -/
inductive NonceClaim where
  | absent             -- no member of that name, or claims that are not an object
  | str (s : List Nat) -- a string, its UTF-16 code units
  | other              -- a number, a boolean, null, an object or an array
  deriving Repr, DecidableEq

/-- What the claims extraction gave for an id_token text. -/
inductive IdClaims where
  | refused            -- it raised
  | null               -- it returned null
  | parsed (n : NonceClaim)
  deriving Repr, DecidableEq

structure Request where
  code : Option (List Nat)
  state : Option (List Nat)
  nonce : Option (List Nat)
  deriving Repr, DecidableEq

structure Payload where
  state : Option (List Nat)
  nonce : Option (List Nat)
  deriving Repr, DecidableEq

structure Body where
  error : Option (List Nat)
  errorDescription : Option (List Nat)
  suberror : Option (List Nat)
  idJwt : Option (List Nat)
  deriving Repr, DecidableEq

structure Params where
  claims : List Nat → IdClaims       -- the claims extraction of an id_token text
  libState : List Nat → Bool       -- the library-state decode of a text: true where it returned

structure Asks where
  claims : List Nat → Option IdClaims
  libState : List Nat → Option Bool

inductive Outcome where
  | stateMismatch      -- clause 1
  | codeMissing        -- clause 3
  | serverRefused      -- clause 4
  | claimsRefused      -- clause 5
  | claimsNull         -- clause 6
  | nonceMismatch      -- clause 7
  | invalidState       -- clause 8
  | pastStateParse (payload : Option Payload)
                       -- clause 9: the payload handed on to the steps after the state parse
  deriving Repr, DecidableEq

/-- Clause 0: a member counts as true exactly when it is a string that is not empty. -/
def truthy : Option (List Nat) → Bool
  | some (_ :: _) => true
  | _ => false

/-- Clause 1: the text of `x || ""`. -/
def orEmpty : Option (List Nat) → List Nat
  | some s => s
  | none => []

/-- Clause 8: the text before the first code unit 124, the character of RESOURCE_DELIM. -/
def libPart (s : List Nat) : List Nat :=
  s.takeWhile (fun c => c != 124)

/-! ## The statement's own words -/

/-- Clause 2: the nonce handed on: the request's nonce where it counts as true, else the payload's
    nonce, else nothing. -/
def nonceOn (r : Request) (p : Option Payload) : Option (List Nat) :=
  if truthy r.nonce = true then r.nonce
  else
    match p with
    | some q => q.nonce
    | none => none

/-- Clause 2: the state handed on: with no payload nothing; a payload under a request state that
    counts as true, the empty string; otherwise the payload's state. -/
def stateOn (r : Request) (p : Option Payload) : Option (List Nat) :=
  match p with
  | none => none
  | some q => if truthy r.state = true then some [] else q.state

/-- Clause 2: the payload handed on is absent exactly where no payload is given and the request's
    nonce does not count as true; otherwise it carries the state and the nonce handed on. -/
def PayloadOn (r : Request) (p : Option Payload) (pl : Option Payload) : Prop :=
  (p = none ∧ truthy r.nonce = false ∧ pl = none) ∨
  ((p ≠ none ∨ truthy r.nonce = true) ∧ pl = some { state := stateOn r p, nonce := nonceOn r p })

/-- Clause 1: the state comparison refuses: the request's state counts as true, a payload is
    given, and the request's state differs from the payload's state or the empty string. -/
def StateRefused (r : Request) (p : Option Payload) : Prop :=
  truthy r.state = true ∧ ∃ q, p = some q ∧ r.state ≠ some (orEmpty q.state)

/-- Clause 4: one of the three error members of the body counts as true. -/
def ServerErr (b : Body) : Prop :=
  truthy b.error = true ∨ truthy b.errorDescription = true ∨ truthy b.suberror = true

/-- Clauses 5 to 7, passed: no id_token that counts as true; or claims that are null with no nonce
    handed on that counts as true; or a claims value whose nonce is that nonce, where it counts as
    true. -/
def ClaimsPass (P : Params) (r : Request) (p : Option Payload) (b : Body) : Prop :=
  truthy b.idJwt = false ∨
  (truthy b.idJwt = true ∧
    ((P.claims (orEmpty b.idJwt) = IdClaims.null ∧ truthy (nonceOn r p) = false) ∨
     (∃ n, P.claims (orEmpty b.idJwt) = IdClaims.parsed n ∧
       (truthy (nonceOn r p) = false ∨ n = NonceClaim.str (orEmpty (nonceOn r p))))))

/-- The behaviour, one constructor for each outcome, each carrying its own test and the passing of
    every earlier one, in the order of clauses 1 to 9. -/
inductive ByCode (P : Params) (r : Request) (p : Option Payload) (b : Body) : Outcome → Prop where
  /-- Clause 1: the state comparison refuses. -/
  | stateMismatch (h1 : StateRefused r p) : ByCode P r p b Outcome.stateMismatch
  /-- Clause 3: the code does not count as true. -/
  | codeMissing (h1 : ¬ StateRefused r p) (h3 : truthy r.code = false) :
      ByCode P r p b Outcome.codeMissing
  /-- Clause 4: an error member of the body counts as true. -/
  | serverRefused (h1 : ¬ StateRefused r p) (h3 : truthy r.code = true) (h4 : ServerErr b) :
      ByCode P r p b Outcome.serverRefused
  /-- Clause 5: the claims extraction of a true id_token raised. -/
  | claimsRefused (h1 : ¬ StateRefused r p) (h3 : truthy r.code = true) (h4 : ¬ ServerErr b)
      (h5 : truthy b.idJwt = true) (hc : P.claims (orEmpty b.idJwt) = IdClaims.refused) :
      ByCode P r p b Outcome.claimsRefused
  /-- Clause 6: the claims are null and the nonce handed on counts as true. -/
  | claimsNull (h1 : ¬ StateRefused r p) (h3 : truthy r.code = true) (h4 : ¬ ServerErr b)
      (h5 : truthy b.idJwt = true) (hc : P.claims (orEmpty b.idJwt) = IdClaims.null)
      (hn : truthy (nonceOn r p) = true) :
      ByCode P r p b Outcome.claimsNull
  /-- Clause 7: the claims are a value whose nonce is not the nonce handed on, which counts as
      true. -/
  | nonceMismatch (h1 : ¬ StateRefused r p) (h3 : truthy r.code = true) (h4 : ¬ ServerErr b)
      (h5 : truthy b.idJwt = true) (n : NonceClaim)
      (hc : P.claims (orEmpty b.idJwt) = IdClaims.parsed n)
      (hn : truthy (nonceOn r p) = true) (hne : n ≠ NonceClaim.str (orEmpty (nonceOn r p))) :
      ByCode P r p b Outcome.nonceMismatch
  /-- Clause 8: the state handed on counts as true and its library part does not decode. -/
  | invalidState (h1 : ¬ StateRefused r p) (h3 : truthy r.code = true) (h4 : ¬ ServerErr b)
      (hc : ClaimsPass P r p b) (hs : truthy (stateOn r p) = true)
      (hd : P.libState (libPart (orEmpty (stateOn r p))) = false) :
      ByCode P r p b Outcome.invalidState
  /-- Clause 9: every test passed, and the outcome is the payload handed on (clause 2). -/
  | pastStateParse (h1 : ¬ StateRefused r p) (h3 : truthy r.code = true) (h4 : ¬ ServerErr b)
      (hc : ClaimsPass P r p b)
      (hs : truthy (stateOn r p) = false ∨ P.libState (libPart (orEmpty (stateOn r p))) = true)
      (pl : Option Payload) (hpl : PayloadOn r p pl) :
      ByCode P r p b (Outcome.pastStateParse pl)

/-! ## The program, from the source's control flow -/

/-- Lines 10063-10065 and 10246: false where `validateState` throws. -/
def stateOk (r : Request) (p : Option Payload) : Bool :=
  match p with
  | none => true
  | some q => if truthy r.state = true then decide (orEmpty r.state = orEmpty q.state) else true

/-- Lines 10066-10069: the payload's state set to the empty string where the comparison ran. -/
def clearState (r : Request) (p : Option Payload) : Option Payload :=
  match p with
  | none => none
  | some q => if truthy r.state = true then some { q with state := some [] } else some q

/-- Lines 10071-10077: where the request's nonce counts as true, the spread of the payload (the
    empty payload for an absent one) with the request's nonce. -/
def copyNonce (r : Request) (v : Option Payload) : Option Payload :=
  if truthy r.nonce = true then
    match v with
    | some q => some { q with nonce := r.nonce }
    | none => some { state := none, nonce := r.nonce }
  else v

/-- The payload the method hands on (lines 10062-10077). -/
def handed (r : Request) (p : Option Payload) : Option Payload :=
  copyNonce r (clearState r p)

/-- The member `nonce` of a payload that may be absent. -/
def pNonce : Option Payload → Option (List Nat)
  | some q => q.nonce
  | none => none

/-- The member `state` of a payload that may be absent. -/
def pState : Option Payload → Option (List Nat)
  | some q => q.state
  | none => none

/-- Lines 6180-6188, given what the claims extraction gave: some exit, or none where the call goes on. -/
def claimsOf (c : IdClaims) (v : Option Payload) : Option Outcome :=
  match c with
  | IdClaims.refused => some Outcome.claimsRefused
  | IdClaims.null => if truthy (pNonce v) = true then some Outcome.claimsNull else none
  | IdClaims.parsed n =>
    if truthy (pNonce v) = true then
      (if n = NonceClaim.str (orEmpty (pNonce v)) then none else some Outcome.nonceMismatch)
    else none

/-- Lines 6193-6195, given the decode's answer. -/
def stateOf (ok : Bool) (v : Option Payload) : Outcome :=
  if ok = true then Outcome.pastStateParse v else Outcome.invalidState

/-- The test of lines 6138-6140. -/
def errTest (b : Body) : Bool :=
  truthy b.error || truthy b.errorDescription || truthy b.suberror

def byCode (P : Params) (r : Request) (p : Option Payload) (b : Body) : Outcome :=
  if stateOk r p = false then Outcome.stateMismatch else
  let v := handed r p
  if truthy r.code = false then Outcome.codeMissing else
  if errTest b = true then Outcome.serverRefused else
  let cr := if truthy b.idJwt = true then claimsOf (P.claims (orEmpty b.idJwt)) v else none
  match cr with
  | some o => o
  | none =>
    if truthy (pState v) = true then stateOf (P.libState (libPart (orEmpty (pState v)))) v
    else Outcome.pastStateParse v

/-! ## The join -/

theorem truthy_some {x : Option (List Nat)} (h : truthy x = true) : x = some (orEmpty x) := by
  cases x with
  | none => simp [truthy] at h
  | some s => rfl

theorem stateOk_false_iff (r : Request) (p : Option Payload) :
    stateOk r p = false ↔ StateRefused r p := by
  unfold stateOk StateRefused
  cases p with
  | none => simp
  | some q =>
    cases hs : truthy r.state
    · simp
    · simp only [ite_true, decide_eq_false_iff_not, true_and]
      constructor
      · intro h
        refine ⟨q, rfl, ?_⟩
        intro e
        apply h
        rw [e]
        rfl
      · intro ⟨q', e, hne⟩ e2
        cases e
        apply hne
        rw [truthy_some hs, e2]

theorem pNonce_handed (r : Request) (p : Option Payload) : pNonce (handed r p) = nonceOn r p := by
  unfold handed copyNonce clearState nonceOn
  cases p <;> cases truthy r.nonce <;> cases truthy r.state <;> rfl

theorem pState_handed (r : Request) (p : Option Payload) : pState (handed r p) = stateOn r p := by
  unfold handed copyNonce clearState stateOn
  cases p <;> cases truthy r.nonce <;> cases truthy r.state <;> rfl

theorem payloadOn_handed (r : Request) (p : Option Payload) : PayloadOn r p (handed r p) := by
  unfold PayloadOn
  cases p with
  | none =>
    cases hn : truthy r.nonce
    · left
      simp [handed, copyNonce, clearState, hn]
    · right
      refine ⟨Or.inr rfl, ?_⟩
      simp [handed, copyNonce, clearState, hn, stateOn, nonceOn]
  | some q =>
    right
    refine ⟨Or.inl (by simp), ?_⟩
    rw [← pNonce_handed, ← pState_handed]
    unfold handed copyNonce clearState
    cases truthy r.nonce <;> cases truthy r.state <;> rfl

theorem payloadOn_unique {r : Request} {p pl pl' : Option Payload} (h : PayloadOn r p pl)
    (h' : PayloadOn r p pl') : pl = pl' := by
  unfold PayloadOn at h h'
  rcases h with ⟨e1, e2, e3⟩ | ⟨e1, e3⟩ <;> rcases h' with ⟨f1, f2, f3⟩ | ⟨f1, f3⟩
  · rw [e3, f3]
  · rcases f1 with f1 | f1
    · exact absurd e1 f1
    · rw [e2] at f1; cases f1
  · rcases e1 with e1 | e1
    · exact absurd f1 e1
    · rw [f2] at e1; cases e1
  · rw [e3, f3]

theorem errTest_iff (b : Body) : errTest b = true ↔ ServerErr b := by
  unfold errTest ServerErr
  simp [Bool.or_eq_true, or_assoc]

theorem byCode_sat (P : Params) (r : Request) (p : Option Payload) (b : Body) :
    ByCode P r p b (byCode P r p b) := by
  unfold byCode
  by_cases h1 : stateOk r p = false
  · simp only [h1, ite_true]
    exact ByCode.stateMismatch ((stateOk_false_iff r p).mp h1)
  have h1' : ¬ StateRefused r p := fun h => h1 ((stateOk_false_iff r p).mpr h)
  simp only [h1]
  cases h3 : truthy r.code
  · simp only [ite_true]
    exact ByCode.codeMissing h1' h3
  simp only [Bool.true_eq_false, ite_false]
  by_cases h4 : errTest b = true
  · simp only [h4, ite_true]
    exact ByCode.serverRefused h1' h3 ((errTest_iff b).mp h4)
  have h4' : ¬ ServerErr b := fun h => h4 ((errTest_iff b).mpr h)
  simp only [h4]
  have hpl := payloadOn_handed r p
  have hN := pNonce_handed r p
  have hS := pState_handed r p
  -- the state parse and what follows it, once the claims step has passed
  have tail : ClaimsPass P r p b →
      ByCode P r p b (if truthy (pState (handed r p)) = true then
        stateOf (P.libState (libPart (orEmpty (pState (handed r p))))) (handed r p)
        else Outcome.pastStateParse (handed r p)) := by
    intro hc
    rw [hS]
    cases hs : truthy (stateOn r p)
    · simp only [Bool.false_eq_true, ite_false]
      exact ByCode.pastStateParse h1' h3 h4' hc (Or.inl hs) _ hpl
    · simp only [ite_true]
      unfold stateOf
      cases hd : P.libState (libPart (orEmpty (stateOn r p)))
      · simp only [Bool.false_eq_true, ite_false]
        exact ByCode.invalidState h1' h3 h4' hc hs hd
      · simp only [ite_true]
        exact ByCode.pastStateParse h1' h3 h4' hc (Or.inr hd) _ hpl
  cases h5 : truthy b.idJwt
  · simp only [Bool.false_eq_true, ite_false]
    exact tail (Or.inl h5)
  simp only [ite_true]
  cases hc : P.claims (orEmpty b.idJwt) with
  | refused =>
    simp only [claimsOf]
    exact ByCode.claimsRefused h1' h3 h4' h5 hc
  | null =>
    simp only [claimsOf, hN]
    cases hn : truthy (nonceOn r p)
    · simp only [Bool.false_eq_true, ite_false]
      exact tail (Or.inr ⟨h5, Or.inl ⟨hc, hn⟩⟩)
    · simp only [ite_true]
      exact ByCode.claimsNull h1' h3 h4' h5 hc hn
  | parsed n =>
    simp only [claimsOf, hN]
    cases hn : truthy (nonceOn r p)
    · simp only [Bool.false_eq_true, ite_false]
      exact tail (Or.inr ⟨h5, Or.inr ⟨n, hc, Or.inl hn⟩⟩)
    · simp only [ite_true]
      by_cases he : n = NonceClaim.str (orEmpty (nonceOn r p))
      · simp only [he, ite_true]
        exact tail (Or.inr ⟨h5, Or.inr ⟨_, hc, Or.inr he⟩⟩)
      · simp only [he, ite_false]
        exact ByCode.nonceMismatch h1' h3 h4' h5 n hc hn he

theorem byCode_unique {P : Params} {r : Request} {p : Option Payload} {b : Body} {o o' : Outcome}
    (h : ByCode P r p b o) (h' : ByCode P r p b o') : o = o' := by
  cases h <;> cases h' <;> first
    | rfl
    | (simp_all [ClaimsPass]; done)
    | (congr 1; apply payloadOn_unique <;> assumption)
    | skip
  all_goals simp_all [ClaimsPass]

theorem byCode_iff (P : Params) (r : Request) (p : Option Payload) (b : Body) (o : Outcome) :
    byCode P r p b = o ↔ ByCode P r p b o := by
  constructor
  · intro h
    rw [← h]
    exact byCode_sat P r p b
  · intro h
    exact byCode_unique (byCode_sat P r p b) h


/-! ## The interface for the conformance run -/

/-- The program over answers that may be absent: the same control flow as `byCode`, reading
    `Q.claims` of the id_token text and `Q.libState` of the library part exactly where `byCode`
    reads the parameters, and `none` wherever an answer it reads is absent. -/
def byCodeAsked (Q : Asks) (r : Request) (p : Option Payload) (b : Body) : Option Outcome :=
  if stateOk r p = false then some Outcome.stateMismatch else
  let v := handed r p
  if truthy r.code = false then some Outcome.codeMissing else
  if errTest b = true then some Outcome.serverRefused else
  let cr : Option (Option Outcome) :=
    if truthy b.idJwt = true then
      match Q.claims (orEmpty b.idJwt) with
      | some c => some (claimsOf c v)
      | none => none
    else some none
  match cr with
  | none => none
  | some (some o) => some o
  | some none =>
    if truthy (pState v) = true then
      match Q.libState (libPart (orEmpty (pState v))) with
      | some ok => some (stateOf ok v)
      | none => none
    else some (Outcome.pastStateParse v)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ t a, Q.claims t = some a → P.claims t = a) ∧ (∀ s a, Q.libState s = some a → P.libState s = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { claims := fun t => some (P.claims t), libState := fun s => some (P.libState s) }

theorem byCodeAsked_sound (P : Params) (Q : Asks) (r : Request) (p : Option Payload) (b : Body)
    (o : Outcome) (h : byCodeAsked Q r p b = some o) (hA : Agrees Q P) :
    byCode P r p b = o := by
  unfold byCodeAsked at h
  unfold byCode
  by_cases h1 : stateOk r p = false
  · simp [h1] at h ⊢
    exact h
  by_cases h3 : truthy r.code = false
  · simp [h1, h3] at h ⊢
    exact h
  by_cases h4 : errTest b = true
  · simp [h1, h3, h4] at h ⊢
    exact h
  simp only [h1, h3, h4, ite_false, Bool.true_eq_false, Bool.false_eq_true] at h ⊢
  -- the claims step: an answer of Q is the answer of P
  have hcr : ∀ x : Option Outcome,
      (if truthy b.idJwt = true then
        (match Q.claims (orEmpty b.idJwt) with
         | some c => some (claimsOf c (handed r p))
         | none => none)
       else some none) = some x →
      (if truthy b.idJwt = true then claimsOf (P.claims (orEmpty b.idJwt)) (handed r p)
       else none) = x := by
    intro x hx
    by_cases h5 : truthy b.idJwt = true
    · rw [h5] at hx ⊢
      simp only [ite_true] at hx ⊢
      split at hx
      · next c hq =>
        rw [hA.1 _ _ hq]
        exact Option.some.inj hx
      · cases hx
    · simp [h5] at hx ⊢
      exact hx
  split at h
  · cases h
  · next o' hm =>
    rw [hcr _ hm]
    exact Option.some.inj h
  · next hm =>
    rw [hcr _ hm]
    by_cases hs : truthy (pState (handed r p)) = true
    · rw [hs] at h ⊢
      simp only [ite_true] at h ⊢
      split at h
      · next ok hq =>
        rw [hA.2 _ _ hq]
        exact Option.some.inj h
      · cases h
    · simp [hs] at h ⊢
      exact h

theorem byCodeAsked_total (P : Params) (r : Request) (p : Option Payload) (b : Body) :
    byCodeAsked P.asks r p b = some (byCode P r p b) := by
  unfold byCodeAsked byCode Params.asks
  by_cases h1 : stateOk r p = false
  · simp [h1]
  by_cases h3 : truthy r.code = false
  · simp [h1, h3]
  by_cases h4 : errTest b = true
  · simp [h1, h3, h4]
  simp only [h1, h3, h4, ite_false, Bool.true_eq_false, Bool.false_eq_true]
  by_cases h5 : truthy b.idJwt = true
  · rw [h5]
    simp only [ite_true]
    cases claimsOf (P.claims (orEmpty b.idJwt)) (handed r p) with
    | some o => rfl
    | none =>
      by_cases hs : truthy (pState (handed r p)) = true
      · simp [hs]
      · simp [hs]
  · by_cases hs : truthy (pState (handed r p)) = true
    · simp [h5, hs]
    · simp [h5, hs]

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

-- a helper for byCodeRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A)
    (h : ask t k = some a) : (k, a) ∈ t := by
  induction t with
  | nil => cases h
  | cons hd tl ih =>
    obtain ⟨k', a'⟩ := hd
    unfold ask at h
    by_cases e : k' = k
    · simp only [e, ite_true, Option.some.injEq] at h
      rw [e, h]
      exact List.Mem.head _
    · simp only [e] at h
      exact List.Mem.tail _ (ih h)

def byCodeRun (r : Request) (p : Option Payload) (b : Body) (claims : List (List Nat × IdClaims))
    (libState : List (List Nat × Bool)) : Option Outcome :=
  byCodeAsked { claims := ask claims, libState := ask libState } r p b

/-- P gives each row's answer. -/
def Covers (claims : List (List Nat × IdClaims)) (libState : List (List Nat × Bool)) (P : Params) :
    Prop :=
  (∀ t a, (t, a) ∈ claims → P.claims t = a) ∧ (∀ s a, (s, a) ∈ libState → P.libState s = a)

theorem byCodeRun_sound (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (claims : List (List Nat × IdClaims)) (libState : List (List Nat × Bool))
    (o : Outcome) (h : byCodeRun r p b claims libState = some o)
    (hC : Covers claims libState P) : byCode P r p b = o :=
  byCodeAsked_sound P _ r p b o h
    ⟨fun t a ht => hC.1 t a (ask_mem claims t a ht), fun s a hs => hC.2 s a (ask_mem libState s a hs)⟩

/-! ## The named theorems -/

theorem stateMismatch_iff (P : Params) (r : Request) (p : Option Payload) (b : Body) :
    byCode P r p b = Outcome.stateMismatch ↔
    truthy r.state = true ∧ ∃ q, p = some q ∧ r.state ≠ some (orEmpty q.state) := by
  rw [byCode_iff]
  constructor
  · intro h
    cases h with
    | stateMismatch h1 => exact h1
  · intro h
    exact ByCode.stateMismatch h

theorem no_payload_no_stateMismatch (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (h : p = none) : byCode P r p b ≠ Outcome.stateMismatch := by
  intro e
  obtain ⟨_, q, hq, _⟩ := (stateMismatch_iff P r p b).mp e
  rw [h] at hq
  cases hq

theorem nonceMismatch_needs_expected (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (h : byCode P r p b = Outcome.nonceMismatch) :
    truthy r.nonce = true ∨ ∃ q, p = some q ∧ truthy q.nonce = true := by
  rw [byCode_iff] at h
  cases h with
  | nonceMismatch _ _ _ _ _ _ hn _ =>
    unfold nonceOn at hn
    by_cases e : truthy r.nonce = true
    · exact Or.inl e
    · simp only [e] at hn
      cases p with
      | none => simp [truthy] at hn
      | some q => exact Or.inr ⟨q, rfl, hn⟩

theorem no_claims_exit_without_jwt (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (h : truthy b.idJwt = false) :
    byCode P r p b ≠ Outcome.claimsRefused ∧ byCode P r p b ≠ Outcome.claimsNull ∧
    byCode P r p b ≠ Outcome.nonceMismatch := by
  refine ⟨fun e => ?_, fun e => ?_, fun e => ?_⟩
  · rw [byCode_iff] at e
    cases e with
    | claimsRefused _ _ _ h5 _ => rw [h] at h5; cases h5
  · rw [byCode_iff] at e
    cases e with
    | claimsNull _ _ _ h5 _ _ => rw [h] at h5; cases h5
  · rw [byCode_iff] at e
    cases e with
    | nonceMismatch _ _ _ h5 _ _ _ _ => rw [h] at h5; cases h5

theorem pastStateParse_nonce (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (q : Option Payload) (h : byCode P r p b = Outcome.pastStateParse q)
    (ht : truthy b.idJwt = true)
    (hn : truthy r.nonce = true) :
    P.claims (orEmpty b.idJwt) = IdClaims.parsed (NonceClaim.str (orEmpty r.nonce)) := by
  rw [byCode_iff] at h
  have hN : nonceOn r p = r.nonce := by simp [nonceOn, hn]
  cases h with
  | pastStateParse _ _ _ hc _ _ _ =>
    unfold ClaimsPass at hc
    rw [hN, hn] at hc
    rcases hc with h5 | ⟨_, ⟨_, hf⟩ | ⟨n, hcn, hf | he⟩⟩
    · rw [ht] at h5; cases h5
    · cases hf
    · cases hf
    · rw [hcn, he]

theorem nonce_ignored_without_expected (P : Params) (r : Request) (p : Option Payload) (b : Body)
    (hn : truthy r.nonce = false)
    (hp : ∀ q, p = some q → truthy q.nonce = false) (n n' : NonceClaim) :
    byCode { P with claims := fun _ => IdClaims.parsed n } r p b =
    byCode { P with claims := fun _ => IdClaims.parsed n' } r p b := by
  have hv : truthy (pNonce (handed r p)) = false := by
    rw [pNonce_handed]
    unfold nonceOn
    simp only [hn, Bool.false_eq_true, ite_false]
    cases p with
    | none => rfl
    | some q => exact hp q rfl
  unfold byCode
  simp only [claimsOf, hv, Bool.false_eq_true, ite_false]

/-! ## The domain -/

/-- A member is absent, or a string of at most 4096 code units each below 65536. -/
def unitOk (s : Option (List Nat)) : Bool :=
  match s with
  | none => true
  | some l => decide (l.length ≤ 4096) && l.all (fun c => decide (c < 65536))

/-- No lone surrogate in a string. `pending` is true where the code unit before was a high surrogate (55296 to
    56319) whose low surrogate (56320 to 57343) has not yet come. -/
def paired : Bool → List Nat → Bool
  | pending, [] => !pending
  | true, c :: rest => decide (56320 ≤ c) && decide (c < 57344) && paired false rest
  | false, c :: rest =>
    if decide (55296 ≤ c) && decide (c < 56320) then paired true rest
    else !(decide (56320 ≤ c) && decide (c < 57344)) && paired false rest

/-- A code is absent, or a string with no lone surrogate. -/
def codeOk (s : Option (List Nat)) : Bool :=
  match s with
  | none => true
  | some l => paired false l

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. Every string member of the request, of the payload and of the response body is
    at most 4096 UTF-16 code units, each below 65536, and the request's code holds no lone surrogate. An absent
    member and an absent payload are not bounded. -/
def inDomain (r : Request) (p : Option Payload) (b : Body) : Bool :=
  unitOk r.code && codeOk r.code && unitOk r.state && unitOk r.nonce &&
  (match p with
   | none => true
   | some q => unitOk q.state && unitOk q.nonce) &&
  unitOk b.error && unitOk b.errorDescription && unitOk b.suberror && unitOk b.idJwt

end Assure.MsalNodeByCode
