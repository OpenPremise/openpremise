/-
M-ITSDANGEROUS-UNSIGN: itsdangerous 2.2.0 `Signer.unsign`.

When a signed value is accepted and what is returned: the encoding of a text input, the split at the last
separator, the signature decode, and acceptance under any base key of the key list. The text encoder, the
URL-safe decoder, the digest, the HMAC over the salt and the MAC are parameters. Sources and lines:
premises/nodes/M-ITSDANGEROUS-UNSIGN/CITATION.json.
-/

namespace Assure.ItsdangerousUnsign

/-! ## Inputs and shared tables -/

/-- The argument of `unsign`: bytes as they are, or a text as the list of its code points (clause 0). -/
inductive Input where
  | bytes (b : List UInt8)
  | text (codePoints : List Nat)
  deriving Repr, DecidableEq

/-- The four derivation names of `derive_key`, and every other name. -/
inductive Derivation where
  | concat | djangoConcat | hmac | identity | unknown
  deriving Repr, DecidableEq

/-- Shared table (signer.py 200, 202, 206, 210, 212): the names are compared exactly. -/
def Derivation.ofName (name : String) : Derivation :=
  if name = "concat" then .concat
  else if name = "django-concat" then .djangoConcat
  else if name = "hmac" then .hmac
  else if name = "none" then .identity
  else .unknown

/-- The six bytes `signer` (signer.py 204). -/
def signerWord : List UInt8 := [115, 105, 103, 110, 101, 114]

/-- The byte `=` (encoding.py 33). -/
def padByte : UInt8 := 61

/-- Shared table, clauses 3b to 3e: the key derived from the base key `skey`; `none` for an unknown name
    (clause 4). -/
def deriveKey (dig : List UInt8 → List UInt8) (hmacSalt : List UInt8 → List UInt8 → List UInt8)
    (d : Derivation) (salt skey : List UInt8) : Option (List UInt8) :=
  match d with
  | .concat => some (dig (salt ++ skey))
  | .djangoConcat => some (dig (salt ++ signerWord ++ skey))
  | .hmac => some (hmacSalt skey salt)
  | .identity => some skey
  | .unknown => none

/-- Shared table, clause 3: the signature text followed by `=` up to the least multiple of four not below its
    length. -/
def padSig (s : List UInt8) : List UInt8 :=
  s ++ List.replicate ((4 - s.length % 4) % 4) padByte

/-! ## The shared tables, stated apart from their definitions

`padSig`, `Derivation.ofName` and `deriveKey` stand on both sides of the join: the Prop and the function both call
them, so the join holds for any definition of them. The three theorems below state each one pointwise, with the
bytes written out, so a changed definition fails a theorem. -/

/-- Clause 3, stated apart from the definition: the pad is fewer than four `=` bytes (byte 61) and brings the
    length to a multiple of four. -/
theorem padSig_spec (s : List UInt8) :
    ∃ n, n < 4 ∧ padSig s = s ++ List.replicate n 61 ∧ (padSig s).length % 4 = 0 := by
  refine ⟨(4 - s.length % 4) % 4, Nat.mod_lt _ (by decide), rfl, ?_⟩
  simp only [padSig, List.length_append, List.length_replicate]
  omega

/-- The derivation names, stated apart from the definition: each of the four names is compared exactly, and every
    other name is unknown. -/
theorem Derivation.ofName_spec (name : String) :
    (Derivation.ofName name = .concat ↔ name = "concat") ∧
    (Derivation.ofName name = .djangoConcat ↔ name = "django-concat") ∧
    (Derivation.ofName name = .hmac ↔ name = "hmac") ∧
    (Derivation.ofName name = .identity ↔ name = "none") ∧
    (Derivation.ofName name = .unknown ↔
      name ≠ "concat" ∧ name ≠ "django-concat" ∧ name ≠ "hmac" ∧ name ≠ "none") := by
  unfold Derivation.ofName
  by_cases h1 : name = "concat"
  · subst h1
    simp
  · by_cases h2 : name = "django-concat"
    · subst h2
      simp
    · by_cases h3 : name = "hmac"
      · subst h3
        simp
      · by_cases h4 : name = "none"
        · subst h4
          simp
        · simp [h1, h2, h3, h4]

/-- Clauses 3b to 3e and 4, one equation each, stated apart from the definition; the six bytes are the word
    `signer`. -/
theorem deriveKey_spec (dig : List UInt8 → List UInt8) (hmacSalt : List UInt8 → List UInt8 → List UInt8)
    (salt skey : List UInt8) :
    deriveKey dig hmacSalt .concat salt skey = some (dig (salt ++ skey)) ∧
    deriveKey dig hmacSalt .djangoConcat salt skey = some (dig (salt ++ [115, 105, 103, 110, 101, 114] ++ skey)) ∧
    deriveKey dig hmacSalt .hmac salt skey = some (hmacSalt skey salt) ∧
    deriveKey dig hmacSalt .identity salt skey = some skey ∧
    deriveKey dig hmacSalt .unknown salt skey = none :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

/-! ## The split (clause 2) -/

/-- Clause 2: `v` is `pre`, the separator, `sig`, and the separator does not occur again in what follows the
    first byte of that occurrence. -/
def IsLastSplit (sep v pre sig : List UInt8) : Prop :=
  v = pre ++ sep ++ sig ∧ ¬ sep <:+: sep.tail ++ sig

/-- The program's split: the tail's split when it has one, else the separator as a prefix. -/
def splitLast (sep v : List UInt8) : Option (List UInt8 × List UInt8) :=
  match v with
  | [] => none
  | x :: xs =>
    match splitLast sep xs with
    | some (pre, sig) => some (x :: pre, sig)
    | none => if sep.isPrefixOf (x :: xs) then some ([], (x :: xs).drop sep.length) else none

theorem splitLast_iff (sep v : List UInt8) (hsep : sep ≠ []) :
    (∀ pre sig, splitLast sep v = some (pre, sig) ↔ IsLastSplit sep v pre sig) ∧
    (splitLast sep v = none ↔ ¬ sep <:+: v) := by
  obtain ⟨a, st, rfl⟩ : ∃ a st, sep = a :: st := by
    cases sep with
    | nil => exact absurd rfl hsep
    | cons a st => exact ⟨a, st, rfl⟩
  induction v with
  | nil =>
    refine ⟨fun pre sig => ?_, ?_⟩
    · simp only [splitLast, reduceCtorEq, false_iff, IsLastSplit]
      intro ⟨h, _⟩
      have := congrArg List.length h
      simp at this
    · simp [splitLast]
  | cons x xs ih =>
    obtain ⟨ih1, ih2⟩ := ih
    have hpre : (a :: st).isPrefixOf (x :: xs) = true ↔ (a :: st) <+: x :: xs :=
      List.isPrefixOf_iff_prefix
    refine ⟨fun pre sig => ?_, ?_⟩
    · cases hs : splitLast (a :: st) xs with
      | some p =>
        obtain ⟨pre', sig'⟩ := p
        have h1 := (ih1 pre' sig').1 hs
        simp only [splitLast, hs, Option.some.injEq, Prod.mk.injEq]
        constructor
        · rintro ⟨rfl, rfl⟩
          exact ⟨by rw [h1.1]; rfl, h1.2⟩
        · rintro ⟨hv, hn⟩
          cases pre with
          | nil =>
            simp only [List.nil_append, List.cons_append, List.cons.injEq] at hv
            obtain ⟨rfl, hv⟩ := hv
            exact absurd ⟨pre', sig', by rw [hv] at h1; exact h1.1.symm⟩ hn
          | cons p pre =>
            simp only [List.cons_append, List.cons.injEq] at hv
            obtain ⟨rfl, hv⟩ := hv
            have h2 := (ih1 pre sig).2 ⟨by simp [hv], hn⟩
            rw [hs] at h2
            simp only [Option.some.injEq, Prod.mk.injEq] at h2
            obtain ⟨rfl, rfl⟩ := h2
            exact ⟨rfl, rfl⟩
      | none =>
        have hn := ih2.1 hs
        simp only [splitLast, hs]
        by_cases hp : (a :: st).isPrefixOf (x :: xs) = true
        · simp only [hp, ↓reduceIte]
          obtain ⟨t, ht⟩ := hpre.1 hp
          simp only [List.cons_append, List.cons.injEq] at ht
          obtain ⟨rfl, rfl⟩ := ht
          simp only [Option.some.injEq, Prod.mk.injEq, List.length_cons, List.drop_succ_cons,
            List.drop_left]
          constructor
          · rintro ⟨rfl, rfl⟩
            exact ⟨rfl, hn⟩
          · rintro ⟨hv, _⟩
            cases pre with
            | nil =>
              simp only [List.nil_append, List.cons_append, List.cons.injEq,
                List.append_cancel_left_eq, true_and] at hv
              exact ⟨rfl, hv⟩
            | cons p pre =>
              simp only [List.cons_append, List.cons.injEq] at hv
              exact absurd ⟨pre, sig, by simp [hv.2]⟩ hn
        · simp only [hp, ↓reduceIte, Bool.false_eq_true]
          simp only [reduceCtorEq, false_iff]
          rintro ⟨hv, hn'⟩
          cases pre with
          | nil =>
            exact hp (hpre.2 ⟨sig, by simp [hv]⟩)
          | cons p pre =>
            simp only [List.cons_append, List.cons.injEq] at hv
            exact hn ⟨pre, sig, by simp [hv.2]⟩
    · rw [List.infix_cons_iff]
      cases hs : splitLast (a :: st) xs with
      | some p =>
        have : ¬ splitLast (a :: st) xs = none := by rw [hs]; simp
        simp only [splitLast, hs, reduceCtorEq, false_iff]
        intro h
        exact this (ih2.2 (fun hi => h (Or.inr hi)))
      | none =>
        have hn := ih2.1 hs
        simp only [splitLast, hs, hn, or_false]
        by_cases hp : (a :: st).isPrefixOf (x :: xs) = true
        · simp only [hp, ↓reduceIte]
          simp only [reduceCtorEq, false_iff, Classical.not_not]
          exact hpre.1 hp
        · simp only [hp, ↓reduceIte, Bool.false_eq_true]
          simp only [true_iff]
          exact fun h => hp (hpre.2 h)

/-! ## The outcomes and the Prop (clauses 0 to 5) -/

/-- The outcome of one call. `encodeError`: the text encoder raised (signer.py 246). `noSeparator`:
    `BadSignature` whose payload is `None` (signer.py 249). `refused payload`: `BadSignature` with a bytes payload
    (signer.py 256). `derivationError`: the `TypeError` of signer.py 213. `accepted value`: the returned bytes
    (signer.py 254). -/
inductive Outcome where
  | encodeError
  | noSeparator
  | refused (payload : List UInt8)
  | derivationError
  | accepted (value : List UInt8)
  deriving Repr, DecidableEq

/-- Clause 3a: some base key of the list, under the derivation, gives a key whose MAC of `v` is `m`. -/
def Accepts (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (d : Derivation) (salt : List UInt8) (keys : List (List UInt8)) (v m : List UInt8) : Prop :=
  ∃ k, k ∈ keys ∧ ∃ key, deriveKey dig hmacSalt d salt k = some key ∧ mac key v = m

/-- Clauses 3 to 5, once the bytes are split into the value `v` and the signature text `s`. -/
def AfterSplit (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt : List UInt8) (keys : List (List UInt8))
    (v s : List UInt8) (o : Outcome) : Prop :=
  -- 3, 5: the decoder raises; the refusal carries the value
  (dec (padSig s) = none ∧ o = .refused v) ∨
  (∃ m, dec (padSig s) = some m ∧
    -- 3a, 5: an empty key list refuses, with the value as payload
    ((keys = [] ∧ o = .refused v) ∨
     -- 4: an unknown name with a non-empty key list is the error
     (keys ≠ [] ∧ Derivation.ofName name = .unknown ∧ o = .derivationError) ∨
     -- 3a to 3e, 5: a known name accepts exactly when some base key matches, returning the value
     (keys ≠ [] ∧ Derivation.ofName name ≠ .unknown ∧
       ((Accepts dig hmacSalt mac (Derivation.ofName name) salt keys v m ∧ o = .accepted v) ∨
        (¬ Accepts dig hmacSalt mac (Derivation.ofName name) salt keys v m ∧ o = .refused v)))))

/-- Clauses 1 to 5 over the bytes `b`. -/
def UnsignsBytes (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (b : List UInt8) (o : Outcome) : Prop :=
  -- 1: no separator, a refusal with no payload
  (¬ sep <:+: b ∧ o = .noSeparator) ∨
  -- 2: the split at the last separator, then clauses 3 to 5
  (∃ v s, IsLastSplit sep b v s ∧ AfterSplit dec dig hmacSalt mac name salt keys v s o)

/-- The Prop: the outcome `o` of `unsign` on the input, clauses 0 to 5. -/
def Unsigns
    (utf8 : List Nat → Option (List UInt8)) (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (inp : Input) (o : Outcome) : Prop :=
  match inp with
  -- 0: bytes are taken as they are
  | .bytes b => UnsignsBytes dec dig hmacSalt mac name salt sep keys b o
  -- 0: a text is encoded; an encoder error ends the call
  | .text cps =>
    (utf8 cps = none ∧ o = .encodeError) ∨
    (∃ b, utf8 cps = some b ∧ UnsignsBytes dec dig hmacSalt mac name salt sep keys b o)

/-! ## The program (signer.py 244-256 and 227-242) -/

/-- Bytes containment (signer.py 248), as contiguous occurrence. -/
def occurs (sep : List UInt8) : List UInt8 → Bool
  | [] => sep.isEmpty
  | x :: xs => sep.isPrefixOf (x :: xs) || occurs sep xs

/-- The loop of signer.py 236-242 over the base keys in the order given: `none` is the derivation error,
    `some true` the first match, `some false` no match. -/
def verifyLoop (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (d : Derivation) (salt v m : List UInt8) : List (List UInt8) → Option Bool
  | [] => some false
  | k :: ks =>
    match deriveKey dig hmacSalt d salt k with
    | none => none
    | some key => if mac key v = m then some true else verifyLoop dig hmacSalt mac d salt v m ks

/-- `verify_signature` (signer.py 227-242): decode, then walk the key list from its newest base key. -/
def verifySignature (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt : List UInt8) (keys : List (List UInt8)) (v sig : List UInt8) : Option Bool :=
  match dec (padSig sig) with
  | none => some false
  | some m => verifyLoop dig hmacSalt mac (Derivation.ofName name) salt v m keys.reverse

/-- signer.py 253-256. -/
def afterSplit (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt : List UInt8) (keys : List (List UInt8)) (v sig : List UInt8) : Outcome :=
  match verifySignature dec dig hmacSalt mac name salt keys v sig with
  | none => .derivationError
  | some true => .accepted v
  | some false => .refused v

/-- signer.py 248-256 over the bytes. -/
def unsignBytes (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8)) (b : List UInt8) : Outcome :=
  if occurs sep b then
    match splitLast sep b with
    | none => .noSeparator
    | some (v, sig) => afterSplit dec dig hmacSalt mac name salt keys v sig
  else .noSeparator

/-- `Signer.unsign` (signer.py 244-256). -/
def unsign
    (utf8 : List Nat → Option (List UInt8)) (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (inp : Input) : Outcome :=
  match inp with
  | .bytes b => unsignBytes dec dig hmacSalt mac name salt sep keys b
  | .text cps =>
    match utf8 cps with
    | none => .encodeError
    | some b => unsignBytes dec dig hmacSalt mac name salt sep keys b

/-! ## The join -/

theorem occurs_iff (sep b : List UInt8) : occurs sep b = true ↔ sep <:+: b := by
  induction b with
  | nil => simp [occurs, List.infix_nil]
  | cons x xs ih =>
    rw [List.infix_cons_iff, ← ih, ← List.isPrefixOf_iff_prefix]
    simp [occurs]

theorem verifyLoop_unknown (dig : List UInt8 → List UInt8)
    (hmacSalt mac : List UInt8 → List UInt8 → List UInt8) (salt v m : List UInt8)
    (ks : List (List UInt8)) (h : ks ≠ []) :
    verifyLoop dig hmacSalt mac .unknown salt v m ks = none := by
  cases ks with
  | nil => exact absurd rfl h
  | cons k ks => rfl

theorem verifyLoop_known (dig : List UInt8 → List UInt8)
    (hmacSalt mac : List UInt8 → List UInt8 → List UInt8) (d : Derivation) (hd : d ≠ .unknown)
    (salt v m : List UInt8) (ks : List (List UInt8)) :
    ∃ r, verifyLoop dig hmacSalt mac d salt v m ks = some r ∧
      (r = true ↔ Accepts dig hmacSalt mac d salt ks v m) := by
  induction ks with
  | nil => exact ⟨false, rfl, by simp [Accepts]⟩
  | cons k ks ih =>
    obtain ⟨key, hkey⟩ : ∃ key, deriveKey dig hmacSalt d salt k = some key := by
      cases d <;> simp [deriveKey] at hd ⊢
    by_cases hm : mac key v = m
    · refine ⟨true, by simp [verifyLoop, hkey, hm], ?_⟩
      simp only [true_iff]
      exact ⟨k, List.mem_cons_self, key, hkey, hm⟩
    · obtain ⟨r, hr, hiff⟩ := ih
      refine ⟨r, by simp [verifyLoop, hkey, hm, hr], ?_⟩
      rw [hiff]
      constructor
      · rintro ⟨k', hk', key', h1, h2⟩
        exact ⟨k', List.mem_cons_of_mem _ hk', key', h1, h2⟩
      · rintro ⟨k', hk', key', h1, h2⟩
        rcases List.mem_cons.1 hk' with rfl | hk'
        · rw [hkey] at h1
          cases h1
          exact absurd h2 hm
        · exact ⟨k', hk', key', h1, h2⟩

theorem accepts_reverse (dig : List UInt8 → List UInt8)
    (hmacSalt mac : List UInt8 → List UInt8 → List UInt8) (d : Derivation)
    (salt : List UInt8) (ks : List (List UInt8)) (v m : List UInt8) :
    Accepts dig hmacSalt mac d salt ks.reverse v m ↔ Accepts dig hmacSalt mac d salt ks v m := by
  simp only [Accepts, List.mem_reverse]

theorem afterSplit_iff (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt : List UInt8) (keys : List (List UInt8)) (v s : List UInt8) (o : Outcome) :
    afterSplit dec dig hmacSalt mac name salt keys v s = o ↔
      AfterSplit dec dig hmacSalt mac name salt keys v s o := by
  unfold afterSplit verifySignature AfterSplit
  cases hd : dec (padSig s) with
  | none =>
    simp only [true_and, reduceCtorEq, false_and, exists_false, or_false]
    exact eq_comm
  | some m =>
    simp only [reduceCtorEq, false_and, false_or, Option.some.injEq, exists_eq_left']
    by_cases hk : keys = []
    · subst hk
      simp only [List.reverse_nil, verifyLoop, true_and, ne_eq, not_true_eq_false, false_and,
        or_false]
      exact eq_comm
    · have hk' : keys.reverse ≠ [] := by simpa using hk
      by_cases hu : Derivation.ofName name = .unknown
      · rw [hu, verifyLoop_unknown _ _ _ _ _ _ _ hk']
        simp only [hk, false_and, ne_eq, not_false_eq_true, true_and, not_true_eq_false,
          false_or, or_false]
        exact eq_comm
      · obtain ⟨r, hr, hiff⟩ := verifyLoop_known dig hmacSalt mac _ hu salt v m keys.reverse
        rw [hr]
        rw [accepts_reverse] at hiff
        simp only [hk, false_and, ne_eq, not_false_eq_true, hu, true_and, false_or]
        cases r with
        | true =>
          have ha := hiff.1 rfl
          simp only [ha, true_and, not_true_eq_false, false_and, or_false]
          exact eq_comm
        | false =>
          have ha : ¬ Accepts dig hmacSalt mac (Derivation.ofName name) salt keys v m :=
            fun h => Bool.false_ne_true (hiff.2 h)
          simp only [ha, false_and, not_false_eq_true, true_and, false_or]
          exact eq_comm

theorem unsignBytes_iff (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8)) (b : List UInt8) (o : Outcome)
    (hsep : sep ≠ []) :
    unsignBytes dec dig hmacSalt mac name salt sep keys b = o ↔
      UnsignsBytes dec dig hmacSalt mac name salt sep keys b o := by
  obtain ⟨hsplit, hnone⟩ := splitLast_iff sep b hsep
  unfold unsignBytes UnsignsBytes
  by_cases hin : sep <:+: b
  · simp only [(occurs_iff sep b).2 hin, ↓reduceIte]
    cases hs : splitLast sep b with
    | none => exact absurd (hnone.1 hs) (Classical.not_not.2 hin)
    | some p =>
      obtain ⟨v0, s0⟩ := p
      have h0 := (hsplit v0 s0).1 hs
      simp only [hin, not_true_eq_false, false_and, false_or]
      rw [afterSplit_iff]
      constructor
      · exact fun h => ⟨v0, s0, h0, h⟩
      · rintro ⟨v, s, h, ha⟩
        have := (hsplit v s).2 h
        rw [hs, Option.some.injEq, Prod.mk.injEq] at this
        obtain ⟨rfl, rfl⟩ := this
        exact ha
  · have hno : occurs sep b = false := by
      cases h : occurs sep b
      · rfl
      · exact absurd ((occurs_iff sep b).1 h) hin
    simp only [hno, Bool.false_eq_true, ↓reduceIte]
    simp only [hin, not_false_eq_true, true_and]
    constructor
    · exact fun h => Or.inl h.symm
    · rintro (h | ⟨v, s, h, _⟩)
      · exact h.symm
      · exact absurd ⟨v, s, by rw [h.1, List.append_assoc]⟩ hin

theorem unsign_iff
    (utf8 : List Nat → Option (List UInt8)) (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (inp : Input) (o : Outcome) (hsep : sep ≠ []) :
    unsign utf8 dec dig hmacSalt mac name salt sep keys inp = o ↔
      Unsigns utf8 dec dig hmacSalt mac name salt sep keys inp o := by
  cases inp with
  | bytes b => exact unsignBytes_iff dec dig hmacSalt mac name salt sep keys b o hsep
  | text cps =>
    simp only [unsign, Unsigns]
    cases hu : utf8 cps with
    | none => simp only [true_and, reduceCtorEq, false_and, exists_false, or_false]; exact eq_comm
    | some b =>
      simp only [reduceCtorEq, false_and, Option.some.injEq, exists_eq_left', false_or]
      exact unsignBytes_iff dec dig hmacSalt mac name salt sep keys b o hsep

/-! ## The key list's order -/

theorem unsignsBytes_congr (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys keys' : List (List UInt8)) (b : List UInt8)
    (o : Outcome) (hnil : keys = [] ↔ keys' = []) (hmem : ∀ k, k ∈ keys ↔ k ∈ keys') :
    UnsignsBytes dec dig hmacSalt mac name salt sep keys b o ↔
      UnsignsBytes dec dig hmacSalt mac name salt sep keys' b o := by
  simp only [UnsignsBytes, AfterSplit, Accepts, ne_eq, hnil, hmem]

theorem accept_perm
    (utf8 : List Nat → Option (List UInt8)) (dec : List UInt8 → Option (List UInt8))
    (dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys keys' : List (List UInt8))
    (inp : Input) (hsep : sep ≠ []) (hperm : keys.Perm keys') :
    unsign utf8 dec dig hmacSalt mac name salt sep keys inp =
      unsign utf8 dec dig hmacSalt mac name salt sep keys' inp := by
  have hnil : keys = [] ↔ keys' = [] := by
    constructor
    · rintro rfl; exact hperm.symm.eq_nil
    · rintro rfl; exact hperm.eq_nil
  have hmem : ∀ k, k ∈ keys ↔ k ∈ keys' := fun k => hperm.mem_iff
  have hc : ∀ b o, UnsignsBytes dec dig hmacSalt mac name salt sep keys b o ↔
      UnsignsBytes dec dig hmacSalt mac name salt sep keys' b o :=
    fun b o => unsignsBytes_congr dec dig hmacSalt mac name salt sep keys keys' b o hnil hmem
  have h := (unsign_iff utf8 dec dig hmacSalt mac name salt sep keys inp _ hsep).1 rfl
  refine ((unsign_iff utf8 dec dig hmacSalt mac name salt sep keys' inp _ hsep).2 ?_).symm
  cases inp with
  | bytes b => exact (hc b _).1 h
  | text cps =>
    rcases h with h | ⟨b, hb, h⟩
    · exact Or.inl h
    · exact Or.inr ⟨b, hb, (hc b _).1 h⟩

/-! ## The entry point for the conformance run -/

/-- `unsign` with each parameter read from a finite table by `List.lookup`, falling back to the default beside
    it. Keys: `utf8T` the code-point list; `decT` the padded signature text; `digT` the digest's whole input;
    `hmacSaltT` (base key, salt); `macT` (key, value). The input is the text when `text` is given, else the
    bytes. -/
def unsignTable
    (utf8T : List (List Nat × Option (List UInt8))) (utf8D : Option (List UInt8))
    (decT : List (List UInt8 × Option (List UInt8))) (decD : Option (List UInt8))
    (digT : List (List UInt8 × List UInt8)) (digD : List UInt8)
    (hmacSaltT : List ((List UInt8 × List UInt8) × List UInt8)) (hmacSaltD : List UInt8)
    (macT : List ((List UInt8 × List UInt8) × List UInt8)) (macD : List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (text : Option (List Nat)) (bytes : List UInt8) : Outcome :=
  unsign (fun cps => (utf8T.lookup cps).getD utf8D) (fun s => (decT.lookup s).getD decD)
    (fun x => (digT.lookup x).getD digD) (fun k s => (hmacSaltT.lookup (k, s)).getD hmacSaltD)
    (fun k v => (macT.lookup (k, v)).getD macD) name salt sep keys
    (match text with
     | some cps => Input.text cps
     | none => Input.bytes bytes)

/-! ## The domain -/

/-- The 65 bytes of the library's alphabet (encoding.py 42): the letters a to z, then A to Z, the ten digits, and
    the three bytes `-_=`. The constructor refuses a separator that occurs in it (signer.py 146-151). -/
def alphabet : List UInt8 :=
  [97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122,
   65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90,
   48, 49, 50, 51, 52, 53, 54, 55, 56, 57,
   45, 95, 61]

/-- The alphabet against its description, so a mistyped byte fails here: 26 bytes from 97, 26 from 65, 10 from 48,
    then 45, 95, 61. -/
theorem alphabet_spec :
    alphabet = (List.range 26).map (fun i => (97 + i).toUInt8) ++ (List.range 26).map (fun i => (65 + i).toUInt8) ++
      (List.range 10).map (fun i => (48 + i).toUInt8) ++ [45, 95, 61] := by
  decide

/-- `sep` occurs in the list as a contiguous run. Structural recursion on the list, so the kernel evaluates it. -/
def occursIn (sep : List UInt8) : List UInt8 → Bool
  | [] => sep.isEmpty
  | x :: t => sep.isPrefixOf (x :: t) || occursIn sep t

/-- `occursIn` is the usual relation: `sep` is a contiguous part of the list. -/
theorem occursIn_iff (sep l : List UInt8) : occursIn sep l = true ↔ sep <:+: l := by
  induction l with
  | nil => simp [occursIn]
  | cons x t ih => simp [occursIn, ih, List.infix_cons_iff]

/-- The library's default separator, the one byte `.`, is not in the alphabet. -/
theorem default_sep_admitted : occursIn [46] alphabet = false := by
  decide

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The separator is not empty, is at most 16 bytes and does not occur in the alphabet
    (an instance the constructor returns never has such a separator); the salt is at most 256 bytes; there are at
    most 8 base keys, each at most 256 bytes; the input is at most 2048 bytes, or 2048 code points each below
    1114112. The derivation name is not bounded. -/
def inDomain (_name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (text : Option (List Nat)) (bytes : List UInt8) : Bool :=
  !sep.isEmpty && decide (sep.length ≤ 16) && !occursIn sep alphabet && decide (salt.length ≤ 256) &&
  decide (keys.length ≤ 8) && keys.all (fun k => decide (k.length ≤ 256)) &&
  decide (bytes.length ≤ 2048) && decide ((text.getD []).length ≤ 2048) && (text.getD []).all (fun c => decide (c < 1114112))

theorem inDomain_sep (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (text : Option (List Nat)) (bytes : List UInt8)
    (h : inDomain name salt sep keys text bytes = true) : sep ≠ [] := by
  rintro rfl
  simp [inDomain] at h

/-! ## Signing (a model of `sign`, signer.py 215-225 and 195-196) -/

/-- `sign`: `none` for an empty key list or an unknown name; otherwise the value, the separator and the encoded
    MAC under the key derived from the newest (last) base key. `enc` is the library's encoder. -/
def sign
    (enc dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8))
    (value : List UInt8) : Option (List UInt8) :=
  match keys.getLast? with
  | none => none
  | some k =>
    match deriveKey dig hmacSalt (Derivation.ofName name) salt k with
    | none => none
    | some key => some (value ++ sep ++ enc (mac key value))

theorem unsign_sign
    (utf8 : List Nat → Option (List UInt8)) (dec : List UInt8 → Option (List UInt8))
    (enc dig : List UInt8 → List UInt8) (hmacSalt mac : List UInt8 → List UInt8 → List UInt8)
    (name : String) (salt sep : List UInt8) (keys : List (List UInt8)) (value s : List UInt8)
    (hsign : sign enc dig hmacSalt mac name salt sep keys value = some (value ++ sep ++ s))
    (hdec : ∀ m : List UInt8, dec (padSig (enc m)) = some m)
    (hsep : ¬ sep <:+: sep.tail ++ s) :
    unsign utf8 dec dig hmacSalt mac name salt sep keys (Input.bytes (value ++ sep ++ s)) =
      Outcome.accepted value := by
  have hne : sep ≠ [] := by
    rintro rfl
    exact hsep (List.nil_infix)
  unfold sign at hsign
  cases hl : keys.getLast? with
  | none => simp only [hl, reduceCtorEq] at hsign
  | some k =>
    simp only [hl] at hsign
    cases hk : deriveKey dig hmacSalt (Derivation.ofName name) salt k with
    | none => simp only [hk, reduceCtorEq] at hsign
    | some key =>
      simp only [hk] at hsign
      simp only [Option.some.injEq, List.append_cancel_left_eq] at hsign
      subst hsign
      have hmemk : k ∈ keys := List.mem_of_getLast? hl
      have hkeys : keys ≠ [] := by rintro rfl; simp at hl
      have hu : Derivation.ofName name ≠ .unknown := by
        intro h; rw [h] at hk; cases hk
      refine (unsign_iff utf8 dec dig hmacSalt mac name salt sep keys _ _ hne).2 ?_
      refine Or.inr ⟨value, enc (mac key value), ⟨by simp, hsep⟩, ?_⟩
      refine Or.inr ⟨mac key value, hdec _, Or.inr (Or.inr ⟨hkeys, hu, Or.inl ⟨?_, rfl⟩⟩)⟩
      exact ⟨k, hmemk, key, hk, rfl⟩

theorem isLastSplit_greatest (sep v pre sig pre' sig' : List UInt8)
    (h : IsLastSplit sep v pre sig) (h' : v = pre' ++ sep ++ sig') :
    pre'.length ≤ pre.length := by
  obtain ⟨hv, hn⟩ := h
  rw [hv, List.append_assoc, List.append_assoc] at h'
  rcases List.append_eq_append_iff.1 h' with ⟨a', rfl, ha⟩ | ⟨c', rfl, _⟩
  · cases a' with
    | nil => simp
    | cons y t =>
      exfalso
      cases sep with
      | nil => exact hn (List.nil_infix)
      | cons x st =>
        simp only [List.cons_append, List.cons.injEq] at ha
        exact hn ⟨t, sig', by simp [ha.2]⟩
  · simp

/-! ## Illustrations (closed computations; they certify nothing) -/

-- Under the separator `ba`, the bytes `x`, `ba`, `abab` split into `xbaa` and `b`.
example : splitLast [98, 97] [120, 98, 97, 97, 98, 97, 98] = some ([120, 98, 97, 97], [98]) := rfl

-- Under the separator `aa`, the bytes `x`, `aa`, `ab` split into `xa` and `b`.
example : splitLast [97, 97] [120, 97, 97, 97, 98] = some ([120, 97], [98]) := rfl

end Assure.ItsdangerousUnsign
