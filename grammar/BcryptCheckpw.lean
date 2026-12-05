/-
M-BCRYPT-CHECKPW: bcrypt 5.0.0, the function checkpw of the module bcrypt (compiled from the Rust file
src/_bcrypt/src/lib.rs of the sdist), and the lines of the Rust function hashpw that it calls. The bool it returns
and the ValueError it raises otherwise. One parameter: what lines 122-134 answer (the decode of 22 salt bytes,
the conversion to sixteen bytes, the hash and its formatting), keyed by the password, the cost, the version and
the 22 salt bytes. Bytes are lists of UInt8; the byte values are written as numbers: 36 is the dollar sign, 43 the
plus sign, 48 to 57 the digits, 50 the digit two, and 121, 98, 97, 120 the letters y, b, a, x.
-/

namespace Assure.BcryptCheckpw

/-- The four version texts the cited lines accept, by the first piece of the hash text. -/
inductive Version where
  | twoY   -- the text 2y
  | twoB   -- the text 2b
  | twoA   -- the text 2a
  | twoX   -- the text 2x
  deriving Repr, DecidableEq

/-- One question of the parameter: the password, the cost, the version and the first 22 bytes of the third piece. -/
structure Key where
  password : List UInt8
  cost     : Nat
  version  : Version
  salt     : List UInt8
  deriving Repr, DecidableEq

inductive Outcome where
  | tooLong              -- clause 1: ValueError with the message on a password above 72 bytes
  | invalidSalt          -- clauses 2 to 6: ValueError with the message Invalid salt
  | returned (ok : Bool) -- clause 7: the returned bool
  deriving Repr, DecidableEq

structure Params where
  hash : Key → Option (List UInt8)            -- lines 122-134: none where they raise, else the bytes they make

structure Asks where
  hash : Key → Option (Option (List UInt8))   -- the same, or none where it was not recorded

/-- Clause 2: the hash text cut at every byte 36, the dollar sign, empty pieces kept. -/
def splitDollar : List UInt8 → List (List UInt8)
  | [] => [[]]
  | b :: r =>
    if b = 36 then [] :: splitDollar r
    else match splitDollar r with
      | [] => [[b]]
      | p :: ps => (b :: p) :: ps

/-- Clause 2: the pieces left once the empty ones are dropped. -/
def pieces (h : List UInt8) : List (List UInt8) :=
  (splitDollar h).filter (fun p => !p.isEmpty)

/-- Clause 3: the version a first piece names, by its bytes. -/
def versionOf (v : List UInt8) : Option Version :=
  if v = [50, 121] then some Version.twoY
  else if v = [50, 98] then some Version.twoB
  else if v = [50, 97] then some Version.twoA
  else if v = [50, 120] then some Version.twoX
  else none

/-- Clause 4: one or more ASCII digits, read as a decimal number. -/
def digitsValue (ds : List UInt8) : Option Nat :=
  if ds ≠ [] ∧ ds.all (fun d => decide (48 ≤ d) && decide (d ≤ 57)) = true then
    some (ds.foldl (fun n d => 10 * n + (d.toNat - 48)) 0)
  else none

/-- Clause 4: the cost a second piece gives: an optional byte 43, the plus sign, then digits, below 2 to the 32. -/
def parseCost (c : List UInt8) : Option Nat :=
  match digitsValue (match c with | 43 :: r => r | _ => c) with
  | some n => if n < 4294967296 then some n else none
  | none => none

/-- The Prop, written from the statement: one case for each way the call ends, each carrying its own test and
    the passing of every earlier test, in the order of clauses 1 to 7. -/
inductive Checks (P : Params) (password hashed : List UInt8) : Outcome → Prop where
  /-- Clause 1: a password above 72 bytes raises the length error, whatever the hash text is. -/
  | tooLong (hl : 72 < password.length) : Checks P password hashed Outcome.tooLong
  /-- Clause 2: a password of at most 72 bytes and a hash text whose pieces are not three. -/
  | notThree (hl : password.length ≤ 72) (hp : ∀ v c r, pieces hashed ≠ [v, c, r]) :
      Checks P password hashed Outcome.invalidSalt
  /-- Clause 3: three pieces, and a first piece that names none of the four versions. -/
  | badVersion (hl : password.length ≤ 72) (v c r : List UInt8) (hp : pieces hashed = [v, c, r])
      (hv : versionOf v = none) : Checks P password hashed Outcome.invalidSalt
  /-- Clause 4: a known version, and a second piece that gives no cost. -/
  | badCost (hl : password.length ≤ 72) (v c r : List UInt8) (ver : Version) (hp : pieces hashed = [v, c, r])
      (hv : versionOf v = some ver) (hc : parseCost c = none) : Checks P password hashed Outcome.invalidSalt
  /-- Clause 5: a cost, and a third piece shorter than 22 bytes. -/
  | shortSalt (hl : password.length ≤ 72) (v c r : List UInt8) (ver : Version) (n : Nat)
      (hp : pieces hashed = [v, c, r]) (hv : versionOf v = some ver) (hc : parseCost c = some n)
      (hr : r.length < 22) : Checks P password hashed Outcome.invalidSalt
  /-- Clause 6: a third piece of at least 22 bytes, and the parameter raises on the key. -/
  | hashRaises (hl : password.length ≤ 72) (v c r : List UInt8) (ver : Version) (n : Nat)
      (hp : pieces hashed = [v, c, r]) (hv : versionOf v = some ver) (hc : parseCost c = some n)
      (hr : 22 ≤ r.length) (hh : P.hash ⟨password, n, ver, r.take 22⟩ = none) :
      Checks P password hashed Outcome.invalidSalt
  /-- Clause 7: the parameter gives bytes on the key, and the call returns whether they equal the whole hash text. -/
  | compared (hl : password.length ≤ 72) (v c r : List UInt8) (ver : Version) (n : Nat)
      (hp : pieces hashed = [v, c, r]) (hv : versionOf v = some ver) (hc : parseCost c = some n)
      (hr : 22 ≤ r.length) (out : List UInt8) (hh : P.hash ⟨password, n, ver, r.take 22⟩ = some out) :
      Checks P password hashed (Outcome.returned (decide (out = hashed)))

/-- Lines 85-142 in their order, with lines 122-134 the parameter. -/
def checkpw (P : Params) (password hashed : List UInt8) : Outcome :=
  if 72 < password.length then Outcome.tooLong                       -- clause 1
  else match pieces hashed with                                       -- clause 2
    | [v, c, r] =>
      match versionOf v with                                          -- clause 3
      | none => Outcome.invalidSalt
      | some ver =>
        match parseCost c with                                        -- clause 4
        | none => Outcome.invalidSalt
        | some n =>
          if r.length < 22 then Outcome.invalidSalt                   -- clause 5
          else match P.hash ⟨password, n, ver, r.take 22⟩ with        -- clause 6
            | none => Outcome.invalidSalt
            | some out => Outcome.returned (decide (out = hashed))    -- clause 7
    | _ => Outcome.invalidSalt

/-- The program over answers that may be absent: the parameter is read once, where clause 6 reads it. -/
def checkpwAsked (Q : Asks) (password hashed : List UInt8) : Option Outcome :=
  if 72 < password.length then some Outcome.tooLong
  else match pieces hashed with
    | [v, c, r] =>
      match versionOf v with
      | none => some Outcome.invalidSalt
      | some ver =>
        match parseCost c with
        | none => some Outcome.invalidSalt
        | some n =>
          if r.length < 22 then some Outcome.invalidSalt
          else match Q.hash ⟨password, n, ver, r.take 22⟩ with
            | none => none
            | some none => some Outcome.invalidSalt
            | some (some out) => some (Outcome.returned (decide (out = hashed)))
    | _ => some Outcome.invalidSalt

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  ∀ k a, Q.hash k = some a → P.hash k = a

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { hash := fun k => some (P.hash k) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the two arguments as their bytes, and the parameter as a table. -/
def checkpwRun (password hashed : List UInt8) (hash : List (Key × Option (List UInt8))) : Option Outcome :=
  checkpwAsked { hash := ask hash } password hashed

/-- P gives each row's answer. -/
def Covers (hash : List (Key × Option (List UInt8))) (P : Params) : Prop :=
  ∀ k a, (k, a) ∈ hash → P.hash k = a

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The password and the hash text are each at most 1024 bytes. -/
def inDomain (password hashed : List UInt8) : Bool :=
  decide (password.length ≤ 1024) && decide (hashed.length ≤ 1024)

variable (P : Params) (Q : Asks) (password hashed : List UInt8)

/-- The join: the program computes the Prop, for every parameter, password and hash text. -/
theorem checkpw_iff (o : Outcome) : checkpw P password hashed = o ↔ Checks P password hashed o := by
  constructor
  · intro h
    subst h
    unfold checkpw
    by_cases hl : 72 < password.length
    · simp only [hl, ite_true]
      exact Checks.tooLong hl
    · have hl' : password.length ≤ 72 := Nat.le_of_not_lt hl
      simp only [hl, ite_false]
      split
      · next v c r hp =>
        split
        · next hv => exact Checks.badVersion hl' v c r hp hv
        · next ver hv =>
          split
          · next hc => exact Checks.badCost hl' v c r ver hp hv hc
          · next n hc =>
            by_cases hr : r.length < 22
            · simp only [hr, ite_true]
              exact Checks.shortSalt hl' v c r ver n hp hv hc hr
            · have hr' : 22 ≤ r.length := Nat.le_of_not_lt hr
              simp only [hr, ite_false]
              split
              · next hh => exact Checks.hashRaises hl' v c r ver n hp hv hc hr' hh
              · next out hh => exact Checks.compared hl' v c r ver n hp hv hc hr' out hh
      · next hne => exact Checks.notThree hl' (fun v c r hp => hne v c r hp)
  · intro h
    cases h with
    | tooLong hl => simp only [checkpw, hl, ite_true]
    | notThree hl hp =>
      unfold checkpw
      simp only [Nat.not_lt.mpr hl, ite_false]
      all_goals split
      all_goals first | rfl | (next v c r hq => exact absurd hq (hp v c r))
    | badVersion hl v c r hp hv =>
      simp only [checkpw, Nat.not_lt.mpr hl, ite_false, hp, hv]
    | badCost hl v c r ver hp hv hc =>
      simp only [checkpw, Nat.not_lt.mpr hl, ite_false, hp, hv, hc]
    | shortSalt hl v c r ver n hp hv hc hr =>
      simp only [checkpw, Nat.not_lt.mpr hl, ite_false, hp, hv, hc, hr, ite_true]
    | hashRaises hl v c r ver n hp hv hc hr hh =>
      simp only [checkpw, Nat.not_lt.mpr hl, ite_false, hp, hv, hc, Nat.not_lt.mpr hr, hh]
    | compared hl v c r ver n hp hv hc hr out hh =>
      simp only [checkpw, Nat.not_lt.mpr hl, ite_false, hp, hv, hc, Nat.not_lt.mpr hr, hh]

/-- Where the program over absent answers gives an outcome, every total parameter that gives each answer Q gives
    makes the program give that outcome. -/
theorem checkpwAsked_sound (o : Outcome) (h : checkpwAsked Q password hashed = some o)
    (hA : Agrees Q P) : checkpw P password hashed = o := by
  unfold checkpwAsked at h
  unfold checkpw
  by_cases hl : 72 < password.length
  · simp only [hl, ite_true, Option.some.injEq] at h ⊢
    exact h
  · simp only [hl, ite_false] at h ⊢
    split at h
    · next v c r hp =>
      split at h
      · next hv =>
        simp only [Option.some.injEq] at h
        exact h
      · next ver hv =>
        split at h
        · next hc =>
          simp only [Option.some.injEq] at h
          exact h
        · next n hc =>
          by_cases hr : r.length < 22
          · simp only [hr, ite_true, Option.some.injEq] at h ⊢
            exact h
          · simp only [hr, ite_false] at h ⊢
            split at h
            · next => cases h
            · next hq =>
              rw [hA _ _ hq]
              simp only [Option.some.injEq] at h
              exact h
            · next out hq =>
              rw [hA _ _ hq]
              simp only [Option.some.injEq] at h
              exact h
    · next hne =>
      simp only [Option.some.injEq] at h
      exact h

/-- On the answers of a total parameter, the program over absent answers gives the program's outcome. -/
theorem checkpwAsked_total :
    checkpwAsked P.asks password hashed = some (checkpw P password hashed) := by
  unfold checkpwAsked checkpw Params.asks
  by_cases hl : 72 < password.length
  · simp only [hl, ite_true]
  · simp only [hl, ite_false]
    split
    · next v c r hp =>
      split
      · rfl
      · next ver hv =>
        split
        · rfl
        · next n hc =>
          by_cases hr : r.length < 22
          · simp only [hr, ite_true]
          · simp only [hr, ite_false]
            cases P.hash ⟨password, n, ver, r.take 22⟩ <;> rfl
    · rfl

/-- A helper for the entry point's soundness: an answer the table gives is one of its rows. -/
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => cases h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    unfold ask at h
    by_cases hk : k' = k
    · subst hk
      simp only [ite_true, Option.some.injEq] at h
      subst h
      exact List.Mem.head _
    · simp only [hk, ite_false] at h
      exact List.Mem.tail _ (ih h)

/-- The entry point's soundness: where it gives an outcome on the table, every total parameter that gives each
    row's answer makes the program give that outcome. -/
theorem checkpwRun_sound (hash : List (Key × Option (List UInt8))) (o : Outcome)
    (h : checkpwRun password hashed hash = some o) (hC : Covers hash P) : checkpw P password hashed = o :=
  checkpwAsked_sound P { hash := ask hash } password hashed o h
    (fun k a hk => hC k a (ask_mem hash k a hk))

/-- Clause 1: a password above 72 bytes gives the length error, whatever the hash text and the parameter are. -/
theorem long_password_raises (h : 72 < password.length) : checkpw P password hashed = Outcome.tooLong := by
  simp only [checkpw, h, ite_true]

/-- The call returns True exactly where every test passes and the parameter's answer is the whole hash text. -/
theorem returns_true_iff :
    checkpw P password hashed = Outcome.returned true ↔
    password.length ≤ 72 ∧ ∃ v c r ver n, pieces hashed = [v, c, r] ∧ versionOf v = some ver ∧
      parseCost c = some n ∧ 22 ≤ r.length ∧ P.hash ⟨password, n, ver, r.take 22⟩ = some hashed := by
  rw [checkpw_iff]
  constructor
  · intro h
    generalize hq : Outcome.returned true = q at h
    cases h with
    | tooLong => cases hq
    | notThree => cases hq
    | badVersion => cases hq
    | badCost => cases hq
    | shortSalt => cases hq
    | hashRaises => cases hq
    | compared hl v c r ver n hp hv hc hr out hh =>
      injection hq with hq
      have he : out = hashed := of_decide_eq_true hq.symm
      subst he
      exact ⟨hl, v, c, r, ver, n, hp, hv, hc, hr, hh⟩
  · intro ⟨hl, v, c, r, ver, n, hp, hv, hc, hr, hh⟩
    have h := Checks.compared hl v c r ver n hp hv hc hr hashed hh
    simp only [decide_true] at h
    exact h

/-- Clause 2: a password of at most 72 bytes and a hash text whose pieces are not three give Invalid salt. -/
theorem not_three_pieces (hl : password.length ≤ 72) (h : (pieces hashed).length ≠ 3) :
    checkpw P password hashed = Outcome.invalidSalt := by
  unfold checkpw
  simp only [Nat.not_lt.mpr hl, ite_false]
  split
  · next v c r hp =>
    rw [hp] at h
    exact absurd rfl h
  · rfl

/-- Two passwords of one length to which the parameter answers alike give one outcome: no byte of the password is
    read but through the parameter. -/
theorem password_only_through_hash (P' : Params) (password' : List UInt8)
    (hl : password'.length = password.length)
    (hh : ∀ n ver s, P'.hash ⟨password', n, ver, s⟩ = P.hash ⟨password, n, ver, s⟩) :
    checkpw P' password' hashed = checkpw P password hashed := by
  unfold checkpw
  rw [hl]
  by_cases h1 : 72 < password.length
  · simp only [h1, ite_true]
  · simp only [h1, ite_false]
    split
    · next v c r hp =>
      split
      · rfl
      · split
        · rfl
        · by_cases hr : r.length < 22
          · simp only [hr, ite_true]
          · simp only [hr, ite_false, hh]
    · rfl

end Assure.BcryptCheckpw
