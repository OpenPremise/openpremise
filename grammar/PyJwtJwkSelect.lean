/-
M-PYJWT-JWK-SELECT: PyJWT's key-set client, the choice of a key by its key id.

A model of one run of the body of `PyJWKClient.get_signing_key(kid)` at release 2.15.1: the first read of the key
set, the filter of `get_signing_keys`, the first match of `match_kid`, the cooldown test, the one forced read and the
two errors of its own. The read of the key set and the clock's reading at the cooldown test are parameters.
The statement's clauses are in `premises/nodes/M-PYJWT-JWK-SELECT/CITATION.json`; the numbers in the comments
below are its clause numbers.
-/

namespace Assure.PyJwtJwkSelect

/-- The use of a key, as the filter reads it. -/
inductive Use where
  | unset   -- None: the key's data has no such member, or it is null
  | sig     -- the text of the three code points 115, 105, 103
  | other   -- any other value
  deriving Repr, DecidableEq

/-- The key id of a key, as the filter and the match read it. -/
inductive KeyId where
  | falsy                 -- no text, and counts as false: None (no such member, or null), a zero, False, an empty list or dict
  | text (s : List Nat)   -- a text, by its code points; the empty text is `text []` and counts as false
  | other                 -- no text, and counts as true
  deriving Repr, DecidableEq

/-- A key of a key set: its use and its key id. -/
structure Key where
  use : Use
  kid : KeyId
  deriving Repr, DecidableEq

/-- What a read of the key set did. -/
inductive ReadAnswer where
  | raised                 -- it raised, whatever the class
  | keys (ks : List Key)   -- it returned a set whose keys are ks, in the set's order
  deriving Repr, DecidableEq

/-- The clock's one reading at the cooldown test: the rational num/den its float stands for. The type takes
    den = 0; `nowInScope` asks 1 ≤ den of the reading wherever a stamp and a reading are both given. -/
structure Reading where
  num : Int
  den : Nat
  deriving Repr, DecidableEq

/-- The parameters: the read of the key set for each value of `refresh`, and the clock's reading. -/
structure Params where
  read : Bool → ReadAnswer   -- the read for this value of refresh: false is the first read, true the forced read
  now  : Reading             -- the clock's reading at the cooldown test

/-- The parameters' answers, each of which may be absent. -/
structure Asks where
  read : Bool → Option ReadAnswer
  now  : Option Reading

/-- The outcome of one run of the method's body. -/
inductive Outcome where
  | readRaised (forced : Bool)          -- clauses 1 (false) and 8 (true): the read's own exception leaves the call
  | noSigningKeys                       -- clauses 3 and 9: PyJWKClientError, the filtered list is empty
  | found (forced : Bool) (pos : Nat)   -- clauses 5 (false) and 10 (true): the key at this position of that read's list
  | notFound                            -- clauses 7 and 11: PyJWKClientError, no key has the sought id
  deriving Repr, DecidableEq

/-! ## The statement's notions -/

/-- Clause 2: the filter keeps the key. -/
def Key.Kept (k : Key) : Prop :=
  (k.use = Use.unset ∨ k.use = Use.sig) ∧ (k.kid = KeyId.other ∨ ∃ s, s ≠ [] ∧ k.kid = KeyId.text s)

/-- Clause 4: the key is in the filtered list and its key id is the sought text. -/
def Key.Matches (k : Key) (kid : Option (List Nat)) : Prop :=
  k.Kept ∧ ∃ s, k.kid = KeyId.text s ∧ kid = some s

/-- Position i of ks holds a key that matches, and no earlier position does. -/
def FirstMatch (kid : Option (List Nat)) (ks : List Key) (i : Nat) : Prop :=
  (∃ k, ks[i]? = some k ∧ k.Matches kid) ∧ ∀ j k, j < i → ks[j]? = some k → ¬ k.Matches kid

/-- No key of ks matches. -/
def NoMatch (kid : Option (List Nat)) (ks : List Key) : Prop := ∀ k, k ∈ ks → ¬ k.Matches kid

/-- Clause 6: the run is cooling down. The reading num/den less the stamp is below the cooldown duration, each
    side taken times den. -/
def Cooling (cacheOn : Bool) (stamp : Option Int) (now : Reading) (cooldown : Int) : Prop :=
  cacheOn = true ∧ ∃ s, stamp = some s ∧ now.num - s * now.den < cooldown * now.den

/-- The first read returned, its filtered list is not empty and no key of it matches. -/
def FirstMisses (P : Params) (kid : Option (List Nat)) : Prop :=
  ∃ ks, P.read false = ReadAnswer.keys ks ∧ (∃ k, k ∈ ks ∧ k.Kept) ∧ NoMatch kid ks

/-- Clause 8's condition: the forced read is asked. -/
def ForcesRead (P : Params) (kid : Option (List Nat)) (cacheOn : Bool) (stamp : Option Int) (cooldown : Int) : Prop :=
  FirstMisses P kid ∧ ¬ Cooling cacheOn stamp P.now cooldown

/-! ## The Prop: one case for each exit of the method's body, in the order of the clauses -/

/-- The outcomes of one run of the body of `get_signing_key(kid)` (clause 0 sets the scope). -/
inductive Selects (P : Params) (kid : Option (List Nat)) (cacheOn : Bool) (stamp : Option Int) (cooldown : Int) :
    Outcome → Prop where
  /-- Clause 1: the first read raised, and its exception leaves the call. -/
  | firstRaised (h : P.read false = ReadAnswer.raised) :
      Selects P kid cacheOn stamp cooldown (Outcome.readRaised false)
  /-- Clauses 2 and 3: the first read returned, and its filtered list is empty. -/
  | firstEmpty (ks : List Key) (h : P.read false = ReadAnswer.keys ks) (he : ∀ k, k ∈ ks → ¬ k.Kept) :
      Selects P kid cacheOn stamp cooldown Outcome.noSigningKeys
  /-- Clauses 2, 4 and 5: the first read returned, and position i holds its first key that matches. -/
  | firstFound (ks : List Key) (i : Nat) (h : P.read false = ReadAnswer.keys ks) (hm : FirstMatch kid ks i) :
      Selects P kid cacheOn stamp cooldown (Outcome.found false i)
  /-- Clauses 6 and 7: the first read returned, its filtered list is not empty, no key of it matches, and the run is
      cooling down. -/
  | cooled (hf : FirstMisses P kid) (hc : Cooling cacheOn stamp P.now cooldown) :
      Selects P kid cacheOn stamp cooldown Outcome.notFound
  /-- Clause 8: the forced read is asked, and it raised; its exception leaves the call. -/
  | forcedRaised (hf : ForcesRead P kid cacheOn stamp cooldown) (h : P.read true = ReadAnswer.raised) :
      Selects P kid cacheOn stamp cooldown (Outcome.readRaised true)
  /-- Clause 9: the forced read returned, and its filtered list is empty. -/
  | forcedEmpty (hf : ForcesRead P kid cacheOn stamp cooldown) (ks : List Key)
      (h : P.read true = ReadAnswer.keys ks) (he : ∀ k, k ∈ ks → ¬ k.Kept) :
      Selects P kid cacheOn stamp cooldown Outcome.noSigningKeys
  /-- Clause 10: the forced read returned, and position i holds its first key that matches. -/
  | forcedFound (hf : ForcesRead P kid cacheOn stamp cooldown) (ks : List Key) (i : Nat)
      (h : P.read true = ReadAnswer.keys ks) (hm : FirstMatch kid ks i) :
      Selects P kid cacheOn stamp cooldown (Outcome.found true i)
  /-- Clause 11: the forced read returned, its filtered list is not empty, and no key of it matches. -/
  | forcedMiss (hf : ForcesRead P kid cacheOn stamp cooldown) (ks : List Key)
      (h : P.read true = ReadAnswer.keys ks) (hne : ∃ k, k ∈ ks ∧ k.Kept) (hn : NoMatch kid ks) :
      Selects P kid cacheOn stamp cooldown Outcome.notFound

/-! ## The program, from the method's control flow -/

/-- The filter's test of one key: its use is None or `sig`, and its key id counts as true. -/
def keepB (k : Key) : Bool :=
  (match k.use with
   | Use.unset => true
   | Use.sig => true
   | Use.other => false) &&
  (match k.kid with
   | KeyId.falsy => false
   | KeyId.text [] => false
   | KeyId.text (_ :: _) => true
   | KeyId.other => true)

/-- The filtered list: the keys the filter keeps, each with its position in the read's list, from position n. -/
def filterPos : Nat → List Key → List (Nat × Key)
  | _, [] => []
  | n, k :: ks => if keepB k then (n, k) :: filterPos (n + 1) ks else filterPos (n + 1) ks

/-- The match's test of one key: its key id equals the sought one. -/
def kidEqB (kid : Option (List Nat)) (k : Key) : Bool :=
  match k.kid, kid with
  | KeyId.text s, some t => decide (s = t)
  | _, _ => false

/-- The walk of the filtered list: the position of the first key whose id equals the sought one, if any. -/
def matchPos (kid : Option (List Nat)) : List (Nat × Key) → Option Nat
  | [] => none
  | (i, k) :: r => if kidEqB kid k then some i else matchPos kid r

/-- What one read's list gives: no key kept, a first match at a position, or kept keys and no match. -/
inductive ListResult where
  | noneKept
  | hit (pos : Nat)
  | miss
  deriving Repr, DecidableEq

/-- The filter, the empty test and the match on one read's list. -/
def scan (kid : Option (List Nat)) (ks : List Key) : ListResult :=
  match filterPos 0 ks with
  | [] => ListResult.noneKept
  | fl =>
    match matchPos kid fl with
    | some i => ListResult.hit i
    | none => ListResult.miss

/-- The cooldown test, with the reading given: the cache is enabled, the stamp is a number, and the reading less
    the stamp is below the duration, both sides taken times the reading's denominator. -/
def coolB (cacheOn : Bool) (stamp : Option Int) (now : Reading) (cooldown : Int) : Bool :=
  match cacheOn, stamp with
  | true, some s => decide (now.num - s * now.den < cooldown * now.den)
  | _, _ => false

/-- After the forced read: its answer, the filter, the empty test, the match and the error. -/
def afterForced (kid : Option (List Nat)) (a : ReadAnswer) : Outcome :=
  match a with
  | ReadAnswer.raised => Outcome.readRaised true
  | ReadAnswer.keys ks =>
    match scan kid ks with
    | ListResult.noneKept => Outcome.noSigningKeys
    | ListResult.hit i => Outcome.found true i
    | ListResult.miss => Outcome.notFound

/-- The program: one run of the method's body over total parameters. -/
def selectKey (P : Params) (kid : Option (List Nat)) (cacheOn : Bool) (stamp : Option Int) (cooldown : Int) :
    Outcome :=
  match P.read false with
  | ReadAnswer.raised => Outcome.readRaised false
  | ReadAnswer.keys ks =>
    match scan kid ks with
    | ListResult.noneKept => Outcome.noSigningKeys
    | ListResult.hit i => Outcome.found false i
    | ListResult.miss =>
      if coolB cacheOn stamp P.now cooldown then Outcome.notFound
      else afterForced kid (P.read true)

/-- The cooldown test over a reading that may be absent: the clock is read only where the cache is enabled and the
    stamp is a number. -/
def coolAsked (cacheOn : Bool) (stamp : Option Int) (now : Option Reading) (cooldown : Int) : Option Bool :=
  match cacheOn, stamp with
  | true, some s =>
    match now with
    | none => none
    | some r => some (decide (r.num - s * r.den < cooldown * r.den))
  | _, _ => some false

/-- The program over answers that may be absent: the same control flow, reading the same answers in the same order,
    and no outcome where an answer it reads is absent. -/
def selectKeyAsked (Q : Asks) (kid : Option (List Nat)) (cacheOn : Bool) (stamp : Option Int) (cooldown : Int) :
    Option Outcome :=
  match Q.read false with
  | none => none
  | some ReadAnswer.raised => some (Outcome.readRaised false)
  | some (ReadAnswer.keys ks) =>
    match scan kid ks with
    | ListResult.noneKept => some Outcome.noSigningKeys
    | ListResult.hit i => some (Outcome.found false i)
    | ListResult.miss =>
      match coolAsked cacheOn stamp Q.now cooldown with
      | none => none
      | some true => some Outcome.notFound
      | some false =>
        match Q.read true with
        | none => none
        | some a => some (afterForced kid a)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ r a, Q.read r = some a → P.read r = a) ∧ (∀ a, Q.now = some a → P.now = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { read := fun r => some (P.read r), now := some P.now }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the asked program on the recorded tables. -/
def selectKeyRun (kid : Option (List Nat)) (cacheOn : Bool) (stamp : Option Int) (cooldown : Int)
    (read : List (Bool × ReadAnswer)) (now : Option Reading) : Option Outcome :=
  selectKeyAsked { read := ask read, now := now } kid cacheOn stamp cooldown

/-- P gives each row's answer and the recorded reading. -/
def Covers (read : List (Bool × ReadAnswer)) (now : Option Reading) (P : Params) : Prop :=
  (∀ r a, (r, a) ∈ read → P.read r = a) ∧ (∀ a, now = some a → P.now = a)

/-- The answers of P with the forced read's answer absent. -/
def Params.asksFirstOnly (P : Params) : Asks :=
  { read := fun r => if r then none else some (P.read r), now := some P.now }

/-! ## The program's tests against the statement's notions -/

theorem keepB_iff (k : Key) : keepB k = true ↔ k.Kept := by
  rcases k with ⟨u, d⟩
  cases u <;> cases d <;> simp [keepB, Key.Kept]
  all_goals first
    | (rename_i s; cases s <;> simp)

theorem kidEqB_iff (kid : Option (List Nat)) (k : Key) :
    (keepB k = true ∧ kidEqB kid k = true) ↔ k.Matches kid := by
  rw [keepB_iff]
  unfold Key.Matches
  rcases k with ⟨u, d⟩
  cases d <;> cases kid <;> simp [kidEqB]
  exact fun _ => eq_comm

theorem filterPos_nil_iff (n : Nat) (ks : List Key) : filterPos n ks = [] ↔ ∀ k, k ∈ ks → ¬ k.Kept := by
  induction ks generalizing n with
  | nil => simp [filterPos]
  | cons k ks ih =>
    unfold filterPos
    cases hk : keepB k with
    | true =>
      have := (keepB_iff k).mp hk
      simp only [ite_true]
      constructor
      · intro h; cases h
      · intro h; exact absurd this (h k (List.mem_cons_self))
    | false =>
      have hn : ¬ k.Kept := fun h => by rw [(keepB_iff k).mpr h] at hk; cases hk
      simp only [Bool.false_eq_true, ite_false]
      rw [ih]
      constructor
      · intro h x hx
        rcases List.mem_cons.mp hx with rfl | hx
        · exact hn
        · exact h x hx
      · intro h x hx; exact h x (List.mem_cons_of_mem _ hx)

theorem matchPos_none_iff (kid : Option (List Nat)) (n : Nat) (ks : List Key) :
    matchPos kid (filterPos n ks) = none ↔ NoMatch kid ks := by
  unfold NoMatch
  induction ks generalizing n with
  | nil => simp [filterPos, matchPos]
  | cons k ks ih =>
    unfold filterPos
    cases hk : keepB k with
    | true =>
      simp only [ite_true, matchPos]
      cases he : kidEqB kid k with
      | true =>
        have hm : k.Matches kid := (kidEqB_iff kid k).mp ⟨hk, he⟩
        simp only [ite_true]
        constructor
        · intro h; cases h
        · intro h; exact absurd hm (h k List.mem_cons_self)
      | false =>
        have hm : ¬ k.Matches kid := fun h => by
          have := ((kidEqB_iff kid k).mpr h).2; rw [he] at this; cases this
        simp only [Bool.false_eq_true, ite_false]
        rw [ih]
        constructor
        · intro h x hx
          rcases List.mem_cons.mp hx with rfl | hx
          · exact hm
          · exact h x hx
        · intro h x hx; exact h x (List.mem_cons_of_mem _ hx)
    | false =>
      have hm : ¬ k.Matches kid := fun h => by
        have := ((kidEqB_iff kid k).mpr h).1; rw [hk] at this; cases this
      simp only [Bool.false_eq_true, ite_false]
      rw [ih]
      constructor
      · intro h x hx
        rcases List.mem_cons.mp hx with rfl | hx
        · exact hm
        · exact h x hx
      · intro h x hx; exact h x (List.mem_cons_of_mem _ hx)

theorem firstMatch_zero (kid : Option (List Nat)) (k : Key) (ks : List Key) :
    FirstMatch kid (k :: ks) 0 ↔ k.Matches kid := by
  unfold FirstMatch
  constructor
  · rintro ⟨⟨k', hk', hm⟩, _⟩
    simp at hk'
    subst hk'
    exact hm
  · intro h
    refine ⟨⟨k, by simp, h⟩, ?_⟩
    intro j k' hj
    omega

theorem firstMatch_succ (kid : Option (List Nat)) (k : Key) (ks : List Key) (j : Nat) :
    FirstMatch kid (k :: ks) (j + 1) ↔ ¬ k.Matches kid ∧ FirstMatch kid ks j := by
  unfold FirstMatch
  constructor
  · rintro ⟨⟨k', hk', hm⟩, hb⟩
    refine ⟨fun h => hb 0 k (by omega) (by simp) h, ⟨k', by simpa using hk', hm⟩, ?_⟩
    intro j' k'' hj hk''
    exact hb (j' + 1) k'' (by omega) (by simpa using hk'')
  · rintro ⟨hn, ⟨k', hk', hm⟩, hb⟩
    refine ⟨⟨k', by simpa using hk', hm⟩, ?_⟩
    intro j' k'' hj hk''
    cases j' with
    | zero =>
      simp at hk''
      subst hk''
      exact hn
    | succ j' =>
      exact hb j' k'' (by omega) (by simpa using hk'')

theorem matchPos_some_iff (kid : Option (List Nat)) (n : Nat) (ks : List Key) (i : Nat) :
    matchPos kid (filterPos n ks) = some i ↔ ∃ j, i = n + j ∧ FirstMatch kid ks j := by
  induction ks generalizing n with
  | nil =>
    simp only [filterPos, matchPos]
    constructor
    · intro h; cases h
    · rintro ⟨j, _, ⟨k, hk, _⟩, _⟩
      simp at hk
  | cons k ks ih =>
    have skip : ¬ k.Matches kid →
        ((∃ j, i = n + 1 + j ∧ FirstMatch kid ks j) ↔ ∃ j, i = n + j ∧ FirstMatch kid (k :: ks) j) := by
      intro hn
      constructor
      · rintro ⟨j, hj, h⟩
        exact ⟨j + 1, by omega, (firstMatch_succ kid k ks j).mpr ⟨hn, h⟩⟩
      · rintro ⟨j, hj, h⟩
        cases j with
        | zero => exact absurd ((firstMatch_zero kid k ks).mp h) hn
        | succ j => exact ⟨j, by omega, ((firstMatch_succ kid k ks j).mp h).2⟩
    unfold filterPos
    cases hk : keepB k with
    | true =>
      simp only [ite_true, matchPos]
      cases he : kidEqB kid k with
      | true =>
        have hm : k.Matches kid := (kidEqB_iff kid k).mp ⟨hk, he⟩
        simp only [ite_true, Option.some.injEq]
        constructor
        · intro h; exact ⟨0, by omega, (firstMatch_zero kid k ks).mpr hm⟩
        · rintro ⟨j, hj, h⟩
          cases j with
          | zero => omega
          | succ j => exact absurd hm ((firstMatch_succ kid k ks j).mp h).1
      | false =>
        have hm : ¬ k.Matches kid := fun h => by
          have := ((kidEqB_iff kid k).mpr h).2; rw [he] at this; cases this
        simp only [Bool.false_eq_true, ite_false]
        rw [ih]
        exact skip hm
    | false =>
      have hm : ¬ k.Matches kid := fun h => by
        have := ((kidEqB_iff kid k).mpr h).1; rw [hk] at this; cases this
      simp only [Bool.false_eq_true, ite_false]
      rw [ih]
      exact skip hm

theorem scan_noneKept_iff (kid : Option (List Nat)) (ks : List Key) :
    scan kid ks = ListResult.noneKept ↔ ∀ k, k ∈ ks → ¬ k.Kept := by
  rw [← filterPos_nil_iff 0 ks]
  unfold scan
  cases filterPos 0 ks with
  | nil => simp
  | cons x xs => cases hm : matchPos kid (x :: xs) <;> simp [hm]

theorem scan_hit_iff (kid : Option (List Nat)) (ks : List Key) (i : Nat) :
    scan kid ks = ListResult.hit i ↔ FirstMatch kid ks i := by
  have h0 : matchPos kid (filterPos 0 ks) = some i ↔ FirstMatch kid ks i := by
    rw [matchPos_some_iff]
    constructor
    · rintro ⟨j, hj, h⟩
      rw [hj, Nat.zero_add]
      exact h
    · intro h
      exact ⟨i, by omega, h⟩
  rw [← h0]
  unfold scan
  cases filterPos 0 ks with
  | nil => simp [matchPos]
  | cons x xs => cases hm : matchPos kid (x :: xs) <;> simp [hm]

theorem scan_miss_iff (kid : Option (List Nat)) (ks : List Key) :
    scan kid ks = ListResult.miss ↔ (∃ k, k ∈ ks ∧ k.Kept) ∧ NoMatch kid ks := by
  have hne : (∃ k, k ∈ ks ∧ k.Kept) ↔ filterPos 0 ks ≠ [] := by
    rw [Ne, filterPos_nil_iff]
    constructor
    · rintro ⟨k, hk, hk'⟩ h
      exact h k hk hk'
    · intro h
      exact Classical.byContradiction fun hc => h (fun k hk hk' => hc ⟨k, hk, hk'⟩)
  rw [hne, ← matchPos_none_iff kid 0 ks]
  unfold scan
  cases filterPos 0 ks with
  | nil => simp
  | cons x xs => cases hm : matchPos kid (x :: xs) <;> simp [hm]

theorem coolB_iff (cacheOn : Bool) (stamp : Option Int) (now : Reading) (cooldown : Int) :
    coolB cacheOn stamp now cooldown = true ↔ Cooling cacheOn stamp now cooldown := by
  cases cacheOn <;> cases stamp <;> simp [coolB, Cooling]

theorem coolAsked_some (cacheOn : Bool) (stamp : Option Int) (r : Reading) (cooldown : Int) :
    coolAsked cacheOn stamp (some r) cooldown = some (coolB cacheOn stamp r cooldown) := by
  cases cacheOn <;> cases stamp <;> rfl

theorem coolAsked_sound (cacheOn : Bool) (stamp : Option Int) (now : Option Reading) (r : Reading)
    (cooldown : Int) (b : Bool) (h : coolAsked cacheOn stamp now cooldown = some b)
    (hA : ∀ a, now = some a → r = a) : coolB cacheOn stamp r cooldown = b := by
  cases now with
  | none =>
    cases cacheOn <;> cases stamp <;> simp [coolAsked, coolB] at h ⊢ <;> exact h
  | some a =>
    rw [hA a rfl, coolAsked_some] at *
    exact Option.some.inj h

theorem not_coolB (cacheOn : Bool) (stamp : Option Int) (now : Reading) (cooldown : Int)
    (h : ¬ Cooling cacheOn stamp now cooldown) : coolB cacheOn stamp now cooldown = false := by
  cases hc : coolB cacheOn stamp now cooldown with
  | true => exact absurd ((coolB_iff cacheOn stamp now cooldown).mp hc) h
  | false => rfl

variable (P : Params) (Q : Asks) (kid : Option (List Nat)) (cacheOn : Bool) (stamp : Option Int) (cooldown : Int)

theorem selectKey_first (ks : List Key) (h : P.read false = ReadAnswer.keys ks) :
    selectKey P kid cacheOn stamp cooldown =
      match scan kid ks with
      | ListResult.noneKept => Outcome.noSigningKeys
      | ListResult.hit i => Outcome.found false i
      | ListResult.miss =>
        if coolB cacheOn stamp P.now cooldown then Outcome.notFound
        else afterForced kid (P.read true) := by
  unfold selectKey
  rw [h]

theorem selectKey_forced (hf : ForcesRead P kid cacheOn stamp cooldown) :
    selectKey P kid cacheOn stamp cooldown = afterForced kid (P.read true) := by
  obtain ⟨⟨ks, h, hm⟩, hn⟩ := hf
  rw [selectKey_first P kid cacheOn stamp cooldown ks h, (scan_miss_iff kid ks).mpr hm]
  simp [not_coolB cacheOn stamp P.now cooldown hn]

theorem selectKey_selects : Selects P kid cacheOn stamp cooldown (selectKey P kid cacheOn stamp cooldown) := by
  cases hr : P.read false with
  | raised =>
    have : selectKey P kid cacheOn stamp cooldown = Outcome.readRaised false := by
      unfold selectKey
      rw [hr]
    rw [this]
    exact Selects.firstRaised hr
  | keys ks =>
    rw [selectKey_first P kid cacheOn stamp cooldown ks hr]
    cases hs : scan kid ks with
    | noneKept => exact Selects.firstEmpty ks hr ((scan_noneKept_iff kid ks).mp hs)
    | hit i => exact Selects.firstFound ks i hr ((scan_hit_iff kid ks i).mp hs)
    | miss =>
      have hfm : FirstMisses P kid := ⟨ks, hr, (scan_miss_iff kid ks).mp hs⟩
      cases hc : coolB cacheOn stamp P.now cooldown with
      | true =>
        exact Selects.cooled hfm ((coolB_iff cacheOn stamp P.now cooldown).mp hc)
      | false =>
        have hfr : ForcesRead P kid cacheOn stamp cooldown :=
          ⟨hfm, fun h => by rw [(coolB_iff cacheOn stamp P.now cooldown).mpr h] at hc; cases hc⟩
        simp only [Bool.false_eq_true, ite_false]
        unfold afterForced
        cases hr2 : P.read true with
        | raised => exact Selects.forcedRaised hfr hr2
        | keys ks2 =>
          simp only
          cases hs2 : scan kid ks2 with
          | noneKept => exact Selects.forcedEmpty hfr ks2 hr2 ((scan_noneKept_iff kid ks2).mp hs2)
          | hit i => exact Selects.forcedFound hfr ks2 i hr2 ((scan_hit_iff kid ks2 i).mp hs2)
          | miss =>
            have hm2 := (scan_miss_iff kid ks2).mp hs2
            exact Selects.forcedMiss hfr ks2 hr2 hm2.1 hm2.2

theorem selects_selectKey (o : Outcome) (h : Selects P kid cacheOn stamp cooldown o) :
    selectKey P kid cacheOn stamp cooldown = o := by
  cases h with
  | firstRaised h =>
    unfold selectKey
    rw [h]
  | firstEmpty ks h he =>
    rw [selectKey_first P kid cacheOn stamp cooldown ks h, (scan_noneKept_iff kid ks).mpr he]
  | firstFound ks i h hm =>
    rw [selectKey_first P kid cacheOn stamp cooldown ks h, (scan_hit_iff kid ks i).mpr hm]
  | cooled hf hc =>
    obtain ⟨ks, h, hm⟩ := hf
    rw [selectKey_first P kid cacheOn stamp cooldown ks h, (scan_miss_iff kid ks).mpr hm]
    simp [(coolB_iff cacheOn stamp P.now cooldown).mpr hc]
  | forcedRaised hf h =>
    rw [selectKey_forced P kid cacheOn stamp cooldown hf]
    unfold afterForced
    rw [h]
  | forcedEmpty hf ks h he =>
    rw [selectKey_forced P kid cacheOn stamp cooldown hf]
    unfold afterForced
    rw [h]
    simp only
    rw [(scan_noneKept_iff kid ks).mpr he]
  | forcedFound hf ks i h hm =>
    rw [selectKey_forced P kid cacheOn stamp cooldown hf]
    unfold afterForced
    rw [h]
    simp only
    rw [(scan_hit_iff kid ks i).mpr hm]
  | forcedMiss hf ks h hne hn =>
    rw [selectKey_forced P kid cacheOn stamp cooldown hf]
    unfold afterForced
    rw [h]
    simp only
    rw [(scan_miss_iff kid ks).mpr ⟨hne, hn⟩]

/-- The join: the program computes the Prop, on every input. -/
theorem selectKey_iff (o : Outcome) :
    selectKey P kid cacheOn stamp cooldown = o ↔ Selects P kid cacheOn stamp cooldown o :=
  ⟨fun h => h ▸ selectKey_selects P kid cacheOn stamp cooldown, selects_selectKey P kid cacheOn stamp cooldown o⟩

/-! ## The asked program against the program -/

theorem selectKeyAsked_sound (o : Outcome) (h : selectKeyAsked Q kid cacheOn stamp cooldown = some o)
    (hA : Agrees Q P) : selectKey P kid cacheOn stamp cooldown = o := by
  unfold selectKeyAsked at h
  cases hq : Q.read false with
  | none =>
    rw [hq] at h
    cases h
  | some a =>
    rw [hq] at h
    unfold selectKey
    rw [hA.1 false a hq]
    cases a with
    | raised => exact Option.some.inj h
    | keys ks =>
      simp only at h ⊢
      cases hs : scan kid ks with
      | noneKept =>
        rw [hs] at h
        exact Option.some.inj h
      | hit i =>
        rw [hs] at h
        exact Option.some.inj h
      | miss =>
        rw [hs] at h
        simp only at h ⊢
        cases hc : coolAsked cacheOn stamp Q.now cooldown with
        | none =>
          rw [hc] at h
          cases h
        | some b =>
          rw [hc] at h
          rw [coolAsked_sound cacheOn stamp Q.now P.now cooldown b hc
            (fun a ha => (hA.2 a ha))]
          cases b with
          | true =>
            simp only at h
            simpa using h
          | false =>
            simp only at h
            cases hq2 : Q.read true with
            | none =>
              rw [hq2] at h
              cases h
            | some a2 =>
              rw [hq2] at h
              rw [hA.1 true a2 hq2]
              simpa using h

theorem selectKeyAsked_total :
    selectKeyAsked P.asks kid cacheOn stamp cooldown = some (selectKey P kid cacheOn stamp cooldown) := by
  unfold selectKeyAsked selectKey Params.asks
  simp only
  cases P.read false with
  | raised => rfl
  | keys ks =>
    simp only
    cases scan kid ks with
    | noneKept => rfl
    | hit i => rfl
    | miss =>
      simp only
      rw [coolAsked_some]
      cases coolB cacheOn stamp P.now cooldown <;> rfl

-- a helper for selectKeyRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => cases h
  | cons p r ih =>
    obtain ⟨k', a'⟩ := p
    unfold ask at h
    by_cases hk : k' = k
    · subst hk
      simp at h
      subst h
      exact List.mem_cons_self
    · simp [hk] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem selectKeyRun_sound (read : List (Bool × ReadAnswer)) (now : Option Reading) (o : Outcome)
    (h : selectKeyRun kid cacheOn stamp cooldown read now = some o) (hC : Covers read now P) :
    selectKey P kid cacheOn stamp cooldown = o :=
  selectKeyAsked_sound P { read := ask read, now := now } kid cacheOn stamp cooldown o h
    ⟨fun r a hq => hC.1 r a (ask_mem read r a hq), hC.2⟩

/-! ## The named theorems -/

theorem found_iff (i : Nat) :
    (selectKey P kid cacheOn stamp cooldown = Outcome.found false i ↔
      ∃ ks, P.read false = ReadAnswer.keys ks ∧ FirstMatch kid ks i) ∧
    (selectKey P kid cacheOn stamp cooldown = Outcome.found true i ↔
      ForcesRead P kid cacheOn stamp cooldown ∧ ∃ ks, P.read true = ReadAnswer.keys ks ∧ FirstMatch kid ks i) := by
  rw [selectKey_iff, selectKey_iff]
  constructor
  · constructor
    · intro h
      cases h with
      | firstFound ks _ hr hm => exact ⟨ks, hr, hm⟩
    · rintro ⟨ks, hr, hm⟩
      exact Selects.firstFound ks i hr hm
  · constructor
    · intro h
      cases h with
      | forcedFound hf ks _ hr hm => exact ⟨hf, ks, hr, hm⟩
    · rintro ⟨hf, ks, hr, hm⟩
      exact Selects.forcedFound hf ks i hr hm

theorem firstMatch_key (ks : List Key) (i : Nat) (h : FirstMatch kid ks i) :
    ∃ u s, ks[i]? = some { use := u, kid := KeyId.text s } ∧ u ≠ Use.other ∧ s ≠ [] ∧ kid = some s := by
  obtain ⟨⟨k, hk, ⟨hu, hd⟩, s, hks, hkid⟩, _⟩ := h
  rcases k with ⟨u, d⟩
  simp only at hks hu hd
  subst hks
  refine ⟨u, s, hk, ?_, ?_, hkid⟩
  · rcases hu with hu | hu <;> rw [hu] <;> simp
  · rcases hd with hd | ⟨s', hs', hd⟩
    · cases hd
    · simp only [KeyId.text.injEq] at hd
      rw [hd]
      exact hs'

theorem found_key (forced : Bool) (i : Nat)
    (h : selectKey P kid cacheOn stamp cooldown = Outcome.found forced i) :
    ∃ ks u s, P.read forced = ReadAnswer.keys ks ∧ ks[i]? = some { use := u, kid := KeyId.text s } ∧
      u ≠ Use.other ∧ s ≠ [] ∧ kid = some s := by
  cases forced with
  | false =>
    obtain ⟨ks, hr, hm⟩ := (found_iff P kid cacheOn stamp cooldown i).1.mp h
    obtain ⟨u, s, hk, hu, hs, hkid⟩ := firstMatch_key kid ks i hm
    exact ⟨ks, u, s, hr, hk, hu, hs, hkid⟩
  | true =>
    obtain ⟨_, ks, hr, hm⟩ := (found_iff P kid cacheOn stamp cooldown i).2.mp h
    obtain ⟨u, s, hk, hu, hs, hkid⟩ := firstMatch_key kid ks i hm
    exact ⟨ks, u, s, hr, hk, hu, hs, hkid⟩

theorem no_key_id_never_found (forced : Bool) (i : Nat) (h : kid = none ∨ kid = some []) :
    selectKey P kid cacheOn stamp cooldown ≠ Outcome.found forced i := by
  intro hf
  obtain ⟨_, _, s, _, _, _, hs, hkid⟩ := found_key P kid cacheOn stamp cooldown forced i hf
  rcases h with h | h
  · rw [h] at hkid
    cases hkid
  · rw [h] at hkid
    exact hs (Option.some.inj hkid).symm

theorem firstMisses_iff :
    FirstMisses P kid ↔ ∃ ks, P.read false = ReadAnswer.keys ks ∧ scan kid ks = ListResult.miss := by
  unfold FirstMisses
  simp only [scan_miss_iff]

theorem forcesRead_iff :
    ForcesRead P kid cacheOn stamp cooldown ↔
      ∃ ks, P.read false = ReadAnswer.keys ks ∧ scan kid ks = ListResult.miss ∧
        coolB cacheOn stamp P.now cooldown = false := by
  unfold ForcesRead
  rw [firstMisses_iff, ← coolB_iff]
  constructor
  · rintro ⟨⟨ks, h, hs⟩, hc⟩
    exact ⟨ks, h, hs, by simpa using hc⟩
  · rintro ⟨ks, h, hs, hc⟩
    exact ⟨⟨ks, h, hs⟩, by simp [hc]⟩

theorem forced_read_iff :
    (selectKeyAsked P.asksFirstOnly kid cacheOn stamp cooldown = none ↔ ForcesRead P kid cacheOn stamp cooldown) ∧
    (¬ ForcesRead P kid cacheOn stamp cooldown →
      selectKeyAsked P.asksFirstOnly kid cacheOn stamp cooldown = some (selectKey P kid cacheOn stamp cooldown)) := by
  rw [forcesRead_iff]
  unfold selectKeyAsked selectKey Params.asksFirstOnly
  simp only [Bool.false_eq_true, ite_false, ite_true]
  cases hr : P.read false with
  | raised => simp
  | keys ks =>
    simp only
    cases hs : scan kid ks with
    | noneKept => simp [hs]
    | hit i => simp [hs]
    | miss =>
      simp only
      rw [coolAsked_some]
      cases coolB cacheOn stamp P.now cooldown <;> simp [hs]

theorem selectKeyAsked_none_iff (hA : Agrees Q P) :
    selectKeyAsked Q kid cacheOn stamp cooldown = none ↔
      Q.read false = none ∨
      (FirstMisses P kid ∧ cacheOn = true ∧ (∃ s, stamp = some s) ∧ Q.now = none) ∨
      (ForcesRead P kid cacheOn stamp cooldown ∧ Q.read true = none) := by
  rw [forcesRead_iff, firstMisses_iff]
  unfold selectKeyAsked
  cases hq : Q.read false with
  | none => simp
  | some a =>
    rw [hA.1 false a hq]
    cases a with
    | raised => simp
    | keys ks =>
      cases hs : scan kid ks with
      | noneKept => simp [hs]
      | hit i => simp [hs]
      | miss =>
        cases hn : Q.now with
        | none =>
          cases hq2 : Q.read true <;> cases cacheOn <;> cases stamp <;> simp [hs, coolAsked, coolB]
        | some r =>
          rw [hA.2 r hn, coolAsked_some]
          cases hq2 : Q.read true <;> cases coolB cacheOn stamp r cooldown <;> simp [hs]

theorem errors_iff :
    (selectKey P kid cacheOn stamp cooldown = Outcome.readRaised false ↔ P.read false = ReadAnswer.raised) ∧
    (selectKey P kid cacheOn stamp cooldown = Outcome.readRaised true ↔
      ForcesRead P kid cacheOn stamp cooldown ∧ P.read true = ReadAnswer.raised) ∧
    (selectKey P kid cacheOn stamp cooldown = Outcome.noSigningKeys ↔
      (∃ ks, P.read false = ReadAnswer.keys ks ∧ ∀ k, k ∈ ks → ¬ k.Kept) ∨
      (ForcesRead P kid cacheOn stamp cooldown ∧
        ∃ ks, P.read true = ReadAnswer.keys ks ∧ ∀ k, k ∈ ks → ¬ k.Kept)) ∧
    (selectKey P kid cacheOn stamp cooldown = Outcome.notFound ↔
      (FirstMisses P kid ∧ Cooling cacheOn stamp P.now cooldown) ∨
      (ForcesRead P kid cacheOn stamp cooldown ∧
        ∃ ks, P.read true = ReadAnswer.keys ks ∧ (∃ k, k ∈ ks ∧ k.Kept) ∧ NoMatch kid ks)) := by
  simp only [selectKey_iff]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · intro h
    cases h with
    | firstRaised h => exact h
  · intro h
    exact Selects.firstRaised h
  · intro h
    cases h with
    | forcedRaised hf h => exact ⟨hf, h⟩
  · rintro ⟨hf, h⟩
    exact Selects.forcedRaised hf h
  · intro h
    cases h with
    | firstEmpty ks h he => exact Or.inl ⟨ks, h, he⟩
    | forcedEmpty hf ks h he => exact Or.inr ⟨hf, ks, h, he⟩
  · rintro (⟨ks, h, he⟩ | ⟨hf, ks, h, he⟩)
    · exact Selects.firstEmpty ks h he
    · exact Selects.forcedEmpty hf ks h he
  · intro h
    cases h with
    | cooled hf hc => exact Or.inl ⟨hf, hc⟩
    | forcedMiss hf ks h hne hn => exact Or.inr ⟨hf, ks, h, hne, hn⟩
  · rintro (⟨hf, hc⟩ | ⟨hf, ks, h, hne, hn⟩)
    · exact Selects.cooled hf hc
    · exact Selects.forcedMiss hf ks h hne hn

/-! ## The domain and the readings in scope -/

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A key id sought that is a text has at most 256 code points, each at most 1114111,
    the largest a text holds; a stamp that is a number lies between minus and plus 2 to the 53, inside which
    every integer is the value of a float; the cooldown duration lies between 0, below which the constructor
    refuses it, and 2 to the 63. The cache flag is not bounded. -/
def inDomain (kid : Option (List Nat)) (_cacheOn : Bool) (stamp : Option Int) (cooldown : Int) : Bool :=
  (match kid with
   | none => true
   | some s => decide (s.length ≤ 256) && s.all (fun c => decide (c ≤ 1114111))) &&
  (match stamp with
   | none => true
   | some t => decide (-(9007199254740992 : Int) ≤ t) && decide (t ≤ 9007199254740992)) &&
  decide (0 ≤ cooldown) && decide (cooldown ≤ 9223372036854775808)

/-- The readings for which agreement with the library is claimed, read from the stamp and the observed reading.
    Where the cooldown test took no reading, or the stamp is None, nothing is subtracted and nothing is asked
    of the reading. Otherwise the reading's denominator is a power of two from 1 to 2 to the 53 (it is at least
    1 and divides 2 to the 53) and the reading less the stamp, counted in units of one over that denominator,
    lies between minus and plus 2 to the 53: that difference is then a value a float holds, so the library's
    float subtraction gives it without rounding. No theorem takes this as a hypothesis. -/
def nowInScope (stamp : Option Int) (now : Option Reading) : Bool :=
  match stamp, now with
  | some s, some r =>
    decide (1 ≤ r.den) && decide (9007199254740992 % r.den = 0) &&
      decide (-(9007199254740992 : Int) ≤ r.num - s * r.den) &&
      decide (r.num - s * r.den ≤ 9007199254740992)
  | _, _ => true

end Assure.PyJwtJwkSelect
