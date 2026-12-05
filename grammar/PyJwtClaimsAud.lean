/-
M-PYJWT-CLAIMS-AUD: PyJWT's audience check on a decoded payload.

The model of `_validate_aud` of the class `PyJWT` at the releases its citation names: when the call returns and
which refusal it raises otherwise. A text is the list of its code points. The claim and the expected audience are
each taken by their Python kind. The node has no parameter: of the library the function builds only its two
exception classes, and what it uses of the interpreter is stated in the clauses.

The Prop `ValidatesAud` is written from the statement's clauses, one constructor for each exit of the function.
The program `validateAud` is written separately, from the control flow of the source text. `validateAud_iff` joins
them over every input. Core only: this file imports nothing.
-/

namespace Assure.PyJwtClaimsAud

/-- One item of a list claim by its Python kind. -/
inductive Item where
  | text (s : List Nat)    -- a str, as its code points
  | other                  -- a value that is not a str
  deriving Repr, DecidableEq

/-- The payload's audience claim by its Python kind. -/
inductive Claim where
  | absent                      -- the payload has no aud member
  | falsy                       -- present, false by the truth test, neither a str nor a list: None, False, a zero number, the empty dict
  | text (s : List Nat)         -- present, a str, as its code points; the empty str is the empty list of code points
  | list (items : List Item)    -- present, a list, the empty list included
  | other                       -- present, true by the truth test, neither a str nor a list: True, a number that is not zero, a dict that is not empty
  deriving Repr, DecidableEq

/-- The caller's expected audience by its Python kind. -/
inductive Expected where
  | nothing                        -- None: no audience is expected
  | text (s : List Nat)            -- one str, as its code points
  | list (xs : List (List Nat))    -- a list of str
  deriving Repr, DecidableEq

/-- What the call gives: its return, or the refusal it raises, by the clause that gives it. -/
inductive Outcome where
  | passed                -- clauses 2, 8 and 12: the call returns None
  | unexpectedClaim       -- clause 3: InvalidAudienceError with that clause's message
  | missingClaim          -- clause 4: MissingRequiredClaimError for the claim name aud
  | strictExpectedKind    -- clause 5: InvalidAudienceError with that clause's message
  | strictClaimFormat     -- clause 6: InvalidAudienceError with that clause's message
  | strictMismatch        -- clause 7: InvalidAudienceError with that clause's message
  | claimFormat           -- clauses 9 and 10: InvalidAudienceError with the one message of both clauses
  | mismatch              -- clause 11: InvalidAudienceError with that clause's message
  deriving Repr, DecidableEq

/-- Clause 1: the claim counts as missing when it is absent or false by the interpreter's truth test. -/
def Claim.missing : Claim → Bool
  | Claim.absent => true
  | Claim.falsy => true
  | Claim.text s => s.isEmpty
  | Claim.list l => l.isEmpty
  | Claim.other => false

/-- Clauses 9 and 10: the claim read as a list of items, a str counting as the list of that one str; none when it
    is neither a str nor a list. -/
def Claim.items : Claim → Option (List Item)
  | Claim.text s => some [Item.text s]
  | Claim.list l => some l
  | _ => none

/-- Clause 11: the expected audience read as a list of texts, a str counting as the list of that one str; none
    when no audience is expected. -/
def Expected.items : Expected → Option (List (List Nat))
  | Expected.nothing => none
  | Expected.text s => some [s]
  | Expected.list xs => some xs

/-! ## The Prop, from the statement's clauses -/

/-- Clause 1, in the statement's words: the claim is missing when the key is absent, or when its value is of the
    false kind, the empty str or the empty list. -/
def ClaimIsMissing (claim : Claim) : Prop :=
  claim = Claim.absent ∨ claim = Claim.falsy ∨ claim = Claim.text [] ∨ claim = Claim.list []

/-- Clauses 9 and 10: the claim's value read as a list of items, a str counting as the list of that one str. -/
inductive ClaimReadsAs : Claim → List Item → Prop where
  /-- Clause 10: a str counts as the list of that one str. -/
  | text (s : List Nat) : ClaimReadsAs (Claim.text s) [Item.text s]
  /-- Clauses 9 and 10: a list is read as its items. -/
  | list (l : List Item) : ClaimReadsAs (Claim.list l) l

/-- Clause 11: the expected audience read as a list of texts, a str counting as the list of that one str. -/
inductive ExpectedReadsAs : Expected → List (List Nat) → Prop where
  /-- Clause 11: a str counts as the list of that one str. -/
  | text (s : List Nat) : ExpectedReadsAs (Expected.text s) [s]
  /-- Clause 11: a list of str is read as its items. -/
  | list (xs : List (List Nat)) : ExpectedReadsAs (Expected.list xs) xs

/-- The behaviour of the call, clause by clause: one constructor for each exit of the function, each carrying its
    own test and the passing of every earlier one, in the order of the clauses. -/
inductive ValidatesAud (audience : Expected) (claim : Claim) (strict : Bool) : Outcome → Prop where
  /-- Clause 2: no audience is expected and the claim is missing; the call returns, whatever the flag is. -/
  | noneExpectedMissing (ha : audience = Expected.nothing) (hm : ClaimIsMissing claim) :
      ValidatesAud audience claim strict Outcome.passed
  /-- Clause 3: no audience is expected and the claim is not missing. -/
  | noneExpectedPresent (ha : audience = Expected.nothing) (hm : ¬ ClaimIsMissing claim) :
      ValidatesAud audience claim strict Outcome.unexpectedClaim
  /-- Clause 4: an audience is expected and the claim is missing, whatever the flag is. -/
  | expectedMissing (ha : audience ≠ Expected.nothing) (hm : ClaimIsMissing claim) :
      ValidatesAud audience claim strict Outcome.missingClaim
  /-- Clause 5: strict, and the expected audience is not a str. -/
  | strictNotText (ha : audience ≠ Expected.nothing) (hm : ¬ ClaimIsMissing claim) (hs : strict = true)
      (hk : ∀ a, audience ≠ Expected.text a) :
      ValidatesAud audience claim strict Outcome.strictExpectedKind
  /-- Clause 6: strict, the expected audience a str, and the claim's value not a str. -/
  | strictClaimNotText (a : List Nat) (ha : audience = Expected.text a) (hm : ¬ ClaimIsMissing claim)
      (hs : strict = true) (hk : ∀ c, claim ≠ Claim.text c) :
      ValidatesAud audience claim strict Outcome.strictClaimFormat
  /-- Clause 7: strict, two str that are not equal. -/
  | strictDiffer (a c : List Nat) (ha : audience = Expected.text a) (hc : claim = Claim.text c)
      (hm : ¬ ClaimIsMissing claim) (hs : strict = true) (hne : a ≠ c) :
      ValidatesAud audience claim strict Outcome.strictMismatch
  /-- Clause 8: strict, two equal str; the call returns. -/
  | strictEqual (a c : List Nat) (ha : audience = Expected.text a) (hc : claim = Claim.text c)
      (hm : ¬ ClaimIsMissing claim) (hs : strict = true) (heq : a = c) :
      ValidatesAud audience claim strict Outcome.passed
  /-- Clause 9: not strict, and the claim's value neither a str nor a list. -/
  | claimNotTextNorList (ha : audience ≠ Expected.nothing) (hm : ¬ ClaimIsMissing claim) (hs : strict = false)
      (ht : ∀ c, claim ≠ Claim.text c) (hl : ∀ l, claim ≠ Claim.list l) :
      ValidatesAud audience claim strict Outcome.claimFormat
  /-- Clause 10: not strict, and an item of the claim's list is not a str. -/
  | itemNotText (vs : List Item) (ha : audience ≠ Expected.nothing) (hm : ¬ ClaimIsMissing claim)
      (hs : strict = false) (hr : ClaimReadsAs claim vs) (ho : Item.other ∈ vs) :
      ValidatesAud audience claim strict Outcome.claimFormat
  /-- Clause 11: not strict, every item a str, and no expected audience equal to an item. -/
  | noneAmong (vs : List Item) (ws : List (List Nat)) (hm : ¬ ClaimIsMissing claim) (hs : strict = false)
      (hr : ClaimReadsAs claim vs) (ho : Item.other ∉ vs) (he : ExpectedReadsAs audience ws)
      (hn : ∀ a, a ∈ ws → Item.text a ∉ vs) :
      ValidatesAud audience claim strict Outcome.mismatch
  /-- Clause 12: not strict, every item a str, and some expected audience equal to an item; the call returns. -/
  | someAmong (vs : List Item) (ws : List (List Nat)) (hm : ¬ ClaimIsMissing claim) (hs : strict = false)
      (hr : ClaimReadsAs claim vs) (ho : Item.other ∉ vs) (he : ExpectedReadsAs audience ws)
      (a : List Nat) (ha : a ∈ ws) (hi : Item.text a ∈ vs) :
      ValidatesAud audience claim strict Outcome.passed

/-! ## The program, from the control flow of the source -/

/-- The strict branch: the expected audience must be a str, the claim's value must be a str, and the two must not
    differ. -/
def strictBranch (audience : Expected) (claim : Claim) : Outcome :=
  match audience with
  | Expected.text a =>
    match claim with
    | Claim.text c => if a != c then Outcome.strictMismatch else Outcome.passed
    | _ => Outcome.strictClaimFormat
  | _ => Outcome.strictExpectedKind

/-- The branch outside strict mode: the claim read as a list, its two format tests, the expected audience read as
    a list, and the membership test. -/
def listBranch (audience : Expected) (claim : Claim) : Outcome :=
  match claim.items with
  | none => Outcome.claimFormat
  | some vs =>
    if vs.any (fun i => i == Item.other) then Outcome.claimFormat
    else
      match audience.items with
      | none => Outcome.unexpectedClaim  -- not reached: the expected audience is not None on this path
      | some ws => if ws.all (fun a => !(vs.contains (Item.text a))) then Outcome.mismatch else Outcome.passed

/-- The program: the test for no expected audience with the claim's truth test inside it, the missing claim, then
    the strict branch or the branch outside it. -/
def validateAud (audience : Expected) (claim : Claim) (strict : Bool) : Outcome :=
  match audience with
  | Expected.nothing => if claim.missing then Outcome.passed else Outcome.unexpectedClaim
  | _ =>
    if claim.missing then Outcome.missingClaim
    else if strict then strictBranch audience claim
    else listBranch audience claim

/-! ## The join -/

theorem missing_iff_prop (claim : Claim) : claim.missing = true ↔ ClaimIsMissing claim := by
  cases claim <;> simp [Claim.missing, ClaimIsMissing]

theorem missing_false_of (claim : Claim) (h : ¬ ClaimIsMissing claim) : claim.missing = false := by
  cases hc : claim.missing
  · rfl
  · exact absurd ((missing_iff_prop claim).1 hc) h

theorem not_missing_of (claim : Claim) (h : claim.missing = false) : ¬ ClaimIsMissing claim := by
  intro hm
  rw [(missing_iff_prop claim).2 hm] at h
  exact Bool.noConfusion h

theorem claim_items_some (claim : Claim) (vs : List Item) (h : claim.items = some vs) : ClaimReadsAs claim vs := by
  cases claim <;> simp [Claim.items] at h
  · subst h; exact ClaimReadsAs.text _
  · subst h; exact ClaimReadsAs.list _

theorem claim_items_none (claim : Claim) (h : claim.items = none) :
    (∀ c, claim ≠ Claim.text c) ∧ (∀ l, claim ≠ Claim.list l) := by
  cases claim <;> simp [Claim.items] at h ⊢

theorem claim_reads_items (claim : Claim) (vs : List Item) (h : ClaimReadsAs claim vs) : claim.items = some vs := by
  cases h <;> rfl

theorem expected_items_some (audience : Expected) (ws : List (List Nat)) (h : audience.items = some ws) :
    ExpectedReadsAs audience ws := by
  cases audience <;> simp [Expected.items] at h
  · subst h; exact ExpectedReadsAs.text _
  · subst h; exact ExpectedReadsAs.list _

theorem expected_reads_items (audience : Expected) (ws : List (List Nat)) (h : ExpectedReadsAs audience ws) :
    audience.items = some ws := by
  cases h <;> rfl

theorem strictBranch_sound (audience : Expected) (claim : Claim) (ha : audience ≠ Expected.nothing)
    (hm : ¬ ClaimIsMissing claim) : ValidatesAud audience claim true (strictBranch audience claim) := by
  cases audience with
  | nothing => exact absurd rfl ha
  | list xs => exact ValidatesAud.strictNotText ha hm rfl (fun a h => Expected.noConfusion h)
  | text a =>
    cases claim with
    | text c =>
      by_cases he : a = c
      · have : strictBranch (Expected.text a) (Claim.text c) = Outcome.passed := by
          simp [strictBranch, he]
        rw [this]; exact ValidatesAud.strictEqual a c rfl rfl hm rfl he
      · have : strictBranch (Expected.text a) (Claim.text c) = Outcome.strictMismatch := by
          simp [strictBranch, he]
        rw [this]; exact ValidatesAud.strictDiffer a c rfl rfl hm rfl he
    | absent => exact ValidatesAud.strictClaimNotText a rfl hm rfl (fun c h => Claim.noConfusion h)
    | falsy => exact ValidatesAud.strictClaimNotText a rfl hm rfl (fun c h => Claim.noConfusion h)
    | list l => exact ValidatesAud.strictClaimNotText a rfl hm rfl (fun c h => Claim.noConfusion h)
    | other => exact ValidatesAud.strictClaimNotText a rfl hm rfl (fun c h => Claim.noConfusion h)

theorem listBranch_sound (audience : Expected) (claim : Claim) (ha : audience ≠ Expected.nothing)
    (hm : ¬ ClaimIsMissing claim) : ValidatesAud audience claim false (listBranch audience claim) := by
  unfold listBranch
  cases hci : claim.items with
  | none =>
    have ⟨ht, hl⟩ := claim_items_none claim hci
    exact ValidatesAud.claimNotTextNorList ha hm rfl ht hl
  | some vs =>
    have hr := claim_items_some claim vs hci
    simp only
    by_cases ho : Item.other ∈ vs
    · have : vs.any (fun i => i == Item.other) = true := by simpa using ho
      simp only [this]
      exact ValidatesAud.itemNotText vs ha hm rfl hr ho
    · have : vs.any (fun i => i == Item.other) = false := by
        cases hb : vs.any (fun i => i == Item.other)
        · rfl
        · exact absurd (by simpa using hb) ho
      rw [this]
      cases hei : audience.items with
      | none => cases audience <;> simp [Expected.items] at hei; exact absurd rfl ha
      | some ws =>
        have he := expected_items_some audience ws hei
        simp only [Bool.false_eq_true, ite_false]
        by_cases hn : ∀ a, a ∈ ws → Item.text a ∉ vs
        · have : ws.all (fun a => !(vs.contains (Item.text a))) = true := by simpa using hn
          rw [this]
          exact ValidatesAud.noneAmong vs ws hm rfl hr ho he hn
        · have : ws.all (fun a => !(vs.contains (Item.text a))) = false := by simpa using hn
          rw [this]
          have ⟨a, haw, hav⟩ : ∃ a, a ∈ ws ∧ Item.text a ∈ vs := by
            simpa using hn
          exact ValidatesAud.someAmong vs ws hm rfl hr ho he a haw hav

theorem validateAud_sound (audience : Expected) (claim : Claim) (strict : Bool) :
    ValidatesAud audience claim strict (validateAud audience claim strict) := by
  have key : ∀ a, a ≠ Expected.nothing → validateAud a claim strict =
      (if claim.missing then Outcome.missingClaim
       else if strict then strictBranch a claim else listBranch a claim) := by
    intro a ha
    cases a with
    | nothing => exact absurd rfl ha
    | text s => rfl
    | list xs => rfl
  by_cases ha : audience = Expected.nothing
  · subst ha
    cases hc : claim.missing
    · simp only [validateAud, hc]
      exact ValidatesAud.noneExpectedPresent rfl (not_missing_of claim hc)
    · simp only [validateAud, hc]
      exact ValidatesAud.noneExpectedMissing rfl ((missing_iff_prop claim).1 hc)
  · rw [key audience ha]
    cases hc : claim.missing
    · have hm := not_missing_of claim hc
      cases strict
      · simpa using listBranch_sound audience claim ha hm
      · simpa using strictBranch_sound audience claim ha hm
    · simp only [ite_true]
      exact ValidatesAud.expectedMissing ha ((missing_iff_prop claim).1 hc)

theorem validateAud_unique (audience : Expected) (claim : Claim) (strict : Bool) (o : Outcome)
    (h : ValidatesAud audience claim strict o) : validateAud audience claim strict = o := by
  cases h with
  | noneExpectedMissing ha hm =>
    subst ha; simp [validateAud, (missing_iff_prop claim).2 hm]
  | noneExpectedPresent ha hm =>
    subst ha; simp [validateAud, missing_false_of claim hm]
  | expectedMissing ha hm =>
    cases audience with
    | nothing => exact absurd rfl ha
    | text a => simp [validateAud, (missing_iff_prop claim).2 hm]
    | list xs => simp [validateAud, (missing_iff_prop claim).2 hm]
  | strictNotText ha hm hs hk =>
    subst hs
    cases audience with
    | nothing => exact absurd rfl ha
    | text a => exact absurd rfl (hk a)
    | list xs => simp [validateAud, missing_false_of claim hm, strictBranch]
  | strictClaimNotText a ha hm hs hk =>
    subst ha hs
    have hf := missing_false_of claim hm
    cases claim with
    | text c => exact absurd rfl (hk c)
    | _ => simp only [validateAud, strictBranch, hf]; rfl
  | strictDiffer a c ha hc hm hs hne =>
    subst ha hc hs
    simp [validateAud, missing_false_of _ hm, strictBranch, hne]
  | strictEqual a c ha hc hm hs heq =>
    subst ha hc hs heq
    simp [validateAud, missing_false_of _ hm, strictBranch]
  | claimNotTextNorList ha hm hs ht hl =>
    subst hs
    have hf := missing_false_of claim hm
    have hci : claim.items = none := by
      cases claim with
      | text c => exact absurd rfl (ht c)
      | list l => exact absurd rfl (hl l)
      | _ => rfl
    cases audience with
    | nothing => exact absurd rfl ha
    | text a => simp [validateAud, hf, listBranch, hci]
    | list xs => simp [validateAud, hf, listBranch, hci]
  | itemNotText vs ha hm hs hr ho =>
    subst hs
    have hf := missing_false_of claim hm
    have hci := claim_reads_items claim vs hr
    have hb : vs.any (fun i => i == Item.other) = true := by simpa using ho
    cases audience with
    | nothing => exact absurd rfl ha
    | text a => simp only [validateAud, hf, listBranch, hci, hb]; rfl
    | list xs => simp only [validateAud, hf, listBranch, hci, hb]; rfl
  | noneAmong vs ws hm hs hr ho he hn =>
    subst hs
    have hf := missing_false_of claim hm
    have hci := claim_reads_items claim vs hr
    have hei := expected_reads_items audience ws he
    have hb : vs.any (fun i => i == Item.other) = false := by
      cases hb : vs.any (fun i => i == Item.other)
      · rfl
      · exact absurd (by simpa using hb) ho
    have hw : ws.all (fun a => !(vs.contains (Item.text a))) = true := by simpa using hn
    cases he with
    | text a => simp only [validateAud, hf, listBranch, hci, hb, hei, hw]; rfl
    | list xs => simp only [validateAud, hf, listBranch, hci, hb, hei, hw]; rfl
  | someAmong vs ws hm hs hr ho he a ha hi =>
    subst hs
    have hf := missing_false_of claim hm
    have hci := claim_reads_items claim vs hr
    have hei := expected_reads_items audience ws he
    have hb : vs.any (fun i => i == Item.other) = false := by
      cases hb : vs.any (fun i => i == Item.other)
      · rfl
      · exact absurd (by simpa using hb) ho
    have hw : ws.all (fun a => !(vs.contains (Item.text a))) = false := by
      cases hw : ws.all (fun a => !(vs.contains (Item.text a)))
      · rfl
      · simp at hw
        exact absurd hi (hw a ha)
    cases he with
    | text a => simp only [validateAud, hf, listBranch, hci, hb, hei, hw]; rfl
    | list xs => simp only [validateAud, hf, listBranch, hci, hb, hei, hw]; rfl

variable (audience : Expected) (claim : Claim) (strict : Bool)

/-- The join: the program computes the Prop, over every input the statement speaks of. -/
theorem validateAud_iff (o : Outcome) :
    validateAud audience claim strict = o ↔ ValidatesAud audience claim strict o := by
  constructor
  · intro h
    rw [← h]
    exact validateAud_sound audience claim strict
  · exact validateAud_unique audience claim strict o

/-- The entry point for the conformance run: the program on the same arguments. -/
def validateAudRun (audience : Expected) (claim : Claim) (strict : Bool) : Option Outcome :=
  some (validateAud audience claim strict)

theorem validateAudRun_sound (o : Outcome) (h : validateAudRun audience claim strict = some o) :
    validateAud audience claim strict = o := by
  simpa [validateAudRun] using h

/-! ## The domain -/

/-- A text inside the domain: at most 256 code points, each at most 1114111, the largest a Python str holds. -/
def textInDomain (s : List Nat) : Bool :=
  decide (s.length ≤ 256) && s.all (fun c => decide (c ≤ 1114111))

/-- An item inside the domain: a text inside it, or an item that is not a text. -/
def itemInDomain : Item → Bool
  | Item.text s => textInDomain s
  | Item.other => true

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. Every text, on either side, has at most 256 code points, each at most 1114111; a
    list of expected audiences and a list claim have at most 16 items each. The flag is not bounded, nor is a
    claim of the absent, the false or the other kind. -/
def inDomain (audience : Expected) (claim : Claim) (_strict : Bool) : Bool :=
  (match audience with
   | Expected.nothing => true
   | Expected.text s => textInDomain s
   | Expected.list xs => decide (xs.length ≤ 16) && xs.all textInDomain) &&
  (match claim with
   | Claim.text s => textInDomain s
   | Claim.list l => decide (l.length ≤ 16) && l.all itemInDomain
   | _ => true)

/-! ## The named theorems -/

/-- Clause 1's helper is true of exactly the four kinds the clause names. -/
theorem missing_kinds :
    claim.missing = true ↔
    claim = Claim.absent ∨ claim = Claim.falsy ∨ claim = Claim.text [] ∨ claim = Claim.list [] := by
  cases claim <;> simp [Claim.missing]

theorem passes_iff :
    validateAud audience claim false = Outcome.passed ↔
    (audience = Expected.nothing ∧ claim.missing = true) ∨
    (claim.missing = false ∧ ∃ wanted values, audience.items = some wanted ∧ claim.items = some values ∧
      (∀ i, i ∈ values → i ≠ Item.other) ∧ ∃ a, a ∈ wanted ∧ Item.text a ∈ values) := by
  cases audience <;> cases claim <;>
    simp [validateAud, listBranch, Claim.missing, Claim.items, Expected.items] <;>
    (repeat' split) <;> simp_all <;>
    first
    | (intro i _ he; subst he; contradiction)
    | (intro h; subst h; contradiction)
    | (intro h; exact absurd rfl (h Item.other ‹Item.other ∈ _›))
    | (intro h; exact (‹∀ x, x ∈ _ → ¬ x = _› _ h) rfl)

theorem passes_strict_iff :
    validateAud audience claim true = Outcome.passed ↔
    (audience = Expected.nothing ∧ claim.missing = true) ∨
    (∃ s, s ≠ [] ∧ audience = Expected.text s ∧ claim = Claim.text s) := by
  cases audience <;> cases claim <;>
    simp [validateAud, strictBranch, Claim.missing] <;>
    (repeat' split) <;> simp_all

theorem missing_iff :
    validateAud audience claim strict = Outcome.missingClaim ↔
    audience ≠ Expected.nothing ∧ claim.missing = true := by
  cases audience <;> cases claim <;> cases strict <;>
    simp [validateAud, strictBranch, listBranch, Claim.missing, Claim.items, Expected.items] <;>
    (repeat' split) <;> simp_all

theorem unexpected_iff :
    validateAud audience claim strict = Outcome.unexpectedClaim ↔
    audience = Expected.nothing ∧ claim.missing = false := by
  cases audience <;> cases claim <;> cases strict <;>
    simp [validateAud, strictBranch, listBranch, Claim.missing, Claim.items, Expected.items] <;>
    (repeat' split) <;> simp_all

theorem strict_refuses_list :
    (∀ xs, validateAud (Expected.list xs) claim true ≠ Outcome.passed) ∧
    (∀ i l, validateAud audience (Claim.list (i :: l)) true ≠ Outcome.passed) := by
  constructor
  · intro xs
    cases claim <;> simp [validateAud, strictBranch, Claim.missing] <;> (repeat' split) <;> simp_all
  · intro i l
    cases audience <;> simp [validateAud, strictBranch, Claim.missing]

/-- The stretch: an empty list of expected audiences never passes, whatever the claim and the flag are. -/
theorem empty_expected_never_passes :
    validateAud (Expected.list []) claim strict ≠ Outcome.passed := by
  cases claim <;> cases strict <;>
    simp [validateAud, strictBranch, listBranch, Claim.missing, Claim.items, Expected.items] <;>
    (repeat' split) <;> simp_all

end Assure.PyJwtClaimsAud
