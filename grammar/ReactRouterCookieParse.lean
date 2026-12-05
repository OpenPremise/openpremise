/-
M-REACT-ROUTER-COOKIE-PARSE: react-router's cookie parse, the accepting side, at release 7.18.4.

The surface is what `parse` of a cookie object, as `createCookie` returns it, resolves to and when it rejects
(`dist/development/index.js`, line 351 and lines 362-389, 392-423 and 446-457). A string, a key and a header are
their UTF-16 code units; a byte string is its bytes. The five outside steps (the cookie package's parse read at
the cookie's name, the text encoder, the key import, the base64 decode and the MAC check) are parameters. The
statement, its citations and its limits are in premises/nodes/M-REACT-ROUTER-COOKIE-PARSE/.
-/

namespace Assure.ReactRouterCookieParse

/-- What the cookie package's parse gave for the header, read at the cookie's name. -/
inductive Member where
  | absent                -- the name is not in the returned object
  | text (s : List Nat)   -- present and a string: its UTF-16 code units
  | other                 -- present and not a string
  | raised                -- the cookie package's parse raised
  deriving Repr, DecidableEq

/-- What the MAC check of one key answered. -/
inductive Verdict where
  | valid      -- it resolved to true
  | invalid    -- it resolved to false
  | raised     -- it raised or rejected
  deriving Repr, DecidableEq

/-- The five outside steps, each a total function. -/
structure Params where
  member   : List Nat → Member                          -- the cookie package's parse of the header, read at the name
  utf8     : List Nat → List Nat                        -- the text encoder: code units to bytes
  importOk : List Nat → Bool                            -- the key import of these bytes: true when it returned
  atob     : List Nat → Option (List Nat)               -- the base64 decode of a text; none when it raised
  verify   : List Nat → List Nat → List Nat → Verdict   -- key bytes, signature bytes, data bytes

/-- The same five steps over answers that may be absent. -/
structure Asks where
  member   : List Nat → Option Member
  utf8     : List Nat → Option (List Nat)
  importOk : List Nat → Option Bool
  atob     : List Nat → Option (Option (List Nat))
  verify   : List Nat → List Nat → List Nat → Option Verdict

/-- What the call settles to. -/
inductive Outcome where
  | resolvedNull                -- clauses 1, 3 and 10: parse resolves to null
  | resolvedEmpty               -- clause 4: parse resolves to the empty string
  | decoded (text : List Nat)   -- clauses 5 and 9: parse resolves to what the data decoder returns for this text
  | parseRaised                 -- clause 2: parse rejects with the cookie package's exception
  | importRaised                -- clause 7: parse rejects with the key import's exception
  deriving Repr, DecidableEq

/-- Clause 6: the value and the hash as the split at the last dot (code point 46) gives them; with no dot,
    the value is the text less its last code unit and the hash is the whole text. -/
def IsSplit (c v h : List Nat) : Prop :=
  (c = v ++ 46 :: h ∧ 46 ∉ h) ∨ (46 ∉ c ∧ v = c.dropLast ∧ h = c)

/-! ## The program, from the control flow of lines 409-456 -/

/-- The last dot of a text: the part before it and the part after it, or none where the text holds no dot.
    Structural on the list: the tail's last dot, where it has one, is the text's. -/
def lastDot : List Nat → Option (List Nat × List Nat)
  | [] => none
  | x :: xs =>
    match lastDot xs with
    | some (v, h) => some (x :: v, h)
    | none => if x = 46 then some ([], xs) else none

/-- The split of lines 363-365: `lastIndexOf` of the dot, then the two slices; with no dot the index is minus one,
    so the value is the text less its last code unit and the hash is the whole text. -/
def splitAt (c : List Nat) : List Nat × List Nat :=
  match lastDot c with
  | some p => p
  | none => (c.dropLast, c)

/-- One key, lines 366-374 with 376-389, given the value and the hash of the split, in the order of the lines:
    the encoding of the value, the encoding of the key, the import, the decode of the hash, the check. None
    where the key fails and the next key is tried. -/
def keyTry (P : Params) (v h k : List Nat) : Option Outcome :=
  let d := P.utf8 v
  let kb := P.utf8 k
  match P.importOk kb with
  | false => some Outcome.importRaised
  | true =>
    match P.atob h with
    | none => none
    | some s =>
      match P.verify kb (s.map (· % 256)) d with
      | Verdict.valid => some (Outcome.decoded v)
      | Verdict.invalid => none
      | Verdict.raised => none

/-- The loop of lines 448-454 over the key list, splitting the member for each key as line 449 calls `unsign`. -/
def walk (P : Params) (c : List Nat) : List (List Nat) → Outcome
  | [] => Outcome.resolvedNull
  | k :: ks =>
    match keyTry P (splitAt c).1 (splitAt c).2 k with
    | some o => o
    | none => walk P c ks

/-- The program: lines 409-423 with `decodeCookieValue` at 446-457. -/
def parse (P : Params) (header : Option (List Nat)) (keys : List (List Nat)) : Outcome :=
  match header with
  | none => Outcome.resolvedNull
  | some [] => Outcome.resolvedNull
  | some (u :: us) =>
    match P.member (u :: us) with
    | Member.raised => Outcome.parseRaised
    | Member.absent => Outcome.resolvedNull
    | Member.other => Outcome.resolvedEmpty
    | Member.text [] => Outcome.resolvedEmpty
    | Member.text (x :: xs) =>
      match keys with
      | [] => Outcome.decoded (x :: xs)
      | k :: ks => walk P (x :: xs) (k :: ks)

/-! ## The Prop, from the statement's clauses -/

/-- What one key does to a member, the index being none where the key fails and the next key is tried. -/
inductive KeyStep (P : Params) (c k : List Nat) : Option Outcome → Prop where
  /-- Clauses 6 and 7: the import of the key's bytes raised or rejected. -/
  | importRaised (v h : List Nat) : IsSplit c v h → P.importOk (P.utf8 k) = false →
      KeyStep P c k (some Outcome.importRaised)
  /-- Clauses 6 and 8: the import returned and the base64 decode of the hash raised. -/
  | atobRaised (v h : List Nat) : IsSplit c v h → P.importOk (P.utf8 k) = true → P.atob h = none →
      KeyStep P c k none
  /-- Clauses 6 and 9: the MAC check answered anything but true. -/
  | rejected (v h s : List Nat) : IsSplit c v h → P.importOk (P.utf8 k) = true → P.atob h = some s →
      P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 v) ≠ Verdict.valid → KeyStep P c k none
  /-- Clauses 6 and 9: the MAC check answered true, and the value is accepted. -/
  | accepted (v h s : List Nat) : IsSplit c v h → P.importOk (P.utf8 k) = true → P.atob h = some s →
      P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 v) = Verdict.valid →
      KeyStep P c k (some (Outcome.decoded v))

/-- The walk along the key list for a member. -/
inductive Walk (P : Params) (c : List Nat) : List (List Nat) → Outcome → Prop where
  /-- Clause 10: no key left, every key having failed. -/
  | done : Walk P c [] Outcome.resolvedNull
  /-- Clause 7: the key's import raised, and no later key is tried. -/
  | raised (k : List Nat) (ks : List (List Nat)) : KeyStep P c k (some Outcome.importRaised) →
      Walk P c (k :: ks) Outcome.importRaised
  /-- Clause 9: the key accepts its value, and no later key is tried. -/
  | accepted (k : List Nat) (ks : List (List Nat)) (v : List Nat) : KeyStep P c k (some (Outcome.decoded v)) →
      Walk P c (k :: ks) (Outcome.decoded v)
  /-- Clauses 8 and 9: the key fails, and the next key is tried. -/
  | next (k : List Nat) (ks : List (List Nat)) (o : Outcome) : KeyStep P c k none → Walk P c ks o →
      Walk P c (k :: ks) o

/-- The Prop, in six constructors: one for each of the five exits before the key loop, each with its own test
    and the passing of the earlier ones, and `keyed`, through which the three exits of the key loop are reached as
    the constructors `raised`, `accepted` and `done` of `Walk`. -/
inductive Parses (P : Params) : Option (List Nat) → List (List Nat) → Outcome → Prop where
  /-- Clause 1: the header is undefined, null or the empty string. -/
  | falsy (header : Option (List Nat)) (keys : List (List Nat)) : (header = none ∨ header = some []) →
      Parses P header keys Outcome.resolvedNull
  /-- Clause 2: the cookie package's parse raised. -/
  | parseRaised (hd : List Nat) (keys : List (List Nat)) : hd ≠ [] → P.member hd = Member.raised →
      Parses P (some hd) keys Outcome.parseRaised
  /-- Clause 3: the cookie's name is not in the returned object. -/
  | absent (hd : List Nat) (keys : List (List Nat)) : hd ≠ [] → P.member hd = Member.absent →
      Parses P (some hd) keys Outcome.resolvedNull
  /-- Clause 4: the member is not a string, or is the empty string. -/
  | notText (hd : List Nat) (keys : List (List Nat)) : hd ≠ [] →
      (P.member hd = Member.other ∨ P.member hd = Member.text []) →
      Parses P (some hd) keys Outcome.resolvedEmpty
  /-- Clause 5: a non-empty string member with an empty key list is decoded whole. -/
  | unsigned (hd c : List Nat) : hd ≠ [] → P.member hd = Member.text c → c ≠ [] →
      Parses P (some hd) [] (Outcome.decoded c)
  /-- Clauses 6 to 10: a non-empty string member with a non-empty key list walks the keys in order. -/
  | keyed (hd c : List Nat) (keys : List (List Nat)) (o : Outcome) : hd ≠ [] → P.member hd = Member.text c →
      c ≠ [] → keys ≠ [] → Walk P c keys o → Parses P (some hd) keys o

/-! ## The program over answers that may be absent -/

/-- One key over answers that may be absent: the outer none where an answer read is absent. It reads the encoding
    of the value, then that of the key, then the import, then the decode where the import returned, then the check
    where the decode returned. -/
def keyTryAsked (Q : Asks) (v h k : List Nat) : Option (Option Outcome) :=
  match Q.utf8 v with
  | none => none
  | some d =>
    match Q.utf8 k with
    | none => none
    | some kb =>
      match Q.importOk kb with
      | none => none
      | some false => some (some Outcome.importRaised)
      | some true =>
        match Q.atob h with
        | none => none
        | some none => some none
        | some (some s) =>
          match Q.verify kb (s.map (· % 256)) d with
          | none => none
          | some Verdict.valid => some (some (Outcome.decoded v))
          | some Verdict.invalid => some none
          | some Verdict.raised => some none

/-- The walk over answers that may be absent. -/
def walkAsked (Q : Asks) (c : List Nat) : List (List Nat) → Option Outcome
  | [] => some Outcome.resolvedNull
  | k :: ks =>
    match keyTryAsked Q (splitAt c).1 (splitAt c).2 k with
    | none => none
    | some (some o) => some o
    | some none => walkAsked Q c ks

/-- The program over answers that may be absent. -/
def parseAsked (Q : Asks) (header : Option (List Nat)) (keys : List (List Nat)) : Option Outcome :=
  match header with
  | none => some Outcome.resolvedNull
  | some [] => some Outcome.resolvedNull
  | some (u :: us) =>
    match Q.member (u :: us) with
    | none => none
    | some Member.raised => some Outcome.parseRaised
    | some Member.absent => some Outcome.resolvedNull
    | some Member.other => some Outcome.resolvedEmpty
    | some (Member.text []) => some Outcome.resolvedEmpty
    | some (Member.text (x :: xs)) =>
      match keys with
      | [] => some (Outcome.decoded (x :: xs))
      | k :: ks => walkAsked Q (x :: xs) (k :: ks)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ h a, Q.member h = some a → P.member h = a) ∧ (∀ t a, Q.utf8 t = some a → P.utf8 t = a) ∧
  (∀ b a, Q.importOk b = some a → P.importOk b = a) ∧ (∀ t a, Q.atob t = some a → P.atob t = a) ∧
  (∀ kb s d a, Q.verify kb s d = some a → P.verify kb s d = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { member := fun h => some (P.member h), utf8 := fun t => some (P.utf8 t),
    importOk := fun b => some (P.importOk b), atob := fun t => some (P.atob t),
    verify := fun kb s d => some (P.verify kb s d) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the program over the recorded tables. -/
def parseRun (header : Option (List Nat)) (keys : List (List Nat))
    (member : List (List Nat × Member)) (utf8 : List (List Nat × List Nat)) (importOk : List (List Nat × Bool))
    (atob : List (List Nat × Option (List Nat))) (verify : List ((List Nat × List Nat × List Nat) × Verdict)) :
    Option Outcome :=
  parseAsked { member := ask member, utf8 := ask utf8, importOk := ask importOk, atob := ask atob,
               verify := fun kb s d => ask verify (kb, s, d) } header keys

/-- P gives each row's answer. -/
def Covers (member : List (List Nat × Member)) (utf8 : List (List Nat × List Nat))
    (importOk : List (List Nat × Bool)) (atob : List (List Nat × Option (List Nat)))
    (verify : List ((List Nat × List Nat × List Nat) × Verdict)) (P : Params) : Prop :=
  (∀ h a, (h, a) ∈ member → P.member h = a) ∧ (∀ t a, (t, a) ∈ utf8 → P.utf8 t = a) ∧
  (∀ b a, (b, a) ∈ importOk → P.importOk b = a) ∧ (∀ t a, (t, a) ∈ atob → P.atob t = a) ∧
  (∀ kb s d a, ((kb, s, d), a) ∈ verify → P.verify kb s d = a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A header, where given, is at most 2048 code units; the key list holds at most 8
    keys, each at most 256 code units; every code unit is below 65536, as in every text of the runtime. An absent
    header is not bounded. -/
def inDomain (header : Option (List Nat)) (keys : List (List Nat)) : Bool :=
  (match header with
   | none => true
   | some h => decide (h.length ≤ 2048) && h.all (fun u => decide (u < 65536))) &&
  decide (keys.length ≤ 8) &&
  keys.all (fun k => decide (k.length ≤ 256) && k.all (fun u => decide (u < 65536)))

/-! ## The split -/

theorem lastDot_none {c : List Nat} (H : lastDot c = none) : 46 ∉ c := by
  induction c with
  | nil => simp
  | cons x xs ih =>
    unfold lastDot at H
    split at H
    · contradiction
    · next heq =>
      split at H
      · contradiction
      · next hx =>
        simp only [List.mem_cons, not_or]
        exact ⟨fun e => hx e.symm, ih heq⟩

theorem lastDot_of_not_mem {c : List Nat} (H : 46 ∉ c) : lastDot c = none := by
  induction c with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.mem_cons, not_or] at H
    unfold lastDot
    rw [ih H.2]
    simp only
    have hx : ¬ x = 46 := fun e => H.1 e.symm
    simp [hx]

theorem lastDot_some {c v h : List Nat} (H : lastDot c = some (v, h)) : c = v ++ 46 :: h ∧ 46 ∉ h := by
  induction c generalizing v with
  | nil => simp [lastDot] at H
  | cons x xs ih =>
    unfold lastDot at H
    split at H
    · next v' h' heq =>
      simp only [Option.some.injEq, Prod.mk.injEq] at H
      obtain ⟨rfl, rfl⟩ := H
      obtain ⟨e, hn⟩ := ih heq
      exact ⟨by rw [e]; rfl, hn⟩
    · next heq =>
      split at H
      · next hx =>
        simp only [Option.some.injEq, Prod.mk.injEq] at H
        obtain ⟨rfl, rfl⟩ := H
        exact ⟨by rw [hx]; rfl, lastDot_none heq⟩
      · contradiction

theorem lastDot_append {v h : List Nat} (hh : 46 ∉ h) : lastDot (v ++ 46 :: h) = some (v, h) := by
  induction v with
  | nil =>
    simp only [List.nil_append]
    unfold lastDot
    rw [lastDot_of_not_mem hh]
    simp
  | cons x xs ih =>
    simp only [List.cons_append]
    unfold lastDot
    rw [ih]

theorem splitAt_isSplit (c : List Nat) : IsSplit c (splitAt c).1 (splitAt c).2 := by
  unfold splitAt
  split
  · next p heq =>
    exact Or.inl (lastDot_some (c := c) (v := p.1) (h := p.2) heq)
  · next heq =>
    exact Or.inr ⟨lastDot_none heq, rfl, rfl⟩

theorem splitAt_of_isSplit {c v h : List Nat} (hs : IsSplit c v h) : splitAt c = (v, h) := by
  rcases hs with ⟨rfl, hh⟩ | ⟨hc, rfl, rfl⟩
  · unfold splitAt
    rw [lastDot_append hh]
  · unfold splitAt
    rw [lastDot_of_not_mem hc]

/-- The split of clause 6 holds of one pair at most. -/
theorem isSplit_unique {c v h v' h' : List Nat} (hs : IsSplit c v h) (hs' : IsSplit c v' h') :
    v = v' ∧ h = h' := by
  have e := (splitAt_of_isSplit hs).symm.trans (splitAt_of_isSplit hs')
  simp only [Prod.mk.injEq] at e
  exact e

/-! ## The join -/

theorem keyTry_keyStep (P : Params) (c k : List Nat) :
    KeyStep P c k (keyTry P (splitAt c).1 (splitAt c).2 k) := by
  have hs := splitAt_isSplit c
  generalize (splitAt c).1 = v at hs ⊢
  generalize (splitAt c).2 = h at hs ⊢
  unfold keyTry
  dsimp only
  split
  · next hi => exact KeyStep.importRaised v h hs hi
  · next hi =>
    split
    · next ha => exact KeyStep.atobRaised v h hs hi ha
    · next s ha =>
      split
      · next hv => exact KeyStep.accepted v h s hs hi ha hv
      · next hv => exact KeyStep.rejected v h s hs hi ha (by rw [hv]; simp)
      · next hv => exact KeyStep.rejected v h s hs hi ha (by rw [hv]; simp)

theorem keyStep_keyTry {P : Params} {c k : List Nat} {r : Option Outcome} (H : KeyStep P c k r) :
    keyTry P (splitAt c).1 (splitAt c).2 k = r := by
  cases H with
  | importRaised v h hs hi =>
    rw [splitAt_of_isSplit hs]
    simp [keyTry, hi]
  | atobRaised v h hs hi ha =>
    rw [splitAt_of_isSplit hs]
    simp [keyTry, hi, ha]
  | rejected v h s hs hi ha hv =>
    rw [splitAt_of_isSplit hs]
    simp only [keyTry, hi, ha]
    revert hv
    cases P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 v) <;> simp
  | accepted v h s hs hi ha hv =>
    rw [splitAt_of_isSplit hs]
    simp [keyTry, hi, ha, hv]

theorem walk_Walk (P : Params) (c : List Nat) : ∀ ks, Walk P c ks (walk P c ks)
  | [] => Walk.done
  | k :: ks => by
    have hk := keyTry_keyStep P c k
    unfold walk
    split
    · next o heq =>
      rw [heq] at hk
      cases hk with
      | importRaised v h hs hi => exact Walk.raised k ks (KeyStep.importRaised v h hs hi)
      | accepted v h s hs hi ha hv => exact Walk.accepted k ks v (KeyStep.accepted v h s hs hi ha hv)
    · next heq =>
      rw [heq] at hk
      exact Walk.next k ks _ hk (walk_Walk P c ks)

theorem Walk_walk {P : Params} {c : List Nat} {ks : List (List Nat)} {o : Outcome} (H : Walk P c ks o) :
    walk P c ks = o := by
  induction H with
  | done => rfl
  | raised k ks hk =>
    simp only [walk, keyStep_keyTry hk]
  | accepted k ks v hk =>
    simp only [walk, keyStep_keyTry hk]
  | next k ks o hk _ ih =>
    simp only [walk, keyStep_keyTry hk, ih]

theorem parse_Parses (P : Params) (header : Option (List Nat)) (keys : List (List Nat)) :
    Parses P header keys (parse P header keys) := by
  match header with
  | none => exact Parses.falsy none keys (Or.inl rfl)
  | some [] => exact Parses.falsy (some []) keys (Or.inr rfl)
  | some (u :: us) =>
    have hne : (u :: us) ≠ [] := List.cons_ne_nil u us
    cases hm : P.member (u :: us) with
    | raised =>
      simp only [parse, hm]
      exact Parses.parseRaised _ keys hne hm
    | absent =>
      simp only [parse, hm]
      exact Parses.absent _ keys hne hm
    | other =>
      simp only [parse, hm]
      exact Parses.notText _ keys hne (Or.inl hm)
    | text c =>
      match c, keys with
      | [], keys =>
        simp only [parse, hm]
        exact Parses.notText _ keys hne (Or.inr hm)
      | x :: xs, [] =>
        simp only [parse, hm]
        exact Parses.unsigned _ _ hne hm (List.cons_ne_nil x xs)
      | x :: xs, k :: ks =>
        simp only [parse, hm]
        exact Parses.keyed _ _ _ _ hne hm (List.cons_ne_nil x xs) (List.cons_ne_nil k ks) (walk_Walk P _ _)

theorem Parses_parse {P : Params} {header : Option (List Nat)} {keys : List (List Nat)} {o : Outcome}
    (H : Parses P header keys o) : parse P header keys = o := by
  cases H with
  | falsy header keys hh =>
    rcases hh with rfl | rfl <;> rfl
  | parseRaised hd keys hne hm =>
    cases hd with
    | nil => exact absurd rfl hne
    | cons u us => simp only [parse, hm]
  | absent hd keys hne hm =>
    cases hd with
    | nil => exact absurd rfl hne
    | cons u us => simp only [parse, hm]
  | notText hd keys hne hm =>
    cases hd with
    | nil => exact absurd rfl hne
    | cons u us =>
      rcases hm with hm | hm <;> simp only [parse, hm]
  | unsigned hd c hne hm hc =>
    cases hd with
    | nil => exact absurd rfl hne
    | cons u us =>
      cases c with
      | nil => exact absurd rfl hc
      | cons x xs => simp only [parse, hm]
  | keyed hd c keys o hne hm hc hk hw =>
    cases hd with
    | nil => exact absurd rfl hne
    | cons u us =>
      cases c with
      | nil => exact absurd rfl hc
      | cons x xs =>
        cases keys with
        | nil => exact absurd rfl hk
        | cons k ks =>
          simp only [parse, hm]
          exact Walk_walk hw

variable (P : Params) (Q : Asks) (header : Option (List Nat)) (keys : List (List Nat))

/-- The join: the program computes the Prop, for every parameter, header, key list and outcome. -/
theorem parse_iff (o : Outcome) : parse P header keys = o ↔ Parses P header keys o := by
  constructor
  · intro h
    rw [← h]
    exact parse_Parses P header keys
  · exact Parses_parse

/-! ## The asked program against the program -/

theorem keyTryAsked_sound (v h k : List Nat) (r : Option Outcome) (H : keyTryAsked Q v h k = some r)
    (hA : Agrees Q P) : keyTry P v h k = r := by
  obtain ⟨_, hu, hi, ha, hv⟩ := hA
  unfold keyTryAsked at H
  split at H
  · contradiction
  · next d hd =>
    split at H
    · contradiction
    · next kb hkb =>
      unfold keyTry
      dsimp only
      rw [hu v d hd, hu k kb hkb]
      split at H
      · contradiction
      · next hb =>
        rw [hi kb false hb]
        simp only [Option.some.injEq] at H
        exact H
      · next hb =>
        rw [hi kb true hb]
        split at H
        · contradiction
        · next hs =>
          rw [ha h none hs]
          simp only [Option.some.injEq] at H
          exact H
        · next s hs =>
          rw [ha h (some s) hs]
          simp only
          split at H
          · contradiction
          · next hw =>
            rw [hv kb _ d Verdict.valid hw]
            simp only [Option.some.injEq] at H
            exact H
          · next hw =>
            rw [hv kb _ d Verdict.invalid hw]
            simp only [Option.some.injEq] at H
            exact H
          · next hw =>
            rw [hv kb _ d Verdict.raised hw]
            simp only [Option.some.injEq] at H
            exact H

theorem walkAsked_sound (c : List Nat) (hA : Agrees Q P) :
    ∀ (ks : List (List Nat)) (o : Outcome), walkAsked Q c ks = some o → walk P c ks = o
  | [], o, H => by
    simp only [walkAsked, Option.some.injEq] at H
    exact H
  | k :: ks, o, H => by
    unfold walkAsked at H
    unfold walk
    split at H
    · contradiction
    · next o' heq =>
      rw [keyTryAsked_sound P Q _ _ k _ heq hA]
      simp only [Option.some.injEq] at H
      exact H
    · next heq =>
      rw [keyTryAsked_sound P Q _ _ k _ heq hA]
      exact walkAsked_sound c hA ks o H

theorem parseAsked_sound (o : Outcome) (h : parseAsked Q header keys = some o) (hA : Agrees Q P) :
    parse P header keys = o := by
  match header, keys with
  | none, _ =>
    simp only [parseAsked, Option.some.injEq] at h
    exact h
  | some [], _ =>
    simp only [parseAsked, Option.some.injEq] at h
    exact h
  | some (u :: us), keys =>
    simp only [parseAsked] at h
    simp only [parse]
    split at h
    · contradiction
    · next hm =>
      rw [hA.1 _ _ hm]
      simp only [Option.some.injEq] at h
      exact h
    · next hm =>
      rw [hA.1 _ _ hm]
      simp only [Option.some.injEq] at h
      exact h
    · next hm =>
      rw [hA.1 _ _ hm]
      simp only [Option.some.injEq] at h
      exact h
    · next hm =>
      rw [hA.1 _ _ hm]
      simp only [Option.some.injEq] at h
      exact h
    · next x xs hm =>
      rw [hA.1 _ _ hm]
      simp only
      split at h
      · simp only [Option.some.injEq] at h
        exact h
      · next k ks =>
        exact walkAsked_sound P Q _ hA _ _ h

theorem keyTryAsked_total (v h k : List Nat) : keyTryAsked P.asks v h k = some (keyTry P v h k) := by
  simp only [keyTryAsked, keyTry, Params.asks]
  cases P.importOk (P.utf8 k) with
  | false => rfl
  | true =>
    simp only
    cases P.atob h with
    | none => rfl
    | some s =>
      simp only
      cases P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 v) <;> rfl

theorem walkAsked_total (c : List Nat) : ∀ ks, walkAsked P.asks c ks = some (walk P c ks)
  | [] => rfl
  | k :: ks => by
    unfold walkAsked walk
    rw [keyTryAsked_total P]
    cases keyTry P (splitAt c).1 (splitAt c).2 k with
    | some o => rfl
    | none => exact walkAsked_total c ks

theorem parseAsked_total : parseAsked P.asks header keys = some (parse P header keys) := by
  match header, keys with
  | none, _ => rfl
  | some [], _ => rfl
  | some (u :: us), keys =>
    simp only [parseAsked, parse, Params.asks]
    cases P.member (u :: us) with
    | raised => rfl
    | absent => rfl
    | other => rfl
    | text c =>
      match c, keys with
      | [], _ => rfl
      | x :: xs, [] => rfl
      | x :: xs, k :: ks =>
        simp only
        exact walkAsked_total P _ _

/-! ## The entry point -/

-- a helper for parseRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons p r ih =>
    obtain ⟨k', a'⟩ := p
    simp only [ask] at h
    split at h
    · next he =>
      simp only [Option.some.injEq] at h
      rw [he, h]
      exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih h)

theorem parseRun_sound (member : List (List Nat × Member)) (utf8 : List (List Nat × List Nat))
    (importOk : List (List Nat × Bool)) (atob : List (List Nat × Option (List Nat)))
    (verify : List ((List Nat × List Nat × List Nat) × Verdict)) (o : Outcome)
    (h : parseRun header keys member utf8 importOk atob verify = some o)
    (hC : Covers member utf8 importOk atob verify P) : parse P header keys = o := by
  obtain ⟨hm, hu, hi, ha, hv⟩ := hC
  refine parseAsked_sound P _ header keys o h ⟨?_, ?_, ?_, ?_, ?_⟩
  · exact fun x a e => hm x a (ask_mem _ _ _ e)
  · exact fun x a e => hu x a (ask_mem _ _ _ e)
  · exact fun x a e => hi x a (ask_mem _ _ _ e)
  · exact fun x a e => ha x a (ask_mem _ _ _ e)
  · exact fun kb s d a e => hv kb s d a (ask_mem verify (kb, s, d) a e)

/-! ## The named theorems -/

theorem unsigned_decodes (hd c : List Nat) (hne : hd ≠ []) (hm : P.member hd = Member.text c) (hc : c ≠ []) :
    parse P (some hd) [] = Outcome.decoded c :=
  Parses_parse (Parses.unsigned hd c hne hm hc)

theorem keyTry_decoded {v h k t : List Nat} (H : keyTry P v h k = some (Outcome.decoded t)) :
    v = t ∧ P.importOk (P.utf8 k) = true ∧ ∃ s, P.atob h = some s ∧
      P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 v) = Verdict.valid := by
  unfold keyTry at H
  dsimp only at H
  split at H
  · simp at H
  · next hi =>
    split at H
    · contradiction
    · next s ha =>
      split at H
      · next hv =>
        simp only [Option.some.injEq, Outcome.decoded.injEq] at H
        exact ⟨H, hi, s, ha, hv⟩
      · contradiction
      · contradiction

theorem walk_decoded (c t : List Nat) : ∀ ks, walk P c ks = Outcome.decoded t →
    ∃ k, k ∈ ks ∧ keyTry P (splitAt c).1 (splitAt c).2 k = some (Outcome.decoded t)
  | [], H => by simp [walk] at H
  | k :: ks, H => by
    unfold walk at H
    split at H
    · next o heq =>
      rw [H] at heq
      exact ⟨k, List.mem_cons_self, heq⟩
    · obtain ⟨k', hk', e⟩ := walk_decoded c t ks H
      exact ⟨k', List.mem_cons_of_mem _ hk', e⟩

theorem keyed_decoded_has_valid_key (hd t : List Nat) (hk : keys ≠ [])
    (h : parse P (some hd) keys = Outcome.decoded t) :
    ∃ c k h' s, P.member hd = Member.text c ∧ k ∈ keys ∧ IsSplit c t h' ∧ P.importOk (P.utf8 k) = true ∧
      P.atob h' = some s ∧ P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 t) = Verdict.valid := by
  match hd, keys, hk with
  | [], _, _ => simp [parse] at h
  | u :: us, [], hk => exact absurd rfl hk
  | u :: us, k :: ks, _ =>
    simp only [parse] at h
    split at h
    · simp at h
    · simp at h
    · simp at h
    · simp at h
    · next x xs hm =>
      obtain ⟨k', hk', e⟩ := walk_decoded P _ t _ h
      obtain ⟨hvt, hi, s, ha, hv⟩ := keyTry_decoded P e
      have hs := splitAt_isSplit (x :: xs)
      rw [hvt] at hs hv
      exact ⟨x :: xs, k', _, s, hm, hk', hs, hi, ha, hv⟩

theorem walk_later (c v h s k : List Nat) (ks : List (List Nat)) (hsp : splitAt c = (v, h))
    (ha : P.atob h = some s)
    (hi : P.importOk (P.utf8 k) = true)
    (hv : P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 v) = Verdict.valid) :
    ∀ pre : List (List Nat), (∀ k', k' ∈ pre → P.importOk (P.utf8 k') = true ∧
      P.verify (P.utf8 k') (s.map (· % 256)) (P.utf8 v) ≠ Verdict.valid) →
    walk P c (pre ++ k :: ks) = Outcome.decoded v
  | [], _ => by
    simp only [List.nil_append, walk, hsp, keyTry, hi, ha, hv]
  | k' :: pre, hpre => by
    have ⟨hi', hv'⟩ := hpre k' List.mem_cons_self
    have hn : keyTry P v h k' = none := by
      simp only [keyTry, hi', ha]
      revert hv'
      cases P.verify (P.utf8 k') (s.map (· % 256)) (P.utf8 v) <;> simp
    simp only [List.cons_append, walk, hsp, hn]
    exact walk_later c v h s k ks hsp ha hi hv pre (fun k'' e => hpre k'' (List.mem_cons_of_mem _ e))

theorem later_key_accepts (hd c k v h s : List Nat) (pre ks : List (List Nat)) (hne : hd ≠ [])
    (hm : P.member hd = Member.text c) (hc : c ≠ []) (hs : IsSplit c v h) (ha : P.atob h = some s)
    (hpre : ∀ k', k' ∈ pre → P.importOk (P.utf8 k') = true ∧
      P.verify (P.utf8 k') (s.map (· % 256)) (P.utf8 v) ≠ Verdict.valid)
    (hi : P.importOk (P.utf8 k) = true)
    (hv : P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 v) = Verdict.valid) :
    parse P (some hd) (pre ++ k :: ks) = Outcome.decoded v := by
  have hw := walk_later P c v h s k ks (splitAt_of_isSplit hs) ha hi hv pre hpre
  match hd, c, hne, hc with
  | [], _, hne, _ => exact absurd rfl hne
  | _, [], _, hc => exact absurd rfl hc
  | u :: us, x :: xs, _, _ =>
    cases e : pre ++ k :: ks with
    | nil => simp at e
    | cons k₀ ks₀ =>
      rw [e] at hw
      simp only [parse, hm]
      exact hw

theorem first_key_accepts (hd c k v h s : List Nat) (ks : List (List Nat)) (hne : hd ≠ [])
    (hm : P.member hd = Member.text c) (hc : c ≠ []) (hs : IsSplit c v h) (hi : P.importOk (P.utf8 k) = true)
    (ha : P.atob h = some s) (hv : P.verify (P.utf8 k) (s.map (· % 256)) (P.utf8 v) = Verdict.valid) :
    parse P (some hd) (k :: ks) = Outcome.decoded v :=
  later_key_accepts P hd c k v h s [] ks hne hm hc hs ha (fun _ e => absurd e List.not_mem_nil) hi hv

theorem walk_append (c : List Nat) (more : List (List Nat)) :
    ∀ ks, walk P c ks ≠ Outcome.resolvedNull → walk P c (ks ++ more) = walk P c ks
  | [], H => absurd rfl H
  | k :: ks, H => by
    simp only [List.cons_append, walk] at H ⊢
    split
    · rfl
    · next heq =>
      rw [heq] at H
      exact walk_append c more ks H

theorem append_keys (more : List (List Nat)) (hk : keys ≠ []) (h : parse P header keys ≠ Outcome.resolvedNull) :
    parse P header (keys ++ more) = parse P header keys := by
  match header, keys, hk with
  | none, _, _ => exact absurd rfl h
  | some [], _, _ => exact absurd rfl h
  | _, [], hk => exact absurd rfl hk
  | some (u :: us), k :: ks, _ =>
    simp only [parse, List.cons_append] at h ⊢
    split
    · rfl
    · rfl
    · rfl
    · rfl
    · next x xs hm =>
      rw [hm] at h
      simp only at h ⊢
      rw [← List.cons_append]
      exact walk_append P _ more (k :: ks) h

/-- Stretch: with an empty key list the asked program reads the cookie package's parse alone. -/
theorem unsigned_asks_member_only (Q' : Asks) (hq : Q'.member = Q.member) :
    parseAsked Q' header [] = parseAsked Q header [] := by
  match header with
  | none => rfl
  | some [] => rfl
  | some (u :: us) =>
    simp only [parseAsked, hq]

end Assure.ReactRouterCookieParse
