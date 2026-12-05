/-
M-PASSPORT-JWT-SCHEME: passport-jwt 4.0.1, the extractor factory of `package/lib/extract_jwt.js` that takes a
scheme argument (lines 53-66 of `package/lib/extract_jwt.js`), and the function it returns called once on a
request: the value that function takes from one request header (named at line 8 of `package/lib/extract_jwt.js`)
under that scheme, through the header parse of `package/lib/auth_header.js`, which `package/lib/extract_jwt.js`
loads at its line 4 (the pattern at line 3 and the parse at lines 7-13 of `package/lib/auth_header.js`).

A string is a JavaScript primitive string, as its UTF-16 code units (`List Nat`). The header's value is taken by its
JavaScript kind (`Header`). The one parameter is the case mapping, `String.prototype.toLowerCase` on a primitive
string (`Params.lower`). `Extracts` is written from the statement's clauses; `extract` is written from the control
flow of the cited source lines, with a parse of its own (`dropSpace`, `takeWord`, `parse`) that follows the steps of
the pattern; `extract_iff` joins them.
-/

namespace Assure.PassportJwtScheme

/-- The value the request's headers object holds under the header name the extractor reads, by its JavaScript
    kind. -/
inductive Header where
  | absent              -- clause 2: the read gives undefined: no property is found, or its value is undefined
  | falsyOther          -- clause 2: a value that is no string and counts as false: null, false, 0, -0, 0n, NaN
  | truthyOther         -- clause 3: any other value that is no string; each counts as true (an array, true)
  | text (s : List Nat) -- a string, as its UTF-16 code units
  deriving Repr, DecidableEq

structure Params where
  lower : List Nat → List Nat           -- the case mapping of a string, as code units

structure Asks where
  lower : List Nat → Option (List Nat)  -- the case mapping, or none where it was not recorded

inductive Outcome where
  | noHeader            -- clause 2: null, the header's value counting as false
  | notText             -- clause 3: null, the parse refusing a value that is no string
  | noMatch             -- clause 4: null, the pattern finding no two words
  | otherScheme         -- clause 6: null, the two schemes differing after the case mapping
  | found (value : List Nat) -- clause 6: the second word, clause 5's value
  deriving Repr, DecidableEq

/-- Clause 4: the code units the pattern's white-space class matches. -/
def spaceUnits : List Nat :=
  [9, 10, 11, 12, 13, 32, 160, 5760, 8192, 8193, 8194, 8195, 8196, 8197, 8198, 8199, 8200, 8201, 8202,
   8232, 8233, 8239, 8287, 12288, 65279]

def isSpace (c : Nat) : Bool := spaceUnits.contains c

/-- Clauses 4 and 5: the pattern's match on s, as the scheme word w and the value word v. -/
def Words (s w v : List Nat) : Prop :=
  ∃ pre sep rest, s = pre ++ w ++ sep ++ v ++ rest ∧
    (∀ c ∈ pre, isSpace c = true) ∧
    w ≠ [] ∧ (∀ c ∈ w, isSpace c = false) ∧
    sep ≠ [] ∧ (∀ c ∈ sep, isSpace c = true) ∧
    v ≠ [] ∧ (∀ c ∈ v, isSpace c = false) ∧
    (∀ c r, rest = c :: r → isSpace c = true)

/-! ## The Prop, from the statement's clauses -/

/-- The statement as a relation: for the case mapping `P`, the scheme argument `scheme` and the header's value
    `hdr`, the call of the returned function ends with outcome `o`. Seven constructors for the five outcomes, in the
    order the call runs its tests: `absent`, `falsy` and `empty` give `noHeader`, and `notText`, `noMatch`,
    `otherScheme` and `found` give the outcome of their own name. Each holds its own test as a hypothesis, and the
    passing of every earlier test: in `notText` by the header's kind it fixes, in `noMatch` by `hdr = Header.text s`
    and `s ≠ []`, and in `otherScheme` and `found` by those two and `Words s w v`. -/
inductive Extracts (P : Params) (scheme : List Nat) (hdr : Header) : Outcome → Prop where
  /-- Clause 2: the read gives undefined (no property, or the value undefined); the call returns null. -/
  | absent : hdr = Header.absent → Extracts P scheme hdr Outcome.noHeader
  /-- Clause 2: a value that is no string and counts as false; the call returns null. -/
  | falsy : hdr = Header.falsyOther → Extracts P scheme hdr Outcome.noHeader
  /-- Clause 2: the empty string counts as false; the call returns null. -/
  | empty : hdr = Header.text [] → Extracts P scheme hdr Outcome.noHeader
  /-- Clause 3: a value that is no string and counts as true; the parse answers null at its type test. -/
  | notText : hdr = Header.truthyOther → Extracts P scheme hdr Outcome.notText
  /-- Clause 4: a non-empty string with no scheme and value in it; the match is null. -/
  | noMatch (s : List Nat) :
      hdr = Header.text s → s ≠ [] → (∀ w v, ¬ Words s w v) → Extracts P scheme hdr Outcome.noMatch
  /-- Clauses 5, 6 and 1: a scheme and value whose case-mapped scheme differs from clause 1's answer. -/
  | otherScheme (s w v : List Nat) :
      hdr = Header.text s → s ≠ [] → Words s w v → P.lower scheme ≠ P.lower w →
      Extracts P scheme hdr Outcome.otherScheme
  /-- Clauses 5, 6 and 1: a scheme and value whose case-mapped scheme equals clause 1's answer; the value. -/
  | found (s w v : List Nat) :
      hdr = Header.text s → s ≠ [] → Words s w v → P.lower scheme = P.lower w →
      Extracts P scheme hdr (Outcome.found v)

/-! ## The program, from the source's control flow -/

/-- The pattern's leading step: skip the code units of the white-space class at the head. -/
def dropSpace : List Nat → List Nat
  | [] => []
  | c :: r => if isSpace c = true then dropSpace r else c :: r

/-- A greedy run of code units outside the white-space class, and what follows it. -/
def takeWord : List Nat → List Nat × List Nat
  | [] => ([], [])
  | c :: r => if isSpace c = true then ([], c :: r) else (c :: (takeWord r).1, (takeWord r).2)

/-- The parse of the header string: the first group (a run outside the class, after any leading white space), the
    white space, and the second group (the next run). `none` is the pattern finding no match. -/
def parse (s : List Nat) : Option (List Nat × List Nat) :=
  match takeWord (dropSpace s) with
  | (w, r) =>
    if w = [] then none
    else match takeWord (dropSpace r) with
      | (v, _) => if v = [] then none else some (w, v)

/-- The call: the factory's case mapping of the argument, the truth test of the header's value, the parse's type
    test and match, the case mapping of the parsed scheme, the strict comparison, the return. -/
def extract (P : Params) (scheme : List Nat) (hdr : Header) : Outcome :=
  let a := P.lower scheme
  match hdr with
  | Header.absent => Outcome.noHeader
  | Header.falsyOther => Outcome.noHeader
  | Header.truthyOther => Outcome.notText
  | Header.text [] => Outcome.noHeader
  | Header.text (c :: r) =>
    match parse (c :: r) with
    | none => Outcome.noMatch
    | some (w, v) => if a = P.lower w then Outcome.found v else Outcome.otherScheme

/-! ## The program over answers that may be absent, and the entry point -/

/-- The same program, each answer of the case mapping read as `Option`; `none` where a read answer is absent. -/
def extractAsked (Q : Asks) (scheme : List Nat) (hdr : Header) : Option Outcome :=
  -- clause 1: the argument's case mapping is asked first, on every header
  match Q.lower scheme with
  | none => none
  | some a =>
    match hdr with
    | Header.absent => some Outcome.noHeader
    | Header.falsyOther => some Outcome.noHeader
    | Header.truthyOther => some Outcome.notText
    | Header.text [] => some Outcome.noHeader
    | Header.text (c :: r) =>
      match parse (c :: r) with
      | none => some Outcome.noMatch
      | some (w, v) =>
        match Q.lower w with
        | none => none
        | some b => if a = b then some (Outcome.found v) else some Outcome.otherScheme

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  ∀ s a, Q.lower s = some a → P.lower s = a

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { lower := fun s => some (P.lower s) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def extractRun (scheme : List Nat) (hdr : Header) (lower : List (List Nat × List Nat)) : Option Outcome :=
  extractAsked { lower := ask lower } scheme hdr

/-- P gives each row's answer. -/
def Covers (lower : List (List Nat × List Nat)) (P : Params) : Prop :=
  ∀ s a, (s, a) ∈ lower → P.lower s = a

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The scheme argument is at most 256 code units and the header's string at most
    8192, and every code unit of either is below 65536. A header's value that is no string is not bounded. -/
def inDomain (scheme : List Nat) (hdr : Header) : Bool :=
  decide (scheme.length ≤ 256) && scheme.all (fun c => decide (c < 65536)) &&
  (match hdr with
   | Header.text s => decide (s.length ≤ 8192) && s.all (fun c => decide (c < 65536))
   | _ => true)

/-! ## The parse lemma -/

theorem dropSpace_spec (s : List Nat) :
    ∃ pre, s = pre ++ dropSpace s ∧ (∀ c ∈ pre, isSpace c = true) ∧
      (∀ c r, dropSpace s = c :: r → isSpace c = false) := by
  induction s with
  | nil => exact ⟨[], rfl, by simp, by simp [dropSpace]⟩
  | cons c r ih =>
    obtain ⟨pre, h1, h2, h3⟩ := ih
    by_cases hc : isSpace c = true
    · refine ⟨c :: pre, ?_, ?_, ?_⟩
      · simp [dropSpace, hc]; exact h1
      · intro d hd
        simp at hd
        rcases hd with hd | hd
        · subst hd; exact hc
        · exact h2 d hd
      · simpa [dropSpace, hc] using h3
    · refine ⟨[], ?_, by simp, ?_⟩
      · simp [dropSpace, hc]
      · intro d t ht
        simp [dropSpace, hc] at ht
        rw [← ht.1]
        simpa using hc

theorem takeWord_spec (s : List Nat) :
    (takeWord s).1 ++ (takeWord s).2 = s ∧ (∀ c ∈ (takeWord s).1, isSpace c = false) ∧
      (∀ c r, (takeWord s).2 = c :: r → isSpace c = true) := by
  induction s with
  | nil => simp [takeWord]
  | cons c r ih =>
    obtain ⟨h1, h2, h3⟩ := ih
    by_cases hc : isSpace c = true
    · refine ⟨?_, ?_, ?_⟩
      · simp [takeWord, hc]
      · simp [takeWord, hc]
      · intro d t ht
        simp [takeWord, hc] at ht
        rw [← ht.1]; exact hc
    · refine ⟨?_, ?_, ?_⟩
      · simp [takeWord, hc, h1]
      · intro d hd
        simp [takeWord, hc] at hd
        rcases hd with hd | hd
        · subst hd; simpa using hc
        · exact h2 d hd
      · simpa [takeWord, hc] using h3

theorem dropSpace_unique (pre t : List Nat) (hp : ∀ c ∈ pre, isSpace c = true)
    (ht : ∀ c r, t = c :: r → isSpace c = false) : dropSpace (pre ++ t) = t := by
  induction pre with
  | nil =>
    cases t with
    | nil => rfl
    | cons c r =>
      have hc := ht c r rfl
      simp [dropSpace, hc]
  | cons c r ih =>
    have hc : isSpace c = true := hp c (by simp)
    have hr : ∀ d ∈ r, isSpace d = true := fun d hd => hp d (by simp [hd])
    simp [dropSpace, hc, ih hr]

theorem takeWord_unique (w t : List Nat) (hw : ∀ c ∈ w, isSpace c = false)
    (ht : ∀ c r, t = c :: r → isSpace c = true) : takeWord (w ++ t) = (w, t) := by
  induction w with
  | nil =>
    cases t with
    | nil => rfl
    | cons c r =>
      have hc := ht c r rfl
      simp [takeWord, hc]
  | cons c r ih =>
    have hc : isSpace c = false := hw c (by simp)
    have hr : ∀ d ∈ r, isSpace d = false := fun d hd => hw d (by simp [hd])
    simp [takeWord, hc, ih hr]

theorem parse_some (s w v : List Nat) (h : parse s = some (w, v)) : Words s w v := by
  unfold parse at h
  obtain ⟨pre, hs, hpre, _⟩ := dropSpace_spec s
  have t := takeWord_spec (dropSpace s)
  generalize hp : takeWord (dropSpace s) = p at h t
  obtain ⟨w0, r0⟩ := p
  obtain ⟨t1, t2, t3⟩ := t
  dsimp only at h t1 t2 t3
  obtain ⟨sep, hr, hsep, _⟩ := dropSpace_spec r0
  have u := takeWord_spec (dropSpace r0)
  generalize hq : takeWord (dropSpace r0) = q at h u
  obtain ⟨v0, r1⟩ := q
  obtain ⟨u1, u2, u3⟩ := u
  dsimp only at h u1 u2 u3
  by_cases hw0 : w0 = []
  · simp [hw0] at h
  by_cases hv0 : v0 = []
  · simp [hw0, hv0] at h
  simp only [hw0, hv0, ite_false, Option.some.injEq, Prod.mk.injEq] at h
  obtain ⟨h1, h2⟩ := h
  rw [← h1, ← h2]
  refine ⟨pre, sep, r1, ?_, hpre, hw0, t2, ?_, hsep, hv0, u2, u3⟩
  · rw [hs, ← t1, hr, ← u1]; simp [List.append_assoc]
  · intro hsep0
    rw [hsep0, List.nil_append] at hr
    cases v0 with
    | nil => exact hv0 rfl
    | cons c q =>
      have e1 : r0 = c :: (q ++ r1) := by rw [hr, ← u1]; simp
      have e2 := t3 c (q ++ r1) e1
      have e3 := u2 c (by simp)
      rw [e2] at e3
      exact Bool.noConfusion e3

theorem parse_of_words (s w v : List Nat) (h : Words s w v) : parse s = some (w, v) := by
  obtain ⟨pre, sep, rest, hs, hpre, hw, hw2, hsep, hsep2, hv, hv2, hrest⟩ := h
  have e1 : dropSpace s = w ++ (sep ++ (v ++ rest)) := by
    rw [hs]
    have := dropSpace_unique pre (w ++ (sep ++ (v ++ rest))) hpre (by
      intro c r hcr
      cases w with
      | nil => exact absurd rfl hw
      | cons d q =>
        simp at hcr
        rw [← hcr.1]; exact hw2 d (by simp))
    simpa [List.append_assoc] using this
  have e2 : takeWord (w ++ (sep ++ (v ++ rest))) = (w, sep ++ (v ++ rest)) := by
    apply takeWord_unique w _ hw2
    intro c r hcr
    cases sep with
    | nil => exact absurd rfl hsep
    | cons d q =>
      simp at hcr
      rw [← hcr.1]; exact hsep2 d (by simp)
  have e3 : dropSpace (sep ++ (v ++ rest)) = v ++ rest := by
    apply dropSpace_unique sep _ hsep2
    intro c r hcr
    cases v with
    | nil => exact absurd rfl hv
    | cons d q =>
      simp at hcr
      rw [← hcr.1]; exact hv2 d (by simp)
  have e4 : takeWord (v ++ rest) = (v, rest) := takeWord_unique v rest hv2 hrest
  unfold parse
  rw [e1, e2]
  simp only [hw, ite_false]
  rw [e3, e4]
  simp [hv]

/-- The parse lemma: the program's parse gives `some (w, v)` on `s` exactly when `Words s w v`. -/
theorem parse_iff (s w v : List Nat) : parse s = some (w, v) ↔ Words s w v :=
  ⟨parse_some s w v, parse_of_words s w v⟩

theorem words_ne_nil (s w v : List Nat) (h : Words s w v) : s ≠ [] := by
  obtain ⟨pre, sep, rest, hs, _, hw, _⟩ := h
  intro h0
  rw [h0] at hs
  cases w with
  | nil => exact hw rfl
  | cons c q => simp at hs

/-! ## The theorems -/

variable (P : Params) (Q : Asks) (scheme : List Nat) (hdr : Header)

theorem extractAsked_sound (o : Outcome) (h : extractAsked Q scheme hdr = some o)
    (hA : Agrees Q P) : extract P scheme hdr = o := by
  unfold extractAsked at h
  split at h
  · cases h
  · rename_i a ha
    have e1 := hA scheme a ha
    unfold extract
    rw [e1]
    split at h
    · simpa using h
    · simpa using h
    · simpa using h
    · simpa using h
    · rename_i c r
      dsimp only
      split at h
      · simpa using h
      · rename_i w v _
        split at h
        · cases h
        · rename_i b hb
          rw [hA w b hb]
          split at h
          · rename_i hab
            simp only [hab, ite_true]
            simpa using h
          · rename_i hab
            simp only [hab, ite_false]
            simpa using h

theorem extractAsked_total :
    extractAsked P.asks scheme hdr = some (extract P scheme hdr) := by
  unfold extractAsked extract Params.asks
  dsimp only
  cases hdr with
  | absent => rfl
  | falsyOther => rfl
  | truthyOther => rfl
  | text s =>
    cases s with
    | nil => rfl
    | cons c r =>
      dsimp only
      cases parse (c :: r) with
      | none => rfl
      | some p =>
        obtain ⟨w, v⟩ := p
        dsimp only
        split <;> rfl

-- a helper for extractRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    unfold ask at h
    split at h
    · rename_i hk
      simp only [Option.some.injEq] at h
      rw [hk, h]
      exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih h)

theorem extractRun_sound (lower : List (List Nat × List Nat)) (o : Outcome)
    (h : extractRun scheme hdr lower = some o) (hC : Covers lower P) :
    extract P scheme hdr = o :=
  extractAsked_sound P { lower := ask lower } scheme hdr o h
    (fun s a hs => hC s a (ask_mem lower s a hs))

-- clause 1 on the entry point: with no row for the scheme argument there is no outcome, on every header
theorem extractRun_first (lower : List (List Nat × List Nat)) (h : ask lower scheme = none) :
    extractRun scheme hdr lower = none := by
  unfold extractRun extractAsked
  dsimp only
  rw [h]

theorem noHeader_iff :
    extract P scheme hdr = Outcome.noHeader ↔
    hdr = Header.absent ∨ hdr = Header.falsyOther ∨ hdr = Header.text [] := by
  cases hdr with
  | absent => simp [extract]
  | falsyOther => simp [extract]
  | truthyOther => simp [extract]
  | text s =>
    cases s with
    | nil => simp [extract]
    | cons c r =>
      simp only [extract, reduceCtorEq, Header.text.injEq, false_or]
      constructor
      · intro h
        split at h
        · exact Outcome.noConfusion h
        · split at h <;> exact Outcome.noConfusion h
      · intro h
        exact h.elim

theorem notText_iff :
    extract P scheme hdr = Outcome.notText ↔ hdr = Header.truthyOther := by
  cases hdr with
  | absent => simp [extract]
  | falsyOther => simp [extract]
  | truthyOther => simp [extract]
  | text s =>
    cases s with
    | nil => simp [extract]
    | cons c r =>
      simp only [extract, reduceCtorEq, iff_false]
      intro h
      split at h
      · exact Outcome.noConfusion h
      · split at h <;> exact Outcome.noConfusion h

/-- The program on a non-empty string: the parse and then the comparison. -/
theorem extract_text (s : List Nat) (hs : s ≠ []) :
    extract P scheme (Header.text s) =
      match parse s with
      | none => Outcome.noMatch
      | some (w, v) => if P.lower scheme = P.lower w then Outcome.found v else Outcome.otherScheme := by
  cases s with
  | nil => exact absurd rfl hs
  | cons c r => rfl

theorem found_iff (v : List Nat) :
    extract P scheme hdr = Outcome.found v ↔
    ∃ s w, hdr = Header.text s ∧ Words s w v ∧ P.lower scheme = P.lower w := by
  constructor
  · intro h
    cases hdr with
    | absent => exact Outcome.noConfusion h
    | falsyOther => exact Outcome.noConfusion h
    | truthyOther => exact Outcome.noConfusion h
    | text s =>
      cases s with
      | nil => exact Outcome.noConfusion h
      | cons c r =>
        rw [extract_text P scheme (c :: r) (by simp)] at h
        split at h
        · exact Outcome.noConfusion h
        · rename_i w v' hp
          split at h
          · rename_i heq
            simp only [Outcome.found.injEq] at h
            rw [← h]
            exact ⟨c :: r, w, rfl, parse_some _ _ _ hp, heq⟩
          · exact Outcome.noConfusion h
  · intro ⟨s, w, hh, hw, heq⟩
    rw [hh, extract_text P scheme s (words_ne_nil s w v hw), parse_of_words s w v hw]
    simp [heq]

theorem noMatch_iff :
    extract P scheme hdr = Outcome.noMatch ↔
    ∃ s, hdr = Header.text s ∧ s ≠ [] ∧ ∀ w v, ¬ Words s w v := by
  constructor
  · intro h
    cases hdr with
    | absent => exact Outcome.noConfusion h
    | falsyOther => exact Outcome.noConfusion h
    | truthyOther => exact Outcome.noConfusion h
    | text s =>
      cases s with
      | nil => exact Outcome.noConfusion h
      | cons c r =>
        rw [extract_text P scheme (c :: r) (by simp)] at h
        split at h
        · rename_i hp
          refine ⟨c :: r, rfl, by simp, ?_⟩
          intro w v hw
          rw [parse_of_words _ w v hw] at hp
          cases hp
        · split at h <;> exact Outcome.noConfusion h
  · intro ⟨s, hh, hs, hn⟩
    rw [hh, extract_text P scheme s hs]
    split
    · rfl
    · rename_i w v hp
      exact absurd (parse_some s w v hp) (hn w v)

theorem otherScheme_iff :
    extract P scheme hdr = Outcome.otherScheme ↔
    ∃ s w v, hdr = Header.text s ∧ Words s w v ∧ P.lower scheme ≠ P.lower w := by
  constructor
  · intro h
    cases hdr with
    | absent => exact Outcome.noConfusion h
    | falsyOther => exact Outcome.noConfusion h
    | truthyOther => exact Outcome.noConfusion h
    | text s =>
      cases s with
      | nil => exact Outcome.noConfusion h
      | cons c r =>
        rw [extract_text P scheme (c :: r) (by simp)] at h
        split at h
        · exact Outcome.noConfusion h
        · rename_i w v hp
          split at h
          · exact Outcome.noConfusion h
          · rename_i hne
            exact ⟨c :: r, w, v, rfl, parse_some _ _ _ hp, hne⟩
  · intro ⟨s, w, v, hh, hw, hne⟩
    rw [hh, extract_text P scheme s (words_ne_nil s w v hw), parse_of_words s w v hw]
    simp [hne]

theorem found_word (v : List Nat) (h : extract P scheme hdr = Outcome.found v) :
    v ≠ [] ∧ ∀ c ∈ v, isSpace c = false := by
  obtain ⟨s, w, _, hw, _⟩ := (found_iff P scheme hdr v).1 h
  obtain ⟨_, _, _, _, _, _, _, _, _, hv, hv2, _⟩ := hw
  exact ⟨hv, hv2⟩

/-- The join: the program computes the Prop, on every case mapping, scheme argument, header and outcome. -/
theorem extract_iff (o : Outcome) :
    extract P scheme hdr = o ↔ Extracts P scheme hdr o := by
  constructor
  · intro h
    cases o with
    | noHeader =>
      rcases (noHeader_iff P scheme hdr).1 h with h1 | h1 | h1
      · exact Extracts.absent h1
      · exact Extracts.falsy h1
      · exact Extracts.empty h1
    | notText => exact Extracts.notText ((notText_iff P scheme hdr).1 h)
    | noMatch =>
      obtain ⟨s, h1, h2, h3⟩ := (noMatch_iff P scheme hdr).1 h
      exact Extracts.noMatch s h1 h2 h3
    | otherScheme =>
      obtain ⟨s, w, v, h1, h2, h3⟩ := (otherScheme_iff P scheme hdr).1 h
      exact Extracts.otherScheme s w v h1 (words_ne_nil s w v h2) h2 h3
    | found v =>
      obtain ⟨s, w, h1, h2, h3⟩ := (found_iff P scheme hdr v).1 h
      exact Extracts.found s w v h1 (words_ne_nil s w v h2) h2 h3
  · intro h
    cases h with
    | absent h1 => exact (noHeader_iff P scheme hdr).2 (Or.inl h1)
    | falsy h1 => exact (noHeader_iff P scheme hdr).2 (Or.inr (Or.inl h1))
    | empty h1 => exact (noHeader_iff P scheme hdr).2 (Or.inr (Or.inr h1))
    | notText h1 => exact (notText_iff P scheme hdr).2 h1
    | noMatch s h1 h2 h3 => exact (noMatch_iff P scheme hdr).2 ⟨s, h1, h2, h3⟩
    | otherScheme s w v h1 _ h3 h4 => exact (otherScheme_iff P scheme hdr).2 ⟨s, w, v, h1, h3, h4⟩
    | found s w v h1 _ h3 h4 => exact (found_iff P scheme hdr v).2 ⟨s, w, h1, h3, h4⟩

-- stretch
theorem leading_space (c : Nat) (s : List Nat) (hc : isSpace c = true) (hs : s ≠ []) :
    extract P scheme (Header.text (c :: s)) = extract P scheme (Header.text s) := by
  have hp : parse (c :: s) = parse s := by
    unfold parse
    simp only [dropSpace, hc, ite_true]
  rw [extract_text P scheme (c :: s) (by simp), extract_text P scheme s hs, hp]

end Assure.PassportJwtScheme
