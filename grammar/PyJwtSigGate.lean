/-
M-PYJWT-SIGGATE: PyJWT 2.15.1's signature gate, `PyJWS.decode_complete` with signature verification on, and
`PyJWS._verify_signature` (`jwt/api_jws.py`). The statement's clauses are in
`premises/nodes/M-PYJWT-SIGGATE/NOTES.md` and `CITATION.json`. A text is the list of its code points.

The functions the gate hands a decision to (the registry lookup, key preparation, the key-length check and the
verifier) are parameters, in `Params`.
-/

namespace Assure.PyJwtSigGate

/-- The header's `alg` member, as the gate reads it. -/
inductive HeaderAlg where
  /-- the header has no `alg` member (clause 2) -/
  | missing
  /-- present, falsy and not a text (clause 2) -/
  | falsy
  /-- a text; `text []` is the empty text and is falsy (clause 2) -/
  | text (name : List Nat)
  /-- present, truthy and not a text -/
  | other
  deriving Repr, DecidableEq

/-- The key the caller passed. -/
inductive KeyKind where
  /-- a `PyJWK` bound to this algorithm name (clause 3) -/
  | jwk (name : List Nat)
  /-- any other key (clause 4) -/
  | other
  deriving Repr, DecidableEq

/-- The answer of the chosen object's `prepare_key` (clause 5). -/
inductive PrepResult where
  /-- returned -/
  | prepared
  /-- raised `InvalidKeyError` -/
  | refused
  /-- raised another exception -/
  | raised
  deriving Repr, DecidableEq

/-- The parameters, each indexed by algorithm name and standing for this call's key, signing input and
    signature. -/
structure Params where
  /-- the instance registry's lookup returned an entry for this name (clause 4) -/
  registered        : List Nat → Bool
  /-- the lookup for a header algorithm that is not text: false, a `KeyError`; true, another exception
      (clause 4) -/
  otherLookupRaises : Bool
  /-- the chosen object's `prepare_key` (clause 5) -/
  prep              : List Nat → PrepResult
  /-- its `check_key_length` returned a true value (clause 6) -/
  lengthMsg         : List Nat → Bool
  /-- its `verify` returned a true value (clause 7) -/
  verify            : List Nat → Bool

/-- How the gate leaves. -/
inductive Outcome where
  /-- `DecodeError`, the precondition's message (clause 1) -/
  | preconditionRefused
  /-- `InvalidAlgorithmError`, "Algorithm not specified" (clause 2) -/
  | algNotSpecified
  /-- `InvalidAlgorithmError`, "The specified alg value is not allowed" (clause 2) -/
  | algNotAllowed
  /-- `InvalidAlgorithmError`, the header's algorithm is not the key's (clause 3) -/
  | algNotKeys
  /-- `InvalidAlgorithmError`, "Algorithm not supported" (clause 4) -/
  | algNotSupported
  /-- the registry lookup raised another exception (clause 4) -/
  | lookupRaised
  /-- `prepare_key` raised `InvalidKeyError` (clause 5) -/
  | prepRefused
  /-- `prepare_key` raised another exception (clause 5) -/
  | prepRaised
  /-- `InvalidKeyError` with the key-length message (clause 6) -/
  | keyLengthRefused
  /-- `InvalidSignatureError`, "Signature verification failed"; warned: the warning was issued (clause 7) -/
  | signatureRefused (warned : Bool)
  /-- the call returns; warned: the warning was issued (clause 7) -/
  | passes (warned : Bool)
  deriving Repr, DecidableEq

/-! ## The Prop, from the statement's clauses -/

/-- Clause 2: `l` is the list the membership test reads: the passed list, or, when none was passed and the key is a
    `PyJWK`, the one-element list of the key's algorithm name. -/
def Listed (allow : Option (List (List Nat))) (key : KeyKind) (l : List (List Nat)) : Prop :=
  allow = some l ∨ (allow = none ∧ ∃ m, key = KeyKind.jwk m ∧ l = [m])

/-- Clause 2: the header's algorithm passes the test at the one raise for a present `alg`: it is a non-empty text
    that is an element of every list the test reads, or it is truthy and not a text and no list is read. -/
def AlgPasses (allow : Option (List (List Nat))) (key : KeyKind) (alg : HeaderAlg) : Prop :=
  (∃ n, alg = HeaderAlg.text n ∧ n ≠ [] ∧ ∀ l, Listed allow key l → n ∈ l) ∨
  (alg = HeaderAlg.other ∧ ∀ l, ¬ Listed allow key l)

/-- Clauses 3 and 4: the algorithm object chosen is the one at the name `n`: the `PyJWK`'s own, when the header's
    algorithm equals the key's name, or the registry's entry for the header's text. -/
def Chooses (P : Params) (key : KeyKind) (alg : HeaderAlg) (n : List Nat) : Prop :=
  (∃ m, key = KeyKind.jwk m ∧ alg = HeaderAlg.text m ∧ n = m) ∨
  (key = KeyKind.other ∧ alg = HeaderAlg.text n ∧ P.registered n = true)

/-- Clauses 5 to 7, once the object at the name `n` is chosen. -/
inductive Tail (P : Params) (strict : Bool) (n : List Nat) : Outcome → Prop where
  /-- clause 5: preparation raised `InvalidKeyError` -/
  | prepRefused (h : P.prep n = PrepResult.refused) : Tail P strict n Outcome.prepRefused
  /-- clause 5: preparation raised another exception -/
  | prepRaised (h : P.prep n = PrepResult.raised) : Tail P strict n Outcome.prepRaised
  /-- clause 6: a key-length message with the strict option on -/
  | keyLength (hp : P.prep n = PrepResult.prepared) (hm : P.lengthMsg n = true) (hs : strict = true) :
      Tail P strict n Outcome.keyLengthRefused
  /-- clauses 6 and 7: past the key-length check (warned exactly when there was a message), the verifier said no -/
  | sigRefused (hp : P.prep n = PrepResult.prepared) (hs : P.lengthMsg n = true → strict = false)
      (hv : P.verify n = false) : Tail P strict n (Outcome.signatureRefused (P.lengthMsg n))
  /-- clauses 6 and 7: past the key-length check, the verifier said yes -/
  | passes (hp : P.prep n = PrepResult.prepared) (hs : P.lengthMsg n = true → strict = false)
      (hv : P.verify n = true) : Tail P strict n (Outcome.passes (P.lengthMsg n))

/-- Clauses 2 to 7: a direct call to `_verify_signature`. One case per exit, each carrying its own test and the
    passing of every earlier test. -/
inductive VerifySignature (P : Params) (allow : Option (List (List Nat))) (key : KeyKind) (alg : HeaderAlg)
    (strict : Bool) : Outcome → Prop where
  /-- clause 2: no `alg` member -/
  | algNotSpecified (h : alg = HeaderAlg.missing) : VerifySignature P allow key alg strict Outcome.algNotSpecified
  /-- clause 2: a falsy `alg`, or one the list's membership test refuses -/
  | algNotAllowed (h0 : alg ≠ HeaderAlg.missing) (h : ¬ AlgPasses allow key alg) :
      VerifySignature P allow key alg strict Outcome.algNotAllowed
  /-- clause 3: a `PyJWK` whose name the header's algorithm does not equal -/
  | algNotKeys (m : List Nat) (h0 : AlgPasses allow key alg) (hk : key = KeyKind.jwk m)
      (h : alg ≠ HeaderAlg.text m) : VerifySignature P allow key alg strict Outcome.algNotKeys
  /-- clause 4: the lookup's `KeyError` -/
  | algNotSupported (h0 : AlgPasses allow key alg) (hk : key = KeyKind.other)
      (h : (∃ n, alg = HeaderAlg.text n ∧ P.registered n = false) ∨
           (alg = HeaderAlg.other ∧ P.otherLookupRaises = false)) :
      VerifySignature P allow key alg strict Outcome.algNotSupported
  /-- clause 4: the lookup raised another exception -/
  | lookupRaised (h0 : AlgPasses allow key alg) (hk : key = KeyKind.other) (ha : alg = HeaderAlg.other)
      (h : P.otherLookupRaises = true) : VerifySignature P allow key alg strict Outcome.lookupRaised
  /-- clauses 3 to 7: the object at `n` is chosen and clauses 5 to 7 decide -/
  | chosen (n : List Nat) (o : Outcome) (h0 : AlgPasses allow key alg) (hc : Chooses P key alg n)
      (ht : Tail P strict n o) : VerifySignature P allow key alg strict o

/-- Clause 1: the precondition of `decode_complete`, which refuses a call whose list is None or empty when the key
    is not a `PyJWK`. -/
def Precondition (allow : Option (List (List Nat))) (key : KeyKind) : Prop :=
  (allow = none ∨ allow = some []) ∧ key = KeyKind.other

/-- Clauses 1 to 7: a call through `PyJWS.decode_complete` with verification on. -/
inductive Gate (P : Params) (allow : Option (List (List Nat))) (key : KeyKind) (alg : HeaderAlg)
    (strict : Bool) : Outcome → Prop where
  /-- clause 1: refused before the signed value is read -/
  | precondition (h : Precondition allow key) : Gate P allow key alg strict Outcome.preconditionRefused
  /-- clauses 2 to 7: past the precondition, `_verify_signature` decides -/
  | verify (o : Outcome) (h : ¬ Precondition allow key) (hv : VerifySignature P allow key alg strict o) :
      Gate P allow key alg strict o

/-! ## The program, from the source's control flow -/

/-- Lines 438-446, after preparation returned. -/
def afterPrepare (P : Params) (strict : Bool) (n : List Nat) : Outcome :=
  let msg := P.lengthMsg n
  if msg && strict then Outcome.keyLengthRefused
  else if P.verify n then Outcome.passes msg else Outcome.signatureRefused msg

/-- Lines 430 or 436, then 438-446. -/
def prepareAndVerify (P : Params) (strict : Bool) (n : List Nat) : Outcome :=
  match P.prep n with
  | PrepResult.refused => Outcome.prepRefused
  | PrepResult.raised => Outcome.prepRaised
  | PrepResult.prepared => afterPrepare P strict n

/-- Line 415: `not alg or (algorithms is not None and alg not in algorithms)`, for a present `alg`. -/
def refusedAt415 (algorithms : Option (List (List Nat))) : HeaderAlg → Bool
  | HeaderAlg.text n =>
    n.isEmpty || (match algorithms with
      | some l => !(l.contains n)
      | none => false)
  | HeaderAlg.other =>
    match algorithms with
    | some _ => true
    | none => false
  | _ => true

/-- Lines 408-409: the list the test at line 415 reads. -/
def algorithmsAt408 (allow : Option (List (List Nat))) (key : KeyKind) : Option (List (List Nat)) :=
  match allow, key with
  | none, KeyKind.jwk m => some [m]
  | a, _ => a

/-- Lines 418-446, once line 415 has let the header's algorithm through. -/
def chooseAndVerify (P : Params) (key : KeyKind) (a : HeaderAlg) (strict : Bool) : Outcome :=
  match key with
  | KeyKind.jwk m =>
    -- 424-430
    if a = HeaderAlg.text m then prepareAndVerify P strict m else Outcome.algNotKeys
  | KeyKind.other =>
    -- 432-436, with the lookup at 114-121
    match a with
    | HeaderAlg.text n => if P.registered n then prepareAndVerify P strict n else Outcome.algNotSupported
    | _ => if P.otherLookupRaises then Outcome.lookupRaised else Outcome.algNotSupported

/-- `PyJWS._verify_signature`, lines 406-446. -/
def verifySignature (P : Params) (allow : Option (List (List Nat))) (key : KeyKind) (alg : HeaderAlg)
    (strict : Bool) : Outcome :=
  match alg with
  | HeaderAlg.missing => Outcome.algNotSpecified
  | a =>
    if refusedAt415 (algorithmsAt408 allow key) a then Outcome.algNotAllowed
    else chooseAndVerify P key a strict

/-- `PyJWS.decode_complete` with verification on: line 247, then the call at 277-285. -/
def gate (P : Params) (allow : Option (List (List Nat))) (key : KeyKind) (alg : HeaderAlg)
    (strict : Bool) : Outcome :=
  let noList : Bool :=
    match allow with
    | none => true
    | some l => l.isEmpty
  let isJwk : Bool :=
    match key with
    | KeyKind.jwk _ => true
    | KeyKind.other => false
  if noList && !isJwk then Outcome.preconditionRefused else verifySignature P allow key alg strict

/-! ## The join -/

theorem refusedAt415_eq_false_iff (allow : Option (List (List Nat))) (key : KeyKind) (alg : HeaderAlg)
    (h0 : alg ≠ HeaderAlg.missing) :
    refusedAt415 (algorithmsAt408 allow key) alg = false ↔ AlgPasses allow key alg := by
  unfold AlgPasses Listed algorithmsAt408
  cases alg with
  | missing => exact absurd rfl h0
  | falsy => simp [refusedAt415]
  | text n =>
    cases allow with
    | none =>
      cases key with
      | jwk m => simp [refusedAt415]
      | other => simp [refusedAt415]
    | some l =>
      cases key <;> simp [refusedAt415]
  | other =>
    cases allow with
    | none => cases key <;> simp [refusedAt415]
    | some l => cases key <;> simp [refusedAt415]

theorem prepareAndVerify_iff (P : Params) (strict : Bool) (n : List Nat) (o : Outcome) :
    prepareAndVerify P strict n = o ↔ Tail P strict n o := by
  constructor
  · intro h
    subst h
    unfold prepareAndVerify
    cases hp : P.prep n with
    | refused => exact Tail.prepRefused hp
    | raised => exact Tail.prepRaised hp
    | prepared =>
      simp only
      cases strict <;> cases hm : P.lengthMsg n <;> cases hv : P.verify n
      all_goals first
        | (rw [show afterPrepare P true n = Outcome.keyLengthRefused by simp [afterPrepare, hm]]
           exact Tail.keyLength hp hm rfl)
        | (rw [show afterPrepare P true n = Outcome.signatureRefused (P.lengthMsg n) by
             simp [afterPrepare, hm, hv]]
           exact Tail.sigRefused hp (by simp [hm]) hv)
        | (rw [show afterPrepare P false n = Outcome.signatureRefused (P.lengthMsg n) by
             simp [afterPrepare, hm, hv]]
           exact Tail.sigRefused hp (by simp) hv)
        | (rw [show afterPrepare P true n = Outcome.passes (P.lengthMsg n) by simp [afterPrepare, hm, hv]]
           exact Tail.passes hp (by simp [hm]) hv)
        | (rw [show afterPrepare P false n = Outcome.passes (P.lengthMsg n) by simp [afterPrepare, hm, hv]]
           exact Tail.passes hp (by simp) hv)
  · intro h
    cases h with
    | prepRefused hp => simp [prepareAndVerify, hp]
    | prepRaised hp => simp [prepareAndVerify, hp]
    | keyLength hp hm hs => simp [prepareAndVerify, afterPrepare, hp, hm, hs]
    | sigRefused hp hs hv =>
      cases hm : P.lengthMsg n
      · simp [prepareAndVerify, afterPrepare, hp, hm, hv]
      · have := hs hm; simp [prepareAndVerify, afterPrepare, hp, hm, hv, this]
    | passes hp hs hv =>
      cases hm : P.lengthMsg n
      · simp [prepareAndVerify, afterPrepare, hp, hm, hv]
      · have := hs hm; simp [prepareAndVerify, afterPrepare, hp, hm, hv, this]

variable (P : Params) (allow : Option (List (List Nat))) (key : KeyKind) (alg : HeaderAlg) (strict : Bool)

theorem verifySignature_present (h0 : alg ≠ HeaderAlg.missing) :
    verifySignature P allow key alg strict =
      if refusedAt415 (algorithmsAt408 allow key) alg then Outcome.algNotAllowed
      else chooseAndVerify P key alg strict := by
  cases alg with
  | missing => exact absurd rfl h0
  | _ => rfl

theorem verifySignature_iff (o : Outcome) :
    verifySignature P allow key alg strict = o ↔ VerifySignature P allow key alg strict o := by
  constructor
  · intro h
    subst h
    by_cases h0 : alg = HeaderAlg.missing
    · subst h0; exact VerifySignature.algNotSpecified rfl
    rw [verifySignature_present P allow key alg strict h0]
    cases hr : refusedAt415 (algorithmsAt408 allow key) alg with
    | true =>
      refine VerifySignature.algNotAllowed h0 ?_
      intro hp
      have := (refusedAt415_eq_false_iff allow key alg h0).2 hp
      rw [hr] at this; exact Bool.noConfusion this
    | false =>
      have hp := (refusedAt415_eq_false_iff allow key alg h0).1 hr
      simp only [Bool.false_eq_true, ↓reduceIte]
      cases key with
      | jwk m =>
        by_cases ha : alg = HeaderAlg.text m
        · subst ha
          simp only [chooseAndVerify, ↓reduceIte]
          exact VerifySignature.chosen m _ hp (Or.inl ⟨m, rfl, rfl, rfl⟩)
            ((prepareAndVerify_iff P strict m _).1 rfl)
        · simp only [chooseAndVerify, ha, ↓reduceIte]; exact VerifySignature.algNotKeys m hp rfl ha
      | other =>
        unfold chooseAndVerify
        cases alg with
        | missing => exact absurd rfl h0
        | falsy => simp [refusedAt415] at hr
        | text n =>
          cases hreg : P.registered n with
          | true =>
            simp only [hreg, ↓reduceIte]
            exact VerifySignature.chosen n _ hp (Or.inr ⟨rfl, rfl, hreg⟩)
              ((prepareAndVerify_iff P strict n _).1 rfl)
          | false =>
            simp only [hreg, Bool.false_eq_true, ↓reduceIte]
            exact VerifySignature.algNotSupported hp rfl (Or.inl ⟨n, rfl, hreg⟩)
        | other =>
          cases hl : P.otherLookupRaises with
          | true =>
            simp only [↓reduceIte]
            exact VerifySignature.lookupRaised hp rfl rfl hl
          | false =>
            simp only [Bool.false_eq_true, ↓reduceIte]
            exact VerifySignature.algNotSupported hp rfl (Or.inr ⟨rfl, hl⟩)
  · intro h
    cases h with
    | algNotSpecified h => subst h; rfl
    | algNotAllowed h0 h =>
      rw [verifySignature_present P allow key alg strict h0]
      cases hr : refusedAt415 (algorithmsAt408 allow key) alg with
      | true => rfl
      | false => exact absurd ((refusedAt415_eq_false_iff allow key alg h0).1 hr) h
    | algNotKeys m h0 hk h =>
      subst hk
      have hm : alg ≠ HeaderAlg.missing := by
        rcases h0 with ⟨n, hn, _⟩ | ⟨hn, _⟩ <;> (subst hn; intro e; cases e)
      rw [verifySignature_present P allow _ alg strict hm,
        (refusedAt415_eq_false_iff allow _ alg hm).2 h0]
      simp only [Bool.false_eq_true, ↓reduceIte, chooseAndVerify, h]
    | algNotSupported h0 hk h =>
      subst hk
      have hm : alg ≠ HeaderAlg.missing := by
        rcases h0 with ⟨n, hn, _⟩ | ⟨hn, _⟩ <;> (subst hn; intro e; cases e)
      rw [verifySignature_present P allow _ alg strict hm,
        (refusedAt415_eq_false_iff allow _ alg hm).2 h0]
      rcases h with ⟨n, hn, hr⟩ | ⟨hn, hr⟩
      · subst hn; simp [chooseAndVerify, hr]
      · subst hn; simp [chooseAndVerify, hr]
    | lookupRaised h0 hk ha h =>
      subst hk; subst ha
      rw [verifySignature_present P allow _ _ strict (by intro e; cases e),
        (refusedAt415_eq_false_iff allow _ _ (by intro e; cases e)).2 h0]
      simp [chooseAndVerify, h]
    | chosen n o h0 hc ht =>
      have hm : alg ≠ HeaderAlg.missing := by
        rcases h0 with ⟨n, hn, _⟩ | ⟨hn, _⟩ <;> (subst hn; intro e; cases e)
      rw [verifySignature_present P allow key alg strict hm,
        (refusedAt415_eq_false_iff allow key alg hm).2 h0]
      have ht' := (prepareAndVerify_iff P strict n o).2 ht
      rcases hc with ⟨m, hk, ha, hn⟩ | ⟨hk, ha, hr⟩
      · subst hk; subst ha; subst hn; simp [chooseAndVerify, ht']
      · subst hk; subst ha; simp [chooseAndVerify, hr, ht']

theorem gate_cases :
    (Precondition allow key ∧ gate P allow key alg strict = Outcome.preconditionRefused) ∨
    (¬ Precondition allow key ∧ gate P allow key alg strict = verifySignature P allow key alg strict) := by
  unfold Precondition gate
  cases allow with
  | none => cases key <;> simp
  | some l =>
    cases l with
    | nil => cases key <;> simp
    | cons a l => cases key <;> simp

theorem gate_iff (o : Outcome) :
    gate P allow key alg strict = o ↔ Gate P allow key alg strict o := by
  rcases gate_cases P allow key alg strict with ⟨hp, he⟩ | ⟨hp, he⟩
  · rw [he]
    constructor
    · intro h; subst h; exact Gate.precondition hp
    · intro h
      cases h with
      | precondition _ => rfl
      | verify _ hn _ => exact absurd hp hn
  · rw [he, verifySignature_iff]
    constructor
    · intro h; exact Gate.verify o hp h
    · intro h
      cases h with
      | precondition h => exact absurd h hp
      | verify _ _ hv => exact hv

theorem gate_eq_verifySignature
    (h : (∃ m, key = KeyKind.jwk m) ∨ (∃ a l, allow = some (a :: l))) :
    gate P allow key alg strict = verifySignature P allow key alg strict := by
  rcases gate_cases P allow key alg strict with ⟨hp, _⟩ | ⟨_, he⟩
  · exfalso
    rcases hp with ⟨ha, hk⟩
    rcases h with ⟨m, hm⟩ | ⟨a, l, hl⟩
    · rw [hk] at hm; cases hm
    · rcases ha with ha | ha <;> (rw [ha] at hl; cases hl)
  · exact he

theorem gate_precondition (h : allow = none ∨ allow = some []) :
    gate P allow KeyKind.other alg strict = Outcome.preconditionRefused := by
  rcases gate_cases P allow KeyKind.other alg strict with ⟨_, he⟩ | ⟨hp, _⟩
  · exact he
  · exact absurd ⟨h, rfl⟩ hp

theorem verifySignature_ne_precondition :
    verifySignature P allow key alg strict ≠ Outcome.preconditionRefused := by
  intro h
  have hv := (verifySignature_iff P allow key alg strict _).1 h
  cases hv with
  | chosen n o _ _ ht => cases ht

/-- What a passing call through `decode_complete` has shown: past the precondition, an algorithm passed line 415,
    the object at `n` was chosen, and clauses 5 to 7 passed it. -/
theorem gate_passes (w : Bool) (h : gate P allow key alg strict = Outcome.passes w) :
    ¬ Precondition allow key ∧ ∃ n, AlgPasses allow key alg ∧ Chooses P key alg n ∧
      Tail P strict n (Outcome.passes w) := by
  have hg := (gate_iff P allow key alg strict _).1 h
  cases hg with
  | verify _ hn hv =>
    refine ⟨hn, ?_⟩
    cases hv with
    | chosen n _ h0 hc ht => exact ⟨n, h0, hc, ht⟩

theorem allowlist_sound (w : Bool) (h : gate P allow key alg strict = Outcome.passes w) :
    ∃ n, alg = HeaderAlg.text n ∧ n ≠ [] ∧
      ((∃ l, allow = some l ∧ n ∈ l) ∨ (allow = none ∧ key = KeyKind.jwk n)) := by
  obtain ⟨hn, n, h0, hc, _⟩ := gate_passes P allow key alg strict w h
  have ha : alg = HeaderAlg.text n := by
    rcases hc with ⟨m, _, ha, hm⟩ | ⟨_, ha, _⟩
    · rw [ha, hm]
    · exact ha
  rcases h0 with ⟨n', hn', hne, hl⟩ | ⟨ho, _⟩
  · rw [ha] at hn'
    cases hn'
    refine ⟨n, ha, hne, ?_⟩
    cases hallow : allow with
    | some l => exact Or.inl ⟨l, rfl, hl l (Or.inl hallow)⟩
    | none =>
      cases key with
      | other => exact absurd ⟨Or.inl hallow, rfl⟩ hn
      | jwk m =>
        have := hl [m] (Or.inr ⟨hallow, m, rfl, rfl⟩)
        rw [List.mem_singleton] at this
        exact Or.inr ⟨rfl, by rw [this]⟩
  · rw [ha] at ho; cases ho

theorem jwk_binding (m : List Nat) (w : Bool)
    (h : gate P allow (KeyKind.jwk m) alg strict = Outcome.passes w) :
    alg = HeaderAlg.text m := by
  obtain ⟨_, n, _, hc, _⟩ := gate_passes P allow (KeyKind.jwk m) alg strict w h
  rcases hc with ⟨m', hk, ha, _⟩ | ⟨hk, _, _⟩
  · cases hk; exact ha
  · cases hk

theorem pass_implies_verify (w : Bool) (h : gate P allow key alg strict = Outcome.passes w) :
    ∃ n, alg = HeaderAlg.text n ∧ P.prep n = PrepResult.prepared ∧ P.verify n = true := by
  obtain ⟨_, n, _, hc, ht⟩ := gate_passes P allow key alg strict w h
  have ha : alg = HeaderAlg.text n := by
    rcases hc with ⟨m, _, ha, hm⟩ | ⟨_, ha, _⟩
    · rw [ha, hm]
    · exact ha
  cases ht with
  | passes hp _ hv => exact ⟨n, ha, hp, hv⟩

theorem warning_only_nonstrict
    (h : gate P allow key alg strict = Outcome.passes true ∨
         gate P allow key alg strict = Outcome.signatureRefused true) :
    strict = false ∧ ∃ n, alg = HeaderAlg.text n ∧ P.prep n = PrepResult.prepared ∧ P.lengthMsg n = true := by
  have hv : ∃ o, (o = Outcome.passes true ∨ o = Outcome.signatureRefused true) ∧
      VerifySignature P allow key alg strict o := by
    rcases h with h | h
    · have hg := (gate_iff P allow key alg strict _).1 h
      cases hg with
      | verify _ _ hv => exact ⟨_, Or.inl rfl, hv⟩
    · have hg := (gate_iff P allow key alg strict _).1 h
      cases hg with
      | verify _ _ hv => exact ⟨_, Or.inr rfl, hv⟩
  obtain ⟨o, ho, hv⟩ := hv
  cases hv with
  | algNotSpecified _ => rcases ho with ho | ho <;> cases ho
  | algNotAllowed _ _ => rcases ho with ho | ho <;> cases ho
  | algNotKeys _ _ _ _ => rcases ho with ho | ho <;> cases ho
  | algNotSupported _ _ _ => rcases ho with ho | ho <;> cases ho
  | lookupRaised _ _ _ _ => rcases ho with ho | ho <;> cases ho
  | chosen n _ _ hc ht =>
    have ha : alg = HeaderAlg.text n := by
      rcases hc with ⟨m, _, ha, hm⟩ | ⟨_, ha, _⟩
      · rw [ha, hm]
      · exact ha
    cases ht with
    | prepRefused _ => rcases ho with ho | ho <;> cases ho
    | prepRaised _ => rcases ho with ho | ho <;> cases ho
    | keyLength _ _ _ => rcases ho with ho | ho <;> cases ho
    | sigRefused hp hs _ =>
      have hm : P.lengthMsg n = true := by
        rcases ho with ho | ho
        · cases ho
        · exact Outcome.signatureRefused.inj ho
      exact ⟨hs hm, n, ha, hp, hm⟩
    | passes hp hs _ =>
      have hm : P.lengthMsg n = true := by
        rcases ho with ho | ho
        · exact Outcome.passes.inj ho
        · cases ho
      exact ⟨hs hm, n, ha, hp, hm⟩

/-! ## The entry points for the conformance run, over plain data -/

/-- A finite table: the first pair whose name equals the name asked, else the default. -/
def lookupTable {α : Type} : List (List Nat × α) → α → List Nat → α
  | [], d, _ => d
  | (k, v) :: t, d, n => if k = n then v else lookupTable t d n

/-- The header's code: 0 missing, 1 a falsy value that is not a text, 2 a text with the code points given, any
    other value other. -/
def decodeAlg (algCode : Nat) (algText : List Nat) : HeaderAlg :=
  match algCode with
  | 0 => HeaderAlg.missing
  | 1 => HeaderAlg.falsy
  | 2 => HeaderAlg.text algText
  | _ => HeaderAlg.other

/-- A preparation code: 0 prepared, 1 refused, any other value raised. -/
def decodePrep (c : Nat) : PrepResult :=
  match c with
  | 0 => PrepResult.prepared
  | 1 => PrepResult.refused
  | _ => PrepResult.raised

/-- The key: `some name` for a `PyJWK` bound to that name, `none` for any other key. -/
def decodeKey (jwk : Option (List Nat)) : KeyKind :=
  match jwk with
  | some m => KeyKind.jwk m
  | none => KeyKind.other

/-- The parameters, from the tables the run records. -/
def tableParams (registered : List (List Nat × Bool)) (registeredElse : Bool) (otherLookupRaises : Bool)
    (prep : List (List Nat × Nat)) (prepElse : Nat)
    (lengthMsg : List (List Nat × Bool)) (lengthMsgElse : Bool)
    (verify : List (List Nat × Bool)) (verifyElse : Bool) : Params where
  registered := lookupTable registered registeredElse
  otherLookupRaises := otherLookupRaises
  prep := fun n => decodePrep (lookupTable prep prepElse n)
  lengthMsg := lookupTable lengthMsg lengthMsgElse
  verify := lookupTable verify verifyElse

/-- A call through `PyJWS.decode_complete` with verification on. -/
def gateRun (allow : Option (List (List Nat))) (jwk : Option (List Nat))
    (algCode : Nat) (algText : List Nat) (strict : Bool)
    (registered : List (List Nat × Bool)) (registeredElse : Bool) (otherLookupRaises : Bool)
    (prep : List (List Nat × Nat)) (prepElse : Nat)
    (lengthMsg : List (List Nat × Bool)) (lengthMsgElse : Bool)
    (verify : List (List Nat × Bool)) (verifyElse : Bool) : Outcome :=
  gate (tableParams registered registeredElse otherLookupRaises prep prepElse lengthMsg lengthMsgElse
      verify verifyElse) allow (decodeKey jwk) (decodeAlg algCode algText) strict

/-- A direct call to `PyJWS._verify_signature`. -/
def verifySignatureRun (allow : Option (List (List Nat))) (jwk : Option (List Nat))
    (algCode : Nat) (algText : List Nat) (strict : Bool)
    (registered : List (List Nat × Bool)) (registeredElse : Bool) (otherLookupRaises : Bool)
    (prep : List (List Nat × Nat)) (prepElse : Nat)
    (lengthMsg : List (List Nat × Bool)) (lengthMsgElse : Bool)
    (verify : List (List Nat × Bool)) (verifyElse : Bool) : Outcome :=
  verifySignature (tableParams registered registeredElse otherLookupRaises prep prepElse lengthMsg lengthMsgElse
      verify verifyElse) allow (decodeKey jwk) (decodeAlg algCode algText) strict

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The algorithm list, where present, holds at most 64 names; each name there, the key's
    name where present and the header's text are at most 256 code points, each below 1114112. The header's code and
    the strict flag are not bounded. -/
def inDomain (allow : Option (List (List Nat))) (jwk : Option (List Nat)) (_algCode : Nat) (algText : List Nat)
    (_strict : Bool) : Bool :=
  decide ((allow.getD []).length ≤ 64) &&
  (allow.getD []).all (fun n => decide (n.length ≤ 256) && n.all (fun c => decide (c < 1114112))) &&
  decide ((jwk.getD []).length ≤ 256) && (jwk.getD []).all (fun c => decide (c < 1114112)) &&
  decide (algText.length ≤ 256) && algText.all (fun c => decide (c < 1114112))

end Assure.PyJwtSigGate
