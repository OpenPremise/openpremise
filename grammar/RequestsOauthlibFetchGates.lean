/-
M-REQUESTS-OAUTHLIB-FETCH-GATES: requests-oauthlib 2.0.0, the opening of `OAuth2Session.fetch_token`: the transport
check on the token URL, the hand-off of the callback URL to the session's client with the session's stored state, and
the fallback to the client's own code, up to the end of the `if` statement that settles the code.

A str is a list of code points; None or a str is an option of one. The two functions the cited lines hand a decision
to (the transport check and the client's callback parse) are the fields of `Params`. `FetchGates` is written from the
statement's clauses; `fetchGates` is written from the source's control flow; `fetchGates_iff` joins them.
-/

namespace Assure.RequestsOauthlibFetchGates

/-- What the callback parse did: the client's parse_request_uri_response, with the read of the client's
    code attribute that follows it. -/
inductive Parse where
  | raised                               -- the call raised; the exception leaves the method unchanged
  | returned (code : Option (List Nat))  -- it returned; the client's code attribute then held this
  deriving Repr, DecidableEq

structure Params where
  secure : List Nat → Bool                           -- is_secure_transport on a URL
  parse  : List Nat → Option (List Nat) → Parse      -- the callback parse on (the callback URL, the expected state)

structure Asks where
  secure : List Nat → Option Bool
  parse  : List Nat → Option (List Nat) → Option Parse

inductive Outcome where
  | insecureTransport                    -- clause 1: InsecureTransportError
  | callbackRaised                       -- clause 3: the exception of the callback parse, unchanged
  | codeMissing                          -- clause 5: ValueError with the message clause 5 quotes
  | proceeds (code : Option (List Nat))  -- clauses 2, 4 and 6: the call goes on with this code
  deriving Repr, DecidableEq

/-- The interpreter's truth test of None or a str: true exactly for a str that is not empty. -/
def truthy : Option (List Nat) → Bool
  | some (_ :: _) => true
  | _ => false

/-- The statement, clause by clause (clause 0 sets the scope: the arguments are the token URL, the code, the
    callback URL, the session's stored state, whether the client is a WebApplicationClient, and the client's code
    attribute before the call). One case per exit of the cited lines, each carrying its own test and the passing of
    every earlier test. A value of None or a str is true when it is `some (c :: cs)`. -/
inductive FetchGates (P : Params) (url : List Nat) (code resp st : Option (List Nat)) (web : Bool)
    (clientCode : Option (List Nat)) : Outcome → Prop where
  /-- Clause 1: the transport check on the token URL answers false; the refusal comes before anything else is read. -/
  | insecure (hs : P.secure url = false) :
      FetchGates P url code resp st web clientCode Outcome.insecureTransport
  /-- Clause 2: the check passes and the code is true; the call goes on with that code. -/
  | given (hs : P.secure url = true) (c : Nat) (cs : List Nat) (hc : code = some (c :: cs)) :
      FetchGates P url code resp st web clientCode (Outcome.proceeds code)
  /-- Clause 3: the check passes, the code is false and the callback URL is true; the callback parse, asked at the
      callback URL and the session's stored state, raised, and its exception leaves the call unchanged. -/
  | raised (hs : P.secure url = true) (hc : ∀ c cs, code ≠ some (c :: cs)) (r : List Nat)
      (hr : resp = some r) (hne : r ≠ [])
      (hp : P.parse r st -- clause 3: the expected state is the session's stored state
        = Parse.raised) :
      FetchGates P url code resp st web clientCode Outcome.callbackRaised
  /-- Clause 4: as clause 3, but the callback parse returned, and the call goes on with the client's code
      attribute as it then stands, true or false. -/
  | returned (hs : P.secure url = true) (hc : ∀ c cs, code ≠ some (c :: cs)) (r : List Nat)
      (hr : resp = some r) (hne : r ≠ []) (k : Option (List Nat))
      (hp : P.parse r st -- clause 3: the expected state is the session's stored state
        = Parse.returned k) :
      FetchGates P url code resp st web clientCode (Outcome.proceeds k)
  /-- Clause 5: the check passes, the code and the callback URL are false, the client is a WebApplicationClient
      and its code attribute is false: the ValueError. -/
  | missing (hs : P.secure url = true) (hc : ∀ c cs, code ≠ some (c :: cs))
      (hr : ∀ c cs, resp ≠ some (c :: cs)) (hw : web = true) (hk : ∀ c cs, clientCode ≠ some (c :: cs)) :
      FetchGates P url code resp st web clientCode Outcome.codeMissing
  /-- Clause 6, first half: as clause 5, but the client's code attribute is true; the call goes on with it. -/
  | stored (hs : P.secure url = true) (hc : ∀ c cs, code ≠ some (c :: cs))
      (hr : ∀ c cs, resp ≠ some (c :: cs)) (hw : web = true) (c : Nat) (cs : List Nat)
      (hk : clientCode = some (c :: cs)) :
      FetchGates P url code resp st web clientCode (Outcome.proceeds clientCode)
  /-- Clause 6, second half: the check passes, the code and the callback URL are false and the client is no
      WebApplicationClient; the call goes on with the code as passed. -/
  | passed (hs : P.secure url = true) (hc : ∀ c cs, code ≠ some (c :: cs))
      (hr : ∀ c cs, resp ≠ some (c :: cs)) (hw : web = false) :
      FetchGates P url code resp st web clientCode (Outcome.proceeds code)

/-- The program, from the source's control flow: the transport check on the token URL; the truth test of the
    code; the truth test of the callback URL and the callback parse at the str it holds and the stored state; the
    class test; the truth test of the client's code attribute. -/
def fetchGates (P : Params) (url : List Nat) (code resp st : Option (List Nat)) (web : Bool)
    (clientCode : Option (List Nat)) : Outcome :=
  match P.secure url with
  | false => Outcome.insecureTransport
  | true =>
    if truthy code then Outcome.proceeds code
    else
      match resp with
      | some (c :: cs) =>
        match P.parse (c :: cs) st with
        | Parse.raised => Outcome.callbackRaised
        | Parse.returned k => Outcome.proceeds k
      | _ =>
        if web then
          if truthy clientCode then Outcome.proceeds clientCode else Outcome.codeMissing
        else Outcome.proceeds code

/-- The program over answers that may be absent: the same reads in the same order, and no outcome where a read
    answer is absent. -/
def fetchGatesAsked (Q : Asks) (url : List Nat) (code resp st : Option (List Nat)) (web : Bool)
    (clientCode : Option (List Nat)) : Option Outcome :=
  match Q.secure url with
  | none => none
  | some false => some Outcome.insecureTransport
  | some true =>
    if truthy code then some (Outcome.proceeds code)
    else
      match resp with
      | some (c :: cs) =>
        match Q.parse (c :: cs) st with
        | none => none
        | some Parse.raised => some Outcome.callbackRaised
        | some (Parse.returned k) => some (Outcome.proceeds k)
      | _ =>
        if web then
          if truthy clientCode then some (Outcome.proceeds clientCode) else some Outcome.codeMissing
        else some (Outcome.proceeds code)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ u a, Q.secure u = some a → P.secure u = a) ∧ (∀ r s a, Q.parse r s = some a → P.parse r s = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { secure := fun u => some (P.secure u), parse := fun r s => some (P.parse r s) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the tables read by `ask`, then `fetchGatesAsked`. -/
def fetchGatesRun (url : List Nat) (code resp st : Option (List Nat)) (web : Bool)
    (clientCode : Option (List Nat)) (secure : List (List Nat × Bool))
    (parse : List ((List Nat × Option (List Nat)) × Parse)) : Option Outcome :=
  fetchGatesAsked { secure := ask secure, parse := fun r s => ask parse (r, s) } url code resp st web clientCode

/-- P gives each row's answer. -/
def Covers (secure : List (List Nat × Bool)) (parse : List ((List Nat × Option (List Nat)) × Parse))
    (P : Params) : Prop :=
  (∀ u a, (u, a) ∈ secure → P.secure u = a) ∧ (∀ r s a, ((r, s), a) ∈ parse → P.parse r s = a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. Each str (the URL, and the code, the callback URL, the expected state and the
    client's code where each is a str) is at most 2048 code points, each at most 1114111. The flag is not
    bounded. -/
def inDomain (url : List Nat) (code resp st : Option (List Nat)) (_web : Bool)
    (clientCode : Option (List Nat)) : Bool :=
  let str (s : List Nat) : Bool := decide (s.length ≤ 2048) && s.all (fun n => decide (n ≤ 1114111))
  let opt (o : Option (List Nat)) : Bool :=
    match o with
    | none => true
    | some s => str s
  str url && opt code && opt resp && opt st && opt clientCode

/-- The program's truth test and the Prop's reading of it agree. -/
theorem truthy_iff (s : Option (List Nat)) : truthy s = true ↔ ∃ c cs, s = some (c :: cs) := by
  cases s with
  | none => simp [truthy]
  | some l => cases l with
    | nil => simp [truthy]
    | cons c cs => simp [truthy]

theorem truthy_false (s : Option (List Nat)) (h : truthy s = false) : ∀ c cs, s ≠ some (c :: cs) := by
  intro c cs hs
  subst hs
  simp [truthy] at h

theorem truthy_resp (s : Option (List Nat)) (h : ∀ c cs, s ≠ some (c :: cs)) : truthy s = false := by
  cases hs : truthy s with
  | false => rfl
  | true =>
    obtain ⟨c, cs, he⟩ := (truthy_iff s).mp hs
    exact absurd he (h c cs)

variable (P : Params) (Q : Asks) (url : List Nat) (code resp st : Option (List Nat)) (web : Bool)
  (clientCode : Option (List Nat))

/-- The join: the program computes the Prop, on every input and every parameters. -/
theorem fetchGates_iff (o : Outcome) :
    fetchGates P url code resp st web clientCode = o ↔ FetchGates P url code resp st web clientCode o := by
  constructor
  · intro h
    subst h
    unfold fetchGates
    split
    · next hs => exact FetchGates.insecure hs
    · next hs =>
      split
      · next hc =>
        obtain ⟨c, cs, he⟩ := (truthy_iff code).mp hc
        exact FetchGates.given hs c cs he
      · next hc =>
        have hc' := truthy_false code (by simpa using hc)
        split
        · next c cs =>
          split
          · next hp => exact FetchGates.raised hs hc' (c :: cs) rfl (by simp) hp
          · next k hp => exact FetchGates.returned hs hc' (c :: cs) rfl (by simp) k hp
        · next hr =>
          have hr' : ∀ c cs, resp ≠ some (c :: cs) := fun c cs he => hr c cs he
          split
          · next hw =>
            split
            · next hk =>
              obtain ⟨c, cs, he⟩ := (truthy_iff clientCode).mp hk
              exact FetchGates.stored hs hc' hr' hw c cs he
            · next hk => exact FetchGates.missing hs hc' hr' hw (truthy_false clientCode (by simpa using hk))
          · next hw => exact FetchGates.passed hs hc' hr' (by simpa using hw)
  · intro h
    cases h with
    | insecure hs => simp [fetchGates, hs]
    | given hs c cs hc => simp [fetchGates, hs, hc, truthy]
    | raised hs hc r hr hne hp =>
      subst hr
      cases r with
      | nil => exact absurd rfl hne
      | cons c cs => simp [fetchGates, hs, truthy_resp code hc, hp]
    | returned hs hc r hr hne k hp =>
      subst hr
      cases r with
      | nil => exact absurd rfl hne
      | cons c cs => simp [fetchGates, hs, truthy_resp code hc, hp]
    | missing hs hc hr hw hk =>
      have hk' := truthy_resp clientCode hk
      simp only [fetchGates, hs, truthy_resp code hc, hw, hk']
      cases resp with
      | none => rfl
      | some l => cases l with
        | nil => rfl
        | cons c cs => exact absurd rfl (hr c cs)
    | stored hs hc hr hw c cs hk =>
      subst hk
      simp only [fetchGates, hs, hw, truthy]
      cases resp with
      | none => rfl
      | some l => cases l with
        | nil => rfl
        | cons c cs => exact absurd rfl (hr c cs)
    | passed hs hc hr hw =>
      simp only [fetchGates, hs, truthy_resp code hc, hw]
      cases resp with
      | none => rfl
      | some l => cases l with
        | nil => rfl
        | cons c cs => exact absurd rfl (hr c cs)

/-- Where the program over absent answers gives an outcome, the program gives it on every P that agrees. -/
theorem fetchGatesAsked_sound (o : Outcome) (h : fetchGatesAsked Q url code resp st web clientCode = some o)
    (hA : Agrees Q P) : fetchGates P url code resp st web clientCode = o := by
  obtain ⟨hS, hP⟩ := hA
  unfold fetchGatesAsked at h
  unfold fetchGates
  cases hq : Q.secure url with
  | none => simp [hq] at h
  | some b =>
    rw [hq] at h
    rw [hS url b hq]
    cases b with
    | false => exact Option.some.inj h
    | true =>
      dsimp only at h ⊢
      cases hc : truthy code with
      | true => simp only [hc, ite_true] at h ⊢; exact Option.some.inj h
      | false =>
        simp only [hc, Bool.false_eq_true, ite_false] at h ⊢
        have tail : ∀ x : Option Outcome, x = some o →
            x = (if web then (if truthy clientCode then some (Outcome.proceeds clientCode)
              else some Outcome.codeMissing) else some (Outcome.proceeds code)) →
            (if web then (if truthy clientCode then Outcome.proceeds clientCode else Outcome.codeMissing)
              else Outcome.proceeds code) = o := by
          intro x hx he
          subst hx
          clear h
          cases web <;> cases hk : truthy clientCode <;> simp only [hk] at he <;>
            simp only [Bool.false_eq_true, ite_true, ite_false] at he ⊢ <;> exact Option.some.inj he.symm
        cases resp with
        | none => exact tail _ h rfl
        | some l => cases l with
          | nil => exact tail _ h rfl
          | cons c cs =>
            dsimp only at h ⊢
            cases hpq : Q.parse (c :: cs) st with
            | none => rw [hpq] at h; exact absurd h (by simp)
            | some a =>
              rw [hpq] at h
              rw [hP (c :: cs) st a hpq]
              cases a with
              | raised => exact Option.some.inj h
              | returned k => exact Option.some.inj h

/-- On parameters that answer every question as P does, the program over absent answers gives the program's
    outcome. -/
theorem fetchGatesAsked_total :
    fetchGatesAsked P.asks url code resp st web clientCode =
      some (fetchGates P url code resp st web clientCode) := by
  unfold fetchGatesAsked fetchGates Params.asks
  simp only
  cases P.secure url with
  | false => rfl
  | true =>
    simp only
    split
    · rfl
    · split
      · next c cs =>
        cases P.parse (c :: cs) st <;> rfl
      · split <;> (try split) <;> rfl

/-- An answer the table gives is one of its rows. -/
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons p r ih =>
    obtain ⟨k', b⟩ := p
    unfold ask at h
    split at h
    · next he =>
      subst he
      have hb : b = a := Option.some.inj h
      subst hb
      exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih h)

/-- The entry point's soundness: where it gives an outcome on the tables, the program gives it on every P that
    gives each row's answer. -/
theorem fetchGatesRun_sound (secure : List (List Nat × Bool))
    (parse : List ((List Nat × Option (List Nat)) × Parse)) (o : Outcome)
    (h : fetchGatesRun url code resp st web clientCode secure parse = some o)
    (hC : Covers secure parse P) : fetchGates P url code resp st web clientCode = o := by
  obtain ⟨hS, hP⟩ := hC
  refine fetchGatesAsked_sound P _ url code resp st web clientCode o h ⟨?_, ?_⟩
  · intro u a hu
    exact hS u a (ask_mem secure u a hu)
  · intro r s a hu
    exact hP r s a (ask_mem parse (r, s) a hu)

-- clause 1 on the entry point: with no row for the URL in the transport check's table there is no outcome,
-- on every input
theorem fetchGatesRun_noTransport (secure : List (List Nat × Bool))
    (parse : List ((List Nat × Option (List Nat)) × Parse)) (h : ask secure url = none) :
    fetchGatesRun url code resp st web clientCode secure parse = none := by
  unfold fetchGatesRun fetchGatesAsked
  simp only [h]

/-- Clause 1: the call is refused for its transport exactly when the check answers false, whatever the rest. -/
theorem insecure_iff :
    fetchGates P url code resp st web clientCode = Outcome.insecureTransport ↔ P.secure url = false := by
  constructor
  · intro h
    have hp := (fetchGates_iff P url code resp st web clientCode _).mp h
    cases hp with
    | insecure hs => exact hs
  · intro hs
    exact (fetchGates_iff P url code resp st web clientCode _).mpr (FetchGates.insecure hs)

/-- Clause 2: a true code goes on unchanged once the check passes, whatever the callback and the client. -/
theorem code_given (c : Nat) (cs : List Nat) (hc : code = some (c :: cs)) (hs : P.secure url = true) :
    fetchGates P url code resp st web clientCode = Outcome.proceeds code :=
  (fetchGates_iff P url code resp st web clientCode _).mpr (FetchGates.given hs c cs hc)

/-- Clause 3: the outcome reads the callback parse only at the one question whose state is the stored state. -/
theorem callback_state (P' : Params) (hs : P'.secure url = P.secure url)
    (hp : ∀ r, resp = some r → P'.parse r st = P.parse r st) :
    fetchGates P' url code resp st web clientCode = fetchGates P url code resp st web clientCode := by
  unfold fetchGates
  rw [hs]
  cases P.secure url with
  | false => rfl
  | true =>
    simp only
    cases resp with
    | none => rfl
    | some l => cases l with
      | nil => rfl
      | cons c cs => simp only [hp (c :: cs) rfl]

/-- Clause 5: the ValueError holds exactly when the check passes, the code and the callback URL are false, the
    client is a WebApplicationClient and its code attribute is false. -/
theorem codeMissing_iff :
    fetchGates P url code resp st web clientCode = Outcome.codeMissing ↔
    P.secure url = true ∧ (∀ c cs, code ≠ some (c :: cs)) ∧ (∀ c cs, resp ≠ some (c :: cs)) ∧
      web = true ∧ (∀ c cs, clientCode ≠ some (c :: cs)) := by
  constructor
  · intro h
    have hp := (fetchGates_iff P url code resp st web clientCode _).mp h
    cases hp with
    | missing hs hc hr hw hk => exact ⟨hs, hc, hr, hw, hk⟩
  · intro ⟨hs, hc, hr, hw, hk⟩
    exact (fetchGates_iff P url code resp st web clientCode _).mpr (FetchGates.missing hs hc hr hw hk)

/-- Clause 4: a returned callback parse sends the call on with whatever code the client then holds, a false one
    included. -/
theorem callback_code_unchecked (r : List Nat) (hr : resp = some r) (hne : r ≠ [])
    (hc : ∀ c cs, code ≠ some (c :: cs)) (hs : P.secure url = true) (k : Option (List Nat))
    (hp : P.parse r st = Parse.returned k) :
    fetchGates P url code resp st web clientCode = Outcome.proceeds k :=
  (fetchGates_iff P url code resp st web clientCode _).mpr (FetchGates.returned hs hc r hr hne k hp)

end Assure.RequestsOauthlibFetchGates
