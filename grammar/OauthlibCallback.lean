/-
M-OAUTHLIB-CALLBACK: what oauthlib's `WebApplicationClient.parse_request_uri_response(uri, state)` accepts on a
login flow's callback, and in which order it refuses (releases 4.0.0 and 3.3.1; the cited functions are
byte-identical in both). The statement, its citations and the limits are in
premises/nodes/M-OAUTHLIB-CALLBACK/NOTES.md and CITATION.json.

Every Python `str` of the surface is a list of code points (`Text`). The interpreter's lower-casing, the URL split
with the query parse, and the errors module's member list are parameters: the model says nothing of what they return.
-/

namespace Assure.OauthlibCallback

/-- A Python `str` as its list of code points. -/
abbrev Text := List Nat

/-- `https://` as code points (recomputed with CPython 3.14.8's `ord`). -/
def httpsPrefix : Text := [104, 116, 116, 112, 115, 58, 47, 47]   -- https://
/-- `state` as code points. -/
def kState : Text := [115, 116, 97, 116, 101]                     -- state
/-- `error` as code points. -/
def kError : Text := [101, 114, 114, 111, 114]                    -- error
/-- `code` as code points. -/
def kCode  : Text := [99, 111, 100, 101]                          -- code

/-- What `parse_qsl(urlparse(uri).query)` answered. -/
inductive QueryAnswer where
  | fields (fs : List (Text × Text))     -- the pairs, in order
  | raised (cls : String)                -- either call raised: the exception's class name
  deriving Repr, DecidableEq

/-- The outcome of one call, one constructor per clause. -/
inductive Outcome where
  /-- Clause 1: `InsecureTransportError` raised by step 1. -/
  | insecure                                              -- clause 1
  /-- Clause 2: the split or the query parse raised; the exception's class name. -/
  | splitRaised (cls : String)                            -- clause 2
  /-- Clause 3: `MismatchingStateError` raised by step 3. -/
  | stateMismatch                                         -- clause 3
  /-- Clause 4: `raise_from_error` raised the class it selected, with the callback's `error` value. -/
  | errorResponse (cls : String) (code : Text)            -- clause 4
  /-- Clause 5: `MissingCodeError` raised by step 5. -/
  | missingCode                                           -- clause 5
  /-- Clause 6: the dict returned (as the pairs it was built from) and its `code` entry. -/
  | accepted (fields : List (Text × Text)) (code : Text)  -- clause 6
  deriving Repr, DecidableEq

/-- Clause 2: the dict's entry for a name, which is the value of the last pair with that name. -/
def lookup : List (Text × Text) → Text → Option Text
  | [], _ => none
  | p :: rest, k =>
    match lookup rest k with
    | some v => some v
    | none => if p.1 = k then some p.2 else none

/-- Clause 4: the name of the first member whose `error` attribute is the callback's value, and the custom class
    when no member's is. -/
def classFor (members : List (String × Option Text)) (e : Text) : String :=
  match members.find? (fun m => decide (m.2 = some e)) with
  | some m => m.1
  | none => "CustomOAuth2Error"

/-- Clause 1's test passes: the environment value is a non-empty `str`, or the lower-cased URI starts with
    `https://`. -/
def Secure (lower : Text → Text) (env : Option Text) (uri : Text) : Prop :=
  (env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri

/-- Clause 3's test passes on the dict built from `fs`: the expected state is `None` or empty, or the dict's `state`
    entry equals it. -/
def StatePass (fs : List (Text × Text)) (state : Option Text) : Prop :=
  state = none ∨ state = some [] ∨ lookup fs kState = state

/-- The behaviour, clause by clause: six cases, each stating that every earlier step passed. -/
def Callback (lower : Text → Text) (query : Text → QueryAnswer)
    (members : List (String × Option Text))
    (env : Option Text) (uri : Text) (state : Option Text) (o : Outcome) : Prop :=
  -- clause 1: insecure transport
  (¬ Secure lower env uri ∧ o = .insecure) ∨
  -- clause 2: the split or the parse raised, and that exception is the outcome
  (Secure lower env uri ∧ ∃ cls, query uri = .raised cls ∧ o = .splitRaised cls) ∨
  -- clause 3: a non-empty expected state the dict's `state` entry does not equal
  (Secure lower env uri ∧ ∃ fs s, query uri = .fields fs ∧ state = some s ∧ s ≠ [] ∧
      lookup fs kState ≠ some s ∧ o = .stateMismatch) ∨
  -- clause 4: an `error` entry, raised as the class the member list selects
  (Secure lower env uri ∧ ∃ fs e, query uri = .fields fs ∧ StatePass fs state ∧
      lookup fs kError = some e ∧ o = .errorResponse (classFor members e) e) ∨
  -- clause 5: no `code` entry
  (Secure lower env uri ∧ ∃ fs, query uri = .fields fs ∧ StatePass fs state ∧
      lookup fs kError = none ∧ lookup fs kCode = none ∧ o = .missingCode) ∨
  -- clause 6: the dict is returned, with its `code` entry
  (Secure lower env uri ∧ ∃ fs c, query uri = .fields fs ∧ StatePass fs state ∧
      lookup fs kError = none ∧ lookup fs kCode = some c ∧ o = .accepted fs c)

/-- Step 1's environment test: `os.environ.get(...)` is truthy, i.e. a non-empty `str`. -/
def envTruthy : Option Text → Bool
  | some (_ :: _) => true
  | _ => false

/-- Step 1: `is_secure_transport(uri)`. -/
def isSecureTransport (lower : Text → Text) (env : Option Text) (uri : Text) : Bool :=
  if envTruthy env then true else httpsPrefix.isPrefixOf (lower uri)

/-- Step 3's test: `state and params.get('state') != state`. -/
def stateRefuses (state : Option Text) (params : List (Text × Text)) : Bool :=
  match state with
  | some (_ :: _) => !decide (lookup params kState = state)
  | _ => false

/-- The program, a cascade of tests in the source's line order. -/
def callback (lower : Text → Text) (query : Text → QueryAnswer)
    (members : List (String × Option Text))
    (env : Option Text) (uri : Text) (state : Option Text) : Outcome :=
  if !isSecureTransport lower env uri then .insecure
  else
    match query uri with
    | .raised cls => .splitRaised cls
    | .fields params =>
      if stateRefuses state params then .stateMismatch
      else
        match lookup params kError with
        | some e => .errorResponse (classFor members e) e
        | none =>
          match lookup params kCode with
          | none => .missingCode
          | some c => .accepted params c

theorem isSecureTransport_iff (lower : Text → Text) (env : Option Text) (uri : Text) :
    isSecureTransport lower env uri = true ↔ Secure lower env uri := by
  unfold isSecureTransport Secure
  cases env with
  | none => simp [envTruthy, List.isPrefixOf_iff_prefix]
  | some t =>
    cases t with
    | nil => simp [envTruthy, List.isPrefixOf_iff_prefix]
    | cons a t => simp [envTruthy]

theorem stateRefuses_iff (state : Option Text) (fs : List (Text × Text)) :
    stateRefuses state fs = true ↔ ¬ StatePass fs state := by
  unfold stateRefuses StatePass
  cases state with
  | none => simp
  | some t =>
    cases t with
    | nil => simp
    | cons a t => simp

theorem stateRefuses_iff_exists (state : Option Text) (fs : List (Text × Text)) :
    ¬ StatePass fs state ↔ ∃ s, state = some s ∧ s ≠ [] ∧ lookup fs kState ≠ some s := by
  unfold StatePass
  cases state with
  | none => simp
  | some t =>
    cases t with
    | nil => simp
    | cons a t => simp

variable (lower : Text → Text) (query : Text → QueryAnswer)
  (members : List (String × Option Text)) (env : Option Text) (uri : Text) (state : Option Text)

/-- The program's outcome satisfies the Prop. -/
theorem callback_sound :
    Callback lower query members env uri state (callback lower query members env uri state) := by
  unfold callback
  by_cases hS : Secure lower env uri
  · have hb := (isSecureTransport_iff lower env uri).2 hS
    simp only [hb, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    cases hq : query uri with
    | raised cls => exact Or.inr (Or.inl ⟨hS, cls, hq, rfl⟩)
    | fields fs =>
      dsimp only
      by_cases h3 : StatePass fs state
      · have hr : stateRefuses state fs = false :=
          Bool.eq_false_iff.2 (fun h => (stateRefuses_iff state fs).1 h h3)
        simp only [hr, Bool.false_eq_true, ↓reduceIte]
        cases he : lookup fs kError with
        | some e => exact Or.inr (Or.inr (Or.inr (Or.inl ⟨hS, fs, e, hq, h3, he, rfl⟩)))
        | none =>
          dsimp only
          cases hc : lookup fs kCode with
          | none => exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨hS, fs, hq, h3, he, hc, rfl⟩))))
          | some c => exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr ⟨hS, fs, c, hq, h3, he, hc, rfl⟩))))
      · have hr : stateRefuses state fs = true := (stateRefuses_iff state fs).2 h3
        simp only [hr, ↓reduceIte]
        obtain ⟨s, hs, hne, hl⟩ := (stateRefuses_iff_exists state fs).1 h3
        exact Or.inr (Or.inr (Or.inl ⟨hS, fs, s, hq, hs, hne, hl, rfl⟩))
  · have hb : isSecureTransport lower env uri = false :=
      Bool.eq_false_iff.2 (fun h => hS ((isSecureTransport_iff lower env uri).1 h))
    simp only [hb, Bool.not_false, ↓reduceIte]
    exact Or.inl ⟨hS, rfl⟩

/-- The Prop's six cases exclude one another: it holds of at most one outcome. -/
theorem Callback_unique (o₁ o₂ : Outcome)
    (h₁ : Callback lower query members env uri state o₁)
    (h₂ : Callback lower query members env uri state o₂) : o₁ = o₂ := by
  unfold Callback at h₁ h₂
  rcases h₁ with ⟨a1, b1⟩ | ⟨a1, x1, b1, c1⟩ | ⟨a1, x1, y1, b1, c1, d1, e1, f1⟩ |
      ⟨a1, x1, y1, b1, c1, d1, f1⟩ | ⟨a1, x1, b1, c1, d1, e1, f1⟩ | ⟨a1, x1, y1, b1, c1, d1, e1, f1⟩ <;>
    rcases h₂ with ⟨a2, b2⟩ | ⟨a2, x2, b2, c2⟩ | ⟨a2, x2, y2, b2, c2, d2, e2, f2⟩ |
      ⟨a2, x2, y2, b2, c2, d2, f2⟩ | ⟨a2, x2, b2, c2, d2, e2, f2⟩ | ⟨a2, x2, y2, b2, c2, d2, e2, f2⟩ <;>
    simp_all [StatePass]

/-- The join: the program computes the Prop, for every parameter and every input. -/
theorem callback_iff (o : Outcome) :
    callback lower query members env uri state = o ↔
      Callback lower query members env uri state o := by
  constructor
  · rintro rfl
    exact callback_sound lower query members env uri state
  · intro h
    exact Callback_unique lower query members env uri state _ _
      (callback_sound lower query members env uri state) h

/-- Step 1 refuses first: when its test fails, nothing later is consulted. -/
theorem insecure_first
    (h1 : ¬ ((env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri)) :
    callback lower query members env uri state = .insecure :=
  (callback_iff lower query members env uri state _).2 (Or.inl ⟨h1, rfl⟩)

/-- Step 2 comes before step 3: an exception from the split or the parse is the outcome. -/
theorem split_before_state
    (h1 : (env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri)
    (cls : String) (h2 : query uri = .raised cls) :
    callback lower query members env uri state = .splitRaised cls :=
  (callback_iff lower query members env uri state _).2 (Or.inr (Or.inl ⟨h1, cls, h2, rfl⟩))

/-- Step 3 comes before step 4: a mismatching non-empty expected state refuses whatever the callback's `error`
    and `code` entries are. -/
theorem state_before_error
    (h1 : (env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri)
    (fs : List (Text × Text)) (h2 : query uri = .fields fs)
    (s : Text) (hs : state = some s) (hne : s ≠ [])
    (h3 : lookup fs kState ≠ some s) :
    callback lower query members env uri state = .stateMismatch :=
  (callback_iff lower query members env uri state _).2
    (Or.inr (Or.inr (Or.inl ⟨h1, fs, s, h2, hs, hne, h3, rfl⟩)))

/-- Step 4 comes before step 5: an `error` entry refuses whatever the callback's `code` entry is. -/
theorem error_before_code
    (h1 : (env ≠ none ∧ env ≠ some []) ∨ httpsPrefix <+: lower uri)
    (fs : List (Text × Text)) (h2 : query uri = .fields fs)
    (h3 : state = none ∨ state = some [] ∨ lookup fs kState = state)
    (e : Text) (h4 : lookup fs kError = some e) :
    callback lower query members env uri state = .errorResponse (classFor members e) e :=
  (callback_iff lower query members env uri state _).2
    (Or.inr (Or.inr (Or.inr (Or.inl ⟨h1, fs, e, h2, h3, h4, rfl⟩))))

/-- With the expected state `None` or empty, step 3 refuses no callback. -/
theorem noState_never_mismatch
    (h : state = none ∨ state = some []) :
    callback lower query members env uri state ≠ .stateMismatch := by
  intro hc
  rcases (callback_iff lower query members env uri state _).1 hc with
    ⟨_, h0⟩ | ⟨_, _, _, h0⟩ | ⟨_, _, s, _, hs, hne, _⟩ | ⟨_, _, _, _, _, _, h0⟩ |
    ⟨_, _, _, _, _, _, h0⟩ | ⟨_, _, _, _, _, _, _, h0⟩
  · cases h0
  · cases h0
  · rcases h with h | h <;> rw [hs] at h <;> cases h; exact hne rfl
  · cases h0
  · cases h0
  · cases h0

/-- Clause 4's selection against the member list's shape: the first match is raised, and the custom class only when
    nothing matches. -/
theorem classFor_spec (members : List (String × Option Text)) (e : Text) (c : String) :
    classFor members e = c ↔
      (∃ pre post, members = pre ++ (c, some e) :: post ∧ ∀ m ∈ pre, m.2 ≠ some e) ∨
      ((∀ m ∈ members, m.2 ≠ some e) ∧ c = "CustomOAuth2Error") := by
  unfold classFor
  cases hf : members.find? (fun m => decide (m.2 = some e)) with
  | some m =>
    rw [List.find?_eq_some_iff_append] at hf
    obtain ⟨hm, as, bs, hsplit, hpre⟩ := hf
    have hm' : m.2 = some e := by simpa using hm
    have hpre' : ∀ x ∈ as, x.2 ≠ some e := fun x hx => by simpa using hpre x hx
    simp only
    constructor
    · intro hc
      left
      refine ⟨as, bs, ?_, hpre'⟩
      rw [hsplit, ← hc, ← hm']
    · intro h
      rcases h with ⟨pre, post, hsp, hp⟩ | ⟨hall, _⟩
      · -- both decompositions find the first match, so the two matched elements are equal
        have key : ∀ (l1 l2 r1 r2 : List (String × Option Text)) (a b : String × Option Text),
            l1 ++ a :: r1 = l2 ++ b :: r2 → a.2 = some e → b.2 = some e →
            (∀ x ∈ l1, x.2 ≠ some e) → (∀ x ∈ l2, x.2 ≠ some e) → a = b := by
          intro l1
          induction l1 with
          | nil =>
            intro l2 r1 r2 a b heq ha hb _ h2
            cases l2 with
            | nil => simp at heq; exact heq.1
            | cons y l2 =>
              simp at heq
              exact absurd (heq.1 ▸ ha) (h2 y (by simp))
          | cons x l1 ih =>
            intro l2 r1 r2 a b heq ha hb h1 h2
            cases l2 with
            | nil =>
              simp at heq
              exact absurd (heq.1 ▸ hb) (h1 x (by simp))
            | cons y l2 =>
              simp at heq
              exact ih l2 r1 r2 a b heq.2 ha hb (fun z hz => h1 z (by simp [hz]))
                (fun z hz => h2 z (by simp [hz]))
        have := key as pre bs post m (c, some e) (hsplit.symm.trans hsp) hm' rfl hpre' hp
        rw [this]
      · exact absurd hm' (hall m (by rw [hsplit]; simp))
  | none =>
    rw [List.find?_eq_none] at hf
    have hall : ∀ m ∈ members, m.2 ≠ some e := fun m hm => by simpa using hf m hm
    simp only
    constructor
    · intro hc; exact Or.inr ⟨hall, hc.symm⟩
    · intro h
      rcases h with ⟨pre, post, hsp, _⟩ | ⟨_, hc⟩
      · exact absurd rfl (hall (c, some e) (by rw [hsp]; simp))
      · exact hc.symm

theorem lookup_none_iff (fs : List (Text × Text)) (k : Text) :
    lookup fs k = none ↔ ∀ p ∈ fs, p.1 ≠ k := by
  induction fs with
  | nil => simp [lookup]
  | cons p rest ih =>
    unfold lookup
    cases h : lookup rest k with
    | some v =>
      simp only [reduceCtorEq, false_iff]
      intro hall
      have := ih.2 (fun q hq => hall q (List.mem_cons_of_mem _ hq))
      rw [h] at this; cases this
    | none =>
      have hr := ih.1 h
      by_cases hp : p.1 = k
      · simp [hp]
      · simp only [hp, ↓reduceIte, true_iff]
        intro q hq
        rcases List.mem_cons.1 hq with hq | hq
        · rw [hq]; exact hp
        · exact hr q hq

theorem lookup_some_iff (fs : List (Text × Text)) (k v : Text) :
    lookup fs k = some v ↔ ∃ pre post, fs = pre ++ (k, v) :: post ∧ ∀ p ∈ post, p.1 ≠ k := by
  induction fs with
  | nil =>
    simp only [lookup, reduceCtorEq, false_iff]
    rintro ⟨pre, post, h, _⟩
    cases pre <;> simp at h
  | cons p rest ih =>
    unfold lookup
    cases h : lookup rest k with
    | some w =>
      simp only [Option.some.injEq]
      constructor
      · intro hw
        obtain ⟨pre, post, hsp, hpost⟩ := ih.1 (hw ▸ h)
        exact ⟨p :: pre, post, by rw [hsp]; rfl, hpost⟩
      · rintro ⟨pre, post, hsp, hpost⟩
        cases pre with
        | nil =>
          simp at hsp
          have : lookup rest k = none := (lookup_none_iff rest k).2 (hsp.2 ▸ hpost)
          rw [h] at this; cases this
        | cons q pre =>
          simp at hsp
          have := ih.2 ⟨pre, post, hsp.2, hpost⟩
          rw [h] at this; cases this; rfl
    | none =>
      have hr := (lookup_none_iff rest k).1 h
      constructor
      · intro hv
        by_cases hp : p.1 = k
        · simp only [hp, ↓reduceIte, Option.some.injEq] at hv
          refine ⟨[], rest, ?_, hr⟩
          rw [← hp, ← hv]; rfl
        · simp [hp] at hv
      · rintro ⟨pre, post, hsp, hpost⟩
        cases pre with
        | nil =>
          simp at hsp
          rw [hsp.1]; simp
        | cons q pre =>
          simp at hsp
          exact absurd rfl (hr (k, v) (by rw [hsp.2]; simp))

/-- Clause 2's dict against the list's shape: a name holds the value of its last pair, and no value when no pair
    has it. -/
theorem lookup_spec (fs : List (Text × Text)) (k : Text) :
    (∀ v : Text, lookup fs k = some v ↔
        ∃ pre post, fs = pre ++ (k, v) :: post ∧ ∀ p ∈ post, p.1 ≠ k) ∧
    (lookup fs k = none ↔ ∀ p ∈ fs, p.1 ≠ k) :=
  ⟨fun v => lookup_some_iff fs k v, lookup_none_iff fs k⟩

/-- The entry point for the conformance run: each function parameter a finite table with a default. -/
def callbackTable
    (lowerTbl : List (Text × Text)) (lowerDflt : Text)
    (queryTbl : List (Text × QueryAnswer)) (queryDflt : QueryAnswer)
    (members : List (String × Option Text))
    (env : Option Text) (uri : Text) (state : Option Text) : Outcome :=
  callback (fun u => (List.lookup u lowerTbl).getD lowerDflt)
           (fun u => (List.lookup u queryTbl).getD queryDflt)
           members env uri state

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The URI is at most 2048 code points; the environment value, where present, at most
    256; the expected state, where present, at most 512; every element is a code point (below 1114112). -/
def inDomain (env : Option Text) (uri : Text) (state : Option Text) : Bool :=
  decide (uri.length ≤ 2048) && uri.all (fun c => decide (c < 1114112)) &&
  decide ((env.getD []).length ≤ 256) && (env.getD []).all (fun c => decide (c < 1114112)) &&
  decide ((state.getD []).length ≤ 512) && (state.getD []).all (fun c => decide (c < 1114112))

end Assure.OauthlibCallback
