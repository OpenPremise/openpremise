namespace Assure.FastapiOAuth2Bearer

/-- The code points for which the interpreter's `str.isspace` is true, which are exactly the code points that
    `str.strip()` with no argument removes from either end. -/
def spaceCodes : List Nat :=
  [9, 10, 11, 12, 13, 28, 29, 30, 31, 32, 133, 160, 5760, 8192, 8193, 8194, 8195, 8196, 8197, 8198, 8199, 8200,
   8201, 8202, 8232, 8233, 8239, 8287, 12288]

/-- The answer of the item lookup that the headers object's `get` calls with the key of line 537's read, where
    that `get` is inherited from the interpreter's library: the text found, or the raise of `KeyError` where no
    header of that name is there. -/
inductive Lookup where
  | found (v : List Nat)   -- the lookup returned this text, by its code points
  | keyError               -- the lookup raised KeyError
  deriving Repr, DecidableEq

structure Params where
  lookup : Lookup   -- the item lookup's answer
  deriving Repr, DecidableEq

structure Asks where
  lookup : Option Lookup   -- the item lookup's answer, or none where it was not recorded
  deriving Repr, DecidableEq

inductive Outcome where
  | raised401                  -- clause 4: HTTPException 401, detail "Not authenticated", headers {"WWW-Authenticate": "Bearer"}
  | returnedNone                      -- clause 5: the call returned None
  | returnedParam (param : List Nat)  -- clause 6: the call returned this text
  deriving Repr, DecidableEq

/-- Clause 2: a code point that `str.strip()` removes. -/
def IsSpace (c : Nat) : Prop := c ∈ spaceCodes

/-- Clause 2: `s.partition(" ")` gives `sc` before the first space and `rest` after it; with no space, `sc` is
    `s` and `rest` is empty. -/
def IsPartition (s sc rest : List Nat) : Prop :=
  (32 ∉ s ∧ sc = s ∧ rest = []) ∨ (s = sc ++ 32 :: rest ∧ 32 ∉ sc)

/-- Clause 2: `rest.strip()` is `t`. -/
def IsStripped (rest t : List Nat) : Prop :=
  ∃ pre post, rest = pre ++ t ++ post ∧ (∀ c ∈ pre, IsSpace c) ∧ (∀ c ∈ post, IsSpace c) ∧
    (∀ c, t.head? = some c → ¬ IsSpace c) ∧ (∀ c, t.getLast? = some c → ¬ IsSpace c)

/-- Clause 3: `sc.lower() == "bearer"`: six code points, each the letter of that place in lower or upper case. -/
def IsBearerWord (sc : List Nat) : Prop :=
  ∃ c0 c1 c2 c3 c4 c5, sc = [c0, c1, c2, c3, c4, c5] ∧ (c0 = 98 ∨ c0 = 66) ∧ (c1 = 101 ∨ c1 = 69) ∧
    (c2 = 97 ∨ c2 = 65) ∧ (c3 = 114 ∨ c3 = 82) ∧ (c4 = 101 ∨ c4 = 69) ∧ (c5 = 114 ∨ c5 = 82)

/-- The test of clauses 4 and 5: the header is None or empty, or the part before its first space is not the
    scheme word of clause 3. -/
def Refused (v : Option (List Nat)) : Prop :=
  v = none ∨ v = some [] ∨ ∃ s sc rest, v = some s ∧ s ≠ [] ∧ IsPartition s sc rest ∧ ¬ IsBearerWord sc

/-- What `get` hands line 537 for the lookup's answer, with no default given, where `get` is inherited from the
    interpreter's library: the text the lookup returned, and None where the lookup raised `KeyError`. The step is
    `collections.abc.Mapping.get`'s, a function of the interpreter's library and not of the release: this file
    states it, and only the cases test it. -/
inductive ValueRead (P : Params) : Option (List Nat) → Prop where
  | found (s : List Nat) (h : P.lookup = Lookup.found s) : ValueRead P (some s)
  | absent (h : P.lookup = Lookup.keyError) : ValueRead P Option.none

/-- The relation of the statement: one case per exit of the call, each carrying that exit's own test. -/
inductive CallsBearer (P : Params) (autoError : Bool) : Outcome → Prop where
  /-- Clause 4: the value is None or empty, or its scheme fails clause 3, and `auto_error` is true: the call
      raises the 401 `HTTPException` with detail "Not authenticated" and headers {"WWW-Authenticate": "Bearer"}. -/
  | raised (v : Option (List Nat)) (hv : ValueRead P v) (hr : Refused v) (ha : autoError = true) : CallsBearer P autoError Outcome.raised401
  /-- Clause 5: the same test, with `auto_error` false: the call returns None. -/
  | none (v : Option (List Nat)) (hv : ValueRead P v) (hr : Refused v) (ha : autoError = false) : CallsBearer P autoError Outcome.returnedNone
  /-- Clause 6, with clauses 2 and 3: a value that is a non-empty text, whose part before the first space
      (clause 2) is the scheme word (clause 3), gives the part after that space, stripped (clause 2). -/
  | param (s sc rest t : List Nat) (hv : ValueRead P (some s)) (hs : s ≠ []) (hp : IsPartition s sc rest)
      (hb : IsBearerWord sc) (ht : IsStripped rest t) : CallsBearer P autoError (Outcome.returnedParam t)

/-! The program, from lines 537-544 of `fastapi/security/oauth2.py` and lines 1-7 of `fastapi/security/utils.py`.
    `mappingGet` is the one part written from no line of the release: it is the step of `Mapping.get`. -/

/-- `value.partition(" ")` without its middle part: the code points before the first 32, and those after it. -/
def splitAtSpace : List Nat → List Nat × List Nat
  | [] => ([], [])
  | c :: r => if c = 32 then ([], r) else (c :: (splitAtSpace r).1, (splitAtSpace r).2)

/-- Drop leading code points of the white-space table. -/
def dropLeadingSpaces : List Nat → List Nat
  | [] => []
  | c :: r => if spaceCodes.contains c then dropLeadingSpaces r else c :: r

/-- `param.strip()`: drop from the front, then from the front of the reverse. -/
def stripSpaces (l : List Nat) : List Nat :=
  (dropLeadingSpaces (dropLeadingSpaces l).reverse).reverse

/-- The truth value of the value read (line 4 of the helper, line 539): None and the empty text are false. -/
def truthy : Option (List Nat) → Bool
  | Option.none => false
  | some [] => false
  | some (_ :: _) => true

/-- `get_authorization_scheme_param`: the pair of empty texts for a false value, else the scheme and the
    stripped param. -/
def schemeParam (v : Option (List Nat)) : List Nat × List Nat :=
  if truthy v then
    match v with
    | some s => ((splitAtSpace s).1, stripSpaces (splitAtSpace s).2)
    | Option.none => ([], [])
  else ([], [])

/-- The six letters of the scheme word, lower case. -/
def wordLower : List Nat := [98, 101, 97, 114, 101, 114]

/-- The six letters of the scheme word, upper case. -/
def wordUpper : List Nat := [66, 69, 65, 82, 69, 82]

/-- Place by place, each code point is the lower or the upper letter of its place, and the lengths agree. -/
def matchesWord : List Nat → List Nat → List Nat → Bool
  | [], [], [] => true
  | c :: r, l :: ls, u :: us => (c == l || c == u) && matchesWord r ls us
  | _, _, _ => false

/-- `scheme.lower() == "bearer"`. -/
def isBearerScheme (sc : List Nat) : Bool := matchesWord sc wordLower wordUpper

/-- The program's own writing of the same step: `Mapping.get` on the lookup's answer, with no default given. -/
def mappingGet : Lookup → Option (List Nat)
  | Lookup.found v => some v
  | Lookup.keyError => Option.none

def bearerCall (P : Params) (autoError : Bool) : Outcome :=
  let authorization := mappingGet P.lookup
  let sp := schemeParam authorization
  if !truthy authorization || !isBearerScheme sp.1 then
    if autoError then Outcome.raised401 else Outcome.returnedNone
  else Outcome.returnedParam sp.2

/-! Lemmas joining the program's helpers to the relations of clauses 2 and 3. -/

theorem splitAtSpace_isPartition (s : List Nat) :
    IsPartition s (splitAtSpace s).1 (splitAtSpace s).2 := by
  induction s with
  | nil => exact Or.inl ⟨by simp, rfl, rfl⟩
  | cons c r ih =>
    by_cases hc : c = 32
    · subst hc
      exact Or.inr ⟨by simp [splitAtSpace], by simp [splitAtSpace]⟩
    · simp only [splitAtSpace, hc, ite_false]
      rcases ih with ⟨h1, h2, h3⟩ | ⟨h1, h2⟩
      · refine Or.inl ⟨?_, ?_, h3⟩
        · simp only [List.mem_cons, not_or]; exact ⟨fun h => hc h.symm, h1⟩
        · rw [h2]
      · refine Or.inr ⟨?_, ?_⟩
        · conv => lhs; rw [h1]
          rfl
        · simp only [List.mem_cons, not_or]; exact ⟨fun h => hc h.symm, h2⟩

theorem isPartition_unique (s sc rest : List Nat) (h : IsPartition s sc rest) :
    splitAtSpace s = (sc, rest) := by
  induction s generalizing sc rest with
  | nil =>
    rcases h with ⟨_, h2, h3⟩ | ⟨h1, _⟩
    · subst h2; subst h3; rfl
    · cases sc <;> simp at h1
  | cons c r ih =>
    rcases h with ⟨h1, h2, h3⟩ | ⟨h1, h2⟩
    · subst h2; subst h3
      simp only [List.mem_cons, not_or] at h1
      have hc : c ≠ 32 := fun h => h1.1 h.symm
      have := ih r [] (Or.inl ⟨h1.2, rfl, rfl⟩)
      simp [splitAtSpace, hc, this]
    · cases sc with
      | nil =>
        simp only [List.nil_append, List.cons.injEq] at h1
        obtain ⟨h1a, h1b⟩ := h1
        subst h1a; subst h1b
        simp [splitAtSpace]
      | cons d sc' =>
        simp only [List.cons_append, List.cons.injEq] at h1
        obtain ⟨h1a, h1b⟩ := h1
        subst h1a
        simp only [List.mem_cons, not_or] at h2
        have hc : c ≠ 32 := fun h => h2.1 h.symm
        have := ih sc' rest (Or.inr ⟨h1b, h2.2⟩)
        simp [splitAtSpace, hc, this]

theorem isPartition_iff (s sc rest : List Nat) :
    IsPartition s sc rest ↔ splitAtSpace s = (sc, rest) := by
  constructor
  · exact isPartition_unique s sc rest
  · intro h
    have := splitAtSpace_isPartition s
    rw [h] at this
    exact this

theorem contains_iff (c : Nat) : spaceCodes.contains c = true ↔ IsSpace c := by
  simp [IsSpace]

theorem dropLeading_prefix (l : List Nat) :
    ∃ pre, l = pre ++ dropLeadingSpaces l ∧ ∀ c ∈ pre, IsSpace c := by
  induction l with
  | nil => exact ⟨[], rfl, by simp⟩
  | cons c r ih =>
    by_cases hc : spaceCodes.contains c = true
    · obtain ⟨pre, h1, h2⟩ := ih
      refine ⟨c :: pre, ?_, ?_⟩
      · simp only [dropLeadingSpaces, hc, ite_true, List.cons_append]
        rw [← h1]
      · intro x hx
        simp only [List.mem_cons] at hx
        rcases hx with hx | hx
        · subst hx; exact (contains_iff x).1 hc
        · exact h2 x hx
    · refine ⟨[], ?_, by simp⟩
      simp only [Bool.not_eq_true] at hc
      simp only [dropLeadingSpaces, hc, Bool.false_eq_true, ite_false, List.nil_append]

theorem dropLeading_head (l : List Nat) :
    ∀ c, (dropLeadingSpaces l).head? = some c → ¬ IsSpace c := by
  induction l with
  | nil => intro c h; simp [dropLeadingSpaces] at h
  | cons d r ih =>
    intro c h
    by_cases hd : spaceCodes.contains d = true
    · simp only [dropLeadingSpaces, hd, ite_true] at h
      exact ih c h
    · simp only [dropLeadingSpaces, hd] at h
      simp only [Bool.false_eq_true, ite_false, List.head?_cons, Option.some.injEq] at h
      subst h
      intro hs
      exact hd ((contains_iff d).2 hs)

theorem dropLeading_unique (pre m : List Nat) (hp : ∀ c ∈ pre, IsSpace c)
    (hm : ∀ c, m.head? = some c → ¬ IsSpace c) : dropLeadingSpaces (pre ++ m) = m := by
  induction pre with
  | nil =>
    cases m with
    | nil => rfl
    | cons d r =>
      have hd : ¬ IsSpace d := hm d rfl
      have hd' : spaceCodes.contains d = false := by
        cases h : spaceCodes.contains d
        · rfl
        · exact absurd ((contains_iff d).1 h) hd
      simp only [List.nil_append, dropLeadingSpaces, hd', Bool.false_eq_true, ite_false]
  | cons p ps ih =>
    have hp1 : spaceCodes.contains p = true := (contains_iff p).2 (hp p (by simp))
    have hp2 : ∀ c ∈ ps, IsSpace c := fun c hc => hp c (by simp [hc])
    simp only [List.cons_append, dropLeadingSpaces, hp1, ite_true]
    exact ih hp2

theorem stripSpaces_isStripped (rest : List Nat) : IsStripped rest (stripSpaces rest) := by
  obtain ⟨pre, h1, h2⟩ := dropLeading_prefix rest
  obtain ⟨q, h3, h4⟩ := dropLeading_prefix (dropLeadingSpaces rest).reverse
  have hB1 := dropLeading_head rest
  have hB2 := dropLeading_head (dropLeadingSpaces rest).reverse
  have hm : dropLeadingSpaces rest = stripSpaces rest ++ q.reverse := by
    unfold stripSpaces
    have := congrArg List.reverse h3
    rw [List.reverse_reverse, List.reverse_append] at this
    exact this
  refine ⟨pre, q.reverse, ?_, h2, ?_, ?_, ?_⟩
  · rw [List.append_assoc, ← hm]; exact h1
  · intro c hc; exact h4 c (List.mem_reverse.1 hc)
  · intro c hc
    apply hB1 c
    rw [hm, List.head?_append, hc]
    rfl
  · intro c hc
    apply hB2 c
    unfold stripSpaces at hc
    rw [List.getLast?_reverse] at hc
    exact hc

theorem isStripped_unique (rest t : List Nat) (h : IsStripped rest t) : stripSpaces rest = t := by
  obtain ⟨pre, post, h1, h2, h3, h4, h5⟩ := h
  subst h1
  cases t with
  | nil =>
    have hall : ∀ c ∈ pre ++ post, IsSpace c := by
      intro c hc
      rcases List.mem_append.1 hc with hc | hc
      · exact h2 c hc
      · exact h3 c hc
    have : dropLeadingSpaces (pre ++ post) = [] := by
      have := dropLeading_unique (pre ++ post) [] hall (by simp)
      simpa using this
    unfold stripSpaces
    simp [this, dropLeadingSpaces]
  | cons d r =>
    have e1 : dropLeadingSpaces (pre ++ (d :: r) ++ post) = d :: r ++ post := by
      rw [List.append_assoc]
      apply dropLeading_unique pre _ h2
      intro c hc
      apply h4 c
      simpa using hc
    unfold stripSpaces
    rw [e1, List.reverse_append]
    have hne : (d :: r).reverse ≠ [] := by simp
    have e2 : dropLeadingSpaces (post.reverse ++ (d :: r).reverse) = (d :: r).reverse := by
      apply dropLeading_unique
      · intro c hc; exact h3 c (List.mem_reverse.1 hc)
      · intro c hc
        apply h5 c
        rw [List.head?_reverse] at hc
        exact hc
    rw [e2, List.reverse_reverse]

theorem isStripped_iff (rest t : List Nat) : IsStripped rest t ↔ stripSpaces rest = t := by
  constructor
  · exact isStripped_unique rest t
  · intro h; rw [← h]; exact stripSpaces_isStripped rest

theorem isBearerScheme_iff (sc : List Nat) : isBearerScheme sc = true ↔ IsBearerWord sc := by
  unfold isBearerScheme IsBearerWord wordLower wordUpper
  rcases sc with _ | ⟨c0, _ | ⟨c1, _ | ⟨c2, _ | ⟨c3, _ | ⟨c4, _ | ⟨c5, _ | ⟨c6, r⟩⟩⟩⟩⟩⟩⟩ <;>
    simp [matchesWord]
  all_goals
    constructor
    · intro h; exact ⟨_, _, _, _, _, _, ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, h⟩
    · rintro ⟨_, _, _, _, _, _, ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, h⟩; exact h

/-- The program's test, in the words of the statement. -/
theorem refused_iff_test (v : Option (List Nat)) :
    Refused v ↔ (!truthy v || !isBearerScheme (schemeParam v).1) = true := by
  rcases v with _ | _ | ⟨c, r⟩
  · simp [Refused, truthy]
  · simp [Refused, truthy]
  · have hs : truthy (some (c :: r)) = true := rfl
    have hsp : (schemeParam (some (c :: r))).1 = (splitAtSpace (c :: r)).1 := by
      simp [schemeParam, hs]
    rw [hsp, hs]
    simp only [Bool.not_true, Bool.false_or, Bool.not_eq_eq_eq_not]
    constructor
    · rintro (h | h | ⟨s, sc, rest, h1, _, h3, h4⟩)
      · cases h
      · cases h
      · cases h1
        have := isPartition_unique _ _ _ h3
        rw [this]
        cases hb : isBearerScheme sc
        · rfl
        · exact absurd ((isBearerScheme_iff sc).1 hb) h4
    · intro h
      refine Or.inr (Or.inr ⟨c :: r, (splitAtSpace (c :: r)).1, (splitAtSpace (c :: r)).2, rfl, by simp,
        splitAtSpace_isPartition _, ?_⟩)
      intro hb
      rw [(isBearerScheme_iff _).2 hb] at h
      cases h

/-- Where the test passes, the value is a non-empty text whose scheme is the word. -/
theorem test_false (v : Option (List Nat)) (h : (!truthy v || !isBearerScheme (schemeParam v).1) = false) :
    ∃ s, v = some s ∧ s ≠ [] ∧ isBearerScheme (splitAtSpace s).1 = true ∧
      schemeParam v = ((splitAtSpace s).1, stripSpaces (splitAtSpace s).2) := by
  rcases v with _ | _ | ⟨c, r⟩
  · simp [truthy] at h
  · simp [truthy] at h
  · have hs : truthy (some (c :: r)) = true := rfl
    have hsp : schemeParam (some (c :: r)) =
        ((splitAtSpace (c :: r)).1, stripSpaces (splitAtSpace (c :: r)).2) := by
      simp [schemeParam, hs]
    rw [hsp, hs] at h
    simp only [Bool.not_true, Bool.false_or, Bool.not_eq_false'] at h
    exact ⟨c :: r, rfl, by simp, h, hsp⟩

variable (P : Params) (Q : Asks) (autoError : Bool)

theorem valueRead_iff (v : Option (List Nat)) : ValueRead P v ↔ mappingGet P.lookup = v := by
  constructor
  · intro h
    cases h with
    | found s h => rw [h]; rfl
    | absent h => rw [h]; rfl
  · intro h
    cases hl : P.lookup with
    | found s =>
      rw [hl] at h
      subst h
      exact ValueRead.found s hl
    | keyError =>
      rw [hl] at h
      subst h
      exact ValueRead.absent hl

theorem bearerCall_iff (o : Outcome) :
    bearerCall P autoError = o ↔ CallsBearer P autoError o := by
  have hvr : ValueRead P (mappingGet P.lookup) := (valueRead_iff P _).2 rfl
  constructor
  · intro h
    subst h
    cases hc : (!truthy (mappingGet P.lookup) || !isBearerScheme (schemeParam (mappingGet P.lookup)).1)
    · obtain ⟨s, hv, hs, hb, hsp⟩ := test_false (mappingGet P.lookup) hc
      have hcall : bearerCall P autoError = Outcome.returnedParam (stripSpaces (splitAtSpace s).2) := by
        simp only [bearerCall, hc, Bool.false_eq_true, ite_false]
        rw [hsp]
      rw [hcall]
      rw [hv] at hvr
      exact CallsBearer.param s (splitAtSpace s).1 (splitAtSpace s).2 _ hvr hs (splitAtSpace_isPartition s)
        ((isBearerScheme_iff _).1 hb) (stripSpaces_isStripped _)
    · have hr : Refused (mappingGet P.lookup) := (refused_iff_test _).2 hc
      cases ha : autoError
      · have : bearerCall P false = Outcome.returnedNone := by simp [bearerCall, hc]
        rw [this]; exact CallsBearer.none _ hvr hr rfl
      · have : bearerCall P true = Outcome.raised401 := by simp [bearerCall, hc]
        rw [this]; exact CallsBearer.raised _ hvr hr rfl
  · intro h
    cases h with
    | raised v hv hr ha =>
      have hm := (valueRead_iff P v).1 hv
      have hc := (refused_iff_test v).1 hr
      rw [← hm] at hc
      subst ha
      simp [bearerCall, hc]
    | none v hv hr ha =>
      have hm := (valueRead_iff P v).1 hv
      have hc := (refused_iff_test v).1 hr
      rw [← hm] at hc
      subst ha
      simp [bearerCall, hc]
    | param s sc rest t hv hs hp hb ht =>
      have hm := (valueRead_iff P _).1 hv
      have hsplit := isPartition_unique s sc rest hp
      have hbs := (isBearerScheme_iff sc).2 hb
      have hst := isStripped_unique rest t ht
      obtain ⟨c, r, rfl⟩ : ∃ c r, s = c :: r := by
        cases s with
        | nil => exact absurd rfl hs
        | cons c r => exact ⟨c, r, rfl⟩
      have htr : truthy (mappingGet P.lookup) = true := by rw [hm]; rfl
      have hsp : schemeParam (mappingGet P.lookup) = (sc, t) := by
        rw [hm]
        simp [schemeParam, truthy, hsplit, hst]
      simp [bearerCall, htr, hsp, hbs]

/-- The program over an answer that may be absent. -/
def bearerCallAsked (Q : Asks) (autoError : Bool) : Option Outcome :=
  match Q.lookup with   -- clause 1: the header is asked for first and once, under the key "Authorization"
  | none => none
  | some l => some (bearerCall { lookup := l } autoError)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  ∀ a, Q.lookup = some a → P.lookup = a

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { lookup := some P.lookup }

theorem bearerCallAsked_sound (o : Outcome) (h : bearerCallAsked Q autoError = some o)
    (hA : Agrees Q P) : bearerCall P autoError = o := by
  unfold bearerCallAsked at h
  split at h
  · cases h
  · rename_i v hq
    have hp := hA v hq
    cases h
    cases P
    simp only at hp
    rw [hp]

theorem bearerCallAsked_total :
    bearerCallAsked P.asks autoError = some (bearerCall P autoError) := by
  rfl

/-- A table: the first row whose key equals the question; no row, no answer. This node has no table and
    calls it nowhere. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def bearerCallRun (autoError : Bool) (lookup : Option Lookup) : Option Outcome :=
  bearerCallAsked { lookup := lookup } autoError

/-- P gives the recorded answer. -/
def Covers (lookup : Option Lookup) (P : Params) : Prop :=
  ∀ a, lookup = some a → P.lookup = a

theorem bearerCallRun_sound (lookup : Option Lookup) (o : Outcome)
    (h : bearerCallRun autoError lookup = some o) (hC : Covers lookup P) :
    bearerCall P autoError = o :=
  bearerCallAsked_sound P { lookup := lookup } autoError o h hC

-- clause 1 on the entry point: with no recorded header read there is no outcome, whatever auto_error is
theorem bearerCallRun_none : bearerCallRun autoError none = none := by
  rfl

theorem refused_iff :
    (bearerCall P autoError = Outcome.raised401 ∨ bearerCall P autoError = Outcome.returnedNone) ↔
    Refused (mappingGet P.lookup) := by
  rw [refused_iff_test]
  cases hc : (!truthy (mappingGet P.lookup) || !isBearerScheme (schemeParam (mappingGet P.lookup)).1) <;>
    cases autoError <;> simp [bearerCall, hc]

theorem autoError_decides_refusal :
    bearerCall P true ≠ Outcome.returnedNone ∧ bearerCall P false ≠ Outcome.raised401 := by
  cases hc : (!truthy (mappingGet P.lookup) || !isBearerScheme (schemeParam (mappingGet P.lookup)).1) <;>
    simp [bearerCall, hc]

theorem param_same_either_way (t : List Nat) :
    bearerCall P true = Outcome.returnedParam t ↔ bearerCall P false = Outcome.returnedParam t := by
  cases hc : (!truthy (mappingGet P.lookup) || !isBearerScheme (schemeParam (mappingGet P.lookup)).1) <;>
    simp [bearerCall, hc]

theorem bearerWord_no_space (sc : List Nat) (hb : IsBearerWord sc) : 32 ∉ sc ∧ sc ≠ [] := by
  obtain ⟨c0, c1, c2, c3, c4, c5, rfl, h0, h1, h2, h3, h4, h5⟩ := hb
  refine ⟨?_, by simp⟩
  simp only [List.mem_cons, List.not_mem_nil, or_false, not_or]
  omega

theorem empty_param (sc ws : List Nat) (hb : IsBearerWord sc) (hw : ∀ c ∈ ws, IsSpace c) :
    bearerCall { lookup := Lookup.found sc } autoError = Outcome.returnedParam [] ∧
    bearerCall { lookup := Lookup.found (sc ++ 32 :: ws) } autoError = Outcome.returnedParam [] := by
  obtain ⟨hn, hne⟩ := bearerWord_no_space sc hb
  constructor
  · apply (bearerCall_iff _ _ _).2
    exact CallsBearer.param sc sc [] [] (ValueRead.found sc rfl) hne (Or.inl ⟨hn, rfl, rfl⟩) hb
      ⟨[], [], rfl, by simp, by simp, by simp, by simp⟩
  · apply (bearerCall_iff _ _ _).2
    exact CallsBearer.param (sc ++ 32 :: ws) sc ws [] (ValueRead.found _ rfl) (by simp) (Or.inr ⟨rfl, hn⟩) hb
      ⟨ws, [], by simp, hw, by simp, by simp, by simp⟩

-- stretch
theorem param_unchecked (sc t : List Nat) (hb : IsBearerWord sc)
    (hh : ∀ c, t.head? = some c → ¬ IsSpace c) (hl : ∀ c, t.getLast? = some c → ¬ IsSpace c) :
    bearerCall { lookup := Lookup.found (sc ++ 32 :: t) } autoError = Outcome.returnedParam t := by
  obtain ⟨hn, _⟩ := bearerWord_no_space sc hb
  apply (bearerCall_iff _ _ _).2
  exact CallsBearer.param (sc ++ 32 :: t) sc t t (ValueRead.found _ rfl) (by simp) (Or.inr ⟨rfl, hn⟩) hb
    ⟨[], [], by simp, by simp, by simp, hh, hl⟩

theorem absent_refused : bearerCall { lookup := Lookup.keyError } autoError = (if autoError then
    Outcome.raised401 else Outcome.returnedNone) := by
  simp [bearerCall, mappingGet, truthy]

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The one input a case chooses that the model reads is `auto_error`, and no value of
    it is excluded; the header's value is a recorded answer and no input, and the domain does not read it. -/
def inDomain (_autoError : Bool) : Bool := true

end Assure.FastapiOAuth2Bearer
