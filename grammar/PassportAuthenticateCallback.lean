/-
M-PASSPORT-AUTHENTICATE-CALLBACK: the middleware that passport 0.7.0 returns from
`passport.authenticate(name, callback)` and `passport.authenticate(name, options, callback)`, called once as
`middleware(req, res, next)` with a function for the callback: the chain of strategies, the five actions a
strategy may call, and what reaches the callback, `next` or the response.

The statement is in premises/nodes/M-PASSPORT-AUTHENTICATE-CALLBACK/NOTES.md, clauses 0 to 11, each citing
lines of `lib/middleware/authenticate.js` and the other files of the registry tarball. The Prop
`Authenticates` is written from the clauses; the program `authenticate` is written from the control flow of
the source text; `authenticate_iff` joins them over every registry and every name.
-/

namespace Assure.PassportAuthenticateCallback

/-- A JavaScript value as the statement reads it. -/
inductive Val where
  | undef              -- undefined, and an argument left out
  | nul                -- null
  | bool (b : Bool)    -- true or false
  | num (n : Int)      -- a number that is an integer
  | str (s : List Nat) -- a string, by its code points
  | obj (k : Nat)      -- an object the case made, by identity: the k-th
  deriving Repr, DecidableEq

/-- Clause 6: the truth value the interpreter's `||` reads from a value. -/
def Val.truthy : Val → Bool
  | Val.undef => false
  | Val.nul => false
  | Val.bool b => b
  | Val.num n => decide (n ≠ 0)
  | Val.str s => decide (s ≠ [])
  | Val.obj _ => true

/-- What a registered strategy's own method, given the request, calls: one of its five actions. -/
inductive Action where
  | success (user info : Val)
  | fail (challenge status : Val)
  | redirect (url status : Val)
  | pass
  | error (err : Val)
  deriving Repr, DecidableEq

/-- The first argument: one name, or an array of names. -/
inductive Name where
  | single (n : List Nat)
  | many (ns : List (List Nat))
  deriving Repr, DecidableEq

inductive Outcome where
  | unknownStrategy (name : List Nat)          -- clause 3: next with the Error naming it
  | succeeded (user info : Val)                -- clause 4: the callback with null, user, info
  | redirected (status url : Val)              -- clause 6: status code, Location, empty body, ended
  | passed                                     -- clause 7: next with no argument
  | errored (err : Val)                        -- clause 8: the callback with err alone
  | failedOne (challenge status : Val)         -- clause 9: the callback with null, false, challenge, status
  | failedAll (challenges statuses : List Val) -- clause 11: the callback with null, false and the two arrays
  | threw                                      -- clause 10: a TypeError leaves the middleware call
  deriving Repr, DecidableEq

/-- The strategy the registry holds under a name: that of the last `use` under it; none where there is none. -/
def strategyFor : List (List Nat × Action) → List Nat → Option Action
  | [], _ => none
  | (k, a) :: r, n =>
    match strategyFor r n with
    | some b => some b
    | none => if k = n then some a else none

/-! ## The program, from the source text's control flow -/

/-- The record `strategy.fail` pushes onto the failure list: a challenge whose `typeof` is `number` moves into
    the status and leaves the challenge undefined; any other challenge is kept with the status given. -/
def recordFail (challenge status : Val) : Val × Val :=
  match challenge with
  | Val.num n => (Val.undef, Val.num n)
  | c => (c, status)

/-- `allFailed` with a callback: with `multi`, the callback gets the mapped challenges and statuses; without
    it, the first failure's two values, and with no failure at all the read of the missing first failure
    throws. -/
def endChain (multi : Bool) (failures : List (Val × Val)) : Outcome :=
  if multi then Outcome.failedAll (failures.map Prod.fst) (failures.map Prod.snd)
  else
    match failures with
    | [] => Outcome.threw
    | f :: _ => Outcome.failedOne f.1 f.2

/-- `attempt`: the names left in the chain, and the failures recorded so far (appended at the end). -/
def attempt (reg : List (List Nat × Action)) (multi : Bool) :
    List (List Nat) → List (Val × Val) → Outcome
  | [], failures => endChain multi failures
  | layer :: rest, failures =>
    if layer = [] then endChain multi failures
    else
      match strategyFor reg layer with
      | none => Outcome.unknownStrategy layer
      | some (Action.success u i) => Outcome.succeeded u i
      | some (Action.fail c s) => attempt reg multi rest (failures ++ [recordFail c s])
      | some (Action.redirect u s) => Outcome.redirected (if s.truthy then s else Val.num 302) u
      | some Action.pass => Outcome.passed
      | some (Action.error e) => Outcome.errored e

/-- The middleware's outcome: the cast of a name that is no array to an array of one, then the first
    attempt at position 0 with no failure recorded. -/
def authenticate (reg : List (List Nat × Action)) (name : Name) : Outcome :=
  match name with
  | Name.single n => attempt reg false [n] []
  | Name.many ns => attempt reg true ns []

/-! ## The Prop, from the statement's clauses -/

/-- Clause 4: the registry holds the action `a` under the name `n`: an entry `(n, a)` after which no entry
    has the name `n` (a later `use` under one name replaces the earlier). -/
def Registered (reg : List (List Nat × Action)) (n : List Nat) (a : Action) : Prop :=
  ∃ pre post, reg = pre ++ (n, a) :: post ∧ ∀ p, p ∈ post → p.1 ≠ n

/-- Clause 3: no entry of the registry has the name `n`. -/
def Unknown (reg : List (List Nat × Action)) (n : List Nat) : Prop :=
  ∀ p, p ∈ reg → p.1 ≠ n

/-- The values the interpreter's `||` reads as false. -/
inductive Falsy : Val → Prop where
  /-- Clause 6: undefined is read as false. -/
  | undef : Falsy Val.undef
  /-- Clause 6: null is read as false. -/
  | nul : Falsy Val.nul
  /-- Clause 6: false is read as false. -/
  | no : Falsy (Val.bool false)
  /-- Clause 6: the number 0 is read as false. -/
  | zero : Falsy (Val.num 0)
  /-- Clause 6: the empty string is read as false. -/
  | empty : Falsy (Val.str [])

/-- The failure a `fail(challenge, status)` records. -/
inductive Recorded : Val → Val → Val × Val → Prop where
  /-- Clause 5: a challenge whose `typeof` is `number` is recorded as the status, the challenge undefined. -/
  | number (n : Int) (s : Val) : Recorded (Val.num n) s (Val.undef, Val.num n)
  /-- Clause 5: any other challenge is recorded with the status as given. -/
  | other (c s : Val) (h : ∀ n, c ≠ Val.num n) : Recorded c s (c, s)

/-- The end of a chain whose every attempt so far called `fail`. -/
inductive Ends : Bool → List (Val × Val) → Outcome → Prop where
  /-- Clause 9: from a name that was no array, the callback gets null, false and the first failure's
      challenge and status. -/
  | one (f : Val × Val) (fs : List (Val × Val)) : Ends false (f :: fs) (Outcome.failedOne f.1 f.2)
  /-- Clause 10: from a name that was no array, with no failure recorded, a TypeError leaves the call. -/
  | none : Ends false [] Outcome.threw
  /-- Clause 11: from an array, the callback gets null, false, the challenges and the statuses in order. -/
  | all (fs : List (Val × Val)) :
      Ends true fs (Outcome.failedAll (fs.map Prod.fst) (fs.map Prod.snd))

/-- One attempt at the position reached: the names left, the failures recorded so far, the outcome. -/
inductive Chain (reg : List (List Nat × Action)) (multi : Bool) :
    List (List Nat) → List (Val × Val) → Outcome → Prop where
  /-- Clause 2: no name is left; clauses 9 to 11 decide with the failures recorded. -/
  | done (fs : List (Val × Val)) (o : Outcome) (h : Ends multi fs o) : Chain reg multi [] fs o
  /-- Clause 2: the name reached is the empty string; the names after it are never tried. -/
  | emptyName (rest : List (List Nat)) (fs : List (Val × Val)) (o : Outcome) (h : Ends multi fs o) :
      Chain reg multi ([] :: rest) fs o
  /-- Clause 3: no strategy is registered under the name: `next` with the Error, failures dropped. -/
  | unknown (l : List Nat) (rest : List (List Nat)) (fs : List (Val × Val)) (hl : l ≠ [])
      (hu : Unknown reg l) : Chain reg multi (l :: rest) fs (Outcome.unknownStrategy l)
  /-- Clause 4: the strategy calls `success(user, info)`: the callback with null, user and info. -/
  | success (l : List Nat) (rest : List (List Nat)) (fs : List (Val × Val)) (u i : Val) (hl : l ≠ [])
      (hr : Registered reg l (Action.success u i)) :
      Chain reg multi (l :: rest) fs (Outcome.succeeded u i)
  /-- Clause 5: the strategy calls `fail(challenge, status)`: one failure recorded, the next position tried. -/
  | fail (l : List Nat) (rest : List (List Nat)) (fs : List (Val × Val)) (c s : Val) (r : Val × Val)
      (o : Outcome) (hl : l ≠ []) (hr : Registered reg l (Action.fail c s)) (hc : Recorded c s r)
      (h : Chain reg multi rest (fs ++ [r]) o) : Chain reg multi (l :: rest) fs o
  /-- Clause 6: `redirect(url, status)` with a status read as true: that status, Location, ended. -/
  | redirectKept (l : List Nat) (rest : List (List Nat)) (fs : List (Val × Val)) (u s : Val)
      (hl : l ≠ []) (hr : Registered reg l (Action.redirect u s)) (hs : ¬ Falsy s) :
      Chain reg multi (l :: rest) fs (Outcome.redirected s u)
  /-- Clause 6: `redirect(url, status)` with a status read as false: 302, Location, ended. -/
  | redirectDefault (l : List Nat) (rest : List (List Nat)) (fs : List (Val × Val)) (u s : Val)
      (hl : l ≠ []) (hr : Registered reg l (Action.redirect u s)) (hs : Falsy s) :
      Chain reg multi (l :: rest) fs (Outcome.redirected (Val.num 302) u)
  /-- Clause 7: the strategy calls `pass()`: `next` with no argument. -/
  | pass (l : List Nat) (rest : List (List Nat)) (fs : List (Val × Val)) (hl : l ≠ [])
      (hr : Registered reg l Action.pass) : Chain reg multi (l :: rest) fs Outcome.passed
  /-- Clause 8: the strategy calls `error(err)`: the callback with err alone. -/
  | error (l : List Nat) (rest : List (List Nat)) (fs : List (Val × Val)) (e : Val) (hl : l ≠ [])
      (hr : Registered reg l (Action.error e)) : Chain reg multi (l :: rest) fs (Outcome.errored e)

/-- Clause 1: a single name is the chain of that name alone with `multi` false, an array is its names with
    `multi` true, each tried from position 0 with no failure recorded. -/
def Authenticates (reg : List (List Nat × Action)) (name : Name) : Outcome → Prop :=
  fun o =>
    match name with
    | Name.single n => Chain reg false [n] [] o -- clause 1: not an array, cast to one
    | Name.many ns => Chain reg true ns [] o    -- clause 1: an array, as given

/-! ## Lemmas of the join -/

theorem strategyFor_none_iff (reg : List (List Nat × Action)) (n : List Nat) :
    strategyFor reg n = none ↔ Unknown reg n := by
  induction reg with
  | nil => simp [strategyFor, Unknown]
  | cons p r ih =>
    obtain ⟨k, a⟩ := p
    simp only [strategyFor, Unknown, List.mem_cons, forall_eq_or_imp]
    cases h : strategyFor r n with
    | some b =>
      simp only [reduceCtorEq, false_iff]
      intro ⟨_, hr⟩
      rw [ih.mpr hr] at h
      simp at h
    | none =>
      have hr := ih.mp h
      by_cases hk : k = n
      · simp [hk]
      · simp only [hk, ite_false, true_iff]
        exact ⟨hk, hr⟩

theorem strategyFor_some_iff (reg : List (List Nat × Action)) (n : List Nat) (a : Action) :
    strategyFor reg n = some a ↔ Registered reg n a := by
  induction reg with
  | nil =>
    simp only [strategyFor, reduceCtorEq, false_iff]
    intro ⟨pre, post, h, _⟩
    cases pre <;> simp at h
  | cons p r ih =>
    obtain ⟨k, b⟩ := p
    constructor
    · intro h
      simp only [strategyFor] at h
      cases hs : strategyFor r n with
      | some b' =>
        rw [hs] at h
        obtain ⟨pre, post, he, hp⟩ := ih.mp (hs.trans h)
        exact ⟨(k, b) :: pre, post, by simp [he], hp⟩
      | none =>
        rw [hs] at h
        by_cases hk : k = n
        · subst hk
          simp only [ite_true, Option.some.injEq] at h
          subst h
          exact ⟨[], r, by simp, (strategyFor_none_iff r k).mp hs⟩
        · simp [hk] at h
    · intro ⟨pre, post, he, hp⟩
      cases pre with
      | nil =>
        simp only [List.nil_append, List.cons.injEq, Prod.mk.injEq] at he
        obtain ⟨⟨hk, hb⟩, hr⟩ := he
        subst hk hb hr
        have hn := (strategyFor_none_iff _ _).mpr hp
        simp [strategyFor, hn]
      | cons q pre' =>
        simp only [List.cons_append, List.cons.injEq] at he
        obtain ⟨hq, hr⟩ := he
        have hs : strategyFor r n = some a := ih.mpr ⟨pre', post, hr, hp⟩
        simp [strategyFor, hs]

theorem falsy_iff (v : Val) : Falsy v ↔ v.truthy = false := by
  constructor
  · intro h
    cases h <;> simp [Val.truthy]
  · intro h
    cases v with
    | undef => exact Falsy.undef
    | nul => exact Falsy.nul
    | bool b =>
      simp only [Val.truthy] at h
      subst h
      exact Falsy.no
    | num n =>
      simp only [Val.truthy, decide_eq_false_iff_not, Classical.not_not] at h
      subst h
      exact Falsy.zero
    | str s =>
      simp only [Val.truthy, decide_eq_false_iff_not, Classical.not_not] at h
      subst h
      exact Falsy.empty
    | obj k => simp [Val.truthy] at h

theorem recordFail_recorded (c s : Val) : Recorded c s (recordFail c s) := by
  cases c with
  | num n => exact Recorded.number n s
  | undef => exact Recorded.other _ s (by simp)
  | nul => exact Recorded.other _ s (by simp)
  | bool b => exact Recorded.other _ s (by simp)
  | str t => exact Recorded.other _ s (by simp)
  | obj k => exact Recorded.other _ s (by simp)

theorem recorded_eq (c s : Val) (r : Val × Val) (h : Recorded c s r) : recordFail c s = r := by
  cases h with
  | number n s => rfl
  | other c s hc =>
    cases c with
    | num n => exact absurd rfl (hc n)
    | _ => rfl

theorem endChain_ends (multi : Bool) (fs : List (Val × Val)) : Ends multi fs (endChain multi fs) := by
  cases multi with
  | true => exact Ends.all fs
  | false =>
    cases fs with
    | nil => exact Ends.none
    | cons f fs => exact Ends.one f fs

theorem ends_eq (multi : Bool) (fs : List (Val × Val)) (o : Outcome) (h : Ends multi fs o) :
    endChain multi fs = o := by
  cases h <;> simp [endChain]

theorem attempt_chain (reg : List (List Nat × Action)) (multi : Bool) (ns : List (List Nat)) :
    ∀ fs, Chain reg multi ns fs (attempt reg multi ns fs) := by
  induction ns with
  | nil => intro fs; exact Chain.done fs _ (endChain_ends multi fs)
  | cons l rest ih =>
    intro fs
    by_cases hl : l = []
    · subst hl
      simp only [attempt, ite_true]
      exact Chain.emptyName rest fs _ (endChain_ends multi fs)
    · simp only [attempt, hl, ite_false]
      cases hs : strategyFor reg l with
      | none => exact Chain.unknown l rest fs hl ((strategyFor_none_iff reg l).mp hs)
      | some a =>
        have hr := (strategyFor_some_iff reg l a).mp hs
        cases a with
        | success u i => exact Chain.success l rest fs u i hl hr
        | fail c s =>
          exact Chain.fail l rest fs c s _ _ hl hr (recordFail_recorded c s) (ih (fs ++ [recordFail c s]))
        | redirect u s =>
          by_cases ht : s.truthy = true
          · simp only [ht, ite_true]
            exact Chain.redirectKept l rest fs u s hl hr
              (fun hf => by rw [(falsy_iff s).mp hf] at ht; exact Bool.false_ne_true ht)
          · simp only [ht]
            exact Chain.redirectDefault l rest fs u s hl hr ((falsy_iff s).mpr (by simpa using ht))
        | pass => exact Chain.pass l rest fs hl hr
        | error e => exact Chain.error l rest fs e hl hr

theorem chain_attempt (reg : List (List Nat × Action)) (multi : Bool) (ns : List (List Nat))
    (fs : List (Val × Val)) (o : Outcome) (h : Chain reg multi ns fs o) : attempt reg multi ns fs = o := by
  induction h with
  | done fs o h => exact ends_eq multi fs o h
  | emptyName rest fs o h => simp only [attempt, ite_true]; exact ends_eq multi fs o h
  | unknown l rest fs hl hu =>
    simp [attempt, hl, (strategyFor_none_iff reg l).mpr hu]
  | success l rest fs u i hl hr =>
    simp [attempt, hl, (strategyFor_some_iff reg l _).mpr hr]
  | fail l rest fs c s r o hl hr hc _ ih =>
    simp only [attempt, hl, ite_false, (strategyFor_some_iff reg l _).mpr hr, recorded_eq c s r hc]
    exact ih
  | redirectKept l rest fs u s hl hr hs =>
    have ht : s.truthy = true := by
      cases h' : s.truthy with
      | true => rfl
      | false => exact absurd ((falsy_iff s).mpr h') hs
    simp [attempt, hl, (strategyFor_some_iff reg l _).mpr hr, ht]
  | redirectDefault l rest fs u s hl hr hs =>
    simp [attempt, hl, (strategyFor_some_iff reg l _).mpr hr, (falsy_iff s).mp hs]
  | pass l rest fs hl hr =>
    simp [attempt, hl, (strategyFor_some_iff reg l _).mpr hr]
  | error l rest fs e hl hr =>
    simp [attempt, hl, (strategyFor_some_iff reg l _).mpr hr]

theorem attempt_many_not_threw (reg : List (List Nat × Action)) (ns : List (List Nat)) :
    ∀ fs, attempt reg true ns fs ≠ Outcome.threw := by
  induction ns with
  | nil => intro fs; simp [attempt, endChain]
  | cons l rest ih =>
    intro fs
    by_cases hl : l = []
    · subst hl; simp [attempt, endChain]
    · simp only [attempt, hl, ite_false]
      split
      · simp
      · simp
      · exact ih _
      · simp
      · simp
      · simp

theorem attempt_all_fail (reg : List (List Nat × Action)) (ns : List (List Nat))
    (h : ∀ l ∈ ns, l ≠ [] ∧ ∃ c s, strategyFor reg l = some (Action.fail c s)) :
    ∀ fs, ∃ cs ss, attempt reg true ns fs = Outcome.failedAll cs ss ∧
      cs.length = fs.length + ns.length ∧ ss.length = fs.length + ns.length := by
  induction ns with
  | nil => intro fs; exact ⟨_, _, rfl, by simp, by simp⟩
  | cons l rest ih =>
    intro fs
    obtain ⟨hl, c, s, hs⟩ := h l (List.mem_cons_self ..)
    have h' : ∀ l ∈ rest, l ≠ [] ∧ ∃ c s, strategyFor reg l = some (Action.fail c s) :=
      fun l' hm => h l' (List.mem_cons_of_mem _ hm)
    obtain ⟨cs, ss, he, hc, hss⟩ := ih h' (fs ++ [recordFail c s])
    refine ⟨cs, ss, ?_, ?_, ?_⟩
    · simp only [attempt, hl, ite_false, hs]; exact he
    · simp only [hc, List.length_append, List.length_cons, List.length_nil]; omega
    · simp only [hss, List.length_append, List.length_cons, List.length_nil]; omega

theorem attempt_redirected_truthy (reg : List (List Nat × Action)) (multi : Bool) (ns : List (List Nat)) :
    ∀ fs s u, attempt reg multi ns fs = Outcome.redirected s u → s.truthy = true := by
  induction ns with
  | nil =>
    intro fs s u h
    simp only [attempt, endChain] at h
    split at h
    · simp at h
    · split at h <;> simp at h
  | cons l rest ih =>
    intro fs s u h
    simp only [attempt] at h
    split at h
    · simp only [endChain] at h
      split at h
      · simp at h
      · split at h <;> simp at h
    · split at h
      · simp at h
      · simp at h
      · exact ih _ s u h
      · rename_i s' _
        simp only [Outcome.redirected.injEq] at h
        obtain ⟨hs, _⟩ := h
        by_cases ht : s'.truthy = true
        · simp only [ht, ite_true] at hs; subst hs; exact ht
        · simp only [ht] at hs; subst hs; simp [Val.truthy]
      · simp at h
      · simp at h

/-! ## The join and the named theorems -/

variable (reg : List (List Nat × Action)) (name : Name)

theorem authenticate_iff (o : Outcome) :
    authenticate reg name = o ↔ Authenticates reg name o := by
  cases name with
  | single n =>
    constructor
    · intro h; subst h; exact attempt_chain reg false [n] []
    · intro h; exact chain_attempt reg false [n] [] o h
  | many ns =>
    constructor
    · intro h; subst h; exact attempt_chain reg true ns []
    · intro h; exact chain_attempt reg true ns [] o h

/-- A table: the first row whose key equals the question; no row, no answer. This node has no table and
    calls it nowhere. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def authenticateRun (reg : List (List Nat × Action)) (name : Name) : Option Outcome :=
  some (authenticate reg name)

theorem authenticateRun_sound (o : Outcome) (h : authenticateRun reg name = some o) :
    authenticate reg name = o := by
  simp only [authenticateRun, Option.some.injEq] at h
  exact h

theorem threw_iff : authenticate reg name = Outcome.threw ↔ name = Name.single [] := by
  cases name with
  | many ns =>
    simp only [authenticate, reduceCtorEq, iff_false]
    exact attempt_many_not_threw reg ns []
  | single n =>
    simp only [authenticate, Name.single.injEq]
    by_cases hn : n = []
    · subst hn; simp [attempt, endChain]
    · simp only [hn, iff_false, attempt, ite_false]
      split
      · simp
      · simp
      · simp [endChain]
      · simp
      · simp
      · simp

theorem halts_at_first (l : List Nat) (rest : List (List Nat)) (a : Action) (hl : l ≠ [])
    (ha : strategyFor reg l = some a) (hf : ∀ c s, a ≠ Action.fail c s) :
    authenticate reg (Name.many (l :: rest)) = authenticate reg (Name.many [l]) := by
  simp only [authenticate, attempt, hl, ite_false, ha]
  cases a with
  | fail c s => exact absurd rfl (hf c s)
  | _ => rfl

theorem all_fail_many (ns : List (List Nat))
    (h : ∀ l ∈ ns, l ≠ [] ∧ ∃ c s, strategyFor reg l = some (Action.fail c s)) :
    ∃ cs ss, authenticate reg (Name.many ns) = Outcome.failedAll cs ss ∧
      cs.length = ns.length ∧ ss.length = ns.length := by
  obtain ⟨cs, ss, he, hc, hs⟩ := attempt_all_fail reg ns h []
  exact ⟨cs, ss, he, by simpa using hc, by simpa using hs⟩

-- stretch
theorem redirected_truthy (s u : Val) (h : authenticate reg name = Outcome.redirected s u) :
    s.truthy = true := by
  cases name with
  | single n => exact attempt_redirected_truthy reg false [n] [] s u h
  | many ns => exact attempt_redirected_truthy reg true ns [] s u h

/-! ## The domain -/

/-- A strategy name of the domain: one to 32 code points, each a lowercase ASCII letter, a digit or the
    hyphen; not the name the library registers its own session strategy under; not the one such name that
    every plain object inherits. -/
def nameOk (n : List Nat) : Bool :=
  decide (n ≠ []) && decide (n.length ≤ 32) &&
  n.all (fun c => decide (97 ≤ c ∧ c ≤ 122) || decide (48 ≤ c ∧ c ≤ 57) || decide (c = 45)) &&
  decide (n ≠ [115, 101, 115, 115, 105, 111, 110]) &&
  decide (n ≠ [99, 111, 110, 115, 116, 114, 117, 99, 116, 111, 114])

/-- A value of the domain: a number between minus and plus 2 to the 53 less one; a string of at most 256
    code points, none above 1114111 and none a surrogate. The other kinds are not bounded. -/
def Val.ok : Val → Bool
  | Val.num n => decide (-(9007199254740991 : Int) ≤ n) && decide (n ≤ 9007199254740991)
  | Val.str s => decide (s.length ≤ 256) &&
      s.all (fun c => decide (c ≤ 1114111) && !decide (55296 ≤ c ∧ c ≤ 57343))
  | _ => true

/-- An action of the domain: each value it carries is one of the domain. -/
def Action.ok : Action → Bool
  | Action.success u i => u.ok && i.ok
  | Action.fail c s => c.ok && s.ok
  | Action.redirect u s => u.ok && s.ok
  | Action.pass => true
  | Action.error e => e.ok

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. At most 16 registrations, each under a name of the domain with an action of the
    domain; the first argument one name, or an array of at most 16 names, each the empty string or a name of the
    domain. -/
def inDomain (reg : List (List Nat × Action)) (name : Name) : Bool :=
  decide (reg.length ≤ 16) && reg.all (fun p => nameOk p.1 && p.2.ok) &&
  (match name with
   | Name.single n => decide (n = []) || nameOk n
   | Name.many ns => decide (ns.length ≤ 16) && ns.all (fun n => decide (n = []) || nameOk n))

end Assure.PassportAuthenticateCallback
