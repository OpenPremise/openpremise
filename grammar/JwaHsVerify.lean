/-!
# M-JWA-HS-VERIFY: the HMAC verifier of the npm package jwa

What `verify(thing, signature, key)` returns and what it throws, where `verify` is the function that the
verifier factory `createHmacVerifier(bits)` of `package/index.js` returns, at the releases 2.0.1 and 1.4.2.
The statement is `premises/nodes/M-JWA-HS-VERIFY/NOTES.md`; the clause numbers below are its own.

`JSON.stringify`, the HMAC chain, `Buffer.from` on a text and `crypto.timingSafeEqual` are parameters: the
model states none of them.
-/

namespace Assure.JwaHsVerify

/-- The size in the algorithm name, which picks the digest of the HMAC chain. -/
inductive Bits where
  | b256
  | b384
  | b512
  deriving Repr, DecidableEq

/-- The first argument by its JavaScript kind. -/
inductive Thing where
  | bytes (b : List UInt8)   -- Buffer.isBuffer is true: these bytes
  | text (u : List Nat)      -- a primitive string: these code units
  | other (id : Nat)         -- any other value; the index says which
  deriving Repr, DecidableEq

/-- The key by the kinds the key check tells apart. The index says which key it is. -/
inductive Key where
  | bytes (id : Nat)   -- Buffer.isBuffer is true
  | text (id : Nat)    -- a primitive string
  | nonObject          -- not bytes, not a string, typeof not 'object': undefined, a boolean, a number, a bigint, a symbol, a function
  | null
  | object (typeMatches exportIsFunction : Bool) (id : Nat)   -- any other object, with the two facts the key check reads
  deriving Repr, DecidableEq

/-- What JSON.stringify did. -/
inductive Json where
  | text (u : List Nat)   -- it returned this text
  | undefined             -- it returned the value undefined
  | threw                 -- it threw
  deriving Repr, DecidableEq

/-- The value the HMAC chain is given. -/
inductive Msg where
  | bytes (b : List UInt8)
  | text (u : List Nat)
  | undefined
  deriving Repr, DecidableEq

/-- What the HMAC chain did. -/
inductive Chain where
  | text (t : List Nat)   -- digest('base64') returned this text
  | threw                 -- createHmac, update or digest threw; a call after the one that threw is not made
  deriving Repr, DecidableEq

structure Params where
  stringify : Nat → Json                       -- JSON.stringify on the value with this index
  hmac      : Bits → Key → Msg → Chain         -- the HMAC chain for a size, a key and a normalised value
  bufText   : List Nat → List UInt8            -- Buffer.from on a text
  equal     : List UInt8 → List UInt8 → Bool   -- crypto.timingSafeEqual on two byte sequences

structure Asks where
  stringify : Nat → Option Json
  hmac      : Bits → Key → Msg → Option Chain
  bufText   : List Nat → Option (List UInt8)
  equal     : List UInt8 → List UInt8 → Option Bool

inductive Outcome where
  | refusedBase           -- clause 2: TypeError, the template as first set
  | refusedExtended       -- clauses 3, 5 and 6: TypeError, the template with the appended text
  | nullKeyThrew          -- clause 4: the engine's TypeError
  | stringifyThrew        -- clause 8
  | chainThrew            -- clause 9
  | returned (b : Bool)   -- clauses 11 and 12
  deriving Repr, DecidableEq

/-- Which keys the key check lets through: bytes and a text whatever the flag; another object only with the flag
    true, a matching type and a function export. -/
def Key.passes (keyObjects : Bool) : Key → Bool
  | Key.bytes _ => true
  | Key.text _ => true
  | Key.nonObject => false
  | Key.null => false
  | Key.object typeMatches exportIsFunction _ => keyObjects && typeMatches && exportIsFunction

/-- Clause 7: the value the HMAC chain is given; none where JSON.stringify threw (clause 8). -/
def normalise (P : Params) : Thing → Option Msg
  | Thing.bytes b => some (Msg.bytes b)
  | Thing.text u => some (Msg.text u)
  | Thing.other i =>
    match P.stringify i with
    | Json.text u => some (Msg.text u)
    | Json.undefined => some Msg.undefined
    | Json.threw => none

/-- Clause 10 as the source runs it: every 61 removed, then every 43 replaced by 45, then every 47 by 95. -/
def urlForm (t : List Nat) : List Nat :=
  ((t.filter (fun c => c != 61)).map (fun c => if c = 43 then 45 else c)).map (fun c => if c = 47 then 95 else c)

/-! ## The Prop, written from the clauses -/

/-- Clauses 1 and 6: the keys the key check lets through. -/
inductive KeyLetThrough : Bool → Key → Prop
  /-- Clause 1: bytes, whatever the flag. -/
  | bytes (keyObjects : Bool) (i : Nat) : KeyLetThrough keyObjects (Key.bytes i)
  /-- Clause 1: a text, whatever the flag. -/
  | text (keyObjects : Bool) (i : Nat) : KeyLetThrough keyObjects (Key.text i)
  /-- Clause 6: with the flag true, another object whose type matches and whose export is a function. -/
  | object (i : Nat) : KeyLetThrough true (Key.object true true i)

/-- Clause 7: the value the HMAC chain is given, by the kind of `thing` and the answer of `JSON.stringify`. -/
inductive Normalised (P : Params) : Thing → Msg → Prop
  /-- Clause 7: bytes are kept as they are. -/
  | bytes (b : List UInt8) : Normalised P (Thing.bytes b) (Msg.bytes b)
  /-- Clause 7: a text is kept as it is. -/
  | text (u : List Nat) : Normalised P (Thing.text u) (Msg.text u)
  /-- Clause 7: another value is replaced by the text JSON.stringify returned for it. -/
  | jsonText (i : Nat) (u : List Nat) (h : P.stringify i = Json.text u) : Normalised P (Thing.other i) (Msg.text u)
  /-- Clause 7: another value is replaced by the value undefined where JSON.stringify returned it. -/
  | jsonUndefined (i : Nat) (h : P.stringify i = Json.undefined) : Normalised P (Thing.other i) Msg.undefined

/-- Clause 10: the computed text as a relation on the chain's text, one case per kind of code unit. -/
inductive UrlRel : List Nat → List Nat → Prop
  /-- Clause 10: the empty text gives the empty text. -/
  | nil : UrlRel [] []
  /-- Clause 10: a code unit 61 is removed. -/
  | drop {t u : List Nat} (h : UrlRel t u) : UrlRel (61 :: t) u
  /-- Clause 10: a code unit 43 is written as 45. -/
  | plus {t u : List Nat} (h : UrlRel t u) : UrlRel (43 :: t) (45 :: u)
  /-- Clause 10: a code unit 47 is written as 95. -/
  | slash {t u : List Nat} (h : UrlRel t u) : UrlRel (47 :: t) (95 :: u)
  /-- Clause 10: every other code unit is kept, in its place. -/
  | keep {c : Nat} {t u : List Nat} (h61 : c ≠ 61) (h43 : c ≠ 43) (h47 : c ≠ 47) (h : UrlRel t u) :
      UrlRel (c :: t) (c :: u)

/-- The behaviour of `verify(thing, signature, key)`: one case per exit, each with its own test and the passing
    of every earlier test (clause 0 sets the scope: the flag and the kinds are inputs). -/
inductive Verifies (P : Params) (keyObjects : Bool) (bits : Bits) (thing : Thing) (signature : List Nat) (key : Key) :
    Outcome → Prop
  /-- Clause 2: with the flag false, a key that is neither bytes nor a text gives the TypeError of the template as
      first set (clause 1: bytes and a text pass first). -/
  | refusedBase (hf : keyObjects = false) (hb : ∀ i, key ≠ Key.bytes i) (ht : ∀ i, key ≠ Key.text i) :
      Verifies P keyObjects bits thing signature key Outcome.refusedBase
  /-- Clause 3: with the flag true, a key whose typeof is not 'object' gives the TypeError of the extended
      template. -/
  | refusedNonObject (hf : keyObjects = true) (hk : key = Key.nonObject) :
      Verifies P keyObjects bits thing signature key Outcome.refusedExtended
  /-- Clause 4: with the flag true, a null key gives the engine's TypeError at the read of its type. -/
  | nullKey (hf : keyObjects = true) (hk : key = Key.null) :
      Verifies P keyObjects bits thing signature key Outcome.nullKeyThrew
  /-- Clause 5: with the flag true, another object whose type does not match gives the TypeError of clause 3. -/
  | refusedType (e : Bool) (i : Nat) (hf : keyObjects = true) (hk : key = Key.object false e i) :
      Verifies P keyObjects bits thing signature key Outcome.refusedExtended
  /-- Clause 6: with the flag true, another object whose type matches and whose export is no function gives the
      TypeError of clause 3. -/
  | refusedExport (i : Nat) (hf : keyObjects = true) (hk : key = Key.object true false i) :
      Verifies P keyObjects bits thing signature key Outcome.refusedExtended
  /-- Clause 8: after the key check has passed, a throw of JSON.stringify leaves verify. -/
  | stringifyThrew (hk : KeyLetThrough keyObjects key) (i : Nat) (ht : thing = Thing.other i)
      (hs : P.stringify i = Json.threw) :
      Verifies P keyObjects bits thing signature key Outcome.stringifyThrew
  /-- Clause 9: after the key check and the normalisation, a throw of the HMAC chain leaves verify. -/
  | chainThrew (hk : KeyLetThrough keyObjects key) (m : Msg) (hm : Normalised P thing m)
      (hh : P.hmac bits key m = Chain.threw) :
      Verifies P keyObjects bits thing signature key Outcome.chainThrew
  /-- Clauses 10 and 11: where the byte counts of the signature and of the computed text differ, false. -/
  | countsDiffer (hk : KeyLetThrough keyObjects key) (m : Msg) (t u : List Nat) (hm : Normalised P thing m)
      (hh : P.hmac bits key m = Chain.text t) (hu : UrlRel t u)
      (hl : (P.bufText signature).length ≠ (P.bufText u).length) :
      Verifies P keyObjects bits thing signature key (Outcome.returned false)
  /-- Clauses 10, 11 and 12: where the byte counts are equal, the comparison's answer, the signature's bytes
      first. -/
  | compared (hk : KeyLetThrough keyObjects key) (m : Msg) (t u : List Nat) (hm : Normalised P thing m)
      (hh : P.hmac bits key m = Chain.text t) (hu : UrlRel t u)
      (hl : (P.bufText signature).length = (P.bufText u).length) :
      Verifies P keyObjects bits thing signature key
        (Outcome.returned (P.equal (P.bufText signature) (P.bufText u)))

/-! ## The program, written from the source's control flow -/

/-- The key check as the source runs it: bytes, a text, the flag, the typeof test, the read of type, the export
    test. `none` is the key check passing. -/
def keyCheck (keyObjects : Bool) (key : Key) : Option Outcome :=
  match key with
  | Key.bytes _ => none
  | Key.text _ => none
  | k =>
    if !keyObjects then some Outcome.refusedBase
    else
      match k with
      | Key.nonObject => some Outcome.refusedExtended
      | Key.null => some Outcome.nullKeyThrew
      | Key.object typeMatches exportIsFunction _ =>
        if !typeMatches then some Outcome.refusedExtended
        else if !exportIsFunction then some Outcome.refusedExtended
        else none
      | _ => none

def verify (P : Params) (keyObjects : Bool) (bits : Bits) (thing : Thing) (signature : List Nat) (key : Key) :
    Outcome :=
  match keyCheck keyObjects key with
  | some o => o
  | none =>
    match normalise P thing with
    | none => Outcome.stringifyThrew
    | some m =>
      match P.hmac bits key m with
      | Chain.threw => Outcome.chainThrew
      | Chain.text t =>
        let a := P.bufText signature
        let b := P.bufText (urlForm t)
        if a.length ≠ b.length then Outcome.returned false
        else Outcome.returned (P.equal a b)

/-- The normalisation over answers that may be absent: `none` where the answer of JSON.stringify is absent,
    `some none` where it threw. -/
def normaliseAsked (Q : Asks) : Thing → Option (Option Msg)
  | Thing.bytes b => some (some (Msg.bytes b))
  | Thing.text u => some (some (Msg.text u))
  | Thing.other i =>
    match Q.stringify i with
    | none => none
    | some (Json.text u) => some (some (Msg.text u))
    | some Json.undefined => some (some Msg.undefined)
    | some Json.threw => some none

def verifyAsked (Q : Asks) (keyObjects : Bool) (bits : Bits) (thing : Thing) (signature : List Nat) (key : Key) :
    Option Outcome :=
  match keyCheck keyObjects key with
  | some o => some o
  | none =>
    match normaliseAsked Q thing with
    | none => none
    | some none => some Outcome.stringifyThrew
    | some (some m) =>
      match Q.hmac bits key m with
      | none => none
      | some Chain.threw => some Outcome.chainThrew
      | some (Chain.text t) =>
        match Q.bufText signature with
        | none => none
        | some a =>
          match Q.bufText (urlForm t) with
          | none => none
          | some b =>
            if a.length ≠ b.length then some (Outcome.returned false)
            else
              match Q.equal a b with
              | none => none
              | some r => some (Outcome.returned r)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ i a, Q.stringify i = some a → P.stringify i = a) ∧ (∀ b k m a, Q.hmac b k m = some a → P.hmac b k m = a) ∧
  (∀ u a, Q.bufText u = some a → P.bufText u = a) ∧ (∀ x y a, Q.equal x y = some a → P.equal x y = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { stringify := fun i => some (P.stringify i), hmac := fun b k m => some (P.hmac b k m),
    bufText := fun u => some (P.bufText u), equal := fun x y => some (P.equal x y) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def verifyRun (keyObjects : Bool) (bits : Bits) (thing : Thing) (signature : List Nat) (key : Key)
    (stringify : List (Nat × Json)) (hmac : List ((Bits × Key × Msg) × Chain))
    (bufText : List (List Nat × List UInt8)) (equal : List ((List UInt8 × List UInt8) × Bool)) : Option Outcome :=
  verifyAsked { stringify := ask stringify, hmac := fun b k m => ask hmac (b, k, m), bufText := ask bufText,
                equal := fun x y => ask equal (x, y) } keyObjects bits thing signature key

/-- P gives each row's answer. -/
def Covers (stringify : List (Nat × Json)) (hmac : List ((Bits × Key × Msg) × Chain))
    (bufText : List (List Nat × List UInt8)) (equal : List ((List UInt8 × List UInt8) × Bool)) (P : Params) : Prop :=
  (∀ i a, (i, a) ∈ stringify → P.stringify i = a) ∧ (∀ b k m a, ((b, k, m), a) ∈ hmac → P.hmac b k m = a) ∧
  (∀ u a, (u, a) ∈ bufText → P.bufText u = a) ∧ (∀ x y a, ((x, y), a) ∈ equal → P.equal x y = a)

/-! ## Lemmas -/

theorem urlForm_nil : urlForm [] = [] := by
  simp [urlForm]

theorem urlForm_cons (c : Nat) (t : List Nat) :
    urlForm (c :: t) =
      (if c = 61 then urlForm t else (if c = 43 then 45 else if c = 47 then 95 else c) :: urlForm t) := by
  unfold urlForm
  by_cases h61 : c = 61
  · subst h61
    simp
  · by_cases h43 : c = 43
    · subst h43
      simp
    · by_cases h47 : c = 47
      · subst h47
        simp
      · simp [h61, h43, h47]

theorem urlRel_urlForm (t : List Nat) : UrlRel t (urlForm t) := by
  induction t with
  | nil => rw [urlForm_nil]; exact UrlRel.nil
  | cons c t ih =>
    rw [urlForm_cons]
    by_cases h61 : c = 61
    · subst h61
      simp only [ite_true]
      exact UrlRel.drop ih
    · by_cases h43 : c = 43
      · subst h43
        simp only [ite_true]
        exact UrlRel.plus ih
      · by_cases h47 : c = 47
        · subst h47
          simp only [ite_true]
          exact UrlRel.slash ih
        · simp only [h61, h43, h47, ite_false]
          exact UrlRel.keep h61 h43 h47 ih

theorem urlRel_eq {t u : List Nat} (h : UrlRel t u) : u = urlForm t := by
  induction h with
  | nil => rw [urlForm_nil]
  | drop _ ih => rw [urlForm_cons]; simp [ih]
  | plus _ ih => rw [urlForm_cons]; simp [ih]
  | slash _ ih => rw [urlForm_cons]; simp [ih]
  | keep h61 h43 h47 _ ih => rw [urlForm_cons]; simp [h61, h43, h47, ih]

theorem urlRel_iff (t u : List Nat) : UrlRel t u ↔ u = urlForm t :=
  ⟨urlRel_eq, fun h => h ▸ urlRel_urlForm t⟩

theorem keyCheck_none_of {keyObjects : Bool} {key : Key} (h : KeyLetThrough keyObjects key) :
    keyCheck keyObjects key = none := by
  cases h <;> simp [keyCheck]

theorem keyCheck_none_passes (keyObjects : Bool) (key : Key) :
    keyCheck keyObjects key = none ↔ key.passes keyObjects = true := by
  cases key with
  | bytes i => simp [keyCheck, Key.passes]
  | text i => simp [keyCheck, Key.passes]
  | nonObject => cases keyObjects <;> simp [keyCheck, Key.passes]
  | null => cases keyObjects <;> simp [keyCheck, Key.passes]
  | object tm ef i => cases keyObjects <;> cases tm <;> cases ef <;> simp [keyCheck, Key.passes]

theorem letThrough_of_keyCheck {keyObjects : Bool} {key : Key} (h : keyCheck keyObjects key = none) :
    KeyLetThrough keyObjects key := by
  cases key with
  | bytes i => exact KeyLetThrough.bytes _ _
  | text i => exact KeyLetThrough.text _ _
  | nonObject => cases keyObjects <;> simp [keyCheck] at h
  | null => cases keyObjects <;> simp [keyCheck] at h
  | object tm ef i =>
    cases keyObjects <;> cases tm <;> cases ef <;> simp [keyCheck] at h
    exact KeyLetThrough.object i

theorem normalise_of {P : Params} {thing : Thing} {m : Msg} (h : Normalised P thing m) :
    normalise P thing = some m := by
  cases h with
  | bytes b => rfl
  | text u => rfl
  | jsonText i u hs => simp [normalise, hs]
  | jsonUndefined i hs => simp [normalise, hs]

theorem normalised_of {P : Params} {thing : Thing} {m : Msg} (h : normalise P thing = some m) :
    Normalised P thing m := by
  cases thing with
  | bytes b => simp [normalise] at h; subst h; exact Normalised.bytes b
  | text u => simp [normalise] at h; subst h; exact Normalised.text u
  | other i =>
    simp only [normalise] at h
    cases hs : P.stringify i with
    | text u => rw [hs] at h; simp at h; subst h; exact Normalised.jsonText i u hs
    | undefined => rw [hs] at h; simp at h; subst h; exact Normalised.jsonUndefined i hs
    | threw => rw [hs] at h; simp at h

theorem normalise_none {P : Params} {thing : Thing} (h : normalise P thing = none) :
    ∃ i, thing = Thing.other i ∧ P.stringify i = Json.threw := by
  cases thing with
  | bytes b => simp [normalise] at h
  | text u => simp [normalise] at h
  | other i =>
    simp only [normalise] at h
    cases hs : P.stringify i with
    | text u => rw [hs] at h; simp at h
    | undefined => rw [hs] at h; simp at h
    | threw => exact ⟨i, rfl, hs⟩

theorem normaliseAsked_sound (P : Params) (Q : Asks) (thing : Thing) (r : Option Msg)
    (h : normaliseAsked Q thing = some r) (hs : ∀ i a, Q.stringify i = some a → P.stringify i = a) :
    normalise P thing = r := by
  cases thing with
  | bytes b => simp [normaliseAsked] at h; simp [normalise, h]
  | text u => simp [normaliseAsked] at h; simp [normalise, h]
  | other i =>
    simp only [normaliseAsked] at h
    simp only [normalise]
    cases hq : Q.stringify i with
    | none => rw [hq] at h; simp at h
    | some a =>
      rw [hq] at h
      rw [hs i a hq]
      cases a <;> simp at h <;> simp [h]

theorem normaliseAsked_of (P : Params) (Q : Asks) (thing : Thing) (hs : ∀ i, Q.stringify i = some (P.stringify i)) :
    normaliseAsked Q thing = some (normalise P thing) := by
  cases thing with
  | bytes b => rfl
  | text u => rfl
  | other i =>
    simp only [normaliseAsked, normalise]
    rw [hs i]
    cases P.stringify i <;> rfl

/-! ## The join -/

variable (P : Params) (Q : Asks) (keyObjects : Bool) (bits : Bits) (thing : Thing) (signature : List Nat) (key : Key)

theorem verify_passed (hk : keyCheck keyObjects key = none) :
    Verifies P keyObjects bits thing signature key (verify P keyObjects bits thing signature key) := by
  have hl := letThrough_of_keyCheck hk
  unfold verify
  simp only [hk]
  cases hn : normalise P thing with
  | none =>
    obtain ⟨i, ht, hs⟩ := normalise_none hn
    exact Verifies.stringifyThrew hl i ht hs
  | some m =>
    simp only
    have hm := normalised_of hn
    cases hh : P.hmac bits key m with
    | threw => exact Verifies.chainThrew hl m hm hh
    | text t =>
      simp only
      by_cases hlen : (P.bufText signature).length = (P.bufText (urlForm t)).length
      · simp only [hlen, ne_eq, not_true_eq_false, ite_false]
        exact Verifies.compared hl m t (urlForm t) hm hh (urlRel_urlForm t) hlen
      · simp only [ne_eq, hlen, not_false_eq_true, ite_true]
        exact Verifies.countsDiffer hl m t (urlForm t) hm hh (urlRel_urlForm t) hlen

theorem verify_iff (o : Outcome) :
    verify P keyObjects bits thing signature key = o ↔ Verifies P keyObjects bits thing signature key o := by
  constructor
  · intro h
    subst h
    cases hk : keyCheck keyObjects key with
    | none => exact verify_passed P keyObjects bits thing signature key hk
    | some o' =>
      have hv : verify P keyObjects bits thing signature key = o' := by
        unfold verify; simp only [hk]
      rw [hv]
      cases key with
      | bytes i => simp [keyCheck] at hk
      | text i => simp [keyCheck] at hk
      | nonObject =>
        cases keyObjects <;> simp [keyCheck] at hk <;> subst hk
        · exact Verifies.refusedBase rfl (by simp) (by simp)
        · exact Verifies.refusedNonObject rfl rfl
      | null =>
        cases keyObjects <;> simp [keyCheck] at hk <;> subst hk
        · exact Verifies.refusedBase rfl (by simp) (by simp)
        · exact Verifies.nullKey rfl rfl
      | object tm ef i =>
        cases keyObjects <;> cases tm <;> cases ef <;> simp [keyCheck] at hk <;> subst hk
        · exact Verifies.refusedBase rfl (by simp) (by simp)
        · exact Verifies.refusedBase rfl (by simp) (by simp)
        · exact Verifies.refusedBase rfl (by simp) (by simp)
        · exact Verifies.refusedBase rfl (by simp) (by simp)
        · exact Verifies.refusedType false i rfl rfl
        · exact Verifies.refusedType true i rfl rfl
        · exact Verifies.refusedExport i rfl rfl
  · intro h
    cases h with
    | refusedBase hf hb ht =>
      subst hf
      cases key with
      | bytes i => exact absurd rfl (hb i)
      | text i => exact absurd rfl (ht i)
      | nonObject => simp [verify, keyCheck]
      | null => simp [verify, keyCheck]
      | object tm ef i => simp [verify, keyCheck]
    | refusedNonObject hf hk => subst hf; subst hk; simp [verify, keyCheck]
    | nullKey hf hk => subst hf; subst hk; simp [verify, keyCheck]
    | refusedType e i hf hk => subst hf; subst hk; simp [verify, keyCheck]
    | refusedExport i hf hk => subst hf; subst hk; simp [verify, keyCheck]
    | stringifyThrew hk i ht hs =>
      subst ht
      simp [verify, keyCheck_none_of hk, normalise, hs]
    | chainThrew hk m hm hh =>
      simp [verify, keyCheck_none_of hk, normalise_of hm, hh]
    | countsDiffer hk m t u hm hh hu hl =>
      rw [urlRel_eq hu] at hl
      simp [verify, keyCheck_none_of hk, normalise_of hm, hh, hl]
    | compared hk m t u hm hh hu hl =>
      rw [urlRel_eq hu] at hl ⊢
      simp [verify, keyCheck_none_of hk, normalise_of hm, hh, hl]

/-! ## The program over answers that may be absent -/

theorem verifyAsked_sound (o : Outcome) (h : verifyAsked Q keyObjects bits thing signature key = some o)
    (hA : Agrees Q P) : verify P keyObjects bits thing signature key = o := by
  obtain ⟨hs, hh, hb, he⟩ := hA
  unfold verifyAsked at h
  unfold verify
  cases hk : keyCheck keyObjects key with
  | some o' =>
    simp only [hk] at h
    simpa using h
  | none =>
    simp only [hk] at h
    simp only
    split at h
    · simp at h
    · rename_i hn
      rw [normaliseAsked_sound P Q thing none hn hs]
      simpa using h
    · rename_i m hn
      rw [normaliseAsked_sound P Q thing (some m) hn hs]
      simp only
      split at h
      · simp at h
      · rename_i hq
        rw [hh _ _ _ _ hq]
        simpa using h
      · rename_i t hq
        rw [hh _ _ _ _ hq]
        simp only
        split at h
        · simp at h
        · rename_i a ha
          rw [hb _ _ ha]
          split at h
          · simp at h
          · rename_i b hb'
            rw [hb _ _ hb']
            split at h
            · rename_i hlen
              simp_all
            · rename_i hlen
              split at h
              · simp at h
              · rename_i r hr
                rw [he _ _ _ hr]
                simp_all

theorem verifyAsked_total :
    verifyAsked P.asks keyObjects bits thing signature key = some (verify P keyObjects bits thing signature key) := by
  unfold verifyAsked verify
  cases hk : keyCheck keyObjects key with
  | some o => rfl
  | none =>
    simp only
    rw [normaliseAsked_of P P.asks thing (fun _ => rfl)]
    cases normalise P thing with
    | none => rfl
    | some m =>
      simp only [Params.asks]
      cases P.hmac bits key m with
      | threw => rfl
      | text t =>
        simp only
        by_cases hlen : (P.bufText signature).length = (P.bufText (urlForm t)).length
        · simp [hlen]
        · simp [hlen]

/-! ## The entry point -/

-- a lemma for verifyRun_sound: an answer ask returns is a row of the table
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons p r ih =>
    obtain ⟨k', a'⟩ := p
    unfold ask at h
    by_cases hk : k' = k
    · subst hk
      simp at h
      subst h
      exact List.mem_cons_self
    · simp only [hk, ite_false] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem verifyRun_sound (stringify : List (Nat × Json)) (hmac : List ((Bits × Key × Msg) × Chain))
    (bufText : List (List Nat × List UInt8)) (equal : List ((List UInt8 × List UInt8) × Bool)) (o : Outcome)
    (h : verifyRun keyObjects bits thing signature key stringify hmac bufText equal = some o)
    (hC : Covers stringify hmac bufText equal P) : verify P keyObjects bits thing signature key = o := by
  obtain ⟨hs, hh, hb, he⟩ := hC
  refine verifyAsked_sound P _ keyObjects bits thing signature key o h ⟨?_, ?_, ?_, ?_⟩
  · intro i a hq
    exact hs i a (ask_mem stringify i a hq)
  · intro b k m a hq
    exact hh b k m a (ask_mem hmac (b, k, m) a hq)
  · intro u a hq
    exact hb u a (ask_mem bufText u a hq)
  · intro x y a hq
    exact he x y a (ask_mem equal (x, y) a hq)

/-! ## The named theorems -/

theorem refused_key_first (h : key.passes keyObjects = false) :
    verify P keyObjects bits thing signature key =
      (if keyObjects then (if key = Key.null then Outcome.nullKeyThrew else Outcome.refusedExtended)
       else Outcome.refusedBase) := by
  cases key with
  | bytes i => simp [Key.passes] at h
  | text i => simp [Key.passes] at h
  | nonObject => cases keyObjects <;> simp [verify, keyCheck]
  | null => cases keyObjects <;> simp [verify, keyCheck]
  | object tm ef i =>
    cases keyObjects <;> cases tm <;> cases ef <;> simp [Key.passes] at h <;> simp [verify, keyCheck]

theorem refused_key_not_asked (h : key.passes keyObjects = false) :
    verifyAsked { stringify := fun _ => none, hmac := fun _ _ _ => none, bufText := fun _ => none,
                  equal := fun _ _ => none } keyObjects bits thing signature key =
      some (if keyObjects then (if key = Key.null then Outcome.nullKeyThrew else Outcome.refusedExtended)
            else Outcome.refusedBase) := by
  cases key with
  | bytes i => simp [Key.passes] at h
  | text i => simp [Key.passes] at h
  | nonObject => cases keyObjects <;> simp [verifyAsked, keyCheck]
  | null => cases keyObjects <;> simp [verifyAsked, keyCheck]
  | object tm ef i =>
    cases keyObjects <;> cases tm <;> cases ef <;> simp [Key.passes] at h <;> simp [verifyAsked, keyCheck]

theorem count_differs_not_asked (m : Msg) (t : List Nat) (hk : key.passes keyObjects = true)
    (hm : normalise P thing = some m) (hh : P.hmac bits key m = Chain.text t)
    (hne : (P.bufText signature).length ≠ (P.bufText (urlForm t)).length) :
    verifyAsked { P.asks with equal := fun _ _ => none } keyObjects bits thing signature key
      = some (Outcome.returned false) := by
  have hc := (keyCheck_none_passes keyObjects key).mpr hk
  unfold verifyAsked
  rw [hc, normaliseAsked_of P _ thing (fun _ => rfl), hm]
  simp [Params.asks, hh, hne]

theorem true_only_on_urlForm
    (hinj : ∀ u, P.bufText signature = P.bufText u → signature = u)
    (heq : ∀ a b, P.equal a b = true → a = b)
    (h : verify P keyObjects bits thing signature key = Outcome.returned true) :
    key.passes keyObjects = true ∧
    ∃ m t, normalise P thing = some m ∧ P.hmac bits key m = Chain.text t ∧ signature = urlForm t := by
  unfold verify at h
  cases hk : keyCheck keyObjects key with
  | some o =>
    rw [hk] at h
    simp only at h
    subst h
    cases key with
    | bytes i => simp [keyCheck] at hk
    | text i => simp [keyCheck] at hk
    | nonObject => cases keyObjects <;> simp [keyCheck] at hk
    | null => cases keyObjects <;> simp [keyCheck] at hk
    | object tm ef i => cases keyObjects <;> cases tm <;> cases ef <;> simp [keyCheck] at hk
  | none =>
    rw [hk] at h
    refine ⟨(keyCheck_none_passes keyObjects key).mp hk, ?_⟩
    simp only at h
    cases hn : normalise P thing with
    | none => rw [hn] at h; simp at h
    | some m =>
      rw [hn] at h
      simp only at h
      cases hh : P.hmac bits key m with
      | threw => rw [hh] at h; simp at h
      | text t =>
        rw [hh] at h
        simp only at h
        refine ⟨m, t, rfl, hh, ?_⟩
        by_cases hlen : (P.bufText signature).length = (P.bufText (urlForm t)).length
        · simp only [hlen, ne_eq, not_true_eq_false, ite_false, Outcome.returned.injEq] at h
          exact hinj _ (heq _ _ h)
        · simp only [ne_eq, hlen, not_false_eq_true, ite_true, Outcome.returned.injEq] at h
          exact absurd h (by simp)

theorem stringify_threw_not_asked (i : Nat) (hk : key.passes keyObjects = true) (hs : P.stringify i = Json.threw) :
    verifyAsked { P.asks with hmac := fun _ _ _ => none, bufText := fun _ => none, equal := fun _ _ => none }
      keyObjects bits (Thing.other i) signature key = some Outcome.stringifyThrew := by
  have hc := (keyCheck_none_passes keyObjects key).mpr hk
  unfold verifyAsked
  rw [hc]
  simp [normaliseAsked, Params.asks, hs]

theorem chain_threw_not_asked (m : Msg) (hk : key.passes keyObjects = true) (hm : normalise P thing = some m)
    (hh : P.hmac bits key m = Chain.threw) :
    verifyAsked { P.asks with bufText := fun _ => none, equal := fun _ _ => none } keyObjects bits thing signature key
      = some Outcome.chainThrew := by
  have hc := (keyCheck_none_passes keyObjects key).mpr hk
  unfold verifyAsked
  rw [hc, normaliseAsked_of P _ thing (fun _ => rfl), hm]
  simp [Params.asks, hh]

theorem genuine_accepted (m : Msg) (t : List Nat) (hk : key.passes keyObjects = true)
    (hm : normalise P thing = some m) (hh : P.hmac bits key m = Chain.text t)
    (hrefl : ∀ a, P.equal a a = true) :
    verify P keyObjects bits thing (urlForm t) key = Outcome.returned true := by
  have hc := (keyCheck_none_passes keyObjects key).mpr hk
  unfold verify
  rw [hc]
  simp [hm, hh, hrefl]

/-! ## The domain -/

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A thing that is bytes is at most 4096 bytes; one that is a text is at most 4096 code
    units; the signature is at most 4094 code units; every code unit is below 65536; every index is below 256. The
    flag, the digest size and the kind of the key are not bounded. -/
def inDomain (_keyObjects : Bool) (_bits : Bits) (thing : Thing) (signature : List Nat) (key : Key) : Bool :=
  (match thing with
   | Thing.bytes b => decide (b.length ≤ 4096)
   | Thing.text u => decide (u.length ≤ 4096) && u.all (fun c => decide (c < 65536))
   | Thing.other i => decide (i < 256)) &&
  decide (signature.length ≤ 4094) && signature.all (fun c => decide (c < 65536)) &&
  (match key with
   | Key.bytes i => decide (i < 256)
   | Key.text i => decide (i < 256)
   | Key.object _ _ i => decide (i < 256)
   | _ => true)

end Assure.JwaHsVerify
