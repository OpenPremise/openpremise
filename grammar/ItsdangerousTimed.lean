import grammar.ItsdangerousUnsign

/-!
M-ITSDANGEROUS-TIMED: itsdangerous 2.2.0 `TimestampSigner.unsign`, the accepting side.

When the timed signer returns a value and what it raises otherwise: what it does with the parent signer's answer,
the split of the timestamp field from the value, what it does with the decoded field, the two age tests, and what
it does with the answer of the conversion of the timestamp to a datetime. The parent call, the decode of the
field, the clock and the conversion are parameters. Sources and lines:
premises/nodes/M-ITSDANGEROUS-TIMED/CITATION.json.
-/

namespace Assure.ItsdangerousTimed

open Assure.ItsdangerousUnsign (IsLastSplit splitLast splitLast_iff occurs occurs_iff occursIn alphabet)

/-! ## Types -/

/-- What the parent call did. -/
inductive Parent where
  | returned (v : List UInt8)                 -- it returned v
  | refused (payload : Option (List UInt8))   -- it raised BadSignature or a subclass, carrying this payload
  | raised                                    -- it raised anything else
  deriving Repr, DecidableEq

/-- What the conversion of a timestamp to a datetime did. -/
inductive Conv where
  | ok        -- it returned a datetime
  | refused   -- it raised ValueError, OSError or OverflowError, or a subclass of one of them
  | other     -- it raised anything else
  deriving Repr, DecidableEq

/-- The four functions the call hands a decision to, each a total function. -/
structure Params where
  parent : List UInt8 → Parent        -- the parent call on the signed value
  decode : List UInt8 → Option Nat    -- the timestamp field decoded; none when decoding raised
  now    : Int                        -- the one clock reading
  conv   : Nat → Conv                 -- the conversion of a timestamp

/-- The same four, each answer possibly absent. -/
structure Asks where
  parent : List UInt8 → Option Parent
  decode : List UInt8 → Option (Option Nat)
  now    : Option Int
  conv   : Nat → Option Conv

/-- The outcomes of the call, one constructor for each exit but the conversion's raise, which has one for four. -/
inductive Outcome where
  | parentRaised                                                          -- clause 1
  | parentRefusal (payload : Option (List UInt8))                         -- clause 3: the kept refusal, raised again, with its own payload
  | timestampMissing (payload : List UInt8)                               -- clause 3
  | malformedAfterRefusal (payload : List UInt8)                          -- clause 5
  | refusedWithMessage (payload : List UInt8) (dateSigned : Option Nat)   -- clause 6: the timestamp whose datetime is carried
  | malformed (payload : List UInt8)                                      -- clause 7
  | expiredOver (payload : List UInt8) (age maxAge : Int) (ts : Nat)      -- clause 8
  | expiredNegative (payload : List UInt8) (age : Int) (ts : Nat)         -- clause 9
  | conversionRaised                                                      -- clause 11
  | returned (value : List UInt8)                                         -- clause 10
  | returnedWithTime (value : List UInt8) (ts : Nat)                      -- clause 10
  deriving Repr, DecidableEq

/-! ## The Prop, written from the statement -/

/-- Clause 2: the working value under a kept refusal is its payload, or the empty bytes when the payload is
    None or empty (both read as the empty list here). -/
def refusalWorking (p : Option (List UInt8)) : List UInt8 :=
  match p with
  | none => []
  | some b => b

/-- The statement as a relation on outcomes: fifteen cases for the fourteen exits (one exit has two), each carrying
    its own test and the passing of every earlier test. The working value is the parent's result (clause 2), or `refusalWorking` of the kept
    refusal's payload. -/
inductive Unsigns (P : Params) (sep signed : List UInt8) (maxAge : Option Int) (withTime : Bool) : Outcome → Prop
  /-- Clause 1: the parent call raised an exception that is no instance of BadSignature. -/
  | parentRaised (h1 : P.parent signed = Parent.raised) :
      Unsigns P sep signed maxAge withTime Outcome.parentRaised
  /-- Clauses 2 and 3: a kept refusal, and the separator does not occur in the working value: the refusal is
      raised again. -/
  | refusalAgain (p : Option (List UInt8)) (h2 : P.parent signed = Parent.refused p)
      (h3 : ¬ sep <:+: refusalWorking p) :
      Unsigns P sep signed maxAge withTime (Outcome.parentRefusal p)
  /-- Clauses 2 and 3: no kept refusal, and the separator does not occur in the working value. -/
  | missing (w : List UInt8) (h2 : P.parent signed = Parent.returned w) (h3 : ¬ sep <:+: w) :
      Unsigns P sep signed maxAge withTime (Outcome.timestampMissing w)
  /-- Clauses 2, 4 and 5: a kept refusal, the split at the last separator, a known timestamp whose conversion
      raises one of the three classes. -/
  | malformedAfterRefusal (p : Option (List UInt8)) (value field : List UInt8) (t : Nat)
      (h2 : P.parent signed = Parent.refused p) (h4 : IsLastSplit sep (refusalWorking p) value field)
      (h4d : P.decode field = some t) (h5 : P.conv t = Conv.refused) :
      Unsigns P sep signed maxAge withTime (Outcome.malformedAfterRefusal value)
  /-- Clause 11, in the place of clauses 5 and 6: a kept refusal, a known timestamp, and a conversion that raises
      an exception outside the three classes of clause 5. -/
  | otherAfterRefusal (p : Option (List UInt8)) (value field : List UInt8) (t : Nat)
      (h2 : P.parent signed = Parent.refused p) (h4 : IsLastSplit sep (refusalWorking p) value field)
      (h4d : P.decode field = some t) (h11 : P.conv t = Conv.other) :
      Unsigns P sep signed maxAge withTime Outcome.conversionRaised
  /-- Clause 6, first shape: a kept refusal and an unknown timestamp. -/
  | refusedUnknown (p : Option (List UInt8)) (value field : List UInt8)
      (h2 : P.parent signed = Parent.refused p) (h4 : IsLastSplit sep (refusalWorking p) value field)
      (h6 : P.decode field = none) :
      Unsigns P sep signed maxAge withTime (Outcome.refusedWithMessage value none)
  /-- Clause 6, second shape: a kept refusal and a known timestamp whose conversion returns. -/
  | refusedConverted (p : Option (List UInt8)) (value field : List UInt8) (t : Nat)
      (h2 : P.parent signed = Parent.refused p) (h4 : IsLastSplit sep (refusalWorking p) value field)
      (h4d : P.decode field = some t) (h6 : P.conv t = Conv.ok) :
      Unsigns P sep signed maxAge withTime (Outcome.refusedWithMessage value (some t))
  /-- Clause 7: no kept refusal and an unknown timestamp. -/
  | malformed (w value field : List UInt8) (h2 : P.parent signed = Parent.returned w)
      (h4 : IsLastSplit sep w value field) (h7 : P.decode field = none) :
      Unsigns P sep signed maxAge withTime (Outcome.malformed value)
  /-- Clause 8: no kept refusal, a known timestamp, a max_age, an age above it, and a conversion that
      returns. -/
  | expiredOver (w value field : List UInt8) (t : Nat) (m : Int) (h2 : P.parent signed = Parent.returned w)
      (h4 : IsLastSplit sep w value field) (h4d : P.decode field = some t) (h8m : maxAge = some m)
      (h8 : P.now - (t : Int) > m) (h8c : P.conv t = Conv.ok) :
      Unsigns P sep signed maxAge withTime (Outcome.expiredOver value (P.now - (t : Int)) m t)
  /-- Clause 11, in the place of clause 8: as clause 8, but the conversion raises, whatever the class. -/
  | overConvRaised (w value field : List UInt8) (t : Nat) (m : Int) (h2 : P.parent signed = Parent.returned w)
      (h4 : IsLastSplit sep w value field) (h4d : P.decode field = some t) (h8m : maxAge = some m)
      (h8 : P.now - (t : Int) > m) (h11 : P.conv t ≠ Conv.ok) :
      Unsigns P sep signed maxAge withTime Outcome.conversionRaised
  /-- Clause 9: as clause 8 up to the first age test, which fails; the age is below zero and the conversion
      returns. -/
  | expiredNegative (w value field : List UInt8) (t : Nat) (m : Int) (h2 : P.parent signed = Parent.returned w)
      (h4 : IsLastSplit sep w value field) (h4d : P.decode field = some t) (h8m : maxAge = some m)
      (h8 : ¬ P.now - (t : Int) > m) (h9 : P.now - (t : Int) < 0) (h9c : P.conv t = Conv.ok) :
      Unsigns P sep signed maxAge withTime (Outcome.expiredNegative value (P.now - (t : Int)) t)
  /-- Clause 11, in the place of clause 9: as clause 9, but the conversion raises, whatever the class. -/
  | negativeConvRaised (w value field : List UInt8) (t : Nat) (m : Int)
      (h2 : P.parent signed = Parent.returned w)
      (h4 : IsLastSplit sep w value field) (h4d : P.decode field = some t) (h8m : maxAge = some m)
      (h8 : ¬ P.now - (t : Int) > m) (h9 : P.now - (t : Int) < 0) (h11 : P.conv t ≠ Conv.ok) :
      Unsigns P sep signed maxAge withTime Outcome.conversionRaised
  /-- Clause 10, the flag false: no kept refusal, a known timestamp, both age tests passed where a max_age is
      given; the value is returned and the conversion is not asked. -/
  | returned (w value field : List UInt8) (t : Nat) (h2 : P.parent signed = Parent.returned w)
      (h4 : IsLastSplit sep w value field) (h4d : P.decode field = some t)
      (hage : ∀ m, maxAge = some m → ¬ P.now - (t : Int) > m ∧ ¬ P.now - (t : Int) < 0)
      (h10 : withTime = false) :
      Unsigns P sep signed maxAge withTime (Outcome.returned value)
  /-- Clause 10, the flag true and a conversion that returns: the pair is returned. -/
  | returnedWithTime (w value field : List UInt8) (t : Nat) (h2 : P.parent signed = Parent.returned w)
      (h4 : IsLastSplit sep w value field) (h4d : P.decode field = some t)
      (hage : ∀ m, maxAge = some m → ¬ P.now - (t : Int) > m ∧ ¬ P.now - (t : Int) < 0)
      (h10 : withTime = true) (h10c : P.conv t = Conv.ok) :
      Unsigns P sep signed maxAge withTime (Outcome.returnedWithTime value t)
  /-- Clause 11, in the place of clause 10 with the flag true: the conversion raises, whatever the class. -/
  | returnConvRaised (w value field : List UInt8) (t : Nat) (h2 : P.parent signed = Parent.returned w)
      (h4 : IsLastSplit sep w value field) (h4d : P.decode field = some t)
      (hage : ∀ m, maxAge = some m → ¬ P.now - (t : Int) > m ∧ ¬ P.now - (t : Int) < 0)
      (h10 : withTime = true) (h11 : P.conv t ≠ Conv.ok) :
      Unsigns P sep signed maxAge withTime Outcome.conversionRaised

/-! ## The program, written from timed.py lines 88-158 -/

/-- Lines 102-106: the separator is not in the result; a kept refusal is raised again, else timestamp missing. -/
def noSepExit (sigError : Option (Option (List UInt8))) (result : List UInt8) : Outcome :=
  match sigError with
  | some p => Outcome.parentRefusal p
  | none => Outcome.timestampMissing result

/-- Lines 155-158. -/
def finish (P : Params) (withTime : Bool) (value : List UInt8) (ts : Nat) : Outcome :=
  if withTime then
    match P.conv ts with
    | Conv.ok => Outcome.returnedWithTime value ts
    | _ => Outcome.conversionRaised
  else Outcome.returned value

/-- Lines 95-158, after the parent call: `sigError` is the kept refusal's payload, `result` the working value. -/
def afterParent (P : Params) (sep : List UInt8) (maxAge : Option Int) (withTime : Bool)
    (sigError : Option (Option (List UInt8))) (result : List UInt8) : Outcome :=
  if occurs sep result then
    match splitLast sep result with
    | none => noSepExit sigError result
    | some (value, tsBytes) =>
      let tsInt := P.decode tsBytes
      match sigError with
      | some _ =>
        match tsInt with
        | some ts =>
          match P.conv ts with
          | Conv.ok => Outcome.refusedWithMessage value (some ts)
          | Conv.refused => Outcome.malformedAfterRefusal value
          | Conv.other => Outcome.conversionRaised
        | none => Outcome.refusedWithMessage value none
      | none =>
        match tsInt with
        | none => Outcome.malformed value
        | some ts =>
          match maxAge with
          | some m =>
            let age := P.now - (ts : Int)
            if age > m then
              match P.conv ts with
              | Conv.ok => Outcome.expiredOver value age m ts
              | _ => Outcome.conversionRaised
            else if age < 0 then
              match P.conv ts with
              | Conv.ok => Outcome.expiredNegative value age ts
              | _ => Outcome.conversionRaised
            else finish P withTime value ts
          | none => finish P withTime value ts
  else noSepExit sigError result

/-- The call: the parent call first (lines 88-93), then the rest. -/
def unsign (P : Params) (sep signed : List UInt8) (maxAge : Option Int) (withTime : Bool) : Outcome :=
  match P.parent signed with
  | Parent.raised => Outcome.parentRaised
  | Parent.returned result => afterParent P sep maxAge withTime none result
  | Parent.refused payload =>
    afterParent P sep maxAge withTime (some payload)
      (match payload with
       | some b => b
       | none => [])

/-! ## The program over answers that may be absent -/

/-- Lines 155-158, each answer possibly absent. -/
def finishAsked (Q : Asks) (withTime : Bool) (value : List UInt8) (ts : Nat) : Option Outcome :=
  if withTime then
    match Q.conv ts with
    | none => none
    | some Conv.ok => some (Outcome.returnedWithTime value ts)
    | some _ => some Outcome.conversionRaised
  else some (Outcome.returned value)

/-- Lines 95-158, each answer possibly absent. -/
def afterParentAsked (Q : Asks) (sep : List UInt8) (maxAge : Option Int) (withTime : Bool)
    (sigError : Option (Option (List UInt8))) (result : List UInt8) : Option Outcome :=
  if occurs sep result then
    match splitLast sep result with
    | none => some (noSepExit sigError result)
    | some (value, tsBytes) =>
      match Q.decode tsBytes with
      | none => none
      | some tsInt =>
        match sigError with
        | some _ =>
          match tsInt with
          | some ts =>
            match Q.conv ts with
            | none => none
            | some Conv.ok => some (Outcome.refusedWithMessage value (some ts))
            | some Conv.refused => some (Outcome.malformedAfterRefusal value)
            | some Conv.other => some Outcome.conversionRaised
          | none => some (Outcome.refusedWithMessage value none)
        | none =>
          match tsInt with
          | none => some (Outcome.malformed value)
          | some ts =>
            match maxAge with
            | some m =>
              match Q.now with
              | none => none
              | some n =>
                let age := n - (ts : Int)
                if age > m then
                  match Q.conv ts with
                  | none => none
                  | some Conv.ok => some (Outcome.expiredOver value age m ts)
                  | some _ => some Outcome.conversionRaised
                else if age < 0 then
                  match Q.conv ts with
                  | none => none
                  | some Conv.ok => some (Outcome.expiredNegative value age ts)
                  | some _ => some Outcome.conversionRaised
                else finishAsked Q withTime value ts
            | none => finishAsked Q withTime value ts
  else some (noSepExit sigError result)

/-- The call with each answer possibly absent: `none` exactly where an answer it reads is absent. -/
def unsignAsked (Q : Asks) (sep signed : List UInt8) (maxAge : Option Int) (withTime : Bool) : Option Outcome :=
  match Q.parent signed with
  | none => none
  | some Parent.raised => some Outcome.parentRaised
  | some (Parent.returned result) => afterParentAsked Q sep maxAge withTime none result
  | some (Parent.refused payload) =>
    afterParentAsked Q sep maxAge withTime (some payload)
      (match payload with
       | some b => b
       | none => [])

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ s a, Q.parent s = some a → P.parent s = a) ∧ (∀ b a, Q.decode b = some a → P.decode b = a) ∧
  (∀ a, Q.now = some a → P.now = a) ∧ (∀ t a, Q.conv t = some a → P.conv t = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { parent := fun s => some (P.parent s), decode := fun b => some (P.decode b), now := some P.now,
    conv := fun t => some (P.conv t) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: each asked parameter a finite table with no default, and the clock's reading an option. -/
def unsignRun (sep signed : List UInt8) (maxAge : Option Int) (withTime : Bool)
    (parent : List (List UInt8 × Parent)) (decode : List (List UInt8 × Option Nat)) (now : Option Int)
    (conv : List (Nat × Conv)) : Option Outcome :=
  unsignAsked { parent := ask parent, decode := ask decode, now := now, conv := ask conv } sep signed maxAge withTime

/-- P gives each row's answer. -/
def Covers (parent : List (List UInt8 × Parent)) (decode : List (List UInt8 × Option Nat)) (now : Option Int)
    (conv : List (Nat × Conv)) (P : Params) : Prop :=
  (∀ s a, (s, a) ∈ parent → P.parent s = a) ∧ (∀ b a, (b, a) ∈ decode → P.decode b = a) ∧
  (∀ a, now = some a → P.now = a) ∧ (∀ t a, (t, a) ∈ conv → P.conv t = a)

/-! ## The domain -/

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The separator is not empty, is at most 16 bytes and does not occur in the alphabet
    (an instance the constructor returns never has such a separator); the signed value is at most 2048 bytes; a
    max_age, where given, lies between minus and plus 2 to the 63. The flag is not bounded. -/
def inDomain (sep signed : List UInt8) (maxAge : Option Int) (_withTime : Bool) : Bool :=
  decide (sep ≠ []) && decide (sep.length ≤ 16) &&
  !Assure.ItsdangerousUnsign.occursIn sep Assure.ItsdangerousUnsign.alphabet && decide (signed.length ≤ 2048) &&
  (match maxAge with
   | none => true
   | some m => decide (-(9223372036854775808 : Int) ≤ m) && decide (m ≤ 9223372036854775808))

/-- The environment: the clock readings for which agreement with the library is claimed, read from the observed
    reading alone. A reading, where the call took one, lies between minus and plus 2 to the 63: with a timestamp
    below 2 to the 64 the age then has at most 20 decimal digits, which keeps its decimal text inside the
    interpreter's limit for writing an int as text, as the statement's scope assumes. A call that took no reading
    passes. No theorem takes this as a hypothesis. -/
def nowInScope (now : Option Int) : Bool :=
  match now with
  | none => true
  | some n => decide (-(9223372036854775808 : Int) ≤ n) && decide (n ≤ 9223372036854775808)

/-! ## The join -/

variable (P : Params) (Q : Asks) (sep signed : List UInt8) (maxAge : Option Int) (withTime : Bool)

theorem refusalWorking_eq (p : Option (List UInt8)) :
    (match p with
     | some b => b
     | none => []) = refusalWorking p := by
  cases p <;> rfl

theorem split_of (hsep : sep ≠ []) (w value field : List UInt8) (h : IsLastSplit sep w value field) :
    occurs sep w = true ∧ splitLast sep w = some (value, field) := by
  refine ⟨(occurs_iff sep w).2 ?_, (((splitLast_iff sep w hsep).1 value field).2 h)⟩
  exact ⟨value, field, by rw [h.1]⟩

theorem not_occurs_of (w : List UInt8) (h : ¬ sep <:+: w) : occurs sep w = false := by
  cases ho : occurs sep w with
  | false => rfl
  | true => exact absurd ((occurs_iff sep w).1 ho) h

theorem conv_ne_ok_refused (c : Conv) (h : c = Conv.refused) : c ≠ Conv.ok := by
  rw [h]; exact fun e => Conv.noConfusion e

theorem conv_ne_ok_other (c : Conv) (h : c = Conv.other) : c ≠ Conv.ok := by
  rw [h]; exact fun e => Conv.noConfusion e

theorem after_none (hsep : sep ≠ []) (w : List UInt8) (hp : P.parent signed = Parent.returned w) :
    Unsigns P sep signed maxAge withTime (afterParent P sep maxAge withTime none w) := by
  unfold afterParent
  cases ho : occurs sep w with
  | false =>
    simp only [Bool.false_eq_true, ite_false, noSepExit]
    exact Unsigns.missing w hp (fun hi => by rw [(occurs_iff sep w).2 hi] at ho; cases ho)
  | true =>
    simp only [ite_true]
    cases hs : splitLast sep w with
    | none =>
      exact absurd ((occurs_iff sep w).1 ho) ((splitLast_iff sep w hsep).2.1 hs)
    | some pr =>
      obtain ⟨value, field⟩ := pr
      have hl := ((splitLast_iff sep w hsep).1 value field).1 hs
      cases hd : P.decode field with
      | none =>
        simp only [hd]
        exact Unsigns.malformed w value field hp hl hd
      | some t =>
        simp only [hd]
        cases hm : maxAge with
        | none =>
          have hage : ∀ m, (none : Option Int) = some m → ¬ P.now - (t : Int) > m ∧ ¬ P.now - (t : Int) < 0 := by
            intro m hm'; cases hm'
          cases hw : withTime with
          | false =>
            simp only [finish, Bool.false_eq_true, ite_false]
            exact Unsigns.returned w value field t hp hl hd hage rfl
          | true =>
            simp only [finish, ite_true]
            cases hc : P.conv t with
            | ok => exact Unsigns.returnedWithTime w value field t hp hl hd hage rfl hc
            | refused =>
              exact Unsigns.returnConvRaised w value field t hp hl hd hage rfl (conv_ne_ok_refused _ hc)
            | other =>
              exact Unsigns.returnConvRaised w value field t hp hl hd hage rfl (conv_ne_ok_other _ hc)
        | some m =>
          by_cases h8 : P.now - (t : Int) > m
          · simp only [h8, ite_true]
            cases hc : P.conv t with
            | ok => exact Unsigns.expiredOver w value field t m hp hl hd rfl h8 hc
            | refused => exact Unsigns.overConvRaised w value field t m hp hl hd rfl h8 (conv_ne_ok_refused _ hc)
            | other => exact Unsigns.overConvRaised w value field t m hp hl hd rfl h8 (conv_ne_ok_other _ hc)
          · simp only [h8, ite_false]
            by_cases h9 : P.now - (t : Int) < 0
            · simp only [h9, ite_true]
              cases hc : P.conv t with
              | ok => exact Unsigns.expiredNegative w value field t m hp hl hd rfl h8 h9 hc
              | refused =>
                exact Unsigns.negativeConvRaised w value field t m hp hl hd rfl h8 h9 (conv_ne_ok_refused _ hc)
              | other =>
                exact Unsigns.negativeConvRaised w value field t m hp hl hd rfl h8 h9 (conv_ne_ok_other _ hc)
            · simp only [h9, ite_false]
              have hage : ∀ m', some m = some m' → ¬ P.now - (t : Int) > m' ∧ ¬ P.now - (t : Int) < 0 := by
                intro m' hm'; cases hm'; exact ⟨h8, h9⟩
              cases hw : withTime with
              | false =>
                simp only [finish, Bool.false_eq_true, ite_false]
                exact Unsigns.returned w value field t hp hl hd hage rfl
              | true =>
                simp only [finish, ite_true]
                cases hc : P.conv t with
                | ok => exact Unsigns.returnedWithTime w value field t hp hl hd hage rfl hc
                | refused =>
                  exact Unsigns.returnConvRaised w value field t hp hl hd hage rfl (conv_ne_ok_refused _ hc)
                | other =>
                  exact Unsigns.returnConvRaised w value field t hp hl hd hage rfl (conv_ne_ok_other _ hc)

theorem after_some (hsep : sep ≠ []) (p : Option (List UInt8)) (hp : P.parent signed = Parent.refused p) :
    Unsigns P sep signed maxAge withTime (afterParent P sep maxAge withTime (some p) (refusalWorking p)) := by
  unfold afterParent
  cases ho : occurs sep (refusalWorking p) with
  | false =>
    simp only [Bool.false_eq_true, ite_false, noSepExit]
    exact Unsigns.refusalAgain p hp (fun hi => by rw [(occurs_iff sep _).2 hi] at ho; cases ho)
  | true =>
    simp only [ite_true]
    cases hs : splitLast sep (refusalWorking p) with
    | none =>
      exact absurd ((occurs_iff sep _).1 ho) ((splitLast_iff sep _ hsep).2.1 hs)
    | some pr =>
      obtain ⟨value, field⟩ := pr
      have hl := ((splitLast_iff sep _ hsep).1 value field).1 hs
      cases hd : P.decode field with
      | none =>
        simp only [hd]
        exact Unsigns.refusedUnknown p value field hp hl hd
      | some t =>
        simp only [hd]
        cases hc : P.conv t with
        | ok => exact Unsigns.refusedConverted p value field t hp hl hd hc
        | refused => exact Unsigns.malformedAfterRefusal p value field t hp hl hd hc
        | other => exact Unsigns.otherAfterRefusal p value field t hp hl hd hc

theorem unsign_iff (hsep : sep ≠ []) (o : Outcome) :
    unsign P sep signed maxAge withTime = o ↔ Unsigns P sep signed maxAge withTime o := by
  constructor
  · rintro rfl
    unfold unsign
    cases hp : P.parent signed with
    | raised => exact Unsigns.parentRaised hp
    | returned w => exact after_none P sep signed maxAge withTime hsep w hp
    | refused p =>
      simp only [refusalWorking_eq]
      exact after_some P sep signed maxAge withTime hsep p hp
  · intro h
    cases h with
    | parentRaised h1 => simp [unsign, h1]
    | refusalAgain p h2 h3 =>
      simp [unsign, h2, refusalWorking_eq, afterParent, not_occurs_of sep _ h3, noSepExit]
    | missing w h2 h3 => simp [unsign, h2, afterParent, not_occurs_of sep _ h3, noSepExit]
    | malformedAfterRefusal p value field t h2 h4 h4d h5 =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      simp [unsign, h2, refusalWorking_eq, afterParent, ho, hs, h4d, h5]
    | otherAfterRefusal p value field t h2 h4 h4d h11 =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      simp [unsign, h2, refusalWorking_eq, afterParent, ho, hs, h4d, h11]
    | refusedUnknown p value field h2 h4 h6 =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      simp [unsign, h2, refusalWorking_eq, afterParent, ho, hs, h6]
    | refusedConverted p value field t h2 h4 h4d h6 =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      simp [unsign, h2, refusalWorking_eq, afterParent, ho, hs, h4d, h6]
    | malformed w value field h2 h4 h7 =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      simp [unsign, h2, afterParent, ho, hs, h7]
    | expiredOver w value field t m h2 h4 h4d h8m h8 h8c =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      subst h8m
      simp [unsign, h2, afterParent, ho, hs, h4d, h8, h8c]
    | overConvRaised w value field t m h2 h4 h4d h8m h8 h11 =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      subst h8m
      simp only [unsign, h2, afterParent, ho, hs, h4d, h8, ite_true]
    | expiredNegative w value field t m h2 h4 h4d h8m h8 h9 h9c =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      subst h8m
      simp [unsign, h2, afterParent, ho, hs, h4d, h8, h9, h9c]
    | negativeConvRaised w value field t m h2 h4 h4d h8m h8 h9 h11 =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      subst h8m
      simp only [unsign, h2, afterParent, ho, hs, h4d, h8, h9, ite_true, ite_false]
    | returned w value field t h2 h4 h4d hage h10 =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      subst h10
      cases hm : maxAge with
      | none => simp [unsign, h2, afterParent, ho, hs, h4d, finish]
      | some m =>
        obtain ⟨h8, h9⟩ := hage m hm
        simp [unsign, h2, afterParent, ho, hs, h4d, h8, h9, finish]
    | returnedWithTime w value field t h2 h4 h4d hage h10 h10c =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      subst h10
      cases hm : maxAge with
      | none => simp [unsign, h2, afterParent, ho, hs, h4d, finish, h10c]
      | some m =>
        obtain ⟨h8, h9⟩ := hage m hm
        simp [unsign, h2, afterParent, ho, hs, h4d, h8, h9, finish, h10c]
    | returnConvRaised w value field t h2 h4 h4d hage h10 h11 =>
      obtain ⟨ho, hs⟩ := split_of sep hsep _ _ _ h4
      subst h10
      cases hm : maxAge with
      | none =>
        simp only [unsign, h2, afterParent, ho, hs, h4d, finish, ite_true]
      | some m =>
        obtain ⟨h8, h9⟩ := hage m hm
        simp only [unsign, h2, afterParent, ho, hs, h4d, h8, h9, finish, ite_true, ite_false]

/-! ## The interface for the run -/

theorem afterAsked_sound (k : Option (Option (List UInt8))) (w : List UInt8) (o : Outcome)
    (h : afterParentAsked Q sep maxAge withTime k w = some o) (hA : Agrees Q P) :
    afterParent P sep maxAge withTime k w = o := by
  obtain ⟨_, hd, hn, hc⟩ := hA
  unfold afterParentAsked finishAsked at h
  unfold afterParent finish
  repeat' (split at h)
  all_goals (first | (cases h; done) | skip)
  all_goals simp_all
  all_goals (repeat' split) <;> first | (exfalso; omega) | simp_all

theorem unsignAsked_sound (o : Outcome) (h : unsignAsked Q sep signed maxAge withTime = some o)
    (hA : Agrees Q P) : unsign P sep signed maxAge withTime = o := by
  unfold unsignAsked at h
  unfold unsign
  split at h
  · cases h
  · next hq => rw [hA.1 _ _ hq]; exact Option.some.inj h
  · next result hq =>
    rw [hA.1 _ _ hq]
    exact afterAsked_sound P Q sep maxAge withTime none result o h hA
  · next payload hq =>
    rw [hA.1 _ _ hq]
    exact afterAsked_sound P Q sep maxAge withTime (some payload) _ o h hA

theorem afterAsked_total (k : Option (Option (List UInt8))) (w : List UInt8) :
    afterParentAsked P.asks sep maxAge withTime k w = some (afterParent P sep maxAge withTime k w) := by
  unfold afterParentAsked finishAsked afterParent finish
  simp only [Params.asks]
  repeat' split
  all_goals simp_all

theorem unsignAsked_total :
    unsignAsked P.asks sep signed maxAge withTime = some (unsign P sep signed maxAge withTime) := by
  unfold unsignAsked unsign
  simp only [Params.asks]
  cases P.parent signed with
  | raised => rfl
  | returned result => exact afterAsked_total P sep maxAge withTime none result
  | refused payload => exact afterAsked_total P sep maxAge withTime (some payload) _

-- a helper for unsignRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => cases h
  | cons r rest ih =>
    obtain ⟨k', a'⟩ := r
    unfold ask at h
    by_cases hk : k' = k
    · simp only [hk, ite_true, Option.some.injEq] at h
      rw [hk, h]
      exact List.mem_cons_self
    · simp only [hk, ite_false] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem unsignRun_sound (parent : List (List UInt8 × Parent)) (decode : List (List UInt8 × Option Nat))
    (now : Option Int) (conv : List (Nat × Conv)) (o : Outcome)
    (h : unsignRun sep signed maxAge withTime parent decode now conv = some o)
    (hC : Covers parent decode now conv P) : unsign P sep signed maxAge withTime = o := by
  obtain ⟨hp, hd, hn, hc⟩ := hC
  refine unsignAsked_sound P _ sep signed maxAge withTime o h ⟨?_, ?_, ?_, ?_⟩
  · exact fun s a ha => hp s a (ask_mem parent s a ha)
  · exact fun b a ha => hd b a (ask_mem decode b a ha)
  · exact hn
  · exact fun t a ha => hc t a (ask_mem conv t a ha)

theorem inDomain_sep (h : inDomain sep signed maxAge withTime = true) : sep ≠ [] := by
  unfold inDomain at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1.1.1.1

/-! ## Further theorems -/

theorem after_some_not_returned (p : Option (List UInt8)) (w : List UInt8) :
    (∀ v, afterParent P sep maxAge withTime (some p) w ≠ Outcome.returned v) ∧
    (∀ v t, afterParent P sep maxAge withTime (some p) w ≠ Outcome.returnedWithTime v t) := by
  unfold afterParent noSepExit
  constructor
  · intro v
    dsimp only
    repeat' split
    all_goals simp_all
  · intro v t
    dsimp only
    repeat' split
    all_goals simp_all

theorem refusal_never_returns (p : Option (List UInt8)) (h : P.parent signed = Parent.refused p) :
    (∀ v, unsign P sep signed maxAge withTime ≠ Outcome.returned v) ∧
    (∀ v t, unsign P sep signed maxAge withTime ≠ Outcome.returnedWithTime v t) := by
  unfold unsign
  rw [h]
  exact after_some_not_returned P sep maxAge withTime p _

theorem returns_iff (hsep : sep ≠ []) :
    ((∃ v, unsign P sep signed maxAge withTime = Outcome.returned v) ∨
     (∃ v t, unsign P sep signed maxAge withTime = Outcome.returnedWithTime v t)) ↔
    ∃ w v field t, P.parent signed = Parent.returned w ∧ Assure.ItsdangerousUnsign.IsLastSplit sep w v field ∧
      P.decode field = some t ∧ (∀ m, maxAge = some m → 0 ≤ P.now - (t : Int) ∧ P.now - (t : Int) ≤ m) ∧
      (withTime = true → P.conv t = Conv.ok) := by
  constructor
  · rintro (⟨v, hv⟩ | ⟨v, t, hv⟩)
    · have hu := (unsign_iff P sep signed maxAge withTime hsep _).1 hv
      cases hu with
      | returned w value field t h2 h4 h4d hage h10 =>
        refine ⟨w, v, field, t, h2, h4, h4d, fun m hm => ?_, fun ht => ?_⟩
        · have := hage m hm
          omega
        · rw [h10] at ht
          cases ht
    · have hu := (unsign_iff P sep signed maxAge withTime hsep _).1 hv
      cases hu with
      | returnedWithTime w value field t h2 h4 h4d hage h10 h10c =>
        refine ⟨w, v, field, t, h2, h4, h4d, fun m hm => ?_, fun _ => h10c⟩
        have := hage m hm
        omega
  · rintro ⟨w, v, field, t, h2, h4, h4d, hage, hconv⟩
    have hage' : ∀ m, maxAge = some m → ¬ P.now - (t : Int) > m ∧ ¬ P.now - (t : Int) < 0 := by
      intro m hm
      have := hage m hm
      omega
    cases hw : withTime with
    | false =>
      left
      refine ⟨v, (unsign_iff P sep signed maxAge false hsep _).2 ?_⟩
      exact Unsigns.returned w v field t h2 h4 h4d hage' rfl
    | true =>
      right
      refine ⟨v, t, (unsign_iff P sep signed maxAge true hsep _).2 ?_⟩
      exact Unsigns.returnedWithTime w v field t h2 h4 h4d hage' rfl (hconv hw)

-- stretch
theorem no_clock_without_maxAge (n : Int) :
    unsign { P with now := n } sep signed none withTime = unsign P sep signed none withTime := by
  unfold unsign afterParent finish
  simp only []

end Assure.ItsdangerousTimed
