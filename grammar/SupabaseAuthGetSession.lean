/-
M-SUPABASE-AUTH-GETSESSION: what `GoTrueClient.prototype.getSession()` of `@supabase/auth-js` 2.118.0
(`package/dist/main/GoTrueClient.js`, the CommonJS build) hands back on the path with no custom lock, where it
returns what the private method `__loadSession` returns.

The storage read, the clock and the refresh call are parameters: the model states none of them. The clauses of the
statement are in `premises/nodes/M-SUPABASE-AUTH-GETSESSION/CITATION.json`; the numbers in the comments below are
theirs. Core only: this file imports nothing.
-/

namespace Assure.SupabaseAuthGetSession

/-- The stored object's expiry member, by its JSON kind. -/
inductive Exp where
  | falsy            -- null, false or the empty string
  | num (n : Int)    -- a number with an integer value; zero is falsy as well
  deriving Repr, DecidableEq

/-- The stored object's member under the second key of the shape test, the refresh's one argument, by its kind. -/
inductive Arg where
  | null              -- null
  | str (s : String)  -- a string, by its text; the empty string included
  deriving Repr, DecidableEq

/-- What one storage read returned, by its kind. -/
inductive Stored where
  | absent                                                  -- the read gave null
  | scalar                                                  -- a number, a string or a boolean
  | obj (hasAccess : Bool) (arg : Option Arg) (exp : Option Exp)
      -- an object or an array: whether the first key of the shape test is in it, the member under the second key
      -- and the expiry member, each none where its key is not in it
  deriving Repr, DecidableEq

/-- What the one refresh call did. -/
inductive Refresh where
  | ok        -- it fulfilled with an answer whose error member is falsy
  | err       -- it fulfilled with an answer whose error member is truthy
  | raised    -- it rejected
  deriving Repr, DecidableEq

structure Params where
  read    : Nat → Stored   -- the storage read at occurrence k of the call: 0 is the first, 1 the second
  now     : Nat → Int      -- the clock reading at occurrence k of the call, in milliseconds
  refresh : Arg → Refresh  -- the refresh call, asked by its one argument

structure Asks where
  read    : Nat → Option Stored
  now     : Nat → Option Int
  refresh : Arg → Option Refresh

inductive Outcome where
  | empty          -- clause 2: no session, no error, nothing removed
  | removed        -- clause 3: no session, no error, after the stored entry was removed
  | fresh          -- clauses 5 and 6: the first read's own object, no error
  | refreshRaised  -- clause 7: the call rejects with what the refresh call rejected with
  | kept           -- clause 8: the second read's own object, no error
  | failed         -- clause 9: no session, and the refresh answer's error
  | thrown         -- clause 10: the call rejects with the refresh answer's error
  | refreshed      -- clause 11: the refresh answer's data member, no error
  deriving Repr, DecidableEq

/-- Clause 4: a stored value passes the shape test exactly when it is an object holding all three keys; the
    relation carries its member under the second key and its expiry member. -/
inductive ValidShape : Stored → Arg → Option Exp → Prop where
  /-- clause 4 -/
  | mk (a : Arg) (e : Exp) : ValidShape (Stored.obj true (some a) (some e)) a (some e)

/-- Clause 6: the margin test, on a valid stored value's expiry member and the reading, is inside the margin. -/
inductive InsideMargin : Exp → Int → Prop where
  /-- clause 6: a nonzero integer member, times 1000, less the reading, below 90000 -/
  | mk (n t : Int) : n ≠ 0 → n * 1000 - t < 90000 → InsideMargin (Exp.num n) t

/-! ## The Prop, written from the clauses -/

/-- Clauses 1 to 11: the outcome of `getSession()` on the path with no lock (clause 1: it is the outcome of
    `__loadSession`). Nine cases, one for each of clauses 2, 3, 5, 6, 7, 8, 9, 10 and 11; two of them,
    `freshUnset` and `freshAhead`, give the outcome `fresh`. Each carries its own test and every earlier one's. -/
inductive LoadsSession (P : Params) (throwOnError : Bool) : Outcome → Prop where
  /-- clause 2: the first read gives null -/
  | empty : P.read 0 = Stored.absent → LoadsSession P throwOnError Outcome.empty
  /-- clause 3: the first read is not null and fails the shape test of clause 4 -/
  | removed : P.read 0 ≠ Stored.absent → (∀ a e, ¬ ValidShape (P.read 0) a e) →
      LoadsSession P throwOnError Outcome.removed
  /-- clause 5: it passes the shape test and its expiry member is falsy (zero included) -/
  | freshUnset (a : Arg) (e : Exp) : ValidShape (P.read 0) a (some e) → (e = Exp.falsy ∨ e = Exp.num 0) →
      LoadsSession P throwOnError Outcome.fresh
  /-- clause 6: it passes, its expiry member is a nonzero integer, and the member times 1000 less the first
      reading is not below 90000 -/
  | freshAhead (a : Arg) (n : Int) : ValidShape (P.read 0) a (some (Exp.num n)) → n ≠ 0 →
      90000 ≤ n * 1000 - P.now 0 → LoadsSession P throwOnError Outcome.fresh
  /-- clause 7: it passes, inside the margin, and the refresh asked at its second member rejects -/
  | refreshRaised (a : Arg) (e : Exp) : ValidShape (P.read 0) a (some e) → InsideMargin e (P.now 0) →
      P.refresh a = Refresh.raised → LoadsSession P throwOnError Outcome.refreshRaised
  /-- clause 8: inside the margin, the refresh answer's error is truthy, and the second read passes the shape test
      with a nonzero integer expiry member whose product with 1000 is above the second reading -/
  | kept (a : Arg) (e : Exp) (b : Arg) (m : Int) : ValidShape (P.read 0) a (some e) →
      InsideMargin e (P.now 0) → P.refresh a = Refresh.err →
      ValidShape (P.read 1) b (some (Exp.num m)) → m ≠ 0 → P.now 1 < m * 1000 →
      LoadsSession P throwOnError Outcome.kept
  /-- clause 9: inside the margin, the refresh answer's error is truthy, the second read does not pass the four
      tests of clause 8, and the flag is false -/
  | failed (a : Arg) (e : Exp) : ValidShape (P.read 0) a (some e) → InsideMargin e (P.now 0) →
      P.refresh a = Refresh.err →
      ¬ (∃ b m, ValidShape (P.read 1) b (some (Exp.num m)) ∧ m ≠ 0 ∧ P.now 1 < m * 1000) →
      throwOnError = false → LoadsSession P throwOnError Outcome.failed
  /-- clause 10: the same, and the flag is true -/
  | thrown (a : Arg) (e : Exp) : ValidShape (P.read 0) a (some e) → InsideMargin e (P.now 0) →
      P.refresh a = Refresh.err →
      ¬ (∃ b m, ValidShape (P.read 1) b (some (Exp.num m)) ∧ m ≠ 0 ∧ P.now 1 < m * 1000) →
      throwOnError = true → LoadsSession P throwOnError Outcome.thrown
  /-- clause 11: inside the margin, and the refresh answer's error is falsy -/
  | refreshed (a : Arg) (e : Exp) : ValidShape (P.read 0) a (some e) → InsideMargin e (P.now 0) →
      P.refresh a = Refresh.ok → LoadsSession P throwOnError Outcome.refreshed

/-! ## The program, written from the source's control flow -/

/-- The shape test (`_isValidSession`): the member under the second key and the expiry member of a value that is an
    object holding all three keys; none for any other value. -/
def shapeOf : Stored → Option (Arg × Exp)
  | Stored.obj true (some a) (some e) => some (a, e)
  | _ => none

/-- The exit at the error test's true branch when the second read does not keep: `_returnResult` with the error
    member, which throws where the flag is set. -/
def failOut (throwOnError : Bool) : Outcome :=
  if throwOnError then Outcome.thrown else Outcome.failed

/-- After a refresh answer whose error is truthy: the second read and its four tests. -/
def secondStep (P : Params) (throwOnError : Bool) : Outcome :=
  match shapeOf (P.read 1) with
  | none => failOut throwOnError
  | some (_, Exp.falsy) => failOut throwOnError
  | some (_, Exp.num m) =>
    if m = 0 then failOut throwOnError
    else if P.now 1 < m * 1000 then Outcome.kept
    else failOut throwOnError

/-- The refresh call and the test of its answer's error member. -/
def refreshStep (P : Params) (throwOnError : Bool) (a : Arg) : Outcome :=
  match P.refresh a with
  | Refresh.raised => Outcome.refreshRaised
  | Refresh.err => secondStep P throwOnError
  | Refresh.ok => Outcome.refreshed

/-- `__loadSession`, from the first read to the last exit. -/
def loadSession (P : Params) (throwOnError : Bool) : Outcome :=
  if P.read 0 = Stored.absent then Outcome.empty
  else
    match shapeOf (P.read 0) with
    | none => Outcome.removed
    | some (a, e) =>
      match e with
      | Exp.falsy => Outcome.fresh
      | Exp.num n =>
        if n = 0 then Outcome.fresh
        else if n * 1000 - P.now 0 < 90000 then refreshStep P throwOnError a
        else Outcome.fresh

/-! ## The program over answers that may be absent -/

/-- The second read and its four tests, over answers that may be absent. -/
def secondStepAsked (Q : Asks) (throwOnError : Bool) : Option Outcome :=
  match Q.read 1 with
  | none => none
  | some s =>
    match shapeOf s with
    | none => some (failOut throwOnError)
    | some (_, Exp.falsy) => some (failOut throwOnError)
    | some (_, Exp.num m) =>
      if m = 0 then some (failOut throwOnError)
      else
        match Q.now 1 with
        | none => none
        | some t => if t < m * 1000 then some Outcome.kept else some (failOut throwOnError)

/-- The refresh call, over answers that may be absent. -/
def refreshStepAsked (Q : Asks) (throwOnError : Bool) (a : Arg) : Option Outcome :=
  match Q.refresh a with
  | none => none
  | some Refresh.raised => some Outcome.refreshRaised
  | some Refresh.err => secondStepAsked Q throwOnError
  | some Refresh.ok => some Outcome.refreshed

def loadSessionAsked (Q : Asks) (throwOnError : Bool) : Option Outcome :=
  match Q.read 0 with
  | none => none
  | some s =>
    if s = Stored.absent then some Outcome.empty
    else
      match shapeOf s with
      | none => some Outcome.removed
      | some (a, e) =>
        match e with
        | Exp.falsy => some Outcome.fresh
        | Exp.num n =>
          if n = 0 then some Outcome.fresh
          else
            match Q.now 0 with
            | none => none
            | some t => if n * 1000 - t < 90000 then refreshStepAsked Q throwOnError a else some Outcome.fresh

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ k a, Q.read k = some a → P.read k = a) ∧ (∀ k a, Q.now k = some a → P.now k = a) ∧
  (∀ a r, Q.refresh a = some r → P.refresh a = r)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { read := fun k => some (P.read k), now := fun k => some (P.now k), refresh := fun a => some (P.refresh a) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def loadSessionRun (throwOnError : Bool) (read : List (Nat × Stored)) (now : List (Nat × Int))
    (refresh : List (Arg × Refresh)) : Option Outcome :=
  loadSessionAsked { read := ask read, now := ask now, refresh := ask refresh } throwOnError

/-- P gives each row's answer. -/
def Covers (read : List (Nat × Stored)) (now : List (Nat × Int)) (refresh : List (Arg × Refresh))
    (P : Params) : Prop :=
  (∀ k a, (k, a) ∈ read → P.read k = a) ∧ (∀ k a, (k, a) ∈ now → P.now k = a) ∧
  (∀ a r, (a, r) ∈ refresh → P.refresh a = r)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The one input a case chooses is the flag; it is not bounded. -/
def inDomain (_throwOnError : Bool) : Bool := true

/-- The environment: the recorded answers for which agreement with the library is claimed and on which a case
    counts. Read from the recorded storage and clock rows alone. An integer expiry member of a recorded stored
    object lies between minus and plus 2 to the 40, and a recorded clock reading between minus and plus 2 to the
    50, so that every product, difference and comparison the cited lines make of them is exact in the
    interpreter's double arithmetic. A row of another kind is not bounded. -/
def recordedInRange (read : List (Nat × Stored)) (now : List (Nat × Int)) : Bool :=
  read.all (fun r => match r.2 with
    | Stored.obj _ _ (some (Exp.num n)) => decide (-(1099511627776 : Int) ≤ n) && decide (n ≤ 1099511627776)
    | _ => true) &&
  now.all (fun r => decide (-(1125899906842624 : Int) ≤ r.2) && decide (r.2 ≤ 1125899906842624))

/-! ## Lemmas on the shape test and the margin -/

theorem shapeOf_some (s : Stored) (a : Arg) (e : Exp) :
    shapeOf s = some (a, e) ↔ ValidShape s a (some e) := by
  constructor
  · intro h
    match s, h with
    | Stored.obj true (some a') (some e'), h =>
      simp only [shapeOf, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      exact ValidShape.mk a' e'
  · intro h
    cases h
    rfl

theorem shapeOf_eq_some (s : Stored) (a : Arg) (e : Exp) :
    shapeOf s = some (a, e) ↔ s = Stored.obj true (some a) (some e) := by
  rw [shapeOf_some]
  constructor
  · intro h; cases h; rfl
  · intro h; subst h; exact ValidShape.mk a e

theorem shapeOf_none (s : Stored) : shapeOf s = none ↔ ∀ a e, ¬ ValidShape s a e := by
  constructor
  · intro h a e hv
    cases hv
    simp [shapeOf] at h
  · intro h
    cases s with
    | absent => rfl
    | scalar => rfl
    | obj b r x =>
      cases b <;> cases r <;> cases x <;> try rfl
      rename_i a e
      exact absurd (ValidShape.mk a e) (h a (some e))

theorem validShape_some (s : Stored) (a : Arg) (e : Option Exp) (h : ValidShape s a e) :
    ∃ e', e = some e' ∧ shapeOf s = some (a, e') := by
  cases h with
  | mk a e' => exact ⟨e', rfl, rfl⟩

theorem insideMargin_iff (e : Exp) (t : Int) :
    InsideMargin e t ↔ ∃ n, e = Exp.num n ∧ n ≠ 0 ∧ n * 1000 - t < 90000 := by
  constructor
  · intro h; cases h with
    | mk n t h1 h2 => exact ⟨n, rfl, h1, h2⟩
  · intro ⟨n, he, h1, h2⟩; subst he; exact InsideMargin.mk n t h1 h2

/-- The second read keeps, as clause 8's four tests. -/
theorem secondStep_kept (P : Params) (throwOnError : Bool) :
    secondStep P throwOnError = Outcome.kept ↔
    ∃ b m, ValidShape (P.read 1) b (some (Exp.num m)) ∧ m ≠ 0 ∧ P.now 1 < m * 1000 := by
  unfold secondStep
  split
  · rename_i hs
    constructor
    · intro h; cases throwOnError <;> simp [failOut] at h
    · intro ⟨b, m, hv, _, _⟩
      rw [(shapeOf_some _ _ _).2 hv] at hs; cases hs
  · rename_i b hs
    constructor
    · intro h; cases throwOnError <;> simp [failOut] at h
    · intro ⟨b', m, hv, _, _⟩
      rw [(shapeOf_some _ _ _).2 hv] at hs; cases hs
  · rename_i b m hs
    have hv := (shapeOf_some _ _ _).1 hs
    constructor
    · intro h
      by_cases h0 : m = 0
      · cases throwOnError <;> simp [h0, failOut] at h
      · by_cases h1 : P.now 1 < m * 1000
        · exact ⟨b, m, hv, h0, h1⟩
        · cases throwOnError <;> simp [h0, h1, failOut] at h
    · intro ⟨b', m', hv', h0, h1⟩
      rw [(shapeOf_some _ _ _).2 hv'] at hs
      simp only [Option.some.injEq, Prod.mk.injEq, Exp.num.injEq] at hs
      obtain ⟨rfl, rfl⟩ := hs
      simp [h0, h1]

theorem secondStep_cases (P : Params) (throwOnError : Bool) :
    secondStep P throwOnError = Outcome.kept ∨ secondStep P throwOnError = failOut throwOnError := by
  unfold secondStep
  split
  · exact Or.inr rfl
  · exact Or.inr rfl
  · split
    · exact Or.inr rfl
    · split
      · exact Or.inl rfl
      · exact Or.inr rfl

/-! ## The join -/

theorem loadSession_sat (P : Params) (throwOnError : Bool) :
    LoadsSession P throwOnError (loadSession P throwOnError) := by
  unfold loadSession
  split
  · rename_i h0; exact LoadsSession.empty h0
  · rename_i h0
    split
    · rename_i hs; exact LoadsSession.removed h0 ((shapeOf_none _).1 hs)
    · rename_i a e hs
      have hv := (shapeOf_some _ _ _).1 hs
      split
      · exact LoadsSession.freshUnset a Exp.falsy hv (Or.inl rfl)
      · rename_i n
        split
        · rename_i hn; subst hn; exact LoadsSession.freshUnset a (Exp.num 0) hv (Or.inr rfl)
        · rename_i hn
          split
          · rename_i hm
            have hi : InsideMargin (Exp.num n) (P.now 0) := InsideMargin.mk n _ hn hm
            unfold refreshStep
            split
            · rename_i hr; exact LoadsSession.refreshRaised a _ hv hi hr
            · rename_i hr
              rcases secondStep_cases P throwOnError with hk | hf
              · rw [hk]
                obtain ⟨b, m, hv1, hm0, hlt⟩ := (secondStep_kept P throwOnError).1 hk
                exact LoadsSession.kept a _ b m hv hi hr hv1 hm0 hlt
              · rw [hf]
                have hnk : ¬ (∃ b m, ValidShape (P.read 1) b (some (Exp.num m)) ∧ m ≠ 0 ∧ P.now 1 < m * 1000) := by
                  intro hx
                  have := (secondStep_kept P throwOnError).2 hx
                  rw [hf] at this
                  cases throwOnError <;> simp [failOut] at this
                cases hflag : throwOnError
                · simp only [failOut]
                  exact LoadsSession.failed a _ hv hi hr hnk rfl
                · simp only [failOut]
                  exact LoadsSession.thrown a _ hv hi hr hnk rfl
            · rename_i hr; exact LoadsSession.refreshed a _ hv hi hr
          · rename_i hm
            exact LoadsSession.freshAhead a n hv hn (Int.not_lt.mp hm)

theorem loadSession_of_inside (P : Params) (throwOnError : Bool) (a : Arg) (e : Exp)
    (hv : ValidShape (P.read 0) a (some e)) (hi : InsideMargin e (P.now 0)) :
    loadSession P throwOnError = refreshStep P throwOnError a := by
  have hs := (shapeOf_eq_some _ _ _).1 ((shapeOf_some _ _ _).2 hv)
  cases hi with
  | mk n t hn hm =>
    unfold loadSession
    rw [hs]
    simp [shapeOf, hn, hm]

theorem loadSession_iff (P : Params) (throwOnError : Bool) (o : Outcome) :
    loadSession P throwOnError = o ↔ LoadsSession P throwOnError o := by
  constructor
  · intro h; subst h; exact loadSession_sat P throwOnError
  · intro h
    cases h with
    | empty h0 => simp [loadSession, h0]
    | removed h0 hn =>
      unfold loadSession
      rw [(shapeOf_none _).2 hn]
      simp [h0]
    | freshUnset a e hv he =>
      have hs := (shapeOf_eq_some _ _ _).1 ((shapeOf_some _ _ _).2 hv)
      unfold loadSession
      rw [hs]
      rcases he with rfl | rfl <;> simp [shapeOf]
    | freshAhead a n hv hn hm =>
      have hs := (shapeOf_eq_some _ _ _).1 ((shapeOf_some _ _ _).2 hv)
      unfold loadSession
      rw [hs]
      have hm' : ¬ (n * 1000 - P.now 0 < 90000) := Int.not_lt.mpr hm
      simp [shapeOf, hn, hm']
    | refreshRaised a e hv hi hr =>
      rw [loadSession_of_inside P throwOnError a e hv hi]
      simp [refreshStep, hr]
    | kept a e b m hv hi hr hv1 hm0 hlt =>
      rw [loadSession_of_inside P throwOnError a e hv hi]
      simp only [refreshStep, hr]
      exact (secondStep_kept P throwOnError).2 ⟨b, m, hv1, hm0, hlt⟩
    | failed a e hv hi hr hnk hflag =>
      rw [loadSession_of_inside P throwOnError a e hv hi]
      simp only [refreshStep, hr]
      rcases secondStep_cases P throwOnError with hk | hf
      · exact absurd ((secondStep_kept P throwOnError).1 hk) hnk
      · rw [hf, hflag]; rfl
    | thrown a e hv hi hr hnk hflag =>
      rw [loadSession_of_inside P throwOnError a e hv hi]
      simp only [refreshStep, hr]
      rcases secondStep_cases P throwOnError with hk | hf
      · exact absurd ((secondStep_kept P throwOnError).1 hk) hnk
      · rw [hf, hflag]; rfl
    | refreshed a e hv hi hr =>
      rw [loadSession_of_inside P throwOnError a e hv hi]
      simp [refreshStep, hr]

/-! ## The program over answers that may be absent, tied to the program -/

theorem secondStepAsked_sound (P : Params) (Q : Asks) (throwOnError : Bool) (o : Outcome)
    (h : secondStepAsked Q throwOnError = some o) (hA : Agrees Q P) : secondStep P throwOnError = o := by
  unfold secondStepAsked at h
  split at h
  · cases h
  · rename_i s hs
    unfold secondStep
    rw [hA.1 1 s hs]
    rcases hsh : shapeOf s with _ | ⟨b, _ | m⟩ <;> simp only [hsh] at h ⊢
    · simpa using h
    · simpa using h
    · by_cases h0 : m = 0
      · simp only [h0, ite_true] at h ⊢; simpa using h
      · simp only [h0, ite_false] at h ⊢
        split at h
        · cases h
        · rename_i t ht
          rw [hA.2.1 1 t ht]
          by_cases hl : t < m * 1000
          · simp only [hl, ite_true] at h ⊢; simpa using h
          · simp only [hl, ite_false] at h ⊢; simpa using h

theorem loadSessionAsked_sound (P : Params) (Q : Asks) (throwOnError : Bool) (o : Outcome)
    (h : loadSessionAsked Q throwOnError = some o) (hA : Agrees Q P) : loadSession P throwOnError = o := by
  unfold loadSessionAsked at h
  split at h
  · cases h
  · rename_i s hs
    unfold loadSession
    rw [hA.1 0 s hs]
    by_cases ha : s = Stored.absent
    · simp only [ha, ite_true] at h ⊢; simpa using h
    · simp only [ha, ite_false] at h ⊢
      rcases hsh : shapeOf s with _ | ⟨a, _ | n⟩ <;> simp only [hsh] at h ⊢
      · simpa using h
      · simpa using h
      · by_cases h0 : n = 0
        · simp only [h0, ite_true] at h ⊢; simpa using h
        · simp only [h0, ite_false] at h ⊢
          split at h
          · cases h
          · rename_i t ht
            rw [hA.2.1 0 t ht]
            by_cases hl : n * 1000 - t < 90000
            · simp only [hl, ite_true] at h ⊢
              unfold refreshStepAsked at h
              unfold refreshStep
              split at h
              · cases h
              · rename_i hr; rw [hA.2.2 a _ hr]; simpa using h
              · rename_i hr; rw [hA.2.2 a _ hr]
                exact secondStepAsked_sound P Q throwOnError o h hA
              · rename_i hr; rw [hA.2.2 a _ hr]; simpa using h
            · simp only [hl, ite_false] at h ⊢; simpa using h

theorem secondStepAsked_total (P : Params) (throwOnError : Bool) :
    secondStepAsked P.asks throwOnError = some (secondStep P throwOnError) := by
  simp only [secondStepAsked, secondStep, Params.asks]
  rcases shapeOf (P.read 1) with _ | ⟨b, _ | m⟩
  · rfl
  · rfl
  · by_cases h0 : m = 0
    · simp [h0]
    · by_cases hl : P.now 1 < m * 1000 <;> simp [h0, hl]

theorem loadSessionAsked_total (P : Params) (throwOnError : Bool) :
    loadSessionAsked P.asks throwOnError = some (loadSession P throwOnError) := by
  simp only [loadSessionAsked, loadSession, Params.asks]
  by_cases ha : P.read 0 = Stored.absent
  · simp [ha]
  · simp only [ha, ite_false]
    rcases shapeOf (P.read 0) with _ | ⟨a, _ | n⟩
    · rfl
    · rfl
    · by_cases h0 : n = 0
      · simp [h0]
      · by_cases hl : n * 1000 - P.now 0 < 90000
        · simp only [h0, hl, ite_false, ite_true, refreshStepAsked, refreshStep]
          cases P.refresh a
          · rfl
          · exact secondStepAsked_total P throwOnError
          · rfl
        · simp [h0, hl]

/-! ## The entry point -/

-- a helper for loadSessionRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons p r ih =>
    obtain ⟨k', a'⟩ := p
    unfold ask at h
    by_cases hk : k' = k
    · simp only [hk, ite_true, Option.some.injEq] at h
      subst hk; subst h
      exact List.mem_cons_self
    · simp only [hk, ite_false] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem loadSessionRun_sound (P : Params) (throwOnError : Bool) (read : List (Nat × Stored))
    (now : List (Nat × Int)) (refresh : List (Arg × Refresh))
    (o : Outcome) (h : loadSessionRun throwOnError read now refresh = some o) (hC : Covers read now refresh P) :
    loadSession P throwOnError = o := by
  apply loadSessionAsked_sound P _ throwOnError o h
  refine ⟨?_, ?_, ?_⟩
  · intro k a hk; exact hC.1 k a (ask_mem read k a hk)
  · intro k a hk; exact hC.2.1 k a (ask_mem now k a hk)
  · intro a r hr; exact hC.2.2 a r (ask_mem refresh a r hr)

-- clause 2 on the entry point: the first storage read is asked before anything else
theorem loadSessionRun_none (throwOnError : Bool) (read : List (Nat × Stored)) (now : List (Nat × Int))
    (refresh : List (Arg × Refresh))
    (h : ask read 0 = none) : loadSessionRun throwOnError read now refresh = none := by
  unfold loadSessionRun loadSessionAsked
  simp only [h]

/-! ## The named theorems -/

theorem fresh_iff (P : Params) (throwOnError : Bool) :
    loadSession P throwOnError = Outcome.fresh ↔
    ∃ a e, P.read 0 = Stored.obj true (some a) (some e) ∧
      (e = Exp.falsy ∨ ∃ n, e = Exp.num n ∧ (n = 0 ∨ 90000 ≤ n * 1000 - P.now 0)) := by
  rw [loadSession_iff]
  constructor
  · intro h
    cases h with
    | freshUnset a e hv he =>
      have hs := (shapeOf_eq_some _ _ _).1 ((shapeOf_some _ _ _).2 hv)
      rcases he with rfl | rfl
      · exact ⟨a, _, hs, Or.inl rfl⟩
      · exact ⟨a, _, hs, Or.inr ⟨0, rfl, Or.inl rfl⟩⟩
    | freshAhead a n hv _ hm =>
      have hs := (shapeOf_eq_some _ _ _).1 ((shapeOf_some _ _ _).2 hv)
      exact ⟨a, _, hs, Or.inr ⟨n, rfl, Or.inr hm⟩⟩
  · intro ⟨a, e, hs, he⟩
    have hv : ValidShape (P.read 0) a (some e) := by rw [hs]; exact ValidShape.mk a e
    rcases he with rfl | ⟨n, rfl, h0 | hm⟩
    · exact LoadsSession.freshUnset a _ hv (Or.inl rfl)
    · subst h0; exact LoadsSession.freshUnset a _ hv (Or.inr rfl)
    · by_cases h0 : n = 0
      · subst h0; exact LoadsSession.freshUnset a _ hv (Or.inr rfl)
      · exact LoadsSession.freshAhead a n hv h0 hm

theorem removed_iff (P : Params) (throwOnError : Bool) :
    loadSession P throwOnError = Outcome.removed ↔
    P.read 0 ≠ Stored.absent ∧ ∀ a e, P.read 0 ≠ Stored.obj true (some a) (some e) := by
  rw [loadSession_iff]
  constructor
  · intro h
    cases h with
    | removed h0 hn =>
      refine ⟨h0, ?_⟩
      intro a e hs
      exact hn a (some e) (by rw [hs]; exact ValidShape.mk a e)
  · intro ⟨h0, hn⟩
    refine LoadsSession.removed h0 ?_
    intro a e hv
    obtain ⟨e', _, hs⟩ := validShape_some _ _ _ hv
    exact hn a e' ((shapeOf_eq_some _ _ _).1 hs)

theorem fresh_ignores_refresh (P : Params) (throwOnError : Bool) (r : Arg → Refresh)
    (h : loadSession P throwOnError = Outcome.fresh) :
    loadSession { P with refresh := r } throwOnError = Outcome.fresh := by
  rw [fresh_iff] at h ⊢
  exact h

theorem thrown_iff (P : Params) (throwOnError : Bool) :
    loadSession P throwOnError = Outcome.thrown ↔
    throwOnError = true ∧ loadSession P false = Outcome.failed := by
  rw [loadSession_iff, loadSession_iff]
  constructor
  · intro h
    cases h with
    | thrown a e hv hi hr hnk hflag => exact ⟨hflag, LoadsSession.failed a e hv hi hr hnk rfl⟩
  · intro ⟨hflag, h⟩
    cases h with
    | failed a e hv hi hr hnk _ => exact LoadsSession.thrown a e hv hi hr hnk hflag

-- stretch
theorem kept_iff (P : Params) (throwOnError : Bool) :
    loadSession P throwOnError = Outcome.kept ↔
    ∃ a, (∃ e, P.read 0 = Stored.obj true (some a) (some e) ∧ InsideMargin e (P.now 0)) ∧
      P.refresh a = Refresh.err ∧
      ∃ b m, P.read 1 = Stored.obj true (some b) (some (Exp.num m)) ∧ m ≠ 0 ∧ P.now 1 < m * 1000 := by
  rw [loadSession_iff]
  constructor
  · intro h
    cases h with
    | kept a e b m hv hi hr hv1 hm0 hlt =>
      exact ⟨a, ⟨e, (shapeOf_eq_some _ _ _).1 ((shapeOf_some _ _ _).2 hv), hi⟩, hr,
        b, m, (shapeOf_eq_some _ _ _).1 ((shapeOf_some _ _ _).2 hv1), hm0, hlt⟩
  · intro ⟨a, ⟨e, hs, hi⟩, hr, b, m, hs1, hm0, hlt⟩
    have hv : ValidShape (P.read 0) a (some e) := by rw [hs]; exact ValidShape.mk a e
    have hv1 : ValidShape (P.read 1) b (some (Exp.num m)) := by rw [hs1]; exact ValidShape.mk b _
    exact LoadsSession.kept a e b m hv hi hr hv1 hm0 hlt

end Assure.SupabaseAuthGetSession
