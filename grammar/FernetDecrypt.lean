import grammar.PyHmac
import grammar.Base64

/-!
# M-FERNET-DECRYPT: cryptography 50.0.2 `Fernet.decrypt`, the accepting side of one key

The statement is in `premises/nodes/M-FERNET-DECRYPT/CITATION.json`. `Decrypts` (the Prop) is written from its
clauses, one constructor per exit. `decrypt` (the program) follows the control flow of `Fernet.decrypt`,
`Fernet._get_unverified_token_data`, `Fernet._decrypt_data` and `Fernet._verify_signature` in
`src/cryptography/fernet.py`. `decrypt_iff` joins them. The decoder, the clock and the four calls on the decryptor
and the unpadder are parameters (`Params`); `decryptAsked` is the program over answers that may be absent, and
`decryptRun` is the entry point over finite tables.
-/

namespace Assure.FernetDecrypt

/-! ## The types -/

/-- The argument token of decrypt by its Python kind. -/
inductive Tok where
  | bytes (b : List UInt8)    -- an instance of bytes, a subclass included
  | str (cs : List Nat)       -- an instance of str, by its code points
  | other                     -- an object of any other class
  deriving Repr, DecidableEq

/-- What the decoder, base64.urlsafe_b64decode, did with the argument token. -/
inductive Dec where
  | ok (data : List UInt8)    -- it returned these bytes
  | refused                   -- it raised TypeError or binascii.Error, a subclass included
  | raised                    -- it raised anything else
  deriving Repr, DecidableEq

/-- What a finalize call did: decryptor.finalize() or unpadder.finalize(). -/
inductive Final where
  | gave (b : List UInt8)     -- it returned these bytes
  | valueError                -- it raised ValueError, a subclass included
  deriving Repr, DecidableEq

structure Params where
  dec       : Tok → Dec                  -- the decoder on that argument
  now       : Int                        -- the clock's one reading, int(time.time())
  decUpdate : List UInt8 → List UInt8    -- clause 10a: decryptor.update on the ciphertext
  decFinal  : Final                      -- clause 10b: decryptor.finalize()
  unpUpdate : List UInt8 → List UInt8    -- clause 10c: unpadder.update on plaintext_padded
  unpFinal  : Final                      -- clause 10d: unpadder.finalize()

structure Asks where
  dec       : Tok → Option Dec
  now       : Option Int
  decUpdate : List UInt8 → Option (List UInt8)
  decFinal  : Option Final
  unpUpdate : List UInt8 → Option (List UInt8)
  unpFinal  : Option Final

inductive Outcome where
  | typeError                   -- clause 1: TypeError
  | decodeRaised                -- clause 2: the decoder's own exception, unchanged
  | invalid                     -- clauses 2, 3, 4, 7, 8, 9, 10b and 10d: InvalidToken
  | returned (pt : List UInt8)  -- clause 10d: the bytes returned
  deriving Repr, DecidableEq

/-- A byte of the key text as the standard alphabet reads it: '-' as '+', '_' as '/', any other byte as itself. -/
def urlChar (b : UInt8) : Char :=
  if b = 45 then '+' else if b = 95 then '/' else Char.ofNat b.toNat

/-- The constructor's key, decoded, inside the domain: the RFC 4648 decoding of the key text read through
    urlChar; the empty list where that decoding refuses. -/
def keyBytes (key : List UInt8) : List UInt8 :=
  (Assure.Base64.decode (String.ofList (key.map urlChar))).getD []

/-- Clause 9: the instance's signing key, key[:16]. -/
def signingKey (key : List UInt8) : List UInt8 := (keyBytes key).take 16

/-- Clause 5: the big-endian value of a list of bytes. -/
def beNat (bs : List UInt8) : Nat := bs.foldl (fun n b => n * 256 + b.toNat) 0

/-- Clause 6: what int() gives of a float given by its 64 bits, truncated toward zero; none for an infinity or a
    NaN, where int() raises. -/
def secsOfBits (b : Nat) : Option Int :=
  let e := (b / 2 ^ 52) % 2048
  let m := b % 2 ^ 52
  if e = 2047 then none
  else
    let mag : Nat :=
      if e = 0 then 0
      else if 1075 ≤ e then (2 ^ 52 + m) * 2 ^ (e - 1075)
      else (2 ^ 52 + m) / 2 ^ (1075 - e)
    some (if (b / 2 ^ 63) % 2 = 1 then -(mag : Int) else (mag : Int))

/-- Clauses 7 and 8: both time tests pass, or ttl is None. -/
def TimePasses (ttl : Option Int) (ts now : Int) : Prop :=
  ∀ l, ttl = some l → ¬ ts + l < now ∧ ¬ now + 60 < ts

/-! ## The Prop, written from the statement's clauses -/

/-- The outcomes of `decrypt(token, ttl)`, one constructor per exit, each carrying its own test and the passing of
    every earlier one (clause 0: the clauses stand in the order the call runs them). The timestamp is
    `beNat ((data.drop 1).take 8)`, the tag `data.drop (data.length - 32)`, the message
    `data.take (data.length - 32)` and the ciphertext `(data.take (data.length - 32)).drop 25`. -/
inductive Decrypts (P : Params) (key : List UInt8) (tok : Tok) (ttl : Option Int) : Outcome → Prop where
  /-- Clause 1: a token of another kind raises TypeError before anything else is done. -/
  | kind : tok = Tok.other → Decrypts P key tok ttl Outcome.typeError
  /-- Clause 2: the decoder raised TypeError or binascii.Error, and InvalidToken is raised. -/
  | refused : tok ≠ Tok.other → P.dec tok = Dec.refused → Decrypts P key tok ttl Outcome.invalid
  /-- Clause 2: the decoder raised anything else, which leaves decrypt unchanged. -/
  | raised : tok ≠ Tok.other → P.dec tok = Dec.raised → Decrypts P key tok ttl Outcome.decodeRaised
  /-- Clause 3: the data is empty or its first byte is not 0x80. -/
  | version (data : List UInt8) : tok ≠ Tok.other → P.dec tok = Dec.ok data →
      data.head? ≠ some 0x80 → Decrypts P key tok ttl Outcome.invalid
  /-- Clause 4: the data is shorter than 9 bytes. -/
  | short (data : List UInt8) : tok ≠ Tok.other → P.dec tok = Dec.ok data →
      data.head? = some 0x80 → data.length < 9 → Decrypts P key tok ttl Outcome.invalid
  /-- Clauses 5, 6 and 7: with ttl given, the timestamp plus ttl is below the clock's reading. -/
  | expired (data : List UInt8) (l : Int) : tok ≠ Tok.other → P.dec tok = Dec.ok data →
      data.head? = some 0x80 → 9 ≤ data.length → ttl = some l →
      (beNat ((data.drop 1).take 8) : Int) + l < P.now → Decrypts P key tok ttl Outcome.invalid
  /-- Clauses 5, 6 and 8: with ttl given and clause 7 passed, the reading plus 60 is below the timestamp. -/
  | future (data : List UInt8) (l : Int) : tok ≠ Tok.other → P.dec tok = Dec.ok data →
      data.head? = some 0x80 → 9 ≤ data.length → ttl = some l →
      ¬ (beNat ((data.drop 1).take 8) : Int) + l < P.now →
      P.now + 60 < (beNat ((data.drop 1).take 8) : Int) → Decrypts P key tok ttl Outcome.invalid
  /-- Clause 9: the time tests passed or ttl is None, and the tag is not the HMAC of the message. -/
  | untagged (data : List UInt8) : tok ≠ Tok.other → P.dec tok = Dec.ok data →
      data.head? = some 0x80 → 9 ≤ data.length →
      TimePasses ttl (beNat ((data.drop 1).take 8)) P.now →
      data.drop (data.length - 32) ≠
        Assure.PyHmac.hmacSha256 (signingKey key) (data.take (data.length - 32)) →
      Decrypts P key tok ttl Outcome.invalid
  /-- Clauses 10a and 10b: the tag is right and decryptor.finalize() raised ValueError. -/
  | decFail (data : List UInt8) : tok ≠ Tok.other → P.dec tok = Dec.ok data →
      data.head? = some 0x80 → 9 ≤ data.length →
      TimePasses ttl (beNat ((data.drop 1).take 8)) P.now →
      data.drop (data.length - 32) =
        Assure.PyHmac.hmacSha256 (signingKey key) (data.take (data.length - 32)) →
      P.decFinal = Final.valueError → Decrypts P key tok ttl Outcome.invalid
  /-- Clauses 10a to 10d: the tag is right, decryptor.finalize() gave bytes and unpadder.finalize() raised
      ValueError. -/
  | unpFail (data f : List UInt8) : tok ≠ Tok.other → P.dec tok = Dec.ok data →
      data.head? = some 0x80 → 9 ≤ data.length →
      TimePasses ttl (beNat ((data.drop 1).take 8)) P.now →
      data.drop (data.length - 32) =
        Assure.PyHmac.hmacSha256 (signingKey key) (data.take (data.length - 32)) →
      P.decFinal = Final.gave f → P.unpFinal = Final.valueError → Decrypts P key tok ttl Outcome.invalid
  /-- Clauses 10a to 10d: the tag is right and both finalize calls gave bytes; the value returned is
      unpadder.update of the decryptor's joined bytes with unpadder.finalize's bytes joined after them. -/
  | returned (data f u : List UInt8) : tok ≠ Tok.other → P.dec tok = Dec.ok data →
      data.head? = some 0x80 → 9 ≤ data.length →
      TimePasses ttl (beNat ((data.drop 1).take 8)) P.now →
      data.drop (data.length - 32) =
        Assure.PyHmac.hmacSha256 (signingKey key) (data.take (data.length - 32)) →
      P.decFinal = Final.gave f → P.unpFinal = Final.gave u →
      Decrypts P key tok ttl
        (Outcome.returned (P.unpUpdate (P.decUpdate ((data.take (data.length - 32)).drop 25) ++ f) ++ u))

/-! ## The program, written from the control flow of the cited lines -/

/-- Line 112: isinstance(token, (str, bytes)). -/
def isTextOrBytes : Tok → Bool
  | Tok.bytes _ => true
  | Tok.str _ => true
  | Tok.other => false

/-- Lines 120-127 over the decoded data: none where InvalidToken is raised (the empty data, a first byte that is
    not 0x80, fewer than 9 bytes), and otherwise the timestamp int.from_bytes(data[1:9], byteorder big). -/
def parseData (data : List UInt8) : Option Nat :=
  match data with
  | [] => none
  | b :: _ =>
    if b != 0x80 then none
    else if data.length < 9 then none
    else some (beNat ((data.drop 1).take 8))

/-- Line 133: data[-32:], the whole data where it is shorter. -/
def tagOf (data : List UInt8) : List UInt8 := data.drop (data.length - 32)

/-- Line 131: memoryview(data)[:-32], empty where the data is shorter than 32 bytes. -/
def msgOf (data : List UInt8) : List UInt8 := data.take (data.length - 32)

/-- Line 155: mv[25:-32]. -/
def ctOf (data : List UInt8) : List UInt8 := (data.drop 25).take (data.length - 32 - 25)

/-- Lines 129-135 with line 151: the HMAC check passes. -/
def tagOk (key data : List UInt8) : Bool :=
  tagOf data == Assure.PyHmac.hmacSha256 (signingKey key) (msgOf data)

/-- Lines 151-169: the HMAC check, then the four calls on the decryptor and the unpadder. -/
def verifyThen (P : Params) (key data : List UInt8) : Outcome :=
  if tagOk key data then
    let plaintextPadded := P.decUpdate (ctOf data)
    match P.decFinal with
    | Final.valueError => Outcome.invalid
    | Final.gave f =>
      let unpadded := P.unpUpdate (plaintextPadded ++ f)
      match P.unpFinal with
      | Final.valueError => Outcome.invalid
      | Final.gave u => Outcome.returned (unpadded ++ u)
  else Outcome.invalid

/-- Lines 137-169: the time tests where time_info is not None, then lines 151-169. -/
def decryptData (P : Params) (key data : List UInt8) (ts : Nat) (timeInfo : Option (Int × Int)) : Outcome :=
  match timeInfo with
  | none => verifyThen P key data
  | some (l, current) =>
    if (ts : Int) + l < current then Outcome.invalid
    else if current + 60 < (ts : Int) then Outcome.invalid
    else verifyThen P key data

/-- Lines 86-92 with 110-127: the parse, the clock where ttl is given, and the hand-off. -/
def decrypt (P : Params) (key : List UInt8) (tok : Tok) (ttl : Option Int) : Outcome :=
  if isTextOrBytes tok then
    match P.dec tok with
    | Dec.refused => Outcome.invalid
    | Dec.raised => Outcome.decodeRaised
    | Dec.ok data =>
      match parseData data with
      | none => Outcome.invalid
      | some ts =>
        match ttl with
        | none => decryptData P key data ts none
        | some l => decryptData P key data ts (some (l, P.now))
  else Outcome.typeError

/-! ## The program over answers that may be absent -/

/-- Lines 151-169 over answers that may be absent. -/
def verifyThenAsked (Q : Asks) (key data : List UInt8) : Option Outcome :=
  if tagOk key data then
    match Q.decUpdate (ctOf data) with
    | none => none
    | some plaintextPadded =>
      match Q.decFinal with
      | none => none
      | some Final.valueError => some Outcome.invalid
      | some (Final.gave f) =>
        match Q.unpUpdate (plaintextPadded ++ f) with
        | none => none
        | some unpadded =>
          match Q.unpFinal with
          | none => none
          | some Final.valueError => some Outcome.invalid
          | some (Final.gave u) => some (Outcome.returned (unpadded ++ u))
  else some Outcome.invalid

/-- Lines 137-169 over answers that may be absent. -/
def decryptDataAsked (Q : Asks) (key data : List UInt8) (ts : Nat) (timeInfo : Option (Int × Int)) :
    Option Outcome :=
  match timeInfo with
  | none => verifyThenAsked Q key data
  | some (l, current) =>
    if (ts : Int) + l < current then some Outcome.invalid
    else if current + 60 < (ts : Int) then some Outcome.invalid
    else verifyThenAsked Q key data

/-- The program over answers that may be absent: the same control flow, reading the same parameters in the same
    order, and none wherever an answer it reads is absent. -/
def decryptAsked (Q : Asks) (key : List UInt8) (tok : Tok) (ttl : Option Int) : Option Outcome :=
  if isTextOrBytes tok then
    match Q.dec tok with
    | none => none
    | some Dec.refused => some Outcome.invalid
    | some Dec.raised => some Outcome.decodeRaised
    | some (Dec.ok data) =>
      match parseData data with
      | none => some Outcome.invalid
      | some ts =>
        match ttl with
        | none => decryptDataAsked Q key data ts none
        | some l =>
          match Q.now with
          | none => none
          | some n => decryptDataAsked Q key data ts (some (l, n))
  else some Outcome.typeError

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ t a, Q.dec t = some a → P.dec t = a) ∧ (∀ n, Q.now = some n → P.now = n) ∧
  (∀ ct a, Q.decUpdate ct = some a → P.decUpdate ct = a) ∧ (∀ a, Q.decFinal = some a → P.decFinal = a) ∧
  (∀ pp a, Q.unpUpdate pp = some a → P.unpUpdate pp = a) ∧ (∀ a, Q.unpFinal = some a → P.unpFinal = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { dec := fun t => some (P.dec t), now := some P.now,
    decUpdate := fun ct => some (P.decUpdate ct), decFinal := some P.decFinal,
    unpUpdate := fun pp => some (P.unpUpdate pp), unpFinal := some P.unpFinal }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def decryptRun (key : List UInt8) (tok : Tok) (ttl : Option Int) (dec : List (Tok × Dec)) (now : Option Nat)
    (decUpdate : List (List UInt8 × List UInt8)) (decFinal : Option Final)
    (unpUpdate : List (List UInt8 × List UInt8)) (unpFinal : Option Final) : Option Outcome :=
  decryptAsked { dec := ask dec, now := now.bind secsOfBits, decUpdate := ask decUpdate, decFinal := decFinal,
                 unpUpdate := ask unpUpdate, unpFinal := unpFinal } key tok ttl

/-- P gives each row's answer; the clock's row is a float's 64 bits, and P's reading is what int() gives of it. -/
def Covers (dec : List (Tok × Dec)) (now : Option Nat)
    (decUpdate : List (List UInt8 × List UInt8)) (decFinal : Option Final)
    (unpUpdate : List (List UInt8 × List UInt8)) (unpFinal : Option Final) (P : Params) : Prop :=
  (∀ t a, (t, a) ∈ dec → P.dec t = a) ∧ (∀ b n, now = some b → secsOfBits b = some n → P.now = n) ∧
  (∀ ct a, (ct, a) ∈ decUpdate → P.decUpdate ct = a) ∧ (∀ a, decFinal = some a → P.decFinal = a) ∧
  (∀ pp a, (pp, a) ∈ unpUpdate → P.unpUpdate pp = a) ∧ (∀ a, unpFinal = some a → P.unpFinal = a)

/-! ## The domain and the environment -/

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The key argument is bytes whose RFC 4648 decoding, with '-' and '_' read as '+'
    and '/', is 32 bytes; a bytes argument holds at most 4096 bytes; a str argument holds at most 4096 code points,
    each at most 0x10FFFF; a ttl, where given, lies between minus and plus 2 to the 63. An argument of another kind
    is not bounded. -/
def inDomain (key : List UInt8) (tok : Tok) (ttl : Option Int) : Bool :=
  decide ((keyBytes key).length = 32) &&
  (match tok with
   | Tok.bytes b => decide (b.length ≤ 4096)
   | Tok.str s => decide (s.length ≤ 4096) && s.all (fun c => decide (c ≤ 1114111))
   | Tok.other => true) &&
  (match ttl with
   | none => true
   | some l => decide (-(9223372036854775808 : Int) ≤ l) && decide (l ≤ 9223372036854775808))

/-- The environment: the clock answers for which agreement with the library is claimed, read from the recorded
    answer alone. A recorded answer is the 64 bits of a float that is neither an infinity nor a NaN, so that
    int() of it returns. A call that read no clock passes. No theorem takes this as a hypothesis. -/
def clockInScope (now : Option Nat) : Bool :=
  match now with
  | none => true
  | some b => decide (b < 18446744073709551616) && (secsOfBits b).isSome

/-! ## Lemmas about the program's pieces -/

theorem isTextOrBytes_false (tok : Tok) : isTextOrBytes tok = false ↔ tok = Tok.other := by
  cases tok <;> simp [isTextOrBytes]

theorem isTextOrBytes_true (tok : Tok) : isTextOrBytes tok = true ↔ tok ≠ Tok.other := by
  cases tok <;> simp [isTextOrBytes]

theorem parseData_none (data : List UInt8) :
    parseData data = none ↔ (data.head? ≠ some 0x80 ∨ data.length < 9) := by
  cases data with
  | nil => simp [parseData]
  | cons b r =>
    by_cases hb : b = 0x80
    · subst hb
      simp [parseData]
      constructor <;> intro h <;> omega
    · simp [parseData, hb]

theorem parseData_some (data : List UInt8) (ts : Nat) :
    parseData data = some ts ↔
      (data.head? = some 0x80 ∧ 9 ≤ data.length ∧ ts = beNat ((data.drop 1).take 8)) := by
  cases data with
  | nil => simp [parseData]
  | cons b r =>
    by_cases hb : b = 0x80
    · subst hb
      by_cases hl : (0x80 :: r).length < 9
      · simp only [List.length_cons] at hl
        simp [parseData, hl]
        omega
      · simp only [List.length_cons] at hl
        simp [parseData, hl]
        constructor
        · intro h; exact ⟨by omega, h.symm⟩
        · intro h; exact h.2.symm
    · simp [parseData, hb]

theorem ctOf_eq (data : List UInt8) : ctOf data = (data.take (data.length - 32)).drop 25 := by
  simp only [ctOf, List.drop_take]

theorem tagOk_iff (key data : List UInt8) :
    tagOk key data = true ↔
      data.drop (data.length - 32) = Assure.PyHmac.hmacSha256 (signingKey key) (data.take (data.length - 32)) := by
  simp [tagOk, tagOf, msgOf]

theorem tagOk_false (key data : List UInt8) :
    tagOk key data = false ↔
      data.drop (data.length - 32) ≠ Assure.PyHmac.hmacSha256 (signingKey key) (data.take (data.length - 32)) := by
  simp [tagOk, tagOf, msgOf]

theorem decrypt_ok (P : Params) (key : List UInt8) (tok : Tok) (ttl : Option Int) (data : List UInt8)
    (h0 : tok ≠ Tok.other) (hd : P.dec tok = Dec.ok data) :
    decrypt P key tok ttl =
      (match parseData data with
       | none => Outcome.invalid
       | some ts =>
         match ttl with
         | none => decryptData P key data ts none
         | some l => decryptData P key data ts (some (l, P.now))) := by
  have h1 : isTextOrBytes tok = true := (isTextOrBytes_true tok).2 h0
  simp only [decrypt, h1, ite_true, hd]

/-- Where clauses 1 to 8 have passed, the program's remaining step is lines 151-169. -/
theorem decrypt_passed (P : Params) (key : List UInt8) (tok : Tok) (ttl : Option Int) (data : List UInt8)
    (h0 : tok ≠ Tok.other) (hd : P.dec tok = Dec.ok data) (hv : data.head? = some 0x80) (hl : 9 ≤ data.length)
    (ht : TimePasses ttl (beNat ((data.drop 1).take 8)) P.now) :
    decrypt P key tok ttl = verifyThen P key data := by
  have hp : parseData data = some (beNat ((data.drop 1).take 8)) := (parseData_some data _).2 ⟨hv, hl, rfl⟩
  rw [decrypt_ok P key tok ttl data h0 hd, hp]
  cases ttl with
  | none => simp only [decryptData]
  | some l =>
    have ⟨h7, h8⟩ := ht l rfl
    simp only [decryptData, h7, h8, ite_false]

theorem verifyThen_sound (P : Params) (key : List UInt8) (tok : Tok) (ttl : Option Int) (data : List UInt8)
    (h0 : tok ≠ Tok.other) (hd : P.dec tok = Dec.ok data) (hv : data.head? = some 0x80) (hl : 9 ≤ data.length)
    (ht : TimePasses ttl (beNat ((data.drop 1).take 8)) P.now) :
    Decrypts P key tok ttl (verifyThen P key data) := by
  cases hg : tagOk key data with
  | false =>
    simp only [verifyThen, hg]
    exact Decrypts.untagged data h0 hd hv hl ht ((tagOk_false key data).1 hg)
  | true =>
    have hg' := (tagOk_iff key data).1 hg
    cases hf : P.decFinal with
    | valueError =>
      simp only [verifyThen, hg, ite_true, hf]
      exact Decrypts.decFail data h0 hd hv hl ht hg' hf
    | gave f =>
      cases hu : P.unpFinal with
      | valueError =>
        simp only [verifyThen, hg, ite_true, hf, hu]
        exact Decrypts.unpFail data f h0 hd hv hl ht hg' hf hu
      | gave u =>
        simp only [verifyThen, hg, ite_true, hf, hu, ctOf_eq]
        exact Decrypts.returned data f u h0 hd hv hl ht hg' hf hu

/-- The program's outcome satisfies the Prop. -/
theorem decrypt_sound (P : Params) (key : List UInt8) (tok : Tok) (ttl : Option Int) :
    Decrypts P key tok ttl (decrypt P key tok ttl) := by
  cases hk : isTextOrBytes tok with
  | false =>
    simp only [decrypt, hk]
    exact Decrypts.kind ((isTextOrBytes_false tok).1 hk)
  | true =>
    have h0 := (isTextOrBytes_true tok).1 hk
    cases hd : P.dec tok with
    | refused =>
      simp only [decrypt, hk, ite_true, hd]
      exact Decrypts.refused h0 hd
    | raised =>
      simp only [decrypt, hk, ite_true, hd]
      exact Decrypts.raised h0 hd
    | ok data =>
      rw [decrypt_ok P key tok ttl data h0 hd]
      cases hp : parseData data with
      | none =>
        simp only []
        rcases (parseData_none data).1 hp with hv | hl
        · exact Decrypts.version data h0 hd hv
        · by_cases hv : data.head? = some 0x80
          · exact Decrypts.short data h0 hd hv hl
          · exact Decrypts.version data h0 hd hv
      | some ts =>
        obtain ⟨hv, hl, hts⟩ := (parseData_some data ts).1 hp
        subst hts
        cases ttl with
        | none =>
          simp only [decryptData]
          exact verifyThen_sound P key tok none data h0 hd hv hl (fun l h => by cases h)
        | some l =>
          simp only [decryptData]
          by_cases h7 : (beNat ((data.drop 1).take 8) : Int) + l < P.now
          · simp only [h7, ite_true]
            exact Decrypts.expired data l h0 hd hv hl rfl h7
          · by_cases h8 : P.now + 60 < (beNat ((data.drop 1).take 8) : Int)
            · simp only [h7, h8, ite_true, ite_false]
              exact Decrypts.future data l h0 hd hv hl rfl h7 h8
            · simp only [h7, h8, ite_false]
              exact verifyThen_sound P key tok (some l) data h0 hd hv hl
                (fun l' h => by cases h; exact ⟨h7, h8⟩)

/-- Each case of the Prop is the program's outcome. -/
theorem decrypt_complete (P : Params) (key : List UInt8) (tok : Tok) (ttl : Option Int) (o : Outcome)
    (h : Decrypts P key tok ttl o) : decrypt P key tok ttl = o := by
  cases h with
  | kind h0 =>
    have hk : isTextOrBytes tok = false := (isTextOrBytes_false tok).2 h0
    simp only [decrypt, hk]
    rfl
  | refused h0 hd =>
    have hk := (isTextOrBytes_true tok).2 h0
    simp only [decrypt, hk, ite_true, hd]
  | raised h0 hd =>
    have hk := (isTextOrBytes_true tok).2 h0
    simp only [decrypt, hk, ite_true, hd]
  | version data h0 hd hv =>
    have hp : parseData data = none := (parseData_none data).2 (Or.inl hv)
    rw [decrypt_ok P key tok ttl data h0 hd, hp]
  | short data h0 hd _ hl =>
    have hp : parseData data = none := (parseData_none data).2 (Or.inr hl)
    rw [decrypt_ok P key tok ttl data h0 hd, hp]
  | expired data l h0 hd hv hl ht h7 =>
    subst ht
    have hp : parseData data = some (beNat ((data.drop 1).take 8)) := (parseData_some data _).2 ⟨hv, hl, rfl⟩
    rw [decrypt_ok P key tok (some l) data h0 hd, hp]
    simp only [decryptData, h7, ite_true]
  | future data l h0 hd hv hl ht h7 h8 =>
    subst ht
    have hp : parseData data = some (beNat ((data.drop 1).take 8)) := (parseData_some data _).2 ⟨hv, hl, rfl⟩
    rw [decrypt_ok P key tok (some l) data h0 hd, hp]
    simp only [decryptData, h7, h8, ite_true, ite_false]
  | untagged data h0 hd hv hl ht hg =>
    rw [decrypt_passed P key tok ttl data h0 hd hv hl ht]
    have hg' := (tagOk_false key data).2 hg
    simp only [verifyThen, hg']
    rfl
  | decFail data h0 hd hv hl ht hg hf =>
    rw [decrypt_passed P key tok ttl data h0 hd hv hl ht]
    have hg' := (tagOk_iff key data).2 hg
    simp only [verifyThen, hg', ite_true, hf]
  | unpFail data f h0 hd hv hl ht hg hf hu =>
    rw [decrypt_passed P key tok ttl data h0 hd hv hl ht]
    have hg' := (tagOk_iff key data).2 hg
    simp only [verifyThen, hg', ite_true, hf, hu]
  | returned data f u h0 hd hv hl ht hg hf hu =>
    rw [decrypt_passed P key tok ttl data h0 hd hv hl ht]
    have hg' := (tagOk_iff key data).2 hg
    simp only [verifyThen, hg', ite_true, hf, hu, ctOf_eq]

/-! ## The join and the named theorems -/

variable (P : Params) (Q : Asks) (key : List UInt8) (tok : Tok) (ttl : Option Int)

/-- The join: the program computes the Prop, for every parameter set and every input. -/
theorem decrypt_iff (o : Outcome) : decrypt P key tok ttl = o ↔ Decrypts P key tok ttl o := by
  constructor
  · intro h
    subst h
    exact decrypt_sound P key tok ttl
  · exact decrypt_complete P key tok ttl o

theorem verifyThenAsked_sound (data : List UInt8) (o : Outcome) (h : verifyThenAsked Q key data = some o)
    (hA : Agrees Q P) : verifyThen P key data = o := by
  obtain ⟨_, _, hdu, hdf, huu, huf⟩ := hA
  unfold verifyThenAsked at h
  unfold verifyThen
  split at h
  · rename_i hg
    simp only [hg, ite_true]
    split at h
    · cases h
    · rename_i pp hpp
      rw [hdu _ _ hpp]
      split at h
      · cases h
      · rename_i hf
        rw [hdf _ hf]
        cases h
        rfl
      · rename_i f hf
        rw [hdf _ hf]
        simp only []
        split at h
        · cases h
        · rename_i up hup
          rw [huu _ _ hup]
          split at h
          · cases h
          · rename_i hu
            rw [huf _ hu]
            cases h
            rfl
          · rename_i u hu
            rw [huf _ hu]
            cases h
            rfl
  · rename_i hg
    simp only [hg]
    cases h
    rfl

theorem decryptDataAsked_sound (data : List UInt8) (ts : Nat) (ti : Option (Int × Int)) (o : Outcome)
    (h : decryptDataAsked Q key data ts ti = some o) (hA : Agrees Q P) : decryptData P key data ts ti = o := by
  unfold decryptDataAsked at h
  unfold decryptData
  split at h
  · exact verifyThenAsked_sound P Q key data o h hA
  · split at h
    · rename_i h7
      simp only [h7, ite_true]
      cases h
      rfl
    · rename_i h7
      split at h
      · rename_i h8
        simp only [h7, h8, ite_true, ite_false]
        cases h
        rfl
      · rename_i h8
        simp only [h7, h8, ite_false]
        exact verifyThenAsked_sound P Q key data o h hA

theorem decryptAsked_sound (o : Outcome) (h : decryptAsked Q key tok ttl = some o)
    (hA : Agrees Q P) : decrypt P key tok ttl = o := by
  have hA' := hA
  obtain ⟨hdec, hnow, _, _, _, _⟩ := hA'
  unfold decryptAsked at h
  unfold decrypt
  split at h
  · rename_i hk
    simp only [hk, ite_true]
    split at h
    · cases h
    · rename_i hq
      rw [hdec _ _ hq]
      cases h
      rfl
    · rename_i hq
      rw [hdec _ _ hq]
      cases h
      rfl
    · rename_i data hq
      rw [hdec _ _ hq]
      simp only []
      split at h
      · rename_i hp
        (try rw [hp])
        cases h
        rfl
      · rename_i ts hp
        (try rw [hp])
        split at h
        · exact decryptDataAsked_sound P Q key data ts none o h hA
        · split at h
          · cases h
          · rename_i n hn
            rw [hnow _ hn]
            exact decryptDataAsked_sound P Q key data ts _ o h hA
  · rename_i hk
    simp only [hk]
    cases h
    rfl

theorem verifyThenAsked_total (data : List UInt8) :
    verifyThenAsked P.asks key data = some (verifyThen P key data) := by
  unfold verifyThenAsked verifyThen
  cases tagOk key data with
  | false => rfl
  | true =>
    simp only [ite_true, Params.asks]
    cases P.decFinal with
    | valueError => rfl
    | gave f =>
      cases P.unpFinal with
      | valueError => rfl
      | gave u => rfl

theorem decryptDataAsked_total (data : List UInt8) (ts : Nat) (ti : Option (Int × Int)) :
    decryptDataAsked P.asks key data ts ti = some (decryptData P key data ts ti) := by
  unfold decryptDataAsked decryptData
  cases ti with
  | none => exact verifyThenAsked_total P key data
  | some p =>
    obtain ⟨l, c⟩ := p
    simp only []
    by_cases h7 : (ts : Int) + l < c
    · simp only [h7, ite_true]
    · by_cases h8 : c + 60 < (ts : Int)
      · simp only [h7, h8, ite_true, ite_false]
      · simp only [h7, h8, ite_false]
        exact verifyThenAsked_total P key data

theorem decryptAsked_total : decryptAsked P.asks key tok ttl = some (decrypt P key tok ttl) := by
  unfold decryptAsked decrypt
  cases isTextOrBytes tok with
  | false => rfl
  | true =>
    simp only [ite_true, Params.asks]
    cases P.dec tok with
    | refused => rfl
    | raised => rfl
    | ok data =>
      simp only []
      cases parseData data with
      | none => rfl
      | some ts =>
        cases ttl with
        | none => exact decryptDataAsked_total P key data ts none
        | some l => exact decryptDataAsked_total P key data ts (some (l, P.now))

-- a helper for decryptRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => cases h
  | cons p r ih =>
    obtain ⟨k', a'⟩ := p
    unfold ask at h
    split at h
    · rename_i hk
      cases h
      subst hk
      exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih h)

theorem decryptRun_sound (dec : List (Tok × Dec)) (now : Option Nat)
    (decUpdate : List (List UInt8 × List UInt8)) (decFinal : Option Final)
    (unpUpdate : List (List UInt8 × List UInt8)) (unpFinal : Option Final) (o : Outcome)
    (h : decryptRun key tok ttl dec now decUpdate decFinal unpUpdate unpFinal = some o)
    (hC : Covers dec now decUpdate decFinal unpUpdate unpFinal P) :
    decrypt P key tok ttl = o := by
  obtain ⟨hdec, hnow, hdu, hdf, huu, huf⟩ := hC
  refine decryptAsked_sound P _ key tok ttl o h ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro t a ht
    exact hdec t a (ask_mem dec t a ht)
  · intro n hn
    cases hb : now with
    | none => rw [hb] at hn; cases hn
    | some b =>
      rw [hb] at hn
      exact hnow b n hb hn
  · intro ct a ht
    exact hdu ct a (ask_mem decUpdate ct a ht)
  · exact hdf
  · intro pp a ht
    exact huu pp a (ask_mem unpUpdate pp a ht)
  · exact huf

/-- The call returns exactly when the token is text or bytes, decodes to data with the version byte and at least
    9 bytes, passes both time tests or has no ttl, carries the HMAC of the rest, and both finalize calls give bytes;
    the value returned is then unpadder.update on the decryptor's joined bytes with unpadder.finalize's bytes
    joined after them. -/
theorem returns_iff (pt : List UInt8) :
    decrypt P key tok ttl = Outcome.returned pt ↔
    tok ≠ Tok.other ∧ ∃ data, P.dec tok = Dec.ok data ∧ data.head? = some 0x80 ∧ 9 ≤ data.length ∧
      TimePasses ttl (beNat ((data.drop 1).take 8)) P.now ∧
      data.drop (data.length - 32) = Assure.PyHmac.hmacSha256 (signingKey key) (data.take (data.length - 32)) ∧
      ∃ f u, P.decFinal = Final.gave f ∧ P.unpFinal = Final.gave u ∧
        pt = P.unpUpdate (P.decUpdate ((data.take (data.length - 32)).drop 25) ++ f) ++ u := by
  rw [decrypt_iff]
  constructor
  · intro h
    cases h with
    | returned data f u h0 hd hv hl ht hg hf hu =>
      exact ⟨h0, data, hd, hv, hl, ht, hg, f, u, hf, hu, rfl⟩
  · intro ⟨h0, data, hd, hv, hl, ht, hg, f, u, hf, hu, hpt⟩
    subst hpt
    exact Decrypts.returned data f u h0 hd hv hl ht hg hf hu

/-- An expired token is refused whatever its tag and whatever the four calls would answer. -/
theorem stale_refused (data : List UInt8) (l : Int) (h0 : tok ≠ Tok.other) (h : P.dec tok = Dec.ok data)
    (hv : data.head? = some 0x80) (hl : 9 ≤ data.length) (ht : ttl = some l)
    (hs : (beNat ((data.drop 1).take 8) : Int) + l < P.now) :
    decrypt P key tok ttl = Outcome.invalid :=
  (decrypt_iff P key tok ttl Outcome.invalid).2 (Decrypts.expired data l h0 h hv hl ht hs)

theorem verifyThen_untagged (P : Params) (key data : List UInt8) (hg : tagOk key data = false) :
    verifyThen P key data = Outcome.invalid := by
  simp only [verifyThen, hg]
  rfl

/-- Where the tag fails, the answers of the four calls change nothing. -/
theorem untagged_never_decrypted (du uu : List UInt8 → List UInt8) (df uf : Final)
    (hg : ∀ data, P.dec tok = Dec.ok data →
      data.drop (data.length - 32) ≠ Assure.PyHmac.hmacSha256 (signingKey key) (data.take (data.length - 32))) :
    decrypt { P with decUpdate := du, decFinal := df, unpUpdate := uu, unpFinal := uf } key tok ttl =
      decrypt P key tok ttl := by
  unfold decrypt
  cases hk : isTextOrBytes tok with
  | false => rfl
  | true =>
    simp only [ite_true]
    cases hd : P.dec tok with
    | refused => rfl
    | raised => rfl
    | ok data =>
      have hg' : tagOk key data = false := (tagOk_false key data).2 (hg data hd)
      simp only []
      cases parseData data with
      | none => rfl
      | some ts =>
        cases ttl with
        | none =>
          simp only [decryptData, verifyThen_untagged _ key data hg']
        | some l =>
          simp only [decryptData, verifyThen_untagged _ key data hg']

/-- With ttl None, the clock's reading changes nothing. -/
theorem no_clock_without_ttl (n : Int) :
    decrypt { P with now := n } key tok none = decrypt P key tok none := by
  rfl

end Assure.FernetDecrypt
