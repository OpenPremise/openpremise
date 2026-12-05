/-
M-FLASK-OPEN-SESSION: the opening side of flask's signed-cookie session at release 3.1.3.

What `SecureCookieSessionInterface.open_session` (`src/flask/sessions.py`, lines 323-335) returns, and what leaves it
otherwise: the early return when the app has no usable signing key, the cookie jar's answer for the configured
cookie name, the age limit, what it does with the answer of the serializer's `loads`, and what it does with the
answer of the session class, called with no argument or on the loaded value. The statement, its clauses and the cited
lines are in premises/nodes/M-FLASK-OPEN-SESSION/CITATION.json.

Three calls are parameters of the model: the cookie jar's lookup (line 327), the serializer's `loads` (line 332) and
the session class (lines 329, 333 and 335). Text and bytes are lists of naturals. The signing key is `none` for None
and `some` of its code points or byte values; its truth value is false exactly for `none` and `some []`. The session
lifetime and the age limit are integers, the lifetime's whole seconds.

`OpensSession` is the Prop, one constructor for each exit, written from the clauses. `openSession` is the program,
written from the control flow of lines 324-335. `openSession_iff` joins them for every input and every choice of the
three parameters. `openSessionAsked` is the program over answers that may be absent, and `openSessionRun` is the
entry point for the conformance run, each parameter a finite table with no default.
-/

namespace Assure.FlaskOpenSession

/-- What the serializer's `loads` did on the cookie value and the age limit. -/
inductive Loads where
  | returned (value : List Nat)   -- it returned a value; the run's text of that value
  | refused                       -- it raised an instance of BadSignature, a subclass included
  | raised                        -- it raised anything else
  deriving Repr, DecidableEq

/-- What a call of the session class did. -/
inductive Build where
  | made (contents : List Nat)    -- it returned a session; the run's text of its items, empty exactly when it holds none
  | refused                       -- it raised an instance of BadSignature, a subclass included
  | raised                        -- it raised anything else
  deriving Repr, DecidableEq

/-- The three parameters, each a total function. -/
structure Params where
  cookie : List Nat → Option (List Nat)   -- the cookie jar's lookup of a name: the value, or none
  loads  : List Nat → Int → Loads         -- loads on a cookie value with an age limit
  build  : Option (List Nat) → Build      -- the session class with no argument (none) or on a loaded value

/-- The three parameters, each answer possibly absent. -/
structure Asks where
  cookie : List Nat → Option (Option (List Nat))
  loads  : List Nat → Int → Option Loads
  build  : Option (List Nat) → Option Build

/-- What `open_session` did. -/
inductive Outcome where
  | noSerializer                  -- clause 1: open_session returns None
  | session (contents : List Nat) -- clauses 3, 6 and 8: the session the session class returned
  | loadsRaised                   -- clause 5: the exception loads raised leaves the call
  | buildRaised                   -- clauses 3, 7 and 8: the exception the session class raised leaves the call
  deriving Repr, DecidableEq

/-- The session class called with no argument, at line 329 or at line 335: a returned session is the call's result,
    and any exception it raises leaves the call, since no handler stands over either line. -/
def fresh : Build → Outcome
  | Build.made c => Outcome.session c
  | Build.refused => Outcome.buildRaised
  | Build.raised => Outcome.buildRaised

/-- The program, from lines 324-335 in their order: the key's truth (324-326), the cookie jar (327), the value's
    truth (328-329), `loads` on the value and the lifetime's seconds (330-332), the session class on the loaded
    value (333), and the handler's call with no argument (334-335). -/
def openSession (P : Params) (key : Option (List Nat)) (name : List Nat) (lifetime : Int) : Outcome :=
  match key with
  | none => Outcome.noSerializer
  | some [] => Outcome.noSerializer
  | some (_ :: _) =>
    match P.cookie name with
    | none => fresh (P.build none)
    | some [] => fresh (P.build none)
    | some (c :: cs) =>
      match P.loads (c :: cs) lifetime with
      | Loads.returned d =>
        match P.build (some d) with
        | Build.made s => Outcome.session s
        | Build.refused => fresh (P.build none)
        | Build.raised => Outcome.buildRaised
      | Loads.refused => fresh (P.build none)
      | Loads.raised => Outcome.loadsRaised

/-- The Prop, written from the statement's clauses: `OpensSession P key name lifetime o` holds when a call with the
    signing key `key`, the cookie name `name` and the lifetime's whole seconds `lifetime` ends with `o`. Each
    constructor is one exit, carrying its own test and the passing of every earlier test. -/
inductive OpensSession (P : Params) (key : Option (List Nat)) (name : List Nat) (lifetime : Int) :
    Outcome → Prop where
  /-- Clause 1: the key's truth value is false, so the call returns None and reads no parameter. -/
  | noKey (hk : key = none ∨ key = some []) :
      OpensSession P key name lifetime Outcome.noSerializer
  /-- Clauses 1, 2 and 3: the key is true, the jar answers None or the empty text for the name, and the session
      class called with no argument returns a session. -/
  | noCookie (c : List Nat) (hk : ¬ (key = none ∨ key = some []))
      (hv : P.cookie name = none ∨ P.cookie name = some [])
      (hb : P.build none = Build.made c) :
      OpensSession P key name lifetime (Outcome.session c)
  /-- Clauses 1, 2 and 3: as `noCookie`, but the session class called with no argument raises, and the exception
      leaves the call. -/
  | noCookieRaised (hk : ¬ (key = none ∨ key = some []))
      (hv : P.cookie name = none ∨ P.cookie name = some [])
      (hb : P.build none = Build.refused ∨ P.build none = Build.raised) :
      OpensSession P key name lifetime Outcome.buildRaised
  /-- Clauses 1 to 6: the jar answers a value that is not empty, `loads` on it and the age limit, which is the
      lifetime unchanged (clause 4), returns `d`, and the session class on `d` returns a session. -/
  | loaded (v d c : List Nat) (hk : ¬ (key = none ∨ key = some []))
      (hv : P.cookie name = some v) (hne : v ≠ [])
      (hl : P.loads v lifetime = Loads.returned d)
      (hb : P.build (some d) = Build.made c) :
      OpensSession P key name lifetime (Outcome.session c)
  /-- Clauses 1, 2, 4 and 5: `loads` raises an exception that is no instance of BadSignature, and it leaves. -/
  | loadsRaised (v : List Nat) (hk : ¬ (key = none ∨ key = some []))
      (hv : P.cookie name = some v) (hne : v ≠ [])
      (hl : P.loads v lifetime = Loads.raised) :
      OpensSession P key name lifetime Outcome.loadsRaised
  /-- Clauses 1, 2, 4, 6 and 7: `loads` returns `d` and the session class on `d` raises an exception that is no
      instance of BadSignature, and it leaves. -/
  | buildRaised (v d : List Nat) (hk : ¬ (key = none ∨ key = some []))
      (hv : P.cookie name = some v) (hne : v ≠ [])
      (hl : P.loads v lifetime = Loads.returned d)
      (hb : P.build (some d) = Build.raised) :
      OpensSession P key name lifetime Outcome.buildRaised
  /-- Clauses 1, 2, 4 and 8: `loads` refuses, or returns `d` and the session class on `d` refuses; the session class
      called with no argument in the handler returns a session. -/
  | refused (v c : List Nat) (hk : ¬ (key = none ∨ key = some []))
      (hv : P.cookie name = some v) (hne : v ≠ [])
      (hr : P.loads v lifetime = Loads.refused ∨
        ∃ d, P.loads v lifetime = Loads.returned d ∧ P.build (some d) = Build.refused)
      (hb : P.build none = Build.made c) :
      OpensSession P key name lifetime (Outcome.session c)
  /-- Clauses 1, 2, 4 and 8: as `refused`, but the session class called with no argument in the handler raises, and
      the exception leaves the call. -/
  | refusedRaised (v : List Nat) (hk : ¬ (key = none ∨ key = some []))
      (hv : P.cookie name = some v) (hne : v ≠ [])
      (hr : P.loads v lifetime = Loads.refused ∨
        ∃ d, P.loads v lifetime = Loads.returned d ∧ P.build (some d) = Build.refused)
      (hb : P.build none = Build.refused ∨ P.build none = Build.raised) :
      OpensSession P key name lifetime Outcome.buildRaised

/-- The session class called with no argument, its answer possibly absent. -/
def freshAsked : Option Build → Option Outcome
  | none => none
  | some b => some (fresh b)

/-- The program over answers that may be absent: the same control flow as `openSession`, reading the same parameters
    in the same order; where an answer it reads is absent, the result is `none`. -/
def openSessionAsked (Q : Asks) (key : Option (List Nat)) (name : List Nat) (lifetime : Int) : Option Outcome :=
  match key with
  | none => some Outcome.noSerializer
  | some [] => some Outcome.noSerializer
  | some (_ :: _) =>
    match Q.cookie name with
    | none => none
    | some none => freshAsked (Q.build none)
    | some (some []) => freshAsked (Q.build none)
    | some (some (c :: cs)) =>
      match Q.loads (c :: cs) lifetime with
      | none => none
      | some (Loads.returned d) =>
        match Q.build (some d) with
        | none => none
        | some (Build.made s) => some (Outcome.session s)
        | some Build.refused => freshAsked (Q.build none)
        | some Build.raised => some Outcome.buildRaised
      | some Loads.refused => freshAsked (Q.build none)
      | some Loads.raised => some Outcome.loadsRaised

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ n a, Q.cookie n = some a → P.cookie n = a) ∧ (∀ v m a, Q.loads v m = some a → P.loads v m = a) ∧
  (∀ d a, Q.build d = some a → P.build d = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { cookie := fun n => some (P.cookie n), loads := fun v m => some (P.loads v m),
    build := fun d => some (P.build d) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point for the conformance run: the key, the name and the lifetime, and one table for each parameter. -/
def openSessionRun (key : Option (List Nat)) (name : List Nat) (lifetime : Int)
    (cookie : List (List Nat × Option (List Nat))) (loads : List ((List Nat × Int) × Loads))
    (build : List (Option (List Nat) × Build)) : Option Outcome :=
  openSessionAsked { cookie := ask cookie, loads := fun v m => ask loads (v, m), build := ask build } key name lifetime

/-- P gives each row's answer. -/
def Covers (cookie : List (List Nat × Option (List Nat))) (loads : List ((List Nat × Int) × Loads))
    (build : List (Option (List Nat) × Build)) (P : Params) : Prop :=
  (∀ n a, (n, a) ∈ cookie → P.cookie n = a) ∧ (∀ v m a, ((v, m), a) ∈ loads → P.loads v m = a) ∧
  (∀ d a, (d, a) ∈ build → P.build d = a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The signing key, where set, is at most 256 code points or bytes, each below
    1114112; the cookie name is at most 64 code points, each below 1114112; the session lifetime, in whole
    seconds, lies between minus and plus 2 to the 40. -/
def inDomain (key : Option (List Nat)) (name : List Nat) (lifetime : Int) : Bool :=
  (match key with
   | none => true
   | some k => decide (k.length ≤ 256) && k.all (fun c => decide (c < 1114112))) &&
  decide (name.length ≤ 64) && name.all (fun c => decide (c < 1114112)) &&
  decide (-(1099511627776 : Int) ≤ lifetime) && decide (lifetime ≤ 1099511627776)

variable (P : Params) (Q : Asks) (key : Option (List Nat)) (name : List Nat) (lifetime : Int)

/-- The program's outcome satisfies the Prop, for every input. -/
theorem openSession_opens : OpensSession P key name lifetime (openSession P key name lifetime) := by
  match key with
  | none => exact OpensSession.noKey (Or.inl rfl)
  | some [] => exact OpensSession.noKey (Or.inr rfl)
  | some (k :: ks) =>
    have hk : ¬ (some (k :: ks) = none ∨ some (k :: ks) = some []) := by simp
    cases hc : P.cookie name with
    | none =>
      cases hb : P.build none with
      | made c =>
        simp only [openSession, hc, hb, fresh]
        exact OpensSession.noCookie c hk (Or.inl hc) hb
      | refused =>
        simp only [openSession, hc, hb, fresh]
        exact OpensSession.noCookieRaised hk (Or.inl hc) (Or.inl hb)
      | raised =>
        simp only [openSession, hc, hb, fresh]
        exact OpensSession.noCookieRaised hk (Or.inl hc) (Or.inr hb)
    | some v =>
      cases v with
      | nil =>
        cases hb : P.build none with
        | made c =>
          simp only [openSession, hc, hb, fresh]
          exact OpensSession.noCookie c hk (Or.inr hc) hb
        | refused =>
          simp only [openSession, hc, hb, fresh]
          exact OpensSession.noCookieRaised hk (Or.inr hc) (Or.inl hb)
        | raised =>
          simp only [openSession, hc, hb, fresh]
          exact OpensSession.noCookieRaised hk (Or.inr hc) (Or.inr hb)
      | cons c cs =>
        have hne : (c :: cs) ≠ [] := by simp
        cases hl : P.loads (c :: cs) lifetime with
        | raised =>
          simp only [openSession, hc, hl]
          exact OpensSession.loadsRaised (c :: cs) hk hc hne hl
        | refused =>
          cases hb : P.build none with
          | made s =>
            simp only [openSession, hc, hl, hb, fresh]
            exact OpensSession.refused (c :: cs) s hk hc hne (Or.inl hl) hb
          | refused =>
            simp only [openSession, hc, hl, hb, fresh]
            exact OpensSession.refusedRaised (c :: cs) hk hc hne (Or.inl hl) (Or.inl hb)
          | raised =>
            simp only [openSession, hc, hl, hb, fresh]
            exact OpensSession.refusedRaised (c :: cs) hk hc hne (Or.inl hl) (Or.inr hb)
        | returned d =>
          cases hd : P.build (some d) with
          | made s =>
            simp only [openSession, hc, hl, hd]
            exact OpensSession.loaded (c :: cs) d s hk hc hne hl hd
          | raised =>
            simp only [openSession, hc, hl, hd]
            exact OpensSession.buildRaised (c :: cs) d hk hc hne hl hd
          | refused =>
            cases hb : P.build none with
            | made s =>
              simp only [openSession, hc, hl, hd, hb, fresh]
              exact OpensSession.refused (c :: cs) s hk hc hne (Or.inr ⟨d, hl, hd⟩) hb
            | refused =>
              simp only [openSession, hc, hl, hd, hb, fresh]
              exact OpensSession.refusedRaised (c :: cs) hk hc hne (Or.inr ⟨d, hl, hd⟩) (Or.inl hb)
            | raised =>
              simp only [openSession, hc, hl, hd, hb, fresh]
              exact OpensSession.refusedRaised (c :: cs) hk hc hne (Or.inr ⟨d, hl, hd⟩) (Or.inr hb)

/-- Past a true key, the program reads the cookie jar. -/
theorem openSession_key (k : Nat) (ks : List Nat) :
    openSession P (some (k :: ks)) name lifetime =
      match P.cookie name with
      | none => fresh (P.build none)
      | some [] => fresh (P.build none)
      | some (c :: cs) =>
        match P.loads (c :: cs) lifetime with
        | Loads.returned d =>
          match P.build (some d) with
          | Build.made s => Outcome.session s
          | Build.refused => fresh (P.build none)
          | Build.raised => Outcome.buildRaised
        | Loads.refused => fresh (P.build none)
        | Loads.raised => Outcome.loadsRaised := rfl

/-- A key that passes the test of clause 1 is a list with a first element. -/
theorem key_cons (hk : ¬ (key = none ∨ key = some [])) : ∃ k ks, key = some (k :: ks) := by
  match key with
  | none => exact absurd (Or.inl rfl) hk
  | some [] => exact absurd (Or.inr rfl) hk
  | some (k :: ks) => exact ⟨k, ks, rfl⟩

/-- A value that is not empty is a list with a first element. -/
theorem value_cons (v : List Nat) (hne : v ≠ []) : ∃ c cs, v = c :: cs := by
  cases v with
  | nil => exact absurd rfl hne
  | cons c cs => exact ⟨c, cs, rfl⟩

/-- Each constructor of the Prop gives the program's outcome. -/
theorem opens_openSession (o : Outcome) (h : OpensSession P key name lifetime o) :
    openSession P key name lifetime = o := by
  cases h with
  | noKey hk => rcases hk with rfl | rfl <;> rfl
  | noCookie c hk hv hb =>
    obtain ⟨k, ks, rfl⟩ := key_cons key hk
    rw [openSession_key]
    rcases hv with hv | hv <;> simp only [hv, hb, fresh]
  | noCookieRaised hk hv hb =>
    obtain ⟨k, ks, rfl⟩ := key_cons key hk
    rw [openSession_key]
    rcases hv with hv | hv <;> rcases hb with hb | hb <;> simp only [hv, hb, fresh]
  | loaded v d c hk hv hne hl hb =>
    obtain ⟨k, ks, rfl⟩ := key_cons key hk
    obtain ⟨c', cs, rfl⟩ := value_cons v hne
    rw [openSession_key]
    simp only [hv, hl, hb]
  | loadsRaised v hk hv hne hl =>
    obtain ⟨k, ks, rfl⟩ := key_cons key hk
    obtain ⟨c', cs, rfl⟩ := value_cons v hne
    rw [openSession_key]
    simp only [hv, hl]
  | buildRaised v d hk hv hne hl hb =>
    obtain ⟨k, ks, rfl⟩ := key_cons key hk
    obtain ⟨c', cs, rfl⟩ := value_cons v hne
    rw [openSession_key]
    simp only [hv, hl, hb]
  | refused v c hk hv hne hr hb =>
    obtain ⟨k, ks, rfl⟩ := key_cons key hk
    obtain ⟨c', cs, rfl⟩ := value_cons v hne
    rw [openSession_key]
    rcases hr with hl | ⟨d, hl, hd⟩
    · simp only [hv, hl, hb, fresh]
    · simp only [hv, hl, hd, hb, fresh]
  | refusedRaised v hk hv hne hr hb =>
    obtain ⟨k, ks, rfl⟩ := key_cons key hk
    obtain ⟨c', cs, rfl⟩ := value_cons v hne
    rw [openSession_key]
    rcases hr with hl | ⟨d, hl, hd⟩ <;> rcases hb with hb | hb
    · simp only [hv, hl, hb, fresh]
    · simp only [hv, hl, hb, fresh]
    · simp only [hv, hl, hd, hb, fresh]
    · simp only [hv, hl, hd, hb, fresh]

/-- The join: the program computes the Prop, for every key, name, lifetime and outcome and every choice of the
    three parameters. -/
theorem openSession_iff (o : Outcome) :
    openSession P key name lifetime = o ↔ OpensSession P key name lifetime o := by
  constructor
  · intro h
    rw [← h]
    exact openSession_opens P key name lifetime
  · exact opens_openSession P key name lifetime o

/-- The call with no argument, asked: an answer it gives is the program's on every P that agrees. -/
theorem freshAsked_sound (o : Outcome) (h : freshAsked (Q.build none) = some o) (hA : Agrees Q P) :
    fresh (P.build none) = o := by
  cases hq : Q.build none with
  | none => simp only [hq, freshAsked] at h; cases h
  | some b =>
    simp only [hq, freshAsked] at h
    rw [hA.2.2 none b hq]
    exact Option.some.inj h

/-- Where the asked program answers, the program gives that answer on every P that gives each answer Q gives. -/
theorem openSessionAsked_sound (o : Outcome) (h : openSessionAsked Q key name lifetime = some o)
    (hA : Agrees Q P) : openSession P key name lifetime = o := by
  match key with
  | none => simp only [openSessionAsked] at h; cases h; rfl
  | some [] => simp only [openSessionAsked] at h; cases h; rfl
  | some (k :: ks) =>
    rw [openSession_key]
    simp only [openSessionAsked] at h
    split at h
    · cases h
    · rename_i hc
      rw [hA.1 name none hc]
      exact freshAsked_sound P Q o h hA
    · rename_i hc
      rw [hA.1 name (some []) hc]
      exact freshAsked_sound P Q o h hA
    · rename_i c cs hc
      rw [hA.1 name (some (c :: cs)) hc]
      simp only
      split at h
      · cases h
      · rename_i d hl
        rw [hA.2.1 (c :: cs) lifetime (Loads.returned d) hl]
        simp only
        split at h
        · cases h
        · rename_i s hd
          rw [hA.2.2 (some d) (Build.made s) hd]
          exact Option.some.inj h
        · rename_i hd
          rw [hA.2.2 (some d) Build.refused hd]
          exact freshAsked_sound P Q o h hA
        · rename_i hd
          rw [hA.2.2 (some d) Build.raised hd]
          exact Option.some.inj h
      · rename_i hl
        rw [hA.2.1 (c :: cs) lifetime Loads.refused hl]
        exact freshAsked_sound P Q o h hA
      · rename_i hl
        rw [hA.2.1 (c :: cs) lifetime Loads.raised hl]
        exact Option.some.inj h

/-- On the parameters that answer every question as P does, the asked program answers as the program does. -/
theorem openSessionAsked_total :
    openSessionAsked P.asks key name lifetime = some (openSession P key name lifetime) := by
  match key with
  | none => rfl
  | some [] => rfl
  | some (k :: ks) =>
    rw [openSession_key]
    simp only [openSessionAsked, Params.asks]
    cases P.cookie name with
    | none => rfl
    | some v =>
      cases v with
      | nil => rfl
      | cons c cs =>
        simp only
        cases P.loads (c :: cs) lifetime with
        | returned d =>
          simp only
          cases P.build (some d) with
          | made s => rfl
          | refused => rfl
          | raised => rfl
        | refused => rfl
        | raised => rfl

/-- An answer the table gives is one of its rows. -/
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp only [ask] at h; cases h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    simp only [ask] at h
    by_cases hk : k' = k
    · simp only [hk, ite_true, Option.some.injEq] at h
      subst h
      rw [hk]
      exact List.Mem.head r
    · simp only [hk, ite_false] at h
      exact List.Mem.tail _ (ih h)

/-- Where the entry point answers on the tables, the program gives that answer on every P that gives each row's
    answer. -/
theorem openSessionRun_sound (cookie : List (List Nat × Option (List Nat)))
    (loads : List ((List Nat × Int) × Loads)) (build : List (Option (List Nat) × Build)) (o : Outcome)
    (h : openSessionRun key name lifetime cookie loads build = some o)
    (hC : Covers cookie loads build P) : openSession P key name lifetime = o := by
  apply openSessionAsked_sound P _ key name lifetime o h
  refine ⟨?_, ?_, ?_⟩
  · intro n a hq
    exact hC.1 n a (ask_mem cookie n a hq)
  · intro v m a hq
    exact hC.2.1 v m a (ask_mem loads (v, m) a hq)
  · intro d a hq
    exact hC.2.2 d a (ask_mem build d a hq)

/-- The call with no argument never gives `noSerializer`. -/
theorem fresh_ne (b : Build) : fresh b ≠ Outcome.noSerializer := by
  cases b <;> simp [fresh]

/-- The call returns None exactly when the signing key is None or empty. -/
theorem noSerializer_iff :
    openSession P key name lifetime = Outcome.noSerializer ↔ (key = none ∨ key = some []) := by
  constructor
  · intro h
    have hp := (openSession_iff P key name lifetime _).mp h
    cases hp with
    | noKey hk => exact hk
  · intro hk
    exact opens_openSession P key name lifetime _ (OpensSession.noKey hk)

/-- A cookie that `loads` refuses ends exactly as a call with no cookie ends. -/
theorem refused_as_absent (v : List Nat) (hv : P.cookie name = some v) (hl : P.loads v lifetime = Loads.refused) :
    openSession P key name lifetime = openSession { P with cookie := fun _ => none } key name lifetime := by
  match key with
  | none => rfl
  | some [] => rfl
  | some (k :: ks) =>
    rw [openSession_key, openSession_key]
    cases v with
    | nil => simp only [hv]
    | cons c cs => simp only [hv, hl]

/-- The exception of `loads` leaves the call exactly when the key is set, the value is not empty and `loads` raised
    something that is no instance of BadSignature. -/
theorem loadsRaised_iff :
    openSession P key name lifetime = Outcome.loadsRaised ↔
    (∃ k, key = some k ∧ k ≠ []) ∧ ∃ v, P.cookie name = some v ∧ v ≠ [] ∧ P.loads v lifetime = Loads.raised := by
  constructor
  · intro h
    have hp := (openSession_iff P key name lifetime _).mp h
    cases hp with
    | loadsRaised v hk hv hne hl =>
      obtain ⟨k, ks, rfl⟩ := key_cons key hk
      exact ⟨⟨k :: ks, rfl, by simp⟩, v, hv, hne, hl⟩
  · rintro ⟨⟨k, rfl, hk⟩, v, hv, hne, hl⟩
    apply opens_openSession
    refine OpensSession.loadsRaised v ?_ hv hne hl
    intro h
    rcases h with h | h
    · cases h
    · exact hk (Option.some.inj h)

/-- With no cookie, or an empty one, the lifetime changes nothing. -/
theorem lifetime_unread (h : P.cookie name = none ∨ P.cookie name = some []) (l l' : Int) :
    openSession P key name l = openSession P key name l' := by
  match key with
  | none => rfl
  | some [] => rfl
  | some (k :: ks) =>
    rw [openSession_key, openSession_key]
    rcases h with h | h <;> simp only [h]

end Assure.FlaskOpenSession
