/-
M-DRF-SESSION-AUTHENTICATE: Django REST framework 3.18.3, the method
`rest_framework.authentication.SessionAuthentication.authenticate` and the method `enforce_csrf` it calls:
when a request gets a user, when the call returns None, and when the CSRF check is applied or skipped.

The statement, its citations and its limits are in `premises/nodes/M-DRF-SESSION-AUTHENTICATE/`. The CSRF check
(Django's `CsrfViewMiddleware`, through `process_request` and `process_view`) is a parameter: one answer, None or a
str by its code points, for each request, keyed by the identity the run assigns to that request object.
-/

namespace Assure.DrfSessionAuthenticate

/-- The value line 124 reads, by the kind the call's two truth tests read from it. -/
inductive User where
  | none                    -- the attribute `user` is absent, or is None
  | falsy                   -- an object other than None whose truth value is False
  | truthy (active : Bool)  -- an object whose truth value is True; `active` is the truth value of its `is_active`
  deriving Repr, DecidableEq

structure Params where
  reason : Nat → Option (List Nat)            -- the CSRF check's one answer for the request of that identity: None, or a str by its code points

structure Asks where
  reason : Nat → Option (Option (List Nat))   -- that answer, or none where it was not recorded

inductive Outcome where
  | returnedNone                    -- clauses 2 and 3: the call returns None
  | csrfFailed (detail : List Nat)  -- clause 5: PermissionDenied, its detail by code points
  | returnedUser                    -- clause 6: the pair of the user read at line 124 and None
  deriving Repr, DecidableEq

/-- Clause 5: the text before the answer in the message line 148 builds, by code points. -/
def csrfFailedPrefix : List Nat := [67, 83, 82, 70, 32, 70, 97, 105, 108, 101, 100, 58, 32]

/-- The program, written from the control flow of lines 124-133 and 142-148: the user's truth value, then its
    `is_active`, then the one answer of the check, then the truth test on that answer, then the refusal or the
    pair. The answer `P.reason req` is read only for a user that passed both tests. -/
def authenticate (P : Params) (req : Nat) (user : User) : Outcome :=
  match user with
  | User.none => Outcome.returnedNone
  | User.falsy => Outcome.returnedNone
  | User.truthy active =>
    match active with
    | false => Outcome.returnedNone
    | true =>
      match P.reason req with
      | none => Outcome.returnedUser
      | some reason =>
        match reason with
        | [] => Outcome.returnedUser
        | c :: cs => Outcome.csrfFailed (csrfFailedPrefix ++ c :: cs)

/-- The behaviour, written from the statement's clauses: five cases for the three exits of the call, each with
    its exit's own test and the passing of every earlier test. Clause 1: the one argument `user` is the one value
    every case reads. -/
def Authenticates (P : Params) (req : Nat)
    (user : User) -- clause 1: the one read of line 124, used by both tests and by the pair
    : Outcome → Prop :=
  fun o =>
    -- clause 2: the value is None (or absent); the check is not asked
    (user = User.none ∧ o = Outcome.returnedNone) ∨
    -- clause 2: a value other than None whose truth value is False; the check is not asked
    (user = User.falsy ∧ o = Outcome.returnedNone) ∨
    -- clause 3: a true value whose `is_active` is False; the check is not asked
    (user = User.truthy false ∧ o = Outcome.returnedNone) ∨
    -- clauses 4 and 5: both tests passed, the check's answer (clause 4: `P.reason req`) has a first element
    (user = User.truthy true ∧
      ∃ c cs, P.reason req = some (c :: cs) ∧ o = Outcome.csrfFailed (csrfFailedPrefix ++ c :: cs)) ∨
    -- clauses 4 and 6: both tests passed, the check's answer (clause 4: `P.reason req`) is None or has no element
    (user = User.truthy true ∧ (P.reason req = none ∨ P.reason req = some []) ∧ o = Outcome.returnedUser)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. Every request identity and every user value the input type holds is inside it. -/
def inDomain (_req : Nat) (_user : User) : Bool := true

variable (P : Params) (Q : Asks) (req : Nat) (user : User)

/-- The join: the program computes the Prop, for every parameter, request identity, user and outcome. -/
theorem authenticate_iff (o : Outcome) :
    authenticate P req user = o ↔ Authenticates P req user o := by
  constructor
  · intro h
    subst h
    cases user with
    | none => exact Or.inl ⟨rfl, rfl⟩
    | falsy => exact Or.inr (Or.inl ⟨rfl, rfl⟩)
    | truthy a =>
      cases a with
      | false => exact Or.inr (Or.inr (Or.inl ⟨rfl, rfl⟩))
      | true =>
        cases hr : P.reason req with
        | none =>
          refine Or.inr (Or.inr (Or.inr (Or.inr ⟨rfl, Or.inl hr, ?_⟩)))
          simp [authenticate, hr]
        | some r =>
          cases r with
          | nil =>
            refine Or.inr (Or.inr (Or.inr (Or.inr ⟨rfl, Or.inr hr, ?_⟩)))
            simp [authenticate, hr]
          | cons c cs =>
            refine Or.inr (Or.inr (Or.inr (Or.inl ⟨rfl, c, cs, hr, ?_⟩)))
            simp [authenticate, hr]
  · intro h
    rcases h with ⟨hu, ho⟩ | ⟨hu, ho⟩ | ⟨hu, ho⟩ | ⟨hu, c, cs, hr, ho⟩ | ⟨hu, hr, ho⟩
    · subst hu; subst ho; rfl
    · subst hu; subst ho; rfl
    · subst hu; subst ho; rfl
    · subst hu; subst ho; simp [authenticate, hr]
    · subst hu; subst ho
      rcases hr with hr | hr <;> simp [authenticate, hr]

/-- The program over an answer that may be absent. -/
def authenticateAsked (Q : Asks) (req : Nat) (user : User) : Option Outcome :=
  match user with
  | User.none => some Outcome.returnedNone
  | User.falsy => some Outcome.returnedNone
  | User.truthy false => some Outcome.returnedNone
  | User.truthy true =>
    match Q.reason req with     -- clause 4: the CSRF check is asked here and nowhere else, keyed by the request
    | none => none
    | some r => some (authenticate { reason := fun _ => r } req (User.truthy true))

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  ∀ k a, Q.reason k = some a → P.reason k = a

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { reason := fun k => some (P.reason k) }

theorem authenticateAsked_sound (o : Outcome) (h : authenticateAsked Q req user = some o)
    (hA : Agrees Q P) : authenticate P req user = o := by
  cases user with
  | none => simp [authenticateAsked] at h; rw [← h]; rfl
  | falsy => simp [authenticateAsked] at h; rw [← h]; rfl
  | truthy a =>
    cases a with
    | false => simp [authenticateAsked] at h; rw [← h]; rfl
    | true =>
      cases hq : Q.reason req with
      | none => simp [authenticateAsked, hq] at h
      | some r =>
        have hp : P.reason req = r := hA req r hq
        simp [authenticateAsked, hq] at h
        rw [← h]
        simp [authenticate, hp]

theorem authenticateAsked_total :
    authenticateAsked P.asks req user = some (authenticate P req user) := by
  cases user with
  | none => rfl
  | falsy => rfl
  | truthy a =>
    cases a with
    | false => rfl
    | true => simp [authenticateAsked, Params.asks, authenticate]

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

-- a helper for authenticateRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    by_cases hk : k' = k
    · subst hk
      simp [ask] at h
      subst h
      exact List.mem_cons_self
    · simp [ask, hk] at h
      exact List.mem_cons_of_mem _ (ih h)

def authenticateRun (req : Nat) (user : User) (reason : List (Nat × Option (List Nat))) : Option Outcome :=
  authenticateAsked { reason := ask reason } req user

/-- P gives each row's answer. -/
def Covers (reason : List (Nat × Option (List Nat))) (P : Params) : Prop :=
  ∀ k a, (k, a) ∈ reason → P.reason k = a

theorem authenticateRun_sound (reason : List (Nat × Option (List Nat))) (o : Outcome)
    (h : authenticateRun req user reason = some o) (hC : Covers reason P) :
    authenticate P req user = o :=
  authenticateAsked_sound P { reason := ask reason } req user o h
    (fun k a hk => hC k a (ask_mem reason k a hk))

-- clause 4 on the entry point: an active user whose table has no row for its request has no outcome
theorem authenticateRun_asks (reason : List (Nat × Option (List Nat))) (h : ask reason req = none) :
    authenticateRun req (User.truthy true) reason = none := by
  simp [authenticateRun, authenticateAsked, h]

-- clauses 2 and 3 on the entry point: the CSRF check is skipped, whatever answers are recorded, or none
theorem csrf_skipped (h : user ≠ User.truthy true) (reason : List (Nat × Option (List Nat))) :
    authenticateRun req user reason = some Outcome.returnedNone := by
  cases user with
  | none => rfl
  | falsy => rfl
  | truthy a =>
    cases a with
    | false => rfl
    | true => exact absurd rfl h

theorem returnedNone_iff :
    authenticate P req user = Outcome.returnedNone ↔ user ≠ User.truthy true := by
  cases user with
  | none => simp [authenticate]
  | falsy => simp [authenticate]
  | truthy a =>
    cases a with
    | false => simp [authenticate]
    | true =>
      simp only [authenticate, ne_eq, not_true_eq_false, iff_false]
      split
      · simp
      · split <;> simp

theorem returnedUser_iff :
    authenticate P req user = Outcome.returnedUser ↔
    user = User.truthy true ∧ (P.reason req = none ∨ P.reason req = some []) := by
  cases user with
  | none => simp [authenticate]
  | falsy => simp [authenticate]
  | truthy a =>
    cases a with
    | false => simp [authenticate]
    | true =>
      cases hr : P.reason req with
      | none => simp [authenticate, hr]
      | some r =>
        cases r with
        | nil => simp [authenticate, hr]
        | cons c cs => simp [authenticate, hr]

theorem csrfFailed_iff (d : List Nat) :
    authenticate P req user = Outcome.csrfFailed d ↔
    user = User.truthy true ∧ ∃ c cs, P.reason req = some (c :: cs) ∧ d = csrfFailedPrefix ++ c :: cs := by
  cases user with
  | none => simp [authenticate]
  | falsy => simp [authenticate]
  | truthy a =>
    cases a with
    | false => simp [authenticate]
    | true =>
      cases hr : P.reason req with
      | none => simp [authenticate, hr]
      | some r =>
        cases r with
        | nil => simp [authenticate, hr]
        | cons c cs =>
          simp only [authenticate, hr, Outcome.csrfFailed.injEq, true_and]
          constructor
          · intro h
            exact ⟨c, cs, rfl, h.symm⟩
          · intro h
            obtain ⟨c', cs', he, hd⟩ := h
            cases he
            exact hd.symm

end Assure.DrfSessionAuthenticate
