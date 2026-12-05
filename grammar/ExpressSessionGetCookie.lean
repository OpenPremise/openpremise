/-
M-EXPRESS-SESSION-GETCOOKIE: express-session 1.19.0, the read of the session identifier from the request's
cookies by the module-private function `getcookie` of `index.js`, with its helper `unsigncookie`, as the
`session(options)` middleware calls it at line 228.

A string is a list of UTF-16 code units (`List Nat`). The two functions the cited lines hand a decision to (the
parse of the cookie header and the signature check of a value under a key) are the fields of `Params`.
`GetsCookie` is written from the statement's clauses; `getCookie` is written from the source's control flow;
`getCookie_iff` joins them. `getCookieAsked` is the same program over answers that may be absent, and
`getCookieRun` is the entry point over finite tables.
-/

namespace Assure.ExpressSessionGetCookie

/-- A value read from a member of a request object, by its JavaScript kind. -/
inductive Member where
  | absent               -- undefined: the member is not there
  | str (s : List Nat)   -- a string, as its UTF-16 code units, the empty string included
  | falsy                -- another value that counts as false: false, null, a zero number, NaN or the BigInt zero
  | other                -- counts as true and is not a string; as the cookies' member, one with no member substr
  deriving Repr, DecidableEq

/-- What the parse of the header gave, read at the cookie's name. -/
inductive Parsed where
  | value (raw : Option (List Nat))   -- it returned; the member at the name is undefined (none) or a string
  | raised                            -- it raised
  deriving Repr, DecidableEq

/-- What one signature check of a value under one key answered. -/
inductive Checked where
  | ok (v : List Nat)    -- it returned the string v
  | refused              -- it returned false
  | raised               -- it raised
  deriving Repr, DecidableEq

/-- A key of the key list, by its JavaScript kind: each question asked of the check is the image of one real call. -/
inductive Key where
  | null                 -- null
  | undefined            -- undefined
  | text (s : List Nat)  -- a string, as its UTF-16 code units
  deriving Repr, DecidableEq

/-- Clause 0: the truth value the language gives a member. -/
def Member.truthy : Member → Bool
  | Member.absent => false
  | Member.str s => !s.isEmpty
  | Member.falsy => false
  | Member.other => true

structure Params where
  parse : List Nat → Parsed                -- the parse of a header, read at the cookie's name
  check : List Nat → Key → Checked       -- the check of a value under a key

structure Asks where
  parse : List Nat → Option Parsed
  check : List Nat → Key → Option Checked

inductive Outcome where
  | parseRaised             -- clause 2: the parse's own exception
  | checkRaised             -- clauses 4 and 9: the signature check's own exception
  | substrRaised            -- clause 8: TypeError
  | returned (v : Member)   -- clause 11: the value returned
  deriving Repr, DecidableEq

/-! ## The Prop, written from the statement's clauses -/

/-- Clause 0: a member counts as true. -/
inductive IsTruthy : Member → Prop where
  /-- Clause 0: a string with at least one code unit counts as true. -/
  | str (c : Nat) (s : List Nat) : IsTruthy (Member.str (c :: s))
  /-- Clause 0: a value that is not a string and counts as true. -/
  | other : IsTruthy Member.other

/-- Clause 4: the walk of a value over the key list, in list order, one check per key, to the check's answer. -/
inductive Walk (P : Params) (v : List Nat) : List Key → Checked → Prop where
  /-- Clause 4: no key left, every answer was false: the result is false. -/
  | nil : Walk P v [] Checked.refused
  /-- Clause 4: a string answer under this key is the result. -/
  | ok {k : Key} {ks : List Key} {w : List Nat} :
      P.check v k = Checked.ok w → Walk P v (k :: ks) (Checked.ok w)
  /-- Clause 4: an exception under this key leaves the call, and no later key is asked. -/
  | raised {k : Key} {ks : List Key} :
      P.check v k = Checked.raised → Walk P v (k :: ks) Checked.raised
  /-- Clause 4: false under this key, then the rest of the list. -/
  | next {k : Key} {ks : List Key} {a : Checked} :
      P.check v k = Checked.refused → Walk P v ks a → Walk P v (k :: ks) a

/-- Clauses 1 to 5: from the header to an outcome that ends the call (`Sum.inl`) or the value so far
    (`Sum.inr`). -/
inductive HeaderStage (P : Params) (keys : List Key) : Option (List Nat) → Sum Outcome Member → Prop where
  /-- Clause 1: no header: the parse is not called and the value so far is undefined. -/
  | none : HeaderStage P keys Option.none (Sum.inr Member.absent)
  /-- Clause 1: the empty header: the parse is not called and the value so far is undefined. -/
  | empty : HeaderStage P keys (some []) (Sum.inr Member.absent)
  /-- Clause 2: the one parse of a header that is not empty raised, and the exception leaves the call. -/
  | parseRaised {h : List Nat} :
      h ≠ [] → P.parse h = Parsed.raised → HeaderStage P keys (some h) (Sum.inl Outcome.parseRaised)
  /-- Clause 3: the parsed member at the name is undefined: the value so far is undefined. -/
  | noMember {h : List Nat} :
      h ≠ [] → P.parse h = Parsed.value Option.none → HeaderStage P keys (some h) (Sum.inr Member.absent)
  /-- Clause 3: the parsed member at the name is the empty string: the value so far is undefined. -/
  | emptyMember {h : List Nat} :
      h ≠ [] → P.parse h = Parsed.value (some []) → HeaderStage P keys (some h) (Sum.inr Member.absent)
  /-- Clause 3: the parsed member is a string that is not empty and has no prefix: the value so far is
      undefined. -/
  | unsigned {h raw : List Nat} :
      h ≠ [] → P.parse h = Parsed.value (some raw) → raw ≠ [] → (∀ rest, raw ≠ 115 :: 58 :: rest) →
      HeaderStage P keys (some h) (Sum.inr Member.absent)
  /-- Clauses 4 and 5: the prefixed member's rest checks with a string answer, which is the value so far. -/
  | signedOk {h rest w : List Nat} :
      h ≠ [] → P.parse h = Parsed.value (some (115 :: 58 :: rest)) → Walk P rest keys (Checked.ok w) →
      HeaderStage P keys (some h) (Sum.inr (Member.str w))
  /-- Clauses 4 and 5: the prefixed member's rest is refused under every key: the value so far is undefined. -/
  | signedRefused {h rest : List Nat} :
      h ≠ [] → P.parse h = Parsed.value (some (115 :: 58 :: rest)) → Walk P rest keys Checked.refused →
      HeaderStage P keys (some h) (Sum.inr Member.absent)
  /-- Clause 4: a check of the prefixed member's rest raised, and the exception leaves the call. -/
  | signedRaised {h rest : List Nat} :
      h ≠ [] → P.parse h = Parsed.value (some (115 :: 58 :: rest)) → Walk P rest keys Checked.raised →
      HeaderStage P keys (some h) (Sum.inl Outcome.checkRaised)

/-- Clause 6: the fall-back to the signed cookies, from the value so far to the value so far. -/
inductive SignedStage (signed : Option Member) : Member → Member → Prop where
  /-- Clause 6: the value so far counts as false and the signed cookies are an object: its member is taken. -/
  | take {v m : Member} : ¬ IsTruthy v → signed = some m → SignedStage signed v m
  /-- Clause 6: the value so far counts as true: it is unchanged. -/
  | keepTrue {v : Member} : IsTruthy v → SignedStage signed v v
  /-- Clause 6: the signed cookies count as false: the value so far is unchanged. -/
  | keepNone {v : Member} : signed = Option.none → SignedStage signed v v

/-- Clauses 7 to 11: the fall-back to the cookies, from the value so far to the outcome. -/
inductive CookiesStage (P : Params) (keys : List Key) (cookies : Option Member) : Member → Outcome → Prop where
  /-- Clauses 7 and 11: the value so far counts as true: it is returned unchanged. -/
  | truthy {v : Member} : IsTruthy v → CookiesStage P keys cookies v (Outcome.returned v)
  /-- Clauses 7 and 11: the cookies count as false: the value so far is returned unchanged. -/
  | none {v : Member} : cookies = Option.none → CookiesStage P keys cookies v (Outcome.returned v)
  /-- Clause 8: the member counts as true and is not a string: TypeError leaves the call. -/
  | substr {v : Member} :
      ¬ IsTruthy v → cookies = some Member.other → CookiesStage P keys cookies v Outcome.substrRaised
  /-- Clauses 9 and 11: the prefixed member's rest checks with a string answer, which is returned. -/
  | signedOk {v : Member} {rest w : List Nat} :
      ¬ IsTruthy v → cookies = some (Member.str (115 :: 58 :: rest)) → Walk P rest keys (Checked.ok w) →
      CookiesStage P keys cookies v (Outcome.returned (Member.str w))
  /-- Clauses 9 and 11: the prefixed member's rest is refused under every key: undefined is returned. -/
  | signedRefused {v : Member} {rest : List Nat} :
      ¬ IsTruthy v → cookies = some (Member.str (115 :: 58 :: rest)) → Walk P rest keys Checked.refused →
      CookiesStage P keys cookies v (Outcome.returned Member.absent)
  /-- Clause 9: a check of the prefixed member's rest raised, and the exception leaves the call. -/
  | signedRaised {v : Member} {rest : List Nat} :
      ¬ IsTruthy v → cookies = some (Member.str (115 :: 58 :: rest)) → Walk P rest keys Checked.raised →
      CookiesStage P keys cookies v Outcome.checkRaised
  /-- Clauses 10 and 11: the member counts as false: the value so far is returned unchanged. -/
  | falsyMember {v m : Member} :
      ¬ IsTruthy v → cookies = some m → ¬ IsTruthy m → CookiesStage P keys cookies v (Outcome.returned v)
  /-- Clauses 10 and 11: the member is a string that is not empty and has no prefix: the value so far is
      returned unchanged. -/
  | unsigned {v : Member} {r : List Nat} :
      ¬ IsTruthy v → cookies = some (Member.str r) → r ≠ [] → (∀ rest, r ≠ 115 :: 58 :: rest) →
      CookiesStage P keys cookies v (Outcome.returned v)

/-- The behaviour: the outcome of `getcookie(req, name, keys)` for the header, the two fall-back objects and the
    key list. -/
inductive GetsCookie (P : Params) (header : Option (List Nat)) (signed cookies : Option Member)
    (keys : List Key) : Outcome → Prop where
  /-- Clauses 2 and 4: the header's stage ends the call with an exception. -/
  | ended {o : Outcome} : HeaderStage P keys header (Sum.inl o) → GetsCookie P header signed cookies keys o
  /-- Clauses 1 to 11: the three stages hand on the value so far, and the call returns as the last decides. -/
  | ran {v v' : Member} {o : Outcome} :
      HeaderStage P keys header (Sum.inr v) → SignedStage signed v v' → CookiesStage P keys cookies v' o →
      GetsCookie P header signed cookies keys o

/-! ## The program, written from lines 545-600 and 690-700 -/

/-- Lines 690-700: `unsigncookie`, one check per key in list order, the first answer that is not false. -/
def unsign (P : Params) (v : List Nat) : List Key → Checked
  | [] => Checked.refused
  | k :: ks =>
    match P.check v k with
    | Checked.refused => unsign P v ks
    | Checked.ok s => Checked.ok s
    | Checked.raised => Checked.raised

/-- Lines 545-567: the header read, its one parse, the member read, the prefix test and the check. -/
def headerPart (P : Params) (header : Option (List Nat)) (keys : List Key) : Sum Outcome Member :=
  match header with
  | none => Sum.inr Member.absent
  | some h =>
    if (Member.str h).truthy then
      match P.parse h with
      | Parsed.raised => Sum.inl Outcome.parseRaised
      | Parsed.value none => Sum.inr Member.absent
      | Parsed.value (some raw) =>
        if (Member.str raw).truthy then
          if decide (raw.take 2 = [115, 58]) then
            match unsign P (raw.drop 2) keys with
            | Checked.ok v => Sum.inr (Member.str v)
            | Checked.refused => Sum.inr Member.absent
            | Checked.raised => Sum.inl Outcome.checkRaised
          else Sum.inr Member.absent
        else Sum.inr Member.absent
    else Sum.inr Member.absent

/-- Lines 570-576: the fall-back to the signed cookies. -/
def signedPart (val : Member) (signed : Option Member) : Member :=
  if !val.truthy then
    match signed with
    | some m => m
    | none => val
  else val

/-- Lines 579-600: the fall-back to the cookies and the return. -/
def cookiesPart (P : Params) (val : Member) (cookies : Option Member) (keys : List Key) : Outcome :=
  if !val.truthy then
    match cookies with
    | none => Outcome.returned val
    | some raw =>
      if raw.truthy then
        match raw with
        | Member.str r =>
          if decide (r.take 2 = [115, 58]) then
            match unsign P (r.drop 2) keys with
            | Checked.ok w => Outcome.returned (Member.str w)
            | Checked.refused => Outcome.returned Member.absent
            | Checked.raised => Outcome.checkRaised
          else Outcome.returned val
        | _ => Outcome.substrRaised
      else Outcome.returned val
  else Outcome.returned val

/-- The program: `getcookie` as lines 544-601 run it. -/
def getCookie (P : Params) (header : Option (List Nat)) (signed cookies : Option Member)
    (keys : List Key) : Outcome :=
  match headerPart P header keys with
  | Sum.inl o => o
  | Sum.inr v => cookiesPart P (signedPart v signed) cookies keys

/-! ## The program over answers that may be absent -/

/-- `unsign` over answers that may be absent: no answer, no outcome. -/
def unsignAsked (Q : Asks) (v : List Nat) : List Key → Option Checked
  | [] => some Checked.refused
  | k :: ks =>
    match Q.check v k with
    | none => none
    | some Checked.refused => unsignAsked Q v ks
    | some (Checked.ok s) => some (Checked.ok s)
    | some Checked.raised => some Checked.raised

/-- `headerPart` over answers that may be absent. -/
def headerAsked (Q : Asks) (header : Option (List Nat)) (keys : List Key) : Option (Sum Outcome Member) :=
  match header with
  | none => some (Sum.inr Member.absent)
  | some h =>
    if (Member.str h).truthy then
      match Q.parse h with
      | none => none
      | some Parsed.raised => some (Sum.inl Outcome.parseRaised)
      | some (Parsed.value none) => some (Sum.inr Member.absent)
      | some (Parsed.value (some raw)) =>
        if (Member.str raw).truthy then
          if decide (raw.take 2 = [115, 58]) then
            match unsignAsked Q (raw.drop 2) keys with
            | none => none
            | some (Checked.ok v) => some (Sum.inr (Member.str v))
            | some Checked.refused => some (Sum.inr Member.absent)
            | some Checked.raised => some (Sum.inl Outcome.checkRaised)
          else some (Sum.inr Member.absent)
        else some (Sum.inr Member.absent)
    else some (Sum.inr Member.absent)

/-- `cookiesPart` over answers that may be absent. -/
def cookiesAsked (Q : Asks) (val : Member) (cookies : Option Member) (keys : List Key) : Option Outcome :=
  if !val.truthy then
    match cookies with
    | none => some (Outcome.returned val)
    | some raw =>
      if raw.truthy then
        match raw with
        | Member.str r =>
          if decide (r.take 2 = [115, 58]) then
            match unsignAsked Q (r.drop 2) keys with
            | none => none
            | some (Checked.ok w) => some (Outcome.returned (Member.str w))
            | some Checked.refused => some (Outcome.returned Member.absent)
            | some Checked.raised => some Outcome.checkRaised
          else some (Outcome.returned val)
        | _ => some Outcome.substrRaised
      else some (Outcome.returned val)
  else some (Outcome.returned val)

/-- The program over answers that may be absent. -/
def getCookieAsked (Q : Asks) (header : Option (List Nat)) (signed cookies : Option Member)
    (keys : List Key) : Option Outcome :=
  match headerAsked Q header keys with
  | none => none
  | some (Sum.inl o) => some o
  | some (Sum.inr v) => cookiesAsked Q (signedPart v signed) cookies keys

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ h a, Q.parse h = some a → P.parse h = a) ∧ (∀ v k a, Q.check v k = some a → P.check v k = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { parse := fun h => some (P.parse h), check := fun v k => some (P.check v k) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the program over the two recorded tables. -/
def getCookieRun (header : Option (List Nat)) (signed cookies : Option Member)
    (keys : List Key) (parse : List (List Nat × Parsed))
    (check : List ((List Nat × Key) × Checked)) : Option Outcome :=
  getCookieAsked { parse := ask parse, check := fun v k => ask check (v, k) } header signed cookies keys

/-- P gives each row's answer. -/
def Covers (parse : List (List Nat × Parsed)) (check : List ((List Nat × Key) × Checked))
    (P : Params) : Prop :=
  (∀ h a, (h, a) ∈ parse → P.parse h = a) ∧ (∀ v k a, ((v, k), a) ∈ check → P.check v k = a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A string member of the signed cookies or of the cookies holds UTF-16 code units,
    each below 65536; the key list is not empty, as the middleware's construction makes it, and each key that
    is a string holds UTF-16 code units. The header is not bounded, nor is a key that is null or undefined.
    No length is bounded. -/
def inDomain (_header : Option (List Nat)) (signed cookies : Option Member) (keys : List Key) : Bool :=
  (match signed with
   | some (Member.str s) => s.all (fun c => decide (c < 65536))
   | _ => true) &&
  (match cookies with
   | some (Member.str s) => s.all (fun c => decide (c < 65536))
   | _ => true) &&
  decide (keys ≠ []) &&
  keys.all (fun k => match k with
    | Key.text s => s.all (fun c => decide (c < 65536))
    | _ => true)

/-! ## The join -/

theorem truthy_iff (m : Member) : m.truthy = true ↔ IsTruthy m := by
  cases m with
  | absent => simp [Member.truthy]; intro h; cases h
  | str s =>
    cases s with
    | nil => simp [Member.truthy]; intro h; cases h
    | cons c s => simp [Member.truthy]; exact IsTruthy.str c s
  | falsy => simp [Member.truthy]; intro h; cases h
  | other => simp [Member.truthy]; exact IsTruthy.other

theorem falsy_iff (m : Member) : m.truthy = false ↔ ¬ IsTruthy m := by
  rw [← truthy_iff]; simp

theorem prefix_iff (raw : List Nat) : decide (raw.take 2 = [115, 58]) = true ↔ ∃ rest, raw = 115 :: 58 :: rest := by
  constructor
  · intro h
    match raw, h with
    | a :: b :: rest, h =>
      simp at h
      obtain ⟨rfl, rfl⟩ := h
      exact ⟨rest, rfl⟩
    | [], h => simp at h
    | [_], h => simp at h
  · rintro ⟨rest, rfl⟩; simp

theorem unsign_walk (P : Params) (v : List Nat) (ks : List Key) : Walk P v ks (unsign P v ks) := by
  induction ks with
  | nil => exact Walk.nil
  | cons k ks ih =>
    unfold unsign
    cases hc : P.check v k with
    | refused => exact Walk.next hc ih
    | ok s => exact Walk.ok hc
    | raised => exact Walk.raised hc

theorem walk_unsign {P : Params} {v : List Nat} {ks : List Key} {a : Checked} (h : Walk P v ks a) :
    unsign P v ks = a := by
  induction h with
  | nil => rfl
  | ok hc => simp [unsign, hc]
  | raised hc => simp [unsign, hc]
  | next hc _ ih => simp [unsign, hc, ih]

theorem unsign_iff (P : Params) (v : List Nat) (ks : List Key) (a : Checked) :
    unsign P v ks = a ↔ Walk P v ks a :=
  ⟨fun h => h ▸ unsign_walk P v ks, walk_unsign⟩

theorem headerPart_holds (P : Params) (header : Option (List Nat)) (keys : List Key) :
    HeaderStage P keys header (headerPart P header keys) := by
  cases header with
  | none => exact HeaderStage.none
  | some h =>
    cases h with
    | nil => exact HeaderStage.empty
    | cons c t =>
      have hne : c :: t ≠ [] := by simp
      cases hp : P.parse (c :: t) with
      | raised => simp [headerPart, Member.truthy, hp]; exact HeaderStage.parseRaised hne hp
      | value r =>
        cases r with
        | none => simp [headerPart, Member.truthy, hp]; exact HeaderStage.noMember hne hp
        | some raw =>
          cases raw with
          | nil => simp [headerPart, Member.truthy, hp]; exact HeaderStage.emptyMember hne hp
          | cons d u =>
            by_cases hx : decide ((d :: u).take 2 = [115, 58]) = true
            · obtain ⟨rest, he⟩ := (prefix_iff _).1 hx
              rw [he] at hp
              have hw := unsign_walk P rest keys
              cases hu : unsign P rest keys with
              | ok w =>
                simp [headerPart, Member.truthy, hp, hu]
                exact HeaderStage.signedOk hne hp (hu ▸ hw)
              | refused =>
                simp [headerPart, Member.truthy, hp, hu]
                exact HeaderStage.signedRefused hne hp (hu ▸ hw)
              | raised =>
                simp [headerPart, Member.truthy, hp, hu]
                exact HeaderStage.signedRaised hne hp (hu ▸ hw)
            · have hn : ∀ rest, d :: u ≠ 115 :: 58 :: rest := by
                intro rest he
                exact hx ((prefix_iff _).2 ⟨rest, he⟩)
              have hx' : ¬ (List.take 2 (d :: u) = [115, 58]) := by simpa using hx
              simp only [headerPart, Member.truthy, hp, List.isEmpty_cons, Bool.not_false, ite_true]
              rw [decide_eq_false hx']
              exact HeaderStage.unsigned hne hp (by simp) hn

theorem headerStage_part {P : Params} {header : Option (List Nat)} {keys : List Key}
    {r : Sum Outcome Member} (h : HeaderStage P keys header r) : headerPart P header keys = r := by
  cases h with
  | none => rfl
  | empty => rfl
  | parseRaised hne hp =>
    rename_i h0
    cases h0 with
    | nil => exact absurd rfl hne
    | cons c t => simp [headerPart, Member.truthy, hp]
  | noMember hne hp =>
    rename_i h0
    cases h0 with
    | nil => exact absurd rfl hne
    | cons c t => simp [headerPart, Member.truthy, hp]
  | emptyMember hne hp =>
    rename_i h0
    cases h0 with
    | nil => exact absurd rfl hne
    | cons c t => simp [headerPart, Member.truthy, hp]
  | unsigned hne hp hr hn =>
    rename_i h0 raw
    cases h0 with
    | nil => exact absurd rfl hne
    | cons c t =>
      cases raw with
      | nil => exact absurd rfl hr
      | cons d u =>
        have hx : ¬ (List.take 2 (d :: u) = [115, 58]) := by
          intro he
          obtain ⟨rest, he'⟩ := (prefix_iff _).1 (decide_eq_true he)
          exact hn rest he'
        simp only [headerPart, Member.truthy, hp, List.isEmpty_cons, Bool.not_false, ite_true]
        rw [decide_eq_false hx]
        rfl
  | signedOk hne hp hw =>
    rename_i h0 rest w
    cases h0 with
    | nil => exact absurd rfl hne
    | cons c t => simp [headerPart, Member.truthy, hp, walk_unsign hw]
  | signedRefused hne hp hw =>
    rename_i h0 rest
    cases h0 with
    | nil => exact absurd rfl hne
    | cons c t => simp [headerPart, Member.truthy, hp, walk_unsign hw]
  | signedRaised hne hp hw =>
    rename_i h0 rest
    cases h0 with
    | nil => exact absurd rfl hne
    | cons c t => simp [headerPart, Member.truthy, hp, walk_unsign hw]

theorem signedPart_holds (v : Member) (signed : Option Member) : SignedStage signed v (signedPart v signed) := by
  cases ht : v.truthy with
  | true => simp [signedPart, ht]; exact SignedStage.keepTrue ((truthy_iff v).1 ht)
  | false =>
    cases signed with
    | none => simp [signedPart, ht]; exact SignedStage.keepNone rfl
    | some m => simp [signedPart, ht]; exact SignedStage.take ((falsy_iff v).1 ht) rfl

theorem signedStage_part {v m : Member} {signed : Option Member} (h : SignedStage signed v m) :
    signedPart v signed = m := by
  cases h with
  | take hv hs => simp [signedPart, (falsy_iff v).2 hv, hs]
  | keepTrue hv => simp [signedPart, (truthy_iff v).2 hv]
  | keepNone hs => cases ht : v.truthy <;> simp [signedPart, ht, hs]

theorem cookiesPart_holds (P : Params) (v : Member) (cookies : Option Member) (keys : List Key) :
    CookiesStage P keys cookies v (cookiesPart P v cookies keys) := by
  cases ht : v.truthy with
  | true => simp [cookiesPart, ht]; exact CookiesStage.truthy ((truthy_iff v).1 ht)
  | false =>
    have hv := (falsy_iff v).1 ht
    cases cookies with
    | none => simp [cookiesPart, ht]; exact CookiesStage.none rfl
    | some m =>
      cases hm : m.truthy with
      | false =>
        simp [cookiesPart, ht, hm]
        exact CookiesStage.falsyMember hv rfl ((falsy_iff m).1 hm)
      | true =>
        cases m with
        | absent => simp [Member.truthy] at hm
        | falsy => simp [Member.truthy] at hm
        | other => simp [cookiesPart, ht, hm]; exact CookiesStage.substr hv rfl
        | str r =>
          by_cases hx : decide (r.take 2 = [115, 58]) = true
          · obtain ⟨rest, rfl⟩ := (prefix_iff _).1 hx
            have hw := unsign_walk P rest keys
            cases hu : unsign P rest keys with
            | ok w => simp [cookiesPart, ht, hu]; exact CookiesStage.signedOk hv rfl (hu ▸ hw)
            | refused => simp [cookiesPart, ht, hu]; exact CookiesStage.signedRefused hv rfl (hu ▸ hw)
            | raised => simp [cookiesPart, ht, hu]; exact CookiesStage.signedRaised hv rfl (hu ▸ hw)
          · have hn : ∀ rest, r ≠ 115 :: 58 :: rest := by
              intro rest he
              exact hx ((prefix_iff _).2 ⟨rest, he⟩)
            have hx' : ¬ (List.take 2 r = [115, 58]) := by simpa using hx
            have hr : r ≠ [] := by intro he; subst he; simp [Member.truthy] at hm
            simp only [cookiesPart, ht, hm, Bool.not_false, ite_true]
            simp [hx']
            exact CookiesStage.unsigned hv rfl hr hn

theorem cookiesStage_part {P : Params} {v : Member} {cookies : Option Member} {keys : List Key} {o : Outcome}
    (h : CookiesStage P keys cookies v o) : cookiesPart P v cookies keys = o := by
  cases h with
  | truthy hv => simp [cookiesPart, (truthy_iff v).2 hv]
  | none hc => cases ht : v.truthy <;> simp [cookiesPart, ht, hc]
  | substr hv hc =>
    unfold cookiesPart; rw [(falsy_iff v).2 hv]; subst hc; simp [Member.truthy]
  | signedOk hv hc hw =>
    unfold cookiesPart; rw [(falsy_iff v).2 hv]; subst hc; simp [Member.truthy, walk_unsign hw]
  | signedRefused hv hc hw =>
    unfold cookiesPart; rw [(falsy_iff v).2 hv]; subst hc; simp [Member.truthy, walk_unsign hw]
  | signedRaised hv hc hw =>
    unfold cookiesPart; rw [(falsy_iff v).2 hv]; subst hc; simp [Member.truthy, walk_unsign hw]
  | falsyMember hv hc hm => simp [cookiesPart, (falsy_iff v).2 hv, hc, (falsy_iff _).2 hm]
  | unsigned hv hc hr hn =>
    rename_i r
    have hx : ¬ (List.take 2 r = [115, 58]) := by
      intro he
      obtain ⟨rest, he'⟩ := (prefix_iff _).1 (decide_eq_true he)
      exact hn rest he'
    have hrt : (Member.str r).truthy = true := by
      cases r with
      | nil => exact absurd rfl hr
      | cons _ _ => simp [Member.truthy]
    simp only [cookiesPart, (falsy_iff v).2 hv, hc, hrt, Bool.not_false, ite_true]
    simp [hx]

theorem getCookie_holds (P : Params) (header : Option (List Nat)) (signed cookies : Option Member)
    (keys : List Key) : GetsCookie P header signed cookies keys (getCookie P header signed cookies keys) := by
  have hh := headerPart_holds P header keys
  unfold getCookie
  cases hp : headerPart P header keys with
  | inl o => rw [hp] at hh; exact GetsCookie.ended hh
  | inr v =>
    rw [hp] at hh
    exact GetsCookie.ran hh (signedPart_holds v signed) (cookiesPart_holds P _ cookies keys)

variable (P : Params) (Q : Asks) (header : Option (List Nat)) (signed cookies : Option Member)
  (keys : List Key)

theorem getCookie_iff (o : Outcome) :
    getCookie P header signed cookies keys = o ↔ GetsCookie P header signed cookies keys o := by
  constructor
  · intro h; exact h ▸ getCookie_holds P header signed cookies keys
  · intro h
    cases h with
    | ended hh => simp [getCookie, headerStage_part hh]
    | ran hh hs hc => simp [getCookie, headerStage_part hh, signedStage_part hs, cookiesStage_part hc]

/-! ## The program over answers that may be absent: soundness and totality -/

theorem unsignAsked_sound {v : List Nat} {ks : List Key} {a : Checked} (hA : Agrees Q P)
    (h : unsignAsked Q v ks = some a) : unsign P v ks = a := by
  induction ks with
  | nil => simp [unsignAsked] at h; simp [unsign, h]
  | cons k ks ih =>
    unfold unsignAsked at h
    split at h
    · simp at h
    · rename_i hq; simp [unsign, hA.2 _ _ _ hq, ih h]
    · rename_i s hq; simp at h; subst h; simp [unsign, hA.2 _ _ _ hq]
    · rename_i hq; simp at h; subst h; simp [unsign, hA.2 _ _ _ hq]

theorem unsignAsked_total (v : List Nat) (ks : List Key) :
    unsignAsked P.asks v ks = some (unsign P v ks) := by
  induction ks with
  | nil => rfl
  | cons k ks ih =>
    simp only [unsignAsked, unsign, Params.asks]
    cases P.check v k with
    | refused => exact ih
    | ok s => rfl
    | raised => rfl

theorem headerAsked_sound {r : Sum Outcome Member} (hA : Agrees Q P)
    (h : headerAsked Q header keys = some r) : headerPart P header keys = r := by
  unfold headerAsked at h
  unfold headerPart
  split at h
  · simpa using h
  · rename_i hd
    split at h
    · rename_i ht
      simp only [ht, ite_true]
      split at h
      · simp at h
      · rename_i hq; simp at h; simp [hA.1 _ _ hq, h]
      · rename_i hq; simp at h; simp [hA.1 _ _ hq, h]
      · rename_i raw hq
        simp only [hA.1 _ _ hq]
        split at h
        · rename_i hr
          simp only [hr, ite_true]
          split at h
          · rename_i hx
            simp only [hx, ite_true]
            split at h
            · simp at h
            · rename_i w hu; simp at h; simp [unsignAsked_sound P Q hA hu, h]
            · rename_i hu; simp at h; simp [unsignAsked_sound P Q hA hu, h]
            · rename_i hu; simp at h; simp [unsignAsked_sound P Q hA hu, h]
          · rename_i hx; simp at h; simp [hx, h]
        · rename_i hr; simp at h; simp [hr, h]
    · rename_i ht; simp at h; simp [ht, h]

theorem headerAsked_total : headerAsked P.asks header keys = some (headerPart P header keys) := by
  unfold headerAsked headerPart
  cases header with
  | none => rfl
  | some h =>
    simp only
    split
    · simp only [Params.asks]
      cases P.parse h with
      | raised => rfl
      | value r =>
        cases r with
        | none => rfl
        | some raw =>
          simp only
          split
          · split
            · have ht := unsignAsked_total P (raw.drop 2) keys
              simp only [Params.asks] at ht
              rw [ht]
              cases unsign P (raw.drop 2) keys <;> rfl
            · rfl
          · rfl
    · rfl

theorem cookiesAsked_sound {v : Member} {o : Outcome} (hA : Agrees Q P)
    (h : cookiesAsked Q v cookies keys = some o) : cookiesPart P v cookies keys = o := by
  unfold cookiesAsked at h
  unfold cookiesPart
  split at h
  · rename_i ht
    simp only [ht, ite_true]
    split at h
    · simp at h; simp [h]
    · rename_i raw
      split at h
      · rename_i hr
        simp only [hr, ite_true]
        split at h
        · rename_i r
          split at h
          · rename_i hx
            simp only [hx, ite_true]
            split at h
            · simp at h
            · rename_i w hu; simp at h; simp [unsignAsked_sound P Q hA hu, h]
            · rename_i hu; simp at h; simp [unsignAsked_sound P Q hA hu, h]
            · rename_i hu; simp at h; simp [unsignAsked_sound P Q hA hu, h]
          · rename_i hx; simp at h; simp [hx, h]
        · rename_i hns
          simp at h
          cases raw with
          | str r => exact absurd rfl (hns r)
          | absent => simp [h]
          | falsy => simp [h]
          | other => simp [h]
      · rename_i hr; simp at h; simp [hr, h]
  · rename_i ht; simp at h; simp [ht, h]

theorem cookiesAsked_total (v : Member) :
    cookiesAsked P.asks v cookies keys = some (cookiesPart P v cookies keys) := by
  unfold cookiesAsked cookiesPart
  split
  · cases cookies with
    | none => rfl
    | some raw =>
      simp only
      split
      · cases raw with
        | str r =>
          simp only
          split
          · rw [unsignAsked_total]
            cases unsign P (r.drop 2) keys <;> rfl
          · rfl
        | absent => rfl
        | falsy => rfl
        | other => rfl
      · rfl
  · rfl

theorem getCookieAsked_sound (o : Outcome) (h : getCookieAsked Q header signed cookies keys = some o)
    (hA : Agrees Q P) : getCookie P header signed cookies keys = o := by
  unfold getCookieAsked at h
  unfold getCookie
  split at h
  · simp at h
  · rename_i o' hq; simp at h; simp [headerAsked_sound P Q header keys hA hq, h]
  · rename_i v hq; simp [headerAsked_sound P Q header keys hA hq, cookiesAsked_sound P Q cookies keys hA h]

theorem getCookieAsked_total :
    getCookieAsked P.asks header signed cookies keys = some (getCookie P header signed cookies keys) := by
  unfold getCookieAsked getCookie
  rw [headerAsked_total]
  cases headerPart P header keys with
  | inl o => rfl
  | inr v => exact cookiesAsked_total P cookies keys _

/-! ## The entry point -/

-- a helper for getCookieRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    unfold ask at h
    split at h
    · rename_i he; simp at h; subst he; subst h; exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih h)

theorem getCookieRun_sound (parse : List (List Nat × Parsed))
    (check : List ((List Nat × Key) × Checked)) (o : Outcome)
    (h : getCookieRun header signed cookies keys parse check = some o) (hC : Covers parse check P) :
    getCookie P header signed cookies keys = o := by
  apply getCookieAsked_sound P _ header signed cookies keys o h
  constructor
  · intro hd a ha; exact hC.1 hd a (ask_mem parse hd a ha)
  · intro v k a ha; exact hC.2 v k a (ask_mem check (v, k) a ha)

/-! ## Named theorems -/

theorem unsign_ok_mem {v : List Nat} {ks : List Key} {s : List Nat} (h : unsign P v ks = Checked.ok s) :
    ∃ k, k ∈ ks ∧ P.check v k = Checked.ok s := by
  induction ks with
  | nil => simp [unsign] at h
  | cons k ks ih =>
    unfold unsign at h
    split at h
    · obtain ⟨k', hk, hc⟩ := ih h
      exact ⟨k', List.mem_cons_of_mem _ hk, hc⟩
    · rename_i s' hc; simp at h; subst h; exact ⟨k, List.mem_cons_self, hc⟩
    · simp at h

theorem headerPart_str {s : List Nat} (h : headerPart P header keys = Sum.inr (Member.str s)) :
    ∃ v k, k ∈ keys ∧ P.check v k = Checked.ok s := by
  unfold headerPart at h
  split at h
  · simp at h
  · split at h
    · split at h
      · simp at h
      · simp at h
      · split at h
        · split at h
          · split at h
            · rename_i w hu
              simp at h; subst h
              obtain ⟨k, hk, hc⟩ := unsign_ok_mem P hu
              exact ⟨_, k, hk, hc⟩
            · simp at h
            · simp at h
          · simp at h
        · simp at h
    · simp at h

theorem signedPart_str {v : Member} {s : List Nat} (h : signedPart v signed = Member.str s) :
    v = Member.str s ∨ signed = some (Member.str s) := by
  unfold signedPart at h
  split at h
  · cases signed with
    | none => left; exact h
    | some m => right; simp at h; rw [h]
  · left; exact h

theorem cookiesPart_str {v : Member} {s : List Nat} (h : cookiesPart P v cookies keys = Outcome.returned (Member.str s)) :
    v = Member.str s ∨ ∃ u k, k ∈ keys ∧ P.check u k = Checked.ok s := by
  unfold cookiesPart at h
  split at h
  · split at h
    · left; simpa using h
    · split at h
      · split at h
        · split at h
          · split at h
            · rename_i w hu
              simp at h; subst h
              obtain ⟨k, hk, hc⟩ := unsign_ok_mem P hu
              right; exact ⟨_, k, hk, hc⟩
            · simp at h
            · simp at h
          · left; simpa using h
        · simp at h
      · left; simpa using h
  · left; simpa using h

-- a string is returned only as the answer of a check under a listed key, or as the signed cookies' member
theorem returned_str_source (s : List Nat)
    (h : getCookie P header signed cookies keys = Outcome.returned (Member.str s)) :
    (∃ v k, k ∈ keys ∧ P.check v k = Checked.ok s) ∨ signed = some (Member.str s) := by
  unfold getCookie at h
  split at h
  · rename_i o hp
    subst h
    exfalso
    have hs := headerPart_holds P header keys
    rw [hp] at hs
    cases hs
  · rename_i v hp
    rcases cookiesPart_str P cookies keys h with hv | hk
    · rcases signedPart_str signed hv with hv' | hs
      · subst hv'; left; exact headerPart_str P header keys hp
      · right; exact hs
    · left; exact hk

theorem unsign_first {v w : List Nat} {pre post : List Key} {k : Key}
    (hpre : ∀ k', k' ∈ pre → P.check v k' = Checked.refused) (hok : P.check v k = Checked.ok w) :
    unsign P v (pre ++ k :: post) = Checked.ok w := by
  induction pre with
  | nil => simp [unsign, hok]
  | cons k0 pre ih =>
    have h0 := hpre k0 List.mem_cons_self
    simp only [List.cons_append, unsign, h0]
    exact ih (fun k' hk' => hpre k' (List.mem_cons_of_mem _ hk'))

-- the first listed key under which the header's signed value checks with an answer that is not empty decides,
-- whatever the other members are
theorem header_first_key_wins (h rest w : List Nat) (pre post : List Key) (k : Key)
    (hh : header = some h) (hne : h ≠ []) (hp : P.parse h = Parsed.value (some (115 :: 58 :: rest)))
    (hk : keys = pre ++ k :: post) (hpre : ∀ k', k' ∈ pre → P.check rest k' = Checked.refused)
    (hok : P.check rest k = Checked.ok w) (hw : w ≠ []) :
    getCookie P header signed cookies keys = Outcome.returned (Member.str w) := by
  have hu := unsign_first P (post := post) hpre hok
  rw [← hk] at hu
  have hs : HeaderStage P keys header (Sum.inr (Member.str w)) := by
    subst hh; exact HeaderStage.signedOk hne hp (walk_unsign_inv hu)
  have hwt : IsTruthy (Member.str w) := by
    cases w with
    | nil => exact absurd rfl hw
    | cons c t => exact IsTruthy.str c t
  apply (getCookie_iff P header signed cookies keys _).2
  exact GetsCookie.ran hs (SignedStage.keepTrue hwt) (CookiesStage.truthy hwt)
where
  walk_unsign_inv {v : List Nat} {ks : List Key} {a : Checked} (hu : unsign P v ks = a) : Walk P v ks a :=
    hu ▸ unsign_walk P v ks

-- with every check refused and no string as the signed cookies' member, no string is returned
theorem unverified_never_str (hall : ∀ v k, k ∈ keys → P.check v k = Checked.refused)
    (hs : ∀ s, signed ≠ some (Member.str s)) (s : List Nat) :
    getCookie P header signed cookies keys ≠ Outcome.returned (Member.str s) := by
  intro h
  rcases returned_str_source P header signed cookies keys s h with ⟨v, k, hk, hc⟩ | hsig
  · rw [hall v k hk] at hc; cases hc
  · exact hs s hsig

-- stretch: with no header, or an empty one, the parse is not read
theorem parse_unread_without_header (f : List Nat → Parsed) (hh : header = none ∨ header = some []) :
    getCookie { P with parse := f } header signed cookies keys = getCookie P header signed cookies keys := by
  rcases hh with rfl | rfl
  · simp [getCookie, headerPart, cookiesPart, unsign_congr]
  · simp [getCookie, headerPart, Member.truthy, cookiesPart, unsign_congr]
where
  unsign_congr (v : List Nat) (ks : List Key) : unsign { P with parse := f } v ks = unsign P v ks := by
    induction ks with
    | nil => rfl
    | cons k ks ih => simp only [unsign, ih]

end Assure.ExpressSessionGetCookie
