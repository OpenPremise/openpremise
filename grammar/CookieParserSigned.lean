/-
M-COOKIE-PARSER-SIGNED: the split that the function exported as signedCookies by cookie-parser 1.4.7
(package/index.js) makes of a parsed object into signed and unsigned values, with the helper signedCookie it calls
for each name. The outside signature check (the function unsign of the module bound at line 16) is a parameter.

A string is a list of naturals, its UTF-16 code units in order. The object is the list of its name and value pairs
in the order the call visits them.
-/

namespace Assure.CookieParserSigned

/-- The kind of a value the object holds under a name. -/
inductive Val where
  | text (s : List Nat)   -- a string, as its UTF-16 code units
  | undef                 -- undefined
  | other                 -- any other value that is not a string
  deriving Repr, DecidableEq

/-- The second argument of the call. -/
inductive Keys where
  | none                         -- undefined
  | one (k : List Nat)           -- one string, as its UTF-16 code units
  | many (ks : List (List Nat))  -- an array of strings
  deriving Repr, DecidableEq

/-- What the outside check answered for one value and one key. -/
inductive Answer where
  | text (v : List Nat)   -- it returned this string
  | refused               -- it returned false
  | raised                -- it raised
  deriving Repr, DecidableEq

/-- What the helper returned for one value. -/
inductive Dec where
  | notText                 -- clause 3: undefined
  | plain (s : List Nat)    -- clause 4: the string itself
  | unsigned (v : List Nat) -- clause 5: the check's string
  | refused                 -- clause 6: false
  deriving Repr, DecidableEq

/-- What the helper did for one value. -/
inductive Step where
  | gives (d : Dec)
  | raised                  -- clause 7
  deriving Repr, DecidableEq

/-- What leaves the call: the returned object and what the first argument holds after it, or a raise and what the
    first argument holds when it has raised. -/
inductive Outcome where
  | returned (signed : List (List Nat × Dec)) (left : List (List Nat × Val))  -- clauses 8 to 10
  | raised (left : List (List Nat × Val))                                     -- clause 11
  deriving Repr, DecidableEq

/-- The parameter: the outside check, on the value after its first two units and one key. -/
structure Params where
  unsign : List Nat → List Nat → Answer   -- the check on the value after its first two units, with one key

/-- The parameter over answers that may be absent. -/
structure Asks where
  unsign : List Nat → List Nat → Option Answer

/-- The two code units of the prefix: the letter s and the colon. -/
def pfx : List Nat := [115, 58]

/-- Clause 2: the keys the helper tries, in order. -/
def keyList : Keys → List (List Nat)
  | Keys.none => []
  | Keys.one k => if k = [] then [] else [k]
  | Keys.many ks => ks

/-! ## The Prop, from the statement's clauses -/

/-- Clause 2: the list of keys the helper reads from the call's second argument. -/
inductive KeysRead : Keys → List (List Nat) → Prop
  /-- Clause 2: undefined has the truth value false and gives the empty list. -/
  | undef : KeysRead Keys.none []
  /-- Clause 2: the empty string has the truth value false and gives the empty list. -/
  | empty : KeysRead (Keys.one []) []
  /-- Clause 2: a string that is not empty gives a list holding that one value. -/
  | one (k : List Nat) (hk : k ≠ []) : KeysRead (Keys.one k) [k]
  /-- Clause 2: an array gives itself, its elements in their order. -/
  | array (ks : List (List Nat)) : KeysRead (Keys.many ks) ks

/-- Clauses 3 to 7: what the helper does for one value, given the list of keys of clause 2. -/
inductive Helps (P : Params) (ks : List (List Nat)) : Val → Step → Prop
  /-- Clause 3: a value that is not a string gives undefined. -/
  | notText (v : Val) (hv : ∀ s, v ≠ Val.text s) : Helps P ks v (Step.gives Dec.notText)
  /-- Clause 4: a string whose first two units are not the prefix gives the value itself. -/
  | plain (s : List Nat) (hp : s.take 2 ≠ pfx) : Helps P ks (Val.text s) (Step.gives (Dec.plain s))
  /-- Clause 5: the first key whose answer is not false answered a string, which the helper returns. -/
  | unsigned (s : List Nat) (pre : List (List Nat)) (k : List Nat) (post : List (List Nat)) (u : List Nat)
      (hp : s.take 2 = pfx) (hks : ks = pre ++ k :: post)
      (hpre : ∀ j, j ∈ pre → P.unsign (s.drop 2) j = Answer.refused)
      (hk : P.unsign (s.drop 2) k = Answer.text u) :
      Helps P ks (Val.text s) (Step.gives (Dec.unsigned u))
  /-- Clause 6: every key of the list, the empty list included, answered false, and the helper returns false. -/
  | refused (s : List Nat) (hp : s.take 2 = pfx)
      (hall : ∀ j, j ∈ ks → P.unsign (s.drop 2) j = Answer.refused) :
      Helps P ks (Val.text s) (Step.gives Dec.refused)
  /-- Clause 7: the check raised for a key, every earlier key having answered false. -/
  | raised (s : List Nat) (pre : List (List Nat)) (k : List Nat) (post : List (List Nat))
      (hp : s.take 2 = pfx) (hks : ks = pre ++ k :: post)
      (hpre : ∀ j, j ∈ pre → P.unsign (s.drop 2) j = Answer.refused)
      (hk : P.unsign (s.drop 2) k = Answer.raised) :
      Helps P ks (Val.text s) Step.raised

/-- Clause 9: the strict equality of a value and the helper's answer for it. -/
inductive Same : Val → Dec → Prop
  /-- Clause 9: undefined and undefined. -/
  | undef : Same Val.undef Dec.notText
  /-- Clause 9: a string and the same string, given back by clause 4. -/
  | plain (s : List Nat) : Same (Val.text s) (Dec.plain s)
  /-- Clause 9: a string and the same string, answered by the check under clause 5. -/
  | unsigned (s : List Nat) : Same (Val.text s) (Dec.unsigned s)

/-- Clauses 1 and 8 to 11: the visit of the names in their order and what leaves the call. -/
inductive Walk (P : Params) (ks : List (List Nat)) : List (List Nat × Val) → Outcome → Prop
  /-- Clause 8: every name has been visited; the call returns what it set, and the object holds what stayed. -/
  | nil : Walk P ks [] (Outcome.returned [] [])
  /-- Clauses 1 and 9: the name stays, and the rest returned. -/
  | stay (n : List Nat) (v : Val) (d : Dec) (rest : List (List Nat × Val))
      (sg : List (List Nat × Dec)) (lf : List (List Nat × Val))
      (hh : Helps P ks v (Step.gives d)) (hs : Same v d) (hr : Walk P ks rest (Outcome.returned sg lf)) :
      Walk P ks ((n, v) :: rest) (Outcome.returned sg ((n, v) :: lf))
  /-- Clauses 1, 9 and 11: the name stays, and the rest raised. -/
  | stayRaised (n : List Nat) (v : Val) (d : Dec) (rest : List (List Nat × Val)) (lf : List (List Nat × Val))
      (hh : Helps P ks v (Step.gives d)) (hs : Same v d) (hr : Walk P ks rest (Outcome.raised lf)) :
      Walk P ks ((n, v) :: rest) (Outcome.raised ((n, v) :: lf))
  /-- Clauses 1 and 10: the name moves to the returned object with the helper's answer, and the rest returned. -/
  | move (n : List Nat) (v : Val) (d : Dec) (rest : List (List Nat × Val))
      (sg : List (List Nat × Dec)) (lf : List (List Nat × Val))
      (hh : Helps P ks v (Step.gives d)) (hs : ¬ Same v d) (hr : Walk P ks rest (Outcome.returned sg lf)) :
      Walk P ks ((n, v) :: rest) (Outcome.returned ((n, d) :: sg) lf)
  /-- Clauses 1, 10 and 11: the name was deleted from the object, and the rest raised. -/
  | moveRaised (n : List Nat) (v : Val) (d : Dec) (rest : List (List Nat × Val)) (lf : List (List Nat × Val))
      (hh : Helps P ks v (Step.gives d)) (hs : ¬ Same v d) (hr : Walk P ks rest (Outcome.raised lf)) :
      Walk P ks ((n, v) :: rest) (Outcome.raised lf)
  /-- Clauses 7 and 11: the helper raised at this name; the object holds it and every name after it. -/
  | raised (n : List Nat) (v : Val) (rest : List (List Nat × Val)) (hh : Helps P ks v Step.raised) :
      Walk P ks ((n, v) :: rest) (Outcome.raised ((n, v) :: rest))

/-- Clauses 0 to 11: the call on the object and its second argument has this outcome. -/
def SignsCookies (P : Params) (obj : List (List Nat × Val)) (keys : Keys) : Outcome → Prop :=
  fun o => ∃ ks, KeysRead keys ks ∧ Walk P ks obj o  -- clause 2, then clauses 1 and 3 to 11

/-! ## The program, from the source's control flow -/

/-- The loop of lines 142-148 and the return of line 150, on the string after the prefix. -/
def tryKeys (P : Params) (b : List Nat) : List (List Nat) → Step
  | [] => Step.gives Dec.refused
  | k :: r =>
    match P.unsign b k with
    | Answer.text u => Step.gives (Dec.unsigned u)
    | Answer.refused => tryKeys P b r
    | Answer.raised => Step.raised

/-- The helper, lines 129-151. -/
def signedCookie (P : Params) (keys : Keys) : Val → Step
  | Val.text s =>
    if s.take 2 = pfx then tryKeys P (s.drop 2) (keyList keys) else Step.gives (Dec.plain s)
  | _ => Step.gives Dec.notText

/-- The test of line 175: whether the value and the helper's answer are not strictly equal. -/
def differs : Val → Dec → Bool
  | Val.undef, Dec.notText => false
  | Val.text s, Dec.plain t => !(decide (s = t))
  | Val.text s, Dec.unsigned t => !(decide (s = t))
  | _, _ => true

/-- A name that stays in the object, in front of what the rest left. -/
def keep (n : List Nat) (v : Val) : Outcome → Outcome
  | Outcome.returned sg lf => Outcome.returned sg ((n, v) :: lf)
  | Outcome.raised lf => Outcome.raised ((n, v) :: lf)

/-- A name set in the returned object, in front of what the rest set. -/
def put (n : List Nat) (d : Dec) : Outcome → Outcome
  | Outcome.returned sg lf => Outcome.returned ((n, d) :: sg) lf
  | Outcome.raised lf => Outcome.raised lf

/-- The function, lines 163-182. -/
def signedCookies (P : Params) : List (List Nat × Val) → Keys → Outcome
  | [], _ => Outcome.returned [] []
  | (n, v) :: rest, keys =>
    match signedCookie P keys v with
    | Step.raised => Outcome.raised ((n, v) :: rest)
    | Step.gives d =>
      if differs v d then put n d (signedCookies P rest keys) else keep n v (signedCookies P rest keys)

/-! ## The program over answers that may be absent -/

/-- The loop of lines 142-148 over answers that may be absent. -/
def tryKeysAsked (Q : Asks) (b : List Nat) : List (List Nat) → Option Step
  | [] => some (Step.gives Dec.refused)
  | k :: r =>
    match Q.unsign b k with
    | none => none
    | some (Answer.text u) => some (Step.gives (Dec.unsigned u))
    | some Answer.refused => tryKeysAsked Q b r
    | some Answer.raised => some Step.raised

/-- The helper over answers that may be absent. -/
def signedCookieAsked (Q : Asks) (keys : Keys) : Val → Option Step
  | Val.text s =>
    if s.take 2 = pfx then tryKeysAsked Q (s.drop 2) (keyList keys) else some (Step.gives (Dec.plain s))
  | _ => some (Step.gives Dec.notText)

/-- The function over answers that may be absent. -/
def signedCookiesAsked (Q : Asks) : List (List Nat × Val) → Keys → Option Outcome
  | [], _ => some (Outcome.returned [] [])
  | (n, v) :: rest, keys =>
    match signedCookieAsked Q keys v with
    | none => none
    | some Step.raised => some (Outcome.raised ((n, v) :: rest))
    | some (Step.gives d) =>
      if differs v d then
        (match signedCookiesAsked Q rest keys with
         | none => none
         | some o => some (put n d o))
      else
        (match signedCookiesAsked Q rest keys with
         | none => none
         | some o => some (keep n v o))

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  ∀ b k a, Q.unsign b k = some a → P.unsign b k = a

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { unsign := fun b k => some (P.unsign b k) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the pairs, the second argument and the check's recorded table. -/
def signedCookiesRun (obj : List (List Nat × Val)) (keys : Keys)
    (unsign : List ((List Nat × List Nat) × Answer)) : Option Outcome :=
  signedCookiesAsked { unsign := fun b k => ask unsign (b, k) } obj keys

/-- P gives each row's answer. -/
def Covers (unsign : List ((List Nat × List Nat) × Answer)) (P : Params) : Prop :=
  ∀ b k a, ((b, k), a) ∈ unsign → P.unsign b k = a

/-! ## The domain -/

/-- A name the engine reads as an array index, or wider: not empty, and every unit a decimal digit. -/
def digitsOnly (n : List Nat) : Bool :=
  !n.isEmpty && n.all (fun c => decide (48 ≤ c) && decide (c ≤ 57))

/-- Every unit is a UTF-16 code unit. -/
def unitsOk (l : List Nat) : Bool :=
  l.all (fun c => decide (c < 65536))

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. At most 32 names, all distinct, none of them digits only; each name at most 256
    units and each string value at most 4096; every unit below 65536; at most 8 keys in an array, each key at
    most 256 units. A value that is not a string is not bounded. -/
def inDomain (obj : List (List Nat × Val)) (keys : Keys) : Bool :=
  decide (obj.length ≤ 32) && decide ((obj.map Prod.fst).Nodup) &&
  obj.all (fun e => !digitsOnly e.1 && decide (e.1.length ≤ 256) && unitsOk e.1 &&
    (match e.2 with
     | Val.text s => decide (s.length ≤ 4096) && unitsOk s
     | _ => true)) &&
  (match keys with
   | Keys.none => true
   | Keys.one k => decide (k.length ≤ 256) && unitsOk k
   | Keys.many ks => decide (ks.length ≤ 8) && ks.all (fun k => decide (k.length ≤ 256) && unitsOk k))

/-! ## The join -/

theorem keyList_read (keys : Keys) : KeysRead keys (keyList keys) := by
  cases keys with
  | none => exact KeysRead.undef
  | one k =>
    by_cases hk : k = []
    · subst hk; exact KeysRead.empty
    · simp only [keyList, hk, ite_false]; exact KeysRead.one k hk
  | many ks => exact KeysRead.array ks

theorem read_keyList {keys : Keys} {ks : List (List Nat)} (h : KeysRead keys ks) : keyList keys = ks := by
  cases h with
  | undef => rfl
  | empty => rfl
  | one k hk => simp [keyList, hk]
  | array ks => rfl

theorem tryKeys_skip (P : Params) (b : List Nat) (pre r : List (List Nat))
    (hpre : ∀ j, j ∈ pre → P.unsign b j = Answer.refused) : tryKeys P b (pre ++ r) = tryKeys P b r := by
  induction pre with
  | nil => rfl
  | cons j pre ih =>
    have hj : P.unsign b j = Answer.refused := hpre j (List.mem_cons_self ..)
    simp only [List.cons_append, tryKeys, hj]
    exact ih (fun j' hm => hpre j' (List.mem_cons_of_mem _ hm))

theorem tryKeys_refused (P : Params) (b : List Nat) (ks : List (List Nat))
    (hall : ∀ j, j ∈ ks → P.unsign b j = Answer.refused) : tryKeys P b ks = Step.gives Dec.refused := by
  have h := tryKeys_skip P b ks [] hall
  simpa [tryKeys] using h

/-- What the loop of the program can end with, by the split of the list. -/
theorem tryKeys_cases (P : Params) (b : List Nat) (ks : List (List Nat)) :
    (tryKeys P b ks = Step.gives Dec.refused ∧ ∀ j, j ∈ ks → P.unsign b j = Answer.refused) ∨
    (∃ pre k post u, ks = pre ++ k :: post ∧ (∀ j, j ∈ pre → P.unsign b j = Answer.refused) ∧
      P.unsign b k = Answer.text u ∧ tryKeys P b ks = Step.gives (Dec.unsigned u)) ∨
    (∃ pre k post, ks = pre ++ k :: post ∧ (∀ j, j ∈ pre → P.unsign b j = Answer.refused) ∧
      P.unsign b k = Answer.raised ∧ tryKeys P b ks = Step.raised) := by
  induction ks with
  | nil => exact Or.inl ⟨rfl, fun j hm => absurd hm (List.not_mem_nil)⟩
  | cons k r ih =>
    cases hk : P.unsign b k with
    | text u =>
      exact Or.inr (Or.inl ⟨[], k, r, u, rfl, fun j hm => absurd hm (List.not_mem_nil), hk,
        by simp [tryKeys, hk]⟩)
    | raised =>
      exact Or.inr (Or.inr ⟨[], k, r, rfl, fun j hm => absurd hm (List.not_mem_nil), hk,
        by simp [tryKeys, hk]⟩)
    | refused =>
      have ht : tryKeys P b (k :: r) = tryKeys P b r := by simp [tryKeys, hk]
      rcases ih with ⟨h1, h2⟩ | ⟨pre, k', post, u, h1, h2, h3, h4⟩ | ⟨pre, k', post, h1, h2, h3, h4⟩
      · refine Or.inl ⟨ht.trans h1, ?_⟩
        intro j hm
        cases hm with
        | head => exact hk
        | tail _ hm => exact h2 j hm
      · refine Or.inr (Or.inl ⟨k :: pre, k', post, u, by simp [h1], ?_, h3, ht.trans h4⟩)
        intro j hm
        cases hm with
        | head => exact hk
        | tail _ hm => exact h2 j hm
      · refine Or.inr (Or.inr ⟨k :: pre, k', post, by simp [h1], ?_, h3, ht.trans h4⟩)
        intro j hm
        cases hm with
        | head => exact hk
        | tail _ hm => exact h2 j hm

theorem helps_prog (P : Params) (keys : Keys) (v : Val) :
    Helps P (keyList keys) v (signedCookie P keys v) := by
  cases v with
  | undef => exact Helps.notText Val.undef (fun s h => Val.noConfusion h)
  | other => exact Helps.notText Val.other (fun s h => Val.noConfusion h)
  | text s =>
    by_cases hp : s.take 2 = pfx
    · simp only [signedCookie, hp, ite_true]
      rcases tryKeys_cases P (s.drop 2) (keyList keys) with
        ⟨h1, h2⟩ | ⟨pre, k, post, u, h1, h2, h3, h4⟩ | ⟨pre, k, post, h1, h2, h3, h4⟩
      · rw [h1]; exact Helps.refused s hp h2
      · rw [h4]; exact Helps.unsigned s pre k post u hp h1 h2 h3
      · rw [h4]; exact Helps.raised s pre k post hp h1 h2 h3
    · simp only [signedCookie, hp, ite_false]
      exact Helps.plain s hp

theorem prog_helps {P : Params} {keys : Keys} {v : Val} {st : Step}
    (h : Helps P (keyList keys) v st) : signedCookie P keys v = st := by
  cases h with
  | notText v hv =>
    cases v with
    | text s => exact absurd rfl (hv s)
    | undef => rfl
    | other => rfl
  | plain s hp => simp [signedCookie, hp]
  | unsigned s pre k post u hp hks hpre hk =>
    simp only [signedCookie, hp, ite_true, hks]
    rw [tryKeys_skip P _ pre _ hpre]
    simp [tryKeys, hk]
  | refused s hp hall =>
    simp only [signedCookie, hp, ite_true]
    exact tryKeys_refused P _ _ hall
  | raised s pre k post hp hks hpre hk =>
    simp only [signedCookie, hp, ite_true, hks]
    rw [tryKeys_skip P _ pre _ hpre]
    simp [tryKeys, hk]

theorem differs_false_iff (v : Val) (d : Dec) : differs v d = false ↔ Same v d := by
  constructor
  · intro h
    cases v <;> cases d <;> simp [differs] at h
    · subst h; exact Same.plain _
    · subst h; exact Same.unsigned _
    · exact Same.undef
  · intro h
    cases h <;> simp [differs]

theorem walk_prog (P : Params) (keys : Keys) (obj : List (List Nat × Val)) :
    Walk P (keyList keys) obj (signedCookies P obj keys) := by
  induction obj with
  | nil => exact Walk.nil
  | cons e rest ih =>
    obtain ⟨n, v⟩ := e
    have hh := helps_prog P keys v
    cases hs : signedCookie P keys v with
    | raised =>
      rw [hs] at hh
      simp only [signedCookies, hs]
      exact Walk.raised n v rest hh
    | gives d =>
      rw [hs] at hh
      simp only [signedCookies, hs]
      cases hd : differs v d with
      | true =>
        have hns : ¬ Same v d := fun hm => by
          rw [(differs_false_iff v d).mpr hm] at hd; exact Bool.noConfusion hd
        simp only [ite_true]
        cases hr : signedCookies P rest keys with
        | returned sg lf =>
          rw [hr] at ih; exact Walk.move n v d rest sg lf hh hns ih
        | raised lf =>
          rw [hr] at ih; exact Walk.moveRaised n v d rest lf hh hns ih
      | false =>
        have hsm : Same v d := (differs_false_iff v d).mp hd
        simp only [Bool.false_eq_true, ite_false]
        cases hr : signedCookies P rest keys with
        | returned sg lf =>
          rw [hr] at ih; exact Walk.stay n v d rest sg lf hh hsm ih
        | raised lf =>
          rw [hr] at ih; exact Walk.stayRaised n v d rest lf hh hsm ih

theorem prog_walk {P : Params} {keys : Keys} {obj : List (List Nat × Val)} {o : Outcome}
    (h : Walk P (keyList keys) obj o) : signedCookies P obj keys = o := by
  induction h with
  | nil => rfl
  | stay n v d rest sg lf hh hs _ ih =>
    have hd : differs v d = false := (differs_false_iff v d).mpr hs
    simp [signedCookies, prog_helps hh, hd, ih, keep]
  | stayRaised n v d rest lf hh hs _ ih =>
    have hd : differs v d = false := (differs_false_iff v d).mpr hs
    simp [signedCookies, prog_helps hh, hd, ih, keep]
  | move n v d rest sg lf hh hs _ ih =>
    have hd : differs v d = true := by
      cases hx : differs v d with
      | true => rfl
      | false => exact absurd ((differs_false_iff v d).mp hx) hs
    simp [signedCookies, prog_helps hh, hd, ih, put]
  | moveRaised n v d rest lf hh hs _ ih =>
    have hd : differs v d = true := by
      cases hx : differs v d with
      | true => rfl
      | false => exact absurd ((differs_false_iff v d).mp hx) hs
    simp [signedCookies, prog_helps hh, hd, ih, put]
  | raised n v rest hh =>
    simp [signedCookies, prog_helps hh]

/-- The join: the program computes the Prop, for every object, second argument, outcome and check. -/
theorem signedCookies_iff (P : Params) (obj : List (List Nat × Val)) (keys : Keys) (o : Outcome) :
    signedCookies P obj keys = o ↔ SignsCookies P obj keys o := by
  constructor
  · intro h
    subst h
    exact ⟨keyList keys, keyList_read keys, walk_prog P keys obj⟩
  · intro ⟨ks, hk, hw⟩
    rw [← read_keyList hk] at hw
    exact prog_walk hw

/-! ## The program over answers that may be absent, tied to the program -/

theorem tryKeysAsked_sound (Q : Asks) (P : Params) (b : List Nat) (ks : List (List Nat)) (st : Step)
    (h : tryKeysAsked Q b ks = some st) (hA : Agrees Q P) : tryKeys P b ks = st := by
  induction ks generalizing st with
  | nil => simp [tryKeysAsked] at h; simp [tryKeys, h]
  | cons k r ih =>
    simp only [tryKeysAsked] at h
    split at h
    · simp at h
    · rename_i u hq
      simp [tryKeys, hA b k _ hq, ← Option.some.inj h]
    · rename_i hq
      simp only [tryKeys, hA b k _ hq]
      exact ih st h
    · rename_i hq
      simp [tryKeys, hA b k _ hq, ← Option.some.inj h]

theorem signedCookieAsked_sound (Q : Asks) (P : Params) (keys : Keys) (v : Val) (st : Step)
    (h : signedCookieAsked Q keys v = some st) (hA : Agrees Q P) : signedCookie P keys v = st := by
  cases v with
  | text s =>
    by_cases hp : s.take 2 = pfx
    · simp only [signedCookieAsked, hp, ite_true] at h
      simp only [signedCookie, hp, ite_true]
      exact tryKeysAsked_sound Q P _ _ st h hA
    · simp only [signedCookieAsked, hp, ite_false] at h
      simp [signedCookie, hp, ← Option.some.inj h]
  | undef => simp [signedCookieAsked] at h; simp [signedCookie, h]
  | other => simp [signedCookieAsked] at h; simp [signedCookie, h]

theorem signedCookiesAsked_sound (Q : Asks) (P : Params) (obj : List (List Nat × Val)) (keys : Keys)
    (o : Outcome) (h : signedCookiesAsked Q obj keys = some o) (hA : Agrees Q P) :
    signedCookies P obj keys = o := by
  induction obj generalizing o with
  | nil => simp [signedCookiesAsked] at h; simp [signedCookies, h]
  | cons e rest ih =>
    obtain ⟨n, v⟩ := e
    simp only [signedCookiesAsked] at h
    split at h
    · simp at h
    · rename_i hq
      simp [signedCookies, signedCookieAsked_sound Q P keys v _ hq hA, ← Option.some.inj h]
    · rename_i d hq
      simp only [signedCookies, signedCookieAsked_sound Q P keys v _ hq hA]
      split at h
      · rename_i hd
        split at h
        · simp at h
        · rename_i o' hr
          simp [hd, ih o' hr, ← Option.some.inj h]
      · rename_i hd
        split at h
        · simp at h
        · rename_i o' hr
          simp [hd, ih o' hr, ← Option.some.inj h]

theorem tryKeysAsked_total (P : Params) (b : List Nat) (ks : List (List Nat)) :
    tryKeysAsked P.asks b ks = some (tryKeys P b ks) := by
  induction ks with
  | nil => rfl
  | cons k r ih =>
    simp only [tryKeysAsked, tryKeys, Params.asks]
    cases P.unsign b k with
    | text u => rfl
    | refused => exact ih
    | raised => rfl

theorem signedCookieAsked_total (P : Params) (keys : Keys) (v : Val) :
    signedCookieAsked P.asks keys v = some (signedCookie P keys v) := by
  cases v with
  | text s =>
    by_cases hp : s.take 2 = pfx
    · simp only [signedCookieAsked, signedCookie, hp, ite_true]
      exact tryKeysAsked_total P _ _
    · simp [signedCookieAsked, signedCookie, hp]
  | undef => rfl
  | other => rfl

theorem signedCookiesAsked_total (P : Params) (obj : List (List Nat × Val)) (keys : Keys) :
    signedCookiesAsked P.asks obj keys = some (signedCookies P obj keys) := by
  induction obj with
  | nil => rfl
  | cons e rest ih =>
    obtain ⟨n, v⟩ := e
    simp only [signedCookiesAsked, signedCookies, signedCookieAsked_total P keys v]
    cases signedCookie P keys v with
    | raised => rfl
    | gives d =>
      simp only [ih]
      cases differs v d <;> rfl

-- a helper for signedCookiesRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    simp only [ask] at h
    by_cases hk : k' = k
    · simp only [hk, ite_true, Option.some.injEq] at h
      subst hk; subst h
      exact List.mem_cons_self ..
    · simp only [hk, ite_false] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem signedCookiesRun_sound (P : Params) (obj : List (List Nat × Val)) (keys : Keys)
    (unsign : List ((List Nat × List Nat) × Answer)) (o : Outcome)
    (h : signedCookiesRun obj keys unsign = some o) (hC : Covers unsign P) :
    signedCookies P obj keys = o := by
  refine signedCookiesAsked_sound _ P obj keys o h ?_
  intro b k a hq
  exact hC b k a (ask_mem unsign (b, k) a hq)

/-! ## The named theorems -/

theorem keep_returned {n : List Nat} {v : Val} {o : Outcome} {sg : List (List Nat × Dec)}
    {lf : List (List Nat × Val)} (h : keep n v o = Outcome.returned sg lf) :
    ∃ lf', o = Outcome.returned sg lf' ∧ lf = (n, v) :: lf' := by
  cases o with
  | returned sg' lf' => simp [keep] at h; exact ⟨lf', by simp [h.1], h.2.symm⟩
  | raised lf' => simp [keep] at h

theorem put_returned {n : List Nat} {d : Dec} {o : Outcome} {sg : List (List Nat × Dec)}
    {lf : List (List Nat × Val)} (h : put n d o = Outcome.returned sg lf) :
    ∃ sg', o = Outcome.returned sg' lf ∧ sg = (n, d) :: sg' := by
  cases o with
  | returned sg' lf' => simp [put] at h; exact ⟨sg', by simp [h.2], h.1.symm⟩
  | raised lf' => simp [put] at h

/-- What a returned call does at its first name: the rest returned, and the name stayed or moved. -/
theorem step_returned (P : Params) (n : List Nat) (v : Val) (rest : List (List Nat × Val)) (keys : Keys)
    (sg : List (List Nat × Dec)) (lf : List (List Nat × Val))
    (h : signedCookies P ((n, v) :: rest) keys = Outcome.returned sg lf) :
    ∃ d, signedCookie P keys v = Step.gives d ∧
      ((differs v d = false ∧ ∃ lf', signedCookies P rest keys = Outcome.returned sg lf' ∧ lf = (n, v) :: lf') ∨
       (differs v d = true ∧ ∃ sg', signedCookies P rest keys = Outcome.returned sg' lf ∧ sg = (n, d) :: sg')) := by
  simp only [signedCookies] at h
  cases hs : signedCookie P keys v with
  | raised => rw [hs] at h; exact Outcome.noConfusion h
  | gives d =>
    rw [hs] at h
    refine ⟨d, rfl, ?_⟩
    cases hd : differs v d with
    | true =>
      simp only [hd, ite_true] at h
      exact Or.inr ⟨rfl, put_returned h⟩
    | false =>
      simp only [hd, Bool.false_eq_true, ite_false] at h
      exact Or.inl ⟨rfl, keep_returned h⟩

/-- A string value without the prefix stays in the object, whatever the check answers. -/
theorem unprefixed_stays (P : Params) (obj : List (List Nat × Val)) (keys : Keys)
    (sg : List (List Nat × Dec)) (lf : List (List Nat × Val)) (n s : List Nat)
    (hm : (n, Val.text s) ∈ obj) (hp : s.take 2 ≠ pfx)
    (h : signedCookies P obj keys = Outcome.returned sg lf) : (n, Val.text s) ∈ lf := by
  induction obj generalizing sg lf with
  | nil => exact absurd hm List.not_mem_nil
  | cons e rest ih =>
    obtain ⟨n', v⟩ := e
    obtain ⟨d, hs, hc⟩ := step_returned P n' v rest keys sg lf h
    cases hm with
    | head =>
      have hd : d = Dec.plain s := by
        simp [signedCookie, hp] at hs; exact hs.symm
      subst hd
      rcases hc with ⟨_, lf', _, hl⟩ | ⟨hd, _⟩
      · rw [hl]; exact List.mem_cons_self ..
      · simp [differs] at hd
    | tail _ hm' =>
      rcases hc with ⟨_, lf', hr, hl⟩ | ⟨_, sg', hr, _⟩
      · rw [hl]; exact List.mem_cons_of_mem _ (ih sg lf' hm' hr)
      · exact ih sg' lf hm' hr

theorem signedCookie_plain {P : Params} {keys : Keys} {v : Val} {s : List Nat}
    (h : signedCookie P keys v = Step.gives (Dec.plain s)) : v = Val.text s := by
  cases v with
  | text t =>
    by_cases hp : t.take 2 = pfx
    · simp only [signedCookie, hp, ite_true] at h
      rcases tryKeys_cases P (t.drop 2) (keyList keys) with
        ⟨h1, _⟩ | ⟨_, _, _, _, _, _, _, h4⟩ | ⟨_, _, _, _, _, _, h4⟩
      · rw [h1] at h; simp at h
      · rw [h4] at h; simp at h
      · rw [h4] at h; simp at h
    · simp [signedCookie, hp] at h; rw [h]
  | undef => simp [signedCookie] at h
  | other => simp [signedCookie] at h

/-- A moved name never holds the value itself. -/
theorem plain_never_lands (P : Params) (obj : List (List Nat × Val)) (keys : Keys)
    (sg : List (List Nat × Dec)) (lf : List (List Nat × Val))
    (h : signedCookies P obj keys = Outcome.returned sg lf) : ∀ n s, (n, Dec.plain s) ∉ sg := by
  induction obj generalizing sg lf with
  | nil =>
    simp [signedCookies] at h
    intro n s hm; rw [h.1] at hm; exact List.not_mem_nil hm
  | cons e rest ih =>
    obtain ⟨n', v⟩ := e
    obtain ⟨d, hs, hc⟩ := step_returned P n' v rest keys sg lf h
    intro n s hm
    rcases hc with ⟨_, lf', hr, _⟩ | ⟨hd, sg', hr, hsg⟩
    · exact ih sg lf' hr n s hm
    · rw [hsg] at hm
      cases hm with
      | head =>
        have hv := signedCookie_plain hs
        subst hv
        simp [differs] at hd
      | tail _ hm' => exact ih sg' lf hr n s hm'

/-- A prefixed string value for which every key's answer is false lands in the returned object as false. -/
theorem refusal_lands (P : Params) (obj : List (List Nat × Val)) (keys : Keys)
    (sg : List (List Nat × Dec)) (lf : List (List Nat × Val)) (n s : List Nat)
    (hm : (n, Val.text s) ∈ obj) (hp : s.take 2 = pfx)
    (hr : ∀ k, k ∈ keyList keys → P.unsign (s.drop 2) k = Answer.refused)
    (h : signedCookies P obj keys = Outcome.returned sg lf) : (n, Dec.refused) ∈ sg := by
  induction obj generalizing sg lf with
  | nil => exact absurd hm List.not_mem_nil
  | cons e rest ih =>
    obtain ⟨n', v⟩ := e
    obtain ⟨d, hs, hc⟩ := step_returned P n' v rest keys sg lf h
    cases hm with
    | head =>
      have hd : d = Dec.refused := by
        simp only [signedCookie, hp, ite_true, tryKeys_refused P _ _ hr] at hs
        exact (Step.gives.inj hs).symm
      subst hd
      rcases hc with ⟨hd, _⟩ | ⟨_, sg', _, hsg⟩
      · simp [differs] at hd
      · rw [hsg]; exact List.mem_cons_self ..
    | tail _ hm' =>
      rcases hc with ⟨_, lf', hr', _⟩ | ⟨_, sg', hr', hsg⟩
      · exact ih sg lf' hm' hr'
      · rw [hsg]; exact List.mem_cons_of_mem _ (ih sg' lf hm' hr')

/-- A first key whose answer is a string decides the helper's answer, whatever the later keys would answer. -/
theorem first_key_wins (P : Params) (keys : Keys) (k : List Nat) (ks : List (List Nat)) (s u : List Nat)
    (hl : keyList keys = k :: ks) (hp : s.take 2 = pfx) (hk : P.unsign (s.drop 2) k = Answer.text u) :
    signedCookie P keys (Val.text s) = Step.gives (Dec.unsigned u) := by
  simp [signedCookie, hp, hl, tryKeys, hk]

end Assure.CookieParserSigned
