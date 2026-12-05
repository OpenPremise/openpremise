/-
M-COOKIESIG-UNSIGN: the npm package cookie-signature at 1.2.2, the function `unsign(input, key)` of its one
module `index.js`: when it returns a text, when it returns the boolean false, and what it throws otherwise.

A text is a list of naturals, its UTF-16 code units; bytes are a list of `UInt8`; a present key is a natural the
case chooses, which only names the key in the table of the HMAC chain. Three functions the surface hands a decision
to are parameters (`Params`): the HMAC chain of lines 19-22, `Buffer.from` on a text, and `crypto.timingSafeEqual`
on two byte sequences of equal count. The clause numbers are those of the node's statement (NOTES.md).
-/

namespace Assure.CookieSigUnsign

/-- The first argument, by its JavaScript kind. -/
inductive InputArg where
  | text (units : List Nat)   -- a primitive string, by its UTF-16 code units
  | notText                   -- any other kind: its typeof is not string
  deriving Repr, DecidableEq

/-- The key argument, by the one test the function makes of it. -/
inductive KeyArg where
  | absent                    -- null or undefined
  | present (index : Nat)     -- any other value: the index names it in the HMAC table and says nothing of it
  deriving Repr, DecidableEq

/-- What the HMAC chain did for a key and a text. -/
inductive Mac where
  | digest (text : List Nat)  -- it returned this digest text
  | threw                     -- one of its three calls threw
  deriving Repr, DecidableEq

/-- The parameters: total functions standing for what Node.js answers. -/
structure Params where
  mac   : Nat → List Nat → Mac             -- the HMAC chain for a present key's index and a text
  bytes : List Nat → List UInt8            -- Buffer.from on a text
  equal : List UInt8 → List UInt8 → Bool   -- crypto.timingSafeEqual on two byte sequences of equal count

/-- The parameters over answers that may be absent. -/
structure Asks where
  mac   : Nat → List Nat → Option Mac
  bytes : List Nat → Option (List UInt8)
  equal : List UInt8 → List UInt8 → Option Bool

/-- The outcome of one call. -/
inductive Outcome where
  | inputTypeError                -- clause 1
  | keyTypeError                  -- clause 2
  | macThrew                      -- clause 4
  | refused                       -- clauses 6 and 7: the boolean false
  | returned (value : List Nat)   -- clause 8: the cut text
  deriving Repr, DecidableEq

/-! ## Clauses 3 and 5 as relations -/

/-- Clause 3: v is the text before the last full stop (code unit 46) of the input, or, when the input holds no
    full stop, the input without its last code unit (the empty text for the empty input). -/
def IsCut (units v : List Nat) : Prop :=
  (∃ rest, units = v ++ 46 :: rest ∧ 46 ∉ rest) ∨
  (46 ∉ units ∧ ((units = [] ∧ v = []) ∨ ∃ u, units = v ++ [u]))

/-- Clause 5: s is the digest text d without its whole trailing run of the code unit 61. -/
def IsStripped (d s : List Nat) : Prop :=
  (∃ n, d = s ++ List.replicate n 61) ∧ ∀ t, s ≠ t ++ [61]

/-! ## The cut and the strip as list work (lines 39 and 23) -/

/-- The code units before the last full stop, where the list holds one; `none` where it holds none. One pass:
    the answer for the tail decides, and only where the tail holds no full stop is the head looked at. -/
def beforeLastDot : List Nat → Option (List Nat)
  | [] => none
  | x :: r =>
    match beforeLastDot r with
    | some p => some (x :: p)
    | none => if x = 46 then some [] else none

/-- Line 39: `input.slice(0, input.lastIndexOf('.'))`. Where `lastIndexOf` finds no full stop it gives minus one,
    and the slice then ends one code unit before the end. -/
def cut (units : List Nat) : List Nat :=
  match beforeLastDot units with
  | some p => p
  | none => units.dropLast

/-- Line 23: the digest text without its trailing run of the code unit 61. One pass: the answer for the tail
    decides, and only where it is empty (the tail was all 61s) is the head looked at. -/
def strip : List Nat → List Nat
  | [] => []
  | x :: r =>
    match strip r with
    | [] => if x = 61 then [] else [x]
    | y :: t => x :: y :: t

theorem beforeLastDot_none_not_mem (l : List Nat) (h : beforeLastDot l = none) : 46 ∉ l := by
  induction l with
  | nil => simp
  | cons x r ih =>
    rw [beforeLastDot] at h
    cases hr : beforeLastDot r with
    | some p => simp [hr] at h
    | none =>
      simp only [hr] at h
      have hx : x ≠ 46 := by
        intro hx
        simp [hx] at h
      have := ih hr
      simp only [List.mem_cons, not_or]
      exact ⟨fun e => hx e.symm, this⟩

theorem beforeLastDot_not_mem (l : List Nat) (h : 46 ∉ l) : beforeLastDot l = none := by
  induction l with
  | nil => rfl
  | cons x r ih =>
    simp only [List.mem_cons, not_or] at h
    rw [beforeLastDot, ih h.2]
    have hx : x ≠ 46 := fun e => h.1 e.symm
    simp [hx]

theorem beforeLastDot_some (l p : List Nat) (h : beforeLastDot l = some p) :
    ∃ rest, l = p ++ 46 :: rest ∧ 46 ∉ rest := by
  induction l generalizing p with
  | nil => simp [beforeLastDot] at h
  | cons x r ih =>
    rw [beforeLastDot] at h
    cases hr : beforeLastDot r with
    | some q =>
      simp only [hr, Option.some.injEq] at h
      obtain ⟨rest, h1, h2⟩ := ih q hr
      subst h
      exact ⟨rest, by simp [h1], h2⟩
    | none =>
      simp only [hr] at h
      have hn := beforeLastDot_none_not_mem r hr
      by_cases hx : x = 46
      · simp only [hx, ite_true, Option.some.injEq] at h
        subst h
        exact ⟨r, by simp [hx], hn⟩
      · simp [hx] at h

theorem beforeLastDot_append (p rest : List Nat) (h : 46 ∉ rest) :
    beforeLastDot (p ++ 46 :: rest) = some p := by
  induction p with
  | nil =>
    simp only [List.nil_append]
    rw [beforeLastDot, beforeLastDot_not_mem rest h]
    simp
  | cons x q ih =>
    simp only [List.cons_append]
    rw [beforeLastDot, ih]

/-- The cut agrees with clause 3. -/
theorem cut_iff (units v : List Nat) : cut units = v ↔ IsCut units v := by
  constructor
  · intro h
    unfold cut at h
    cases hb : beforeLastDot units with
    | some p =>
      simp only [hb] at h
      subst h
      exact Or.inl (beforeLastDot_some units p hb)
    | none =>
      simp only [hb] at h
      subst h
      have hn := beforeLastDot_none_not_mem units hb
      refine Or.inr ⟨hn, ?_⟩
      cases units with
      | nil => exact Or.inl ⟨rfl, rfl⟩
      | cons x r =>
        refine Or.inr ⟨(x :: r).getLast (by simp), ?_⟩
        exact (List.dropLast_concat_getLast (by simp)).symm
  · intro h
    unfold cut
    rcases h with ⟨rest, h1, h2⟩ | ⟨hn, ⟨h1, h2⟩ | ⟨u, h1⟩⟩
    · rw [h1, beforeLastDot_append v rest h2]
    · subst h1
      subst h2
      rfl
    · rw [beforeLastDot_not_mem units hn, h1]
      simp

theorem strip_decomp (d : List Nat) : ∃ n, d = strip d ++ List.replicate n 61 := by
  induction d with
  | nil => exact ⟨0, rfl⟩
  | cons x r ih =>
    obtain ⟨n, hn⟩ := ih
    rw [strip]
    cases hr : strip r with
    | nil =>
      rw [hr] at hn
      by_cases hx : x = 61
      · exact ⟨n + 1, by simp [hx, hn, List.replicate_succ]⟩
      · exact ⟨n, by simp [hx, hn]⟩
    | cons y t =>
      rw [hr] at hn
      exact ⟨n, by simp [hn]⟩

theorem strip_no_trail (d : List Nat) : ∀ t, strip d ≠ t ++ [61] := by
  induction d with
  | nil => intro t h; simp [strip] at h
  | cons x r ih =>
    intro t h
    rw [strip] at h
    cases hr : strip r with
    | nil =>
      simp only [hr] at h
      by_cases hx : x = 61
      · simp [hx] at h
      · simp only [hx, ite_false] at h
        cases t with
        | nil =>
          simp only [List.nil_append, List.cons.injEq] at h
          exact hx h.1
        | cons a t' => simp at h
    | cons y t' =>
      simp only [hr] at h
      cases t with
      | nil => simp at h
      | cons a t'' =>
        simp only [List.cons_append, List.cons.injEq] at h
        exact ih t'' (hr.trans h.2)

theorem strip_snoc (l : List Nat) : strip (l ++ [61]) = strip l := by
  induction l with
  | nil => simp [strip]
  | cons x r ih =>
    simp only [List.cons_append]
    rw [strip, strip, ih]

theorem strip_replicate (s : List Nat) (n : Nat) : strip (s ++ List.replicate n 61) = strip s := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [List.replicate_succ', ← List.append_assoc, strip_snoc, ih]

theorem strip_self (s : List Nat) (h : ∀ t, s ≠ t ++ [61]) : strip s = s := by
  induction s with
  | nil => rfl
  | cons x r ih =>
    cases r with
    | nil =>
      have hx : x ≠ 61 := by
        intro hx
        exact h [] (by simp [hx])
      simp [strip, hx]
    | cons y t =>
      have hr : ∀ t', y :: t ≠ t' ++ [61] := by
        intro t' e
        exact h (x :: t') (by simp [e])
      rw [strip, ih hr]

/-- The strip agrees with clause 5. -/
theorem strip_iff (d s : List Nat) : strip d = s ↔ IsStripped d s := by
  constructor
  · intro h
    subst h
    exact ⟨strip_decomp d, strip_no_trail d⟩
  · rintro ⟨⟨n, hn⟩, ht⟩
    rw [hn, strip_replicate, strip_self s ht]

/-! ## The Prop -/

/-- The behaviour, clause by clause: one constructor for each exit, carrying that exit's own test and the passing
    of every earlier test, in the statement's order. -/
inductive Unsigns (P : Params) (input : InputArg) (key : KeyArg) : Outcome → Prop where
  /-- Clause 1: the first argument is not a text; the key argument is not read. -/
  | notText (h1 : input = InputArg.notText) : Unsigns P input key Outcome.inputTypeError
  /-- Clauses 1 and 2: a text, and the key argument is null or undefined; nothing is called. -/
  | keyAbsent (units : List Nat) (h1 : input = InputArg.text units) (h2 : key = KeyArg.absent) :
      Unsigns P input key Outcome.keyTypeError
  /-- Clauses 1 to 4: a text, a present key, the cut of clause 3, and the chain throws. -/
  | chainThrew (units v : List Nat) (k : Nat) (h1 : input = InputArg.text units) (h2 : key = KeyArg.present k)
      (h3 : IsCut units v) (h4 : P.mac k v = Mac.threw) : Unsigns P input key Outcome.macThrew
  /-- Clauses 1 to 6: the chain returns a digest text, the expected text is the cut, a full stop and the
      stripped digest, and the two byte counts differ: the boolean false. -/
  | countDiffers (units v d s : List Nat) (k : Nat) (h1 : input = InputArg.text units)
      (h2 : key = KeyArg.present k) (h3 : IsCut units v) (h4 : P.mac k v = Mac.digest d) (h5 : IsStripped d s)
      (h6 : (P.bytes (v ++ 46 :: s)).length ≠ (P.bytes units).length) : Unsigns P input key Outcome.refused
  /-- Clauses 1 to 7: the counts are equal and the comparison, expected bytes first, answers false. -/
  | compareFalse (units v d s : List Nat) (k : Nat) (h1 : input = InputArg.text units)
      (h2 : key = KeyArg.present k) (h3 : IsCut units v) (h4 : P.mac k v = Mac.digest d) (h5 : IsStripped d s)
      (h6 : (P.bytes (v ++ 46 :: s)).length = (P.bytes units).length)
      (h7 : P.equal (P.bytes (v ++ 46 :: s)) (P.bytes units) = false) : Unsigns P input key Outcome.refused
  /-- Clauses 1 to 8: the counts are equal and the comparison answers true: the cut text is returned. -/
  | accepted (units v d s : List Nat) (k : Nat) (h1 : input = InputArg.text units)
      (h2 : key = KeyArg.present k) (h3 : IsCut units v) (h4 : P.mac k v = Mac.digest d) (h5 : IsStripped d s)
      (h6 : (P.bytes (v ++ 46 :: s)).length = (P.bytes units).length)
      (h8 : P.equal (P.bytes (v ++ 46 :: s)) (P.bytes units) = true) : Unsigns P input key (Outcome.returned v)

/-! ## The program -/

/-- Lines 37-46, with lines 19-23 of `sign` in the place of the call at line 40. -/
def unsign (P : Params) (input : InputArg) (key : KeyArg) : Outcome :=
  match input with
  | InputArg.notText => Outcome.inputTypeError                    -- line 37
  | InputArg.text units =>
    match key with
    | KeyArg.absent => Outcome.keyTypeError                       -- line 38
    | KeyArg.present k =>
      let tentative := cut units                                  -- line 39
      match P.mac k tentative with                                -- lines 40 and 19-22
      | Mac.threw => Outcome.macThrew
      | Mac.digest d =>
        let expectedBuffer := P.bytes (tentative ++ 46 :: strip d)  -- lines 19, 23 and 41
        let inputBuffer := P.bytes units                          -- line 42
        if expectedBuffer.length = inputBuffer.length then        -- line 44; the right side of && only after it
          if P.equal expectedBuffer inputBuffer then              -- line 45
            Outcome.returned tentative                            -- line 46
          else Outcome.refused
        else Outcome.refused

variable (P : Params) (Q : Asks) (input : InputArg) (key : KeyArg)

/-- The join: the program computes the Prop, for every input, key and parameters. -/
theorem unsign_iff (o : Outcome) : unsign P input key = o ↔ Unsigns P input key o := by
  constructor
  · intro h
    subst h
    cases input with
    | notText => exact Unsigns.notText rfl
    | text units =>
      cases key with
      | absent => exact Unsigns.keyAbsent units rfl rfl
      | present k =>
        have hc : IsCut units (cut units) := (cut_iff units (cut units)).mp rfl
        cases hm : P.mac k (cut units) with
        | threw =>
          simp only [unsign, hm]
          exact Unsigns.chainThrew units (cut units) k rfl rfl hc hm
        | digest d =>
          have hs : IsStripped d (strip d) := (strip_iff d (strip d)).mp rfl
          simp only [unsign, hm]
          by_cases hl : (P.bytes (cut units ++ 46 :: strip d)).length = (P.bytes units).length
          · cases he : P.equal (P.bytes (cut units ++ 46 :: strip d)) (P.bytes units) with
            | true =>
              simp only [hl, ite_true]
              exact Unsigns.accepted units (cut units) d (strip d) k rfl rfl hc hm hs hl he
            | false =>
              simp only [hl, ite_true]
              exact Unsigns.compareFalse units (cut units) d (strip d) k rfl rfl hc hm hs hl he
          · simp only [hl, ite_false]
            exact Unsigns.countDiffers units (cut units) d (strip d) k rfl rfl hc hm hs hl
  · intro h
    cases h with
    | notText h1 => subst h1; rfl
    | keyAbsent units h1 h2 => subst h1; subst h2; rfl
    | chainThrew units v k h1 h2 h3 h4 =>
      subst h1; subst h2
      rw [← (cut_iff units v).mpr h3] at h4
      simp [unsign, h4]
    | countDiffers units v d s k h1 h2 h3 h4 h5 h6 =>
      subst h1; subst h2
      have hv := (cut_iff units v).mpr h3
      have hs := (strip_iff d s).mpr h5
      subst hv; subst hs
      simp [unsign, h4, h6]
    | compareFalse units v d s k h1 h2 h3 h4 h5 h6 h7 =>
      subst h1; subst h2
      have hv := (cut_iff units v).mpr h3
      have hs := (strip_iff d s).mpr h5
      subst hv; subst hs
      simp [unsign, h4, h6, h7]
    | accepted units v d s k h1 h2 h3 h4 h5 h6 h8 =>
      subst h1; subst h2
      have hv := (cut_iff units v).mpr h3
      have hs := (strip_iff d s).mpr h5
      subst hv; subst hs
      simp [unsign, h4, h6, h8]

/-! ## The interface for the conformance run -/

/-- The program over answers that may be absent: the same control flow, the same reads in the same order; an
    absent answer read ends the run with no outcome. -/
def unsignAsked (Q : Asks) (input : InputArg) (key : KeyArg) : Option Outcome :=
  match input with
  | InputArg.notText => some Outcome.inputTypeError
  | InputArg.text units =>
    match key with
    | KeyArg.absent => some Outcome.keyTypeError
    | KeyArg.present k =>
      let tentative := cut units
      match Q.mac k tentative with
      | none => none
      | some Mac.threw => some Outcome.macThrew
      | some (Mac.digest d) =>
        match Q.bytes (tentative ++ 46 :: strip d) with
        | none => none
        | some expectedBuffer =>
          match Q.bytes units with
          | none => none
          | some inputBuffer =>
            if expectedBuffer.length = inputBuffer.length then
              match Q.equal expectedBuffer inputBuffer with
              | none => none
              | some true => some (Outcome.returned tentative)
              | some false => some Outcome.refused
            else some Outcome.refused

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ k t a, Q.mac k t = some a → P.mac k t = a) ∧ (∀ t a, Q.bytes t = some a → P.bytes t = a) ∧
  (∀ x y a, Q.equal x y = some a → P.equal x y = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { mac := fun k t => some (P.mac k t), bytes := fun t => some (P.bytes t),
    equal := fun x y => some (P.equal x y) }

theorem unsignAsked_sound (o : Outcome) (h : unsignAsked Q input key = some o) (hA : Agrees Q P) :
    unsign P input key = o := by
  obtain ⟨hmac, hbytes, hequal⟩ := hA
  unfold unsignAsked at h
  unfold unsign
  split at h
  · simp only [Option.some.injEq] at h; exact h
  · split at h
    · simp only [Option.some.injEq] at h; exact h
    · rename_i k
      simp only at h ⊢
      split at h
      · exact absurd h (by simp)
      · rename_i hm
        rw [hmac _ _ _ hm]
        simp only [Option.some.injEq] at h; exact h
      · rename_i d hm
        rw [hmac _ _ _ hm]
        simp only
        split at h
        · exact absurd h (by simp)
        · rename_i e he
          rw [hbytes _ _ he]
          split at h
          · exact absurd h (by simp)
          · rename_i b hb
            rw [hbytes _ _ hb]
            split at h
            · rename_i hl
              simp only [hl, ite_true]
              split at h
              · exact absurd h (by simp)
              · rename_i hq
                rw [hequal _ _ _ hq]
                simp only [Option.some.injEq] at h
                simp [h]
              · rename_i hq
                rw [hequal _ _ _ hq]
                simp only [Option.some.injEq] at h
                simp [h]
            · rename_i hl
              simp only [hl, ite_false]
              simp only [Option.some.injEq] at h; exact h

theorem unsignAsked_total : unsignAsked P.asks input key = some (unsign P input key) := by
  unfold unsignAsked unsign Params.asks
  cases input with
  | notText => rfl
  | text units =>
    cases key with
    | absent => rfl
    | present k =>
      simp only
      cases hm : P.mac k (cut units) with
      | threw => rfl
      | digest d =>
        simp only
        by_cases hl : (P.bytes (cut units ++ 46 :: strip d)).length = (P.bytes units).length
        · cases he : P.equal (P.bytes (cut units ++ 46 :: strip d)) (P.bytes units) with
          | true => simp [hl]
          | false => simp [hl]
        · simp [hl]

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- An answer the lookup gives is a row of the table. -/
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    by_cases hk : k' = k
    · simp only [ask, hk, ite_true, Option.some.injEq] at h
      subst hk; subst h
      exact List.mem_cons_self
    · simp only [ask, hk, ite_false] at h
      exact List.mem_cons_of_mem _ (ih h)

/-- The entry point: the program over the run's three tables. -/
def unsignRun (input : InputArg) (key : KeyArg) (mac : List ((Nat × List Nat) × Mac))
    (bytes : List (List Nat × List UInt8)) (equal : List ((List UInt8 × List UInt8) × Bool)) : Option Outcome :=
  unsignAsked { mac := fun k t => ask mac (k, t), bytes := ask bytes, equal := fun x y => ask equal (x, y) } input key

/-- P gives each row's answer. -/
def Covers (mac : List ((Nat × List Nat) × Mac)) (bytes : List (List Nat × List UInt8))
    (equal : List ((List UInt8 × List UInt8) × Bool)) (P : Params) : Prop :=
  (∀ k t a, ((k, t), a) ∈ mac → P.mac k t = a) ∧ (∀ t a, (t, a) ∈ bytes → P.bytes t = a) ∧
  (∀ x y a, ((x, y), a) ∈ equal → P.equal x y = a)

theorem unsignRun_sound (mac : List ((Nat × List Nat) × Mac)) (bytes : List (List Nat × List UInt8))
    (equal : List ((List UInt8 × List UInt8) × Bool)) (o : Outcome)
    (h : unsignRun input key mac bytes equal = some o) (hC : Covers mac bytes equal P) :
    unsign P input key = o := by
  obtain ⟨hm, hb, he⟩ := hC
  refine unsignAsked_sound P _ input key o h ⟨?_, ?_, ?_⟩
  · intro k t a ha
    exact hm k t a (ask_mem mac (k, t) a ha)
  · intro t a ha
    exact hb t a (ask_mem bytes t a ha)
  · intro x y a ha
    exact he x y a (ask_mem equal (x, y) a ha)

/-! ## The domain -/

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A text is at most 4096 code units, each below 65536; a present key's index is
    below 256. An input that is not a text and an absent key are not bounded. -/
def inDomain (input : InputArg) (key : KeyArg) : Bool :=
  (match input with
   | InputArg.text units => decide (units.length ≤ 4096) && units.all (fun u => decide (u < 65536))
   | InputArg.notText => true) &&
  (match key with
   | KeyArg.absent => true
   | KeyArg.present k => decide (k < 256))

/-! ## Theorems beside the join -/

/-- A returned text is the cut of the input (clauses 3 and 8). -/
theorem returned_is_cut (v : List Nat) (h : unsign P input key = Outcome.returned v) :
    ∃ units, input = InputArg.text units ∧ IsCut units v := by
  have hu := (unsign_iff P input key _).mp h
  cases hu with
  | accepted units _ _ _ _ h1 _ h3 _ _ _ _ => exact ⟨units, h1, h3⟩

/-- When the two byte counts differ the result is the boolean false, and the comparison is not asked
    (clause 6): it holds with a comparison that answers nothing. -/
theorem count_mismatch_refused (units v d s : List Nat) (k : Nat) (e b : List UInt8)
    (hv : IsCut units v) (hm : Q.mac k v = some (Mac.digest d)) (hs : IsStripped d s)
    (he : Q.bytes (v ++ 46 :: s) = some e) (hb : Q.bytes units = some b) (hne : e.length ≠ b.length) :
    unsignAsked { Q with equal := fun _ _ => none } (InputArg.text units) (KeyArg.present k)
      = some Outcome.refused := by
  have hv' := (cut_iff units v).mpr hv
  have hs' := (strip_iff d s).mpr hs
  subst hv'; subst hs'
  simp [unsignAsked, hm, he, hb, hne]

/-- Under a comparison that answers true only on equal sequences, a returned text means the input's bytes are
    the bytes of that text, a full stop and the stripped digest text the chain gives for it under that key. -/
theorem accepted_bytes_signed (units v : List Nat)
    (heq : ∀ x y, x.length = y.length → P.equal x y = true → x = y)
    (h : unsign P (InputArg.text units) key = Outcome.returned v) :
    ∃ k d s, key = KeyArg.present k ∧ P.mac k v = Mac.digest d ∧ IsStripped d s ∧
      P.bytes (v ++ 46 :: s) = P.bytes units := by
  have hu := (unsign_iff P _ key _).mp h
  cases hu with
  | accepted units' _ d s k h1 h2 _ h4 h5 h6 h8 =>
    simp only [InputArg.text.injEq] at h1
    subst h1
    exact ⟨k, d, s, h2, h4, h5, heq _ _ h6 h8⟩

/-- Under, besides, a `Buffer.from` that gives no other text the input's bytes, the input is exactly the
    returned text, a full stop and the stripped digest text. -/
theorem accepted_is_signed (units v : List Nat)
    (hinj : ∀ t, P.bytes t = P.bytes units → t = units)
    (heq : ∀ x y, x.length = y.length → P.equal x y = true → x = y)
    (h : unsign P (InputArg.text units) key = Outcome.returned v) :
    ∃ k d s, key = KeyArg.present k ∧ P.mac k v = Mac.digest d ∧ IsStripped d s ∧ units = v ++ 46 :: s := by
  obtain ⟨k, d, s, h1, h2, h3, h4⟩ := accepted_bytes_signed P key units v heq h
  exact ⟨k, d, s, h1, h2, h3, (hinj _ h4).symm⟩

/-- The converse, for a digest text whose stripped form holds no full stop, under a comparison that answers
    true on a sequence and itself. -/
theorem signed_is_accepted (v d s : List Nat) (k : Nat) (hm : P.mac k v = Mac.digest d) (hs : IsStripped d s)
    (hdot : 46 ∉ s) (hrefl : ∀ x, P.equal x x = true) :
    unsign P (InputArg.text (v ++ 46 :: s)) (KeyArg.present k) = Outcome.returned v := by
  have hc : cut (v ++ 46 :: s) = v := (cut_iff _ v).mpr (Or.inl ⟨s, rfl, hdot⟩)
  have hs' := (strip_iff d s).mpr hs
  simp [unsign, hc, hm, hs', hrefl]

end Assure.CookieSigUnsign
