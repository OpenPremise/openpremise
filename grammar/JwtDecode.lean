/-
M-JWT-DECODE: jwt-decode 4.0.0, `jwtDecode` of `build/cjs/index.js` with its helpers `base64UrlDecode` and
`b64DecodeUnicode`: the outcome of a call, a returned value or the error it throws.

A text is a list of naturals, its UTF-16 code units. The three functions of the platform the cited lines hand a
decision to (the base64 decoder, the percent decoder, the JSON parser) are the fields of `Params`. `JwtDecodes` is
written from the statement's clauses; `jwtDecode` is written from the source's control flow; `jwtDecode_iff` joins
them. `jwtDecodeAsked` is the program over answers that may be absent, and `jwtDecodeRun` the entry point over tables.
-/

namespace Assure.JwtDecode

/-- The first argument by its kind. -/
inductive Arg where
  | str (units : List Nat)   -- a primitive string, as its UTF-16 code units
  | other                    -- a value whose typeof is not string
  deriving Repr, DecidableEq

/-- The second argument by what lines 42-43 read of it. -/
inductive Opts where
  | falsy        -- left out, or another value that counts as false: replaced by an empty object
  | headerTrue   -- a value whose member header, own or inherited, is exactly true
  | otherwise    -- a value that counts as true and whose member header is not exactly true
  deriving Repr, DecidableEq

/-- What the platform's base64 decoder did on one text. -/
inductive Dec where
  | ok (s : List Nat)        -- it returned this text
  | raised (msg : List Nat)  -- it raised, with this message
  deriving Repr, DecidableEq

/-- What the platform's JSON parser did on one text. -/
inductive Parse where
  | ok (written : List Nat)  -- it returned a value, written as the run writes it
  | raised (msg : List Nat)  -- it raised, with this message
  deriving Repr, DecidableEq

structure Params where
  atob  : List Nat → Dec                -- the base64 decoder
  uri   : List Nat → Option (List Nat)  -- the percent decoder; none when it raised
  parse : List Nat → Parse              -- the JSON parser

structure Asks where
  atob  : List Nat → Option Dec
  uri   : List Nat → Option (Option (List Nat))
  parse : List Nat → Option Parse

inductive Outcome where
  | notString                                    -- clause 1
  | missingPart (part : Nat)                     -- clause 3
  | invalidBase64 (part : Nat) (detail : List Nat)  -- clauses 5 and 7
  | invalidJson (part : Nat) (detail : List Nat)    -- clause 9
  | returned (written : List Nat)                -- clause 10
  deriving Repr, DecidableEq

/-- Clause 5: the message of the error thrown at line 29, as code units. -/
def lengthMsg : List Nat :=
  [98, 97, 115, 101, 54, 52, 32, 115, 116, 114, 105, 110, 103, 32, 105, 115, 32, 110, 111, 116, 32, 111, 102, 32,
   116, 104, 101, 32, 99, 111, 114, 114, 101, 99, 116, 32, 108, 101, 110, 103, 116, 104]

/-- Clause 8: one hexadecimal digit, upper case, as a code unit. -/
def hexDigit (d : Nat) : Nat := if d < 10 then 48 + d else 55 + d

/-- Clause 8: the hexadecimal digits of n in front of acc; the fuel is n + 1 at the one call. -/
def hexAux : Nat → Nat → List Nat → List Nat
  | 0, _, acc => acc
  | fuel + 1, n, acc =>
    if n / 16 = 0 then hexDigit (n % 16) :: acc else hexAux fuel (n / 16) (hexDigit (n % 16) :: acc)

/-- Clause 8: the upper-case hexadecimal text of a code unit, with a zero in front when it has one digit. -/
def hexUnits (c : Nat) : List Nat :=
  match hexAux (c + 1) c [] with
  | [d] => [48, d]
  | ds => ds

/-- Clause 8: the text lines 9-15 hand the percent decoder: every unit but the four line terminators becomes a
    percent sign and its hexadecimal text; a unit 10, 13, 8232 or 8233 stays as it is. -/
def percentOf : List Nat → List Nat
  | [] => []
  | c :: r => (if c = 10 ∨ c = 13 ∨ c = 8232 ∨ c = 8233 then [c] else 37 :: hexUnits c) ++ percentOf r

/-! ## The program, from the source's control flow (lines 8-61) -/

/-- Line 44: `split` at the dot, code unit 46, into the pieces between the dots, by structural recursion. -/
def splitDot : List Nat → List (List Nat)
  | [] => [[]]
  | c :: r =>
    if c = 46 then [] :: splitDot r
    else
      match splitDot r with
      | [] => [[c]]
      | p :: ps => (c :: p) :: ps

/-- Line 43: the index of the part. -/
def partIndex (o : Opts) : Nat :=
  match o with
  | Opts.headerTrue => 0
  | _ => 1

/-- Line 18: the two replacements. -/
def urlReplace (part : List Nat) : List Nat :=
  part.map (fun c => if c = 45 then 43 else if c = 95 then 47 else c)

/-- Lines 19-30: the length test and the padding; none where line 29 throws. -/
def padOut (out : List Nat) : Option (List Nat) :=
  match out.length % 4 with
  | 0 => some out
  | 2 => some (out ++ [61, 61])
  | 3 => some (out ++ [61])
  | _ => none

/-- Lines 31-36 with lines 8-16: the decoder at line 9, the percent decoder on the text built from its answer, and
    the decoder asked again at line 35 where either raised. -/
def decodeStep (P : Params) (out : List Nat) : Dec :=
  match P.atob out with
  | Dec.ok s =>
    match P.uri (percentOf s) with
    | some d => Dec.ok d
    | none => P.atob out
  | Dec.raised _ => P.atob out

/-- Lines 38-61: the call. -/
def jwtDecode (P : Params) (a : Arg) (o : Opts) : Outcome :=
  match a with
  | Arg.other => Outcome.notString
  | Arg.str u =>
    match (splitDot u)[partIndex o]? with
    | none => Outcome.missingPart (partIndex o + 1)
    | some part =>
      match padOut (urlReplace part) with
      | none => Outcome.invalidBase64 (partIndex o + 1) lengthMsg
      | some out =>
        match decodeStep P out with
        | Dec.raised m => Outcome.invalidBase64 (partIndex o + 1) m
        | Dec.ok d =>
          match P.parse d with
          | Parse.raised m => Outcome.invalidJson (partIndex o + 1) m
          | Parse.ok w => Outcome.returned w

/-! ## The Prop, from the statement's clauses -/

/-- Clauses 2 and 3: the part the call selects, with its number. -/
inductive SelectedPart (u : List Nat) : Opts → Nat → List Nat → Prop where
  /-- Clauses 2 and 3: the member header exactly true gives the index 0, part number 1, the units before the first
      dot. -/
  | header : SelectedPart u Opts.headerTrue 1 (u.takeWhile (· != 46))
  /-- Clauses 2 and 3: otherwise the index 1, part number 2: the text is x, a dot, then y, with no dot in x, and the
      part is the units of y before its first dot. -/
  | payload (o : Opts) (x y : List Nat) : o ≠ Opts.headerTrue → 46 ∉ x → u = x ++ 46 :: y →
      SelectedPart u o 2 (y.takeWhile (· != 46))

/-- Clause 6: the padding of the replaced text by its remainder on division by 4. -/
inductive Padded (r : List Nat) : List Nat → Prop where
  /-- Clause 6: remainder 0, nothing added. -/
  | zero : r.length % 4 = 0 → Padded r r
  /-- Clause 6: remainder 2, two signs = added. -/
  | two : r.length % 4 = 2 → Padded r (r ++ [61, 61])
  /-- Clause 6: remainder 3, one sign = added. -/
  | three : r.length % 4 = 3 → Padded r (r ++ [61])

/-- Clause 8: the decoded text, where the base64 decoder returned on the padded text. -/
inductive Decoded (P : Params) (t : List Nat) : List Nat → Prop where
  /-- Clause 8: the percent decoder returned on the percent text of the decoder's answer. -/
  | percent (s d : List Nat) : P.atob t = Dec.ok s → P.uri (percentOf s) = some d → Decoded P t d
  /-- Clause 8: the percent decoder raised, and the decoder's answer to the same question is the decoded text. -/
  | fallback (s : List Nat) : P.atob t = Dec.ok s → P.uri (percentOf s) = none → Decoded P t s

/-- The outcome of a call, one case per exit, each with its own test and the passing of every earlier test. -/
inductive JwtDecodes (P : Params) : Arg → Opts → Outcome → Prop where
  /-- Clause 1: the first argument is not a string. -/
  | notString (o : Opts) : JwtDecodes P Arg.other o Outcome.notString
  /-- Clauses 2 and 3: the index 1 and no dot in the text: part number 2 is missing. -/
  | missing (u : List Nat) (o : Opts) : o ≠ Opts.headerTrue → 46 ∉ u →
      JwtDecodes P (Arg.str u) o (Outcome.missingPart 2)
  /-- Clauses 4 and 5: the replaced part leaves remainder 1, and the length message is the detail. -/
  | badLength (u : List Nat) (o : Opts) (n : Nat) (part : List Nat) : SelectedPart u o n part →
      (part.map (fun c => if c = 45 then 43 else if c = 95 then 47 else c)).length % 4 = 1 →
      JwtDecodes P (Arg.str u) o (Outcome.invalidBase64 n lengthMsg)
  /-- Clauses 4, 6 and 7: the base64 decoder raises on the padded text. -/
  | badBase64 (u : List Nat) (o : Opts) (n : Nat) (part t m : List Nat) : SelectedPart u o n part →
      Padded (part.map (fun c => if c = 45 then 43 else if c = 95 then 47 else c)) t →
      P.atob t = Dec.raised m →
      JwtDecodes P (Arg.str u) o (Outcome.invalidBase64 n m)
  /-- Clauses 4, 6, 8 and 9: the decoding returns and the JSON parser raises. -/
  | badJson (u : List Nat) (o : Opts) (n : Nat) (part t d m : List Nat) : SelectedPart u o n part →
      Padded (part.map (fun c => if c = 45 then 43 else if c = 95 then 47 else c)) t →
      Decoded P t d → P.parse d = Parse.raised m →
      JwtDecodes P (Arg.str u) o (Outcome.invalidJson n m)
  /-- Clauses 4, 6, 8 and 10: the decoding returns and the JSON parser's value is returned unchanged. -/
  | returned (u : List Nat) (o : Opts) (n : Nat) (part t d w : List Nat) : SelectedPart u o n part →
      Padded (part.map (fun c => if c = 45 then 43 else if c = 95 then 47 else c)) t →
      Decoded P t d → P.parse d = Parse.ok w →
      JwtDecodes P (Arg.str u) o (Outcome.returned w)

/-! ## The program over answers that may be absent, the tables, the entry point and the domain -/

/-- Lines 31-36 over answers that may be absent, asking in the program's order. -/
def decodeAsked (Q : Asks) (out : List Nat) : Option Dec :=
  match Q.atob out with
  | none => none
  | some (Dec.ok s) =>
    match Q.uri (percentOf s) with
    | none => none
    | some (some d) => some (Dec.ok d)
    | some none => Q.atob out
  | some (Dec.raised _) => Q.atob out

/-- The program over answers that may be absent. -/
def jwtDecodeAsked (Q : Asks) (a : Arg) (o : Opts) : Option Outcome :=
  match a with
  | Arg.other => some Outcome.notString
  | Arg.str u =>
    match (splitDot u)[partIndex o]? with
    | none => some (Outcome.missingPart (partIndex o + 1))
    | some part =>
      match padOut (urlReplace part) with
      | none => some (Outcome.invalidBase64 (partIndex o + 1) lengthMsg)
      | some out =>
        match decodeAsked Q out with
        | none => none
        | some (Dec.raised m) => some (Outcome.invalidBase64 (partIndex o + 1) m)
        | some (Dec.ok d) =>
          match Q.parse d with
          | none => none
          | some (Parse.raised m) => some (Outcome.invalidJson (partIndex o + 1) m)
          | some (Parse.ok w) => some (Outcome.returned w)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ t r, Q.atob t = some r → P.atob t = r) ∧ (∀ t r, Q.uri t = some r → P.uri t = r) ∧
  (∀ t r, Q.parse t = some r → P.parse t = r)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { atob := fun t => some (P.atob t), uri := fun t => some (P.uri t), parse := fun t => some (P.parse t) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def jwtDecodeRun (a : Arg) (o : Opts) (atob : List (List Nat × Dec)) (uri : List (List Nat × Option (List Nat)))
    (parse : List (List Nat × Parse)) : Option Outcome :=
  jwtDecodeAsked { atob := ask atob, uri := ask uri, parse := ask parse } a o

/-- P gives each row's answer. -/
def Covers (atob : List (List Nat × Dec)) (uri : List (List Nat × Option (List Nat)))
    (parse : List (List Nat × Parse)) (P : Params) : Prop :=
  (∀ t r, (t, r) ∈ atob → P.atob t = r) ∧ (∀ t r, (t, r) ∈ uri → P.uri t = r) ∧
  (∀ t r, (t, r) ∈ parse → P.parse t = r)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A string first argument has at most 4096 code units, each below 65536. A first
    argument that is not a string, and the second argument, are not bounded. -/
def inDomain (a : Arg) (_o : Opts) : Bool :=
  match a with
  | Arg.str u => decide (u.length ≤ 4096) && u.all (fun c => decide (c < 65536))
  | Arg.other => true

/-! ## Lemmas about the split, the padding and the decoding -/

theorem splitDot_head (u : List Nat) : (splitDot u)[0]? = some (u.takeWhile (· != 46)) := by
  induction u with
  | nil => rfl
  | cons c r ih =>
    by_cases hc : c = 46
    · subst hc; simp [splitDot]
    · have hb : (c != 46) = true := by simp [hc]
      cases h : splitDot r with
      | nil => rw [h] at ih; simp at ih
      | cons p ps =>
        rw [h] at ih
        simp at ih
        simp [splitDot, hc, h, hb, ih]

theorem splitDot_nodot (u : List Nat) (h : 46 ∉ u) : splitDot u = [u] := by
  induction u with
  | nil => rfl
  | cons c r ih =>
    have hc : c ≠ 46 := fun e => h (e ▸ List.mem_cons_self)
    have hr : 46 ∉ r := fun e => h (List.mem_cons_of_mem _ e)
    simp [splitDot, hc, ih hr]

theorem splitDot_append (x y : List Nat) (hx : 46 ∉ x) : splitDot (x ++ 46 :: y) = x :: splitDot y := by
  induction x with
  | nil => simp [splitDot]
  | cons c r ih =>
    have hc : c ≠ 46 := fun e => hx (e ▸ List.mem_cons_self)
    have hr : 46 ∉ r := fun e => hx (List.mem_cons_of_mem _ e)
    simp [splitDot, hc, ih hr]

theorem dot_split (u : List Nat) (h : 46 ∈ u) : ∃ x y, 46 ∉ x ∧ u = x ++ 46 :: y := by
  induction u with
  | nil => simp at h
  | cons c r ih =>
    by_cases hc : c = 46
    · exact ⟨[], r, by simp, by simp [hc]⟩
    · have hr : 46 ∈ r := by
        rcases List.mem_cons.1 h with e | e
        · exact absurd e.symm hc
        · exact e
      obtain ⟨x, y, hx, rfl⟩ := ih hr
      refine ⟨c :: x, y, ?_, by simp⟩
      intro e
      rcases List.mem_cons.1 e with e | e
      · exact hc e.symm
      · exact hx e

theorem select_some (u : List Nat) (o : Opts) (p : List Nat) (h : (splitDot u)[partIndex o]? = some p) :
    SelectedPart u o (partIndex o + 1) p := by
  cases o with
  | headerTrue =>
    simp only [partIndex] at h ⊢
    rw [splitDot_head] at h
    cases h
    exact SelectedPart.header
  | falsy | otherwise =>
    simp only [partIndex] at h ⊢
    by_cases hd : 46 ∈ u
    · obtain ⟨x, y, hx, rfl⟩ := dot_split u hd
      rw [splitDot_append x y hx] at h
      simp only [List.getElem?_cons_succ] at h
      rw [splitDot_head] at h
      cases h
      exact SelectedPart.payload _ x y (by simp) hx rfl
    · rw [splitDot_nodot u hd] at h
      simp at h

theorem select_none (u : List Nat) (o : Opts) (h : (splitDot u)[partIndex o]? = none) :
    o ≠ Opts.headerTrue ∧ 46 ∉ u := by
  cases o with
  | headerTrue =>
    simp only [partIndex] at h
    rw [splitDot_head] at h
    simp at h
  | falsy | otherwise =>
    refine ⟨by simp, ?_⟩
    intro hd
    obtain ⟨x, y, hx, rfl⟩ := dot_split u hd
    simp only [partIndex] at h
    rw [splitDot_append x y hx] at h
    simp only [List.getElem?_cons_succ] at h
    rw [splitDot_head] at h
    simp at h

theorem selected_spec (u : List Nat) (o : Opts) (n : Nat) (p : List Nat) (h : SelectedPart u o n p) :
    n = partIndex o + 1 ∧ (splitDot u)[partIndex o]? = some p := by
  cases h with
  | header => exact ⟨rfl, splitDot_head u⟩
  | payload _ x y ho hx hu =>
    subst hu
    have hi : partIndex o = 1 := by cases o <;> simp_all [partIndex]
    rw [hi, splitDot_append x y hx]
    exact ⟨rfl, by simp only [List.getElem?_cons_succ]; exact splitDot_head y⟩

theorem missing_spec (u : List Nat) (o : Opts) (ho : o ≠ Opts.headerTrue) (hu : 46 ∉ u) :
    partIndex o = 1 ∧ (splitDot u)[partIndex o]? = none := by
  have hi : partIndex o = 1 := by cases o <;> simp_all [partIndex]
  rw [hi, splitDot_nodot u hu]
  exact ⟨rfl, rfl⟩

theorem padOut_none (r : List Nat) : padOut r = none ↔ r.length % 4 = 1 := by
  have hb : r.length % 4 < 4 := Nat.mod_lt _ (by decide)
  unfold padOut
  generalize r.length % 4 = m at hb ⊢
  match m, hb with
  | 0, _ => simp
  | 1, _ => simp
  | 2, _ => simp
  | 3, _ => simp

theorem padOut_some (r t : List Nat) : padOut r = some t ↔ Padded r t := by
  have hb : r.length % 4 < 4 := Nat.mod_lt _ (by decide)
  constructor
  · intro h
    unfold padOut at h
    generalize hm : r.length % 4 = m at hb h
    match m, hb with
    | 0, _ => cases h; exact Padded.zero hm
    | 1, _ => simp at h
    | 2, _ => cases h; exact Padded.two hm
    | 3, _ => cases h; exact Padded.three hm
  · intro h
    cases h with
    | zero hm => simp [padOut, hm]
    | two hm => simp [padOut, hm]
    | three hm => simp [padOut, hm]

theorem decodeStep_ok (P : Params) (t d : List Nat) : decodeStep P t = Dec.ok d ↔ Decoded P t d := by
  constructor
  · intro h
    cases ha : P.atob t with
    | raised m => simp [decodeStep, ha] at h
    | ok s =>
      cases hu : P.uri (percentOf s) with
      | some e =>
        simp only [decodeStep, ha, hu, Dec.ok.injEq] at h
        subst h
        exact Decoded.percent s e ha hu
      | none =>
        simp only [decodeStep, ha, hu, Dec.ok.injEq] at h
        subst h
        exact Decoded.fallback s ha hu
  · intro h
    cases h with
    | percent s d ha hu => simp [decodeStep, ha, hu]
    | fallback s ha hu => simp [decodeStep, ha, hu]

theorem decodeStep_raised (P : Params) (t m : List Nat) : decodeStep P t = Dec.raised m ↔ P.atob t = Dec.raised m := by
  cases ha : P.atob t with
  | raised m' => simp [decodeStep, ha]
  | ok s =>
    cases hu : P.uri (percentOf s) with
    | some e => simp [decodeStep, ha, hu]
    | none => simp [decodeStep, ha, hu]

/-! ## The join -/

theorem jwtDecodes_of (P : Params) (a : Arg) (o : Opts) : JwtDecodes P a o (jwtDecode P a o) := by
  cases a with
  | other => exact JwtDecodes.notString o
  | str u =>
    cases hs : (splitDot u)[partIndex o]? with
    | none =>
      obtain ⟨ho, hu⟩ := select_none u o hs
      simp only [jwtDecode, hs]
      rw [(missing_spec u o ho hu).1]
      exact JwtDecodes.missing u o ho hu
    | some part =>
      have hsel := select_some u o part hs
      cases hp : padOut (urlReplace part) with
      | none =>
        simp only [jwtDecode, hs, hp]
        exact JwtDecodes.badLength u o _ part hsel ((padOut_none _).1 hp)
      | some out =>
        have hpad := (padOut_some _ _).1 hp
        cases hd : decodeStep P out with
        | raised m =>
          simp only [jwtDecode, hs, hp, hd]
          exact JwtDecodes.badBase64 u o _ part out m hsel hpad ((decodeStep_raised P out m).1 hd)
        | ok d =>
          have hdec := (decodeStep_ok P out d).1 hd
          cases hq : P.parse d with
          | raised m =>
            simp only [jwtDecode, hs, hp, hd, hq]
            exact JwtDecodes.badJson u o _ part out d m hsel hpad hdec hq
          | ok w =>
            simp only [jwtDecode, hs, hp, hd, hq]
            exact JwtDecodes.returned u o _ part out d w hsel hpad hdec hq

theorem jwtDecode_of (P : Params) (a : Arg) (o : Opts) (r : Outcome) (h : JwtDecodes P a o r) :
    jwtDecode P a o = r := by
  cases h with
  | notString => rfl
  | missing u o ho hu =>
    obtain ⟨hi, hs⟩ := missing_spec u o ho hu
    simp only [jwtDecode]
    rw [hs, hi]
  | badLength u o n part hsel hl =>
    obtain ⟨hn, hs⟩ := selected_spec u o n part hsel
    have hp : padOut (urlReplace part) = none := (padOut_none _).2 hl
    simp only [jwtDecode, hs, hp, hn]
  | badBase64 u o n part t m hsel hpad ha =>
    obtain ⟨hn, hs⟩ := selected_spec u o n part hsel
    have hp : padOut (urlReplace part) = some t := (padOut_some _ _).2 hpad
    have hd := (decodeStep_raised P t m).2 ha
    simp only [jwtDecode, hs, hp, hd, hn]
  | badJson u o n part t d m hsel hpad hdec hq =>
    obtain ⟨hn, hs⟩ := selected_spec u o n part hsel
    have hp : padOut (urlReplace part) = some t := (padOut_some _ _).2 hpad
    have hd := (decodeStep_ok P t d).2 hdec
    simp only [jwtDecode, hs, hp, hd, hq, hn]
  | returned u o n part t d w hsel hpad hdec hq =>
    obtain ⟨hn, hs⟩ := selected_spec u o n part hsel
    have hp : padOut (urlReplace part) = some t := (padOut_some _ _).2 hpad
    have hd := (decodeStep_ok P t d).2 hdec
    simp only [jwtDecode, hs, hp, hd, hq]

variable (P : Params) (Q : Asks) (a : Arg) (o : Opts)

theorem jwtDecode_iff (r : Outcome) : jwtDecode P a o = r ↔ JwtDecodes P a o r := by
  constructor
  · intro h
    subst h
    exact jwtDecodes_of P a o
  · exact jwtDecode_of P a o r

/-! ## The program over answers that may be absent, tied to the program -/

theorem decodeAsked_sound (out : List Nat) (r : Dec) (h : decodeAsked Q out = some r) (hA : Agrees Q P) :
    decodeStep P out = r := by
  cases hq : Q.atob out with
  | none => simp [decodeAsked, hq] at h
  | some x =>
    have hp := hA.1 _ _ hq
    cases x with
    | raised m =>
      simp only [decodeAsked, hq, Option.some.injEq] at h
      subst h
      simp [decodeStep, hp]
    | ok s =>
      cases hu : Q.uri (percentOf s) with
      | none => simp [decodeAsked, hq, hu] at h
      | some y =>
        have hu' := hA.2.1 _ _ hu
        cases y with
        | none =>
          simp only [decodeAsked, hq, hu, Option.some.injEq] at h
          subst h
          simp [decodeStep, hp, hu']
        | some d =>
          simp only [decodeAsked, hq, hu, Option.some.injEq] at h
          subst h
          simp [decodeStep, hp, hu']

theorem jwtDecodeAsked_sound (r : Outcome) (h : jwtDecodeAsked Q a o = some r) (hA : Agrees Q P) :
    jwtDecode P a o = r := by
  cases a with
  | other => exact Option.some.inj h
  | str u =>
    cases hs : (splitDot u)[partIndex o]? with
    | none =>
      simp only [jwtDecodeAsked, hs, Option.some.injEq] at h
      simp only [jwtDecode, hs]
      exact h
    | some part =>
      cases hp : padOut (urlReplace part) with
      | none =>
        simp only [jwtDecodeAsked, hs, hp, Option.some.injEq] at h
        simp only [jwtDecode, hs, hp]
        exact h
      | some out =>
        cases hd : decodeAsked Q out with
        | none => simp [jwtDecodeAsked, hs, hp, hd] at h
        | some x =>
          have hd' := decodeAsked_sound P Q out x hd hA
          cases x with
          | raised m =>
            simp only [jwtDecodeAsked, hs, hp, hd, Option.some.injEq] at h
            simp only [jwtDecode, hs, hp, hd']
            exact h
          | ok d =>
            cases hq : Q.parse d with
            | none => simp [jwtDecodeAsked, hs, hp, hd, hq] at h
            | some y =>
              have hq' := hA.2.2 _ _ hq
              cases y with
              | raised m =>
                simp only [jwtDecodeAsked, hs, hp, hd, hq, Option.some.injEq] at h
                simp only [jwtDecode, hs, hp, hd', hq']
                exact h
              | ok w =>
                simp only [jwtDecodeAsked, hs, hp, hd, hq, Option.some.injEq] at h
                simp only [jwtDecode, hs, hp, hd', hq']
                exact h

theorem decodeAsked_total (out : List Nat) : decodeAsked P.asks out = some (decodeStep P out) := by
  unfold decodeAsked decodeStep
  simp only [Params.asks]
  cases ha : P.atob out with
  | raised m => simp
  | ok s =>
    cases hu : P.uri (percentOf s) with
    | some d => simp [hu]
    | none => simp [hu]

theorem jwtDecodeAsked_total : jwtDecodeAsked P.asks a o = some (jwtDecode P a o) := by
  cases a with
  | other => rfl
  | str u =>
    cases hs : (splitDot u)[partIndex o]? with
    | none => simp only [jwtDecodeAsked, jwtDecode, hs]
    | some part =>
      cases hp : padOut (urlReplace part) with
      | none => simp only [jwtDecodeAsked, jwtDecode, hs, hp]
      | some out =>
        have hd := decodeAsked_total P out
        cases hd' : decodeStep P out with
        | raised m =>
          rw [hd'] at hd
          simp only [jwtDecodeAsked, jwtDecode, hs, hp, hd, hd']
        | ok d =>
          rw [hd'] at hd
          cases hq : P.parse d with
          | raised m =>
            simp only [jwtDecodeAsked, jwtDecode, hs, hp, hd, hd']
            simp only [Params.asks, hq]
          | ok w =>
            simp only [jwtDecodeAsked, jwtDecode, hs, hp, hd, hd']
            simp only [Params.asks, hq]

/-! ## The entry point, tied to the program -/

-- a helper for jwtDecodeRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', b⟩ := row
    simp only [ask] at h
    by_cases hk : k' = k
    · subst hk
      simp only [ite_true, Option.some.injEq] at h
      subst h
      exact List.mem_cons_self
    · simp only [hk, ite_false] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem jwtDecodeRun_sound (atob : List (List Nat × Dec)) (uri : List (List Nat × Option (List Nat)))
    (parse : List (List Nat × Parse)) (r : Outcome) (h : jwtDecodeRun a o atob uri parse = some r)
    (hC : Covers atob uri parse P) : jwtDecode P a o = r := by
  refine jwtDecodeAsked_sound P _ a o r h ⟨?_, ?_, ?_⟩
  · intro t x hx; exact hC.1 t x (ask_mem _ _ _ hx)
  · intro t x hx; exact hC.2.1 t x (ask_mem _ _ _ hx)
  · intro t x hx; exact hC.2.2 t x (ask_mem _ _ _ hx)

/-! ## The named theorems -/

theorem notString_iff : jwtDecode P a o = Outcome.notString ↔ a = Arg.other := by
  constructor
  · intro h
    cases (jwtDecode_iff P a o _).1 h
    rfl
  · intro h
    subst h
    rfl

theorem missingPart_iff (n : Nat) :
    jwtDecode P a o = Outcome.missingPart n ↔
    n = 2 ∧ o ≠ Opts.headerTrue ∧ ∃ u, a = Arg.str u ∧ 46 ∉ u := by
  constructor
  · intro h
    cases (jwtDecode_iff P a o _).1 h with
    | missing u o ho hu => exact ⟨rfl, ho, u, rfl, hu⟩
  · intro h
    obtain ⟨hn, ho, u, ha, hu⟩ := h
    subst hn ha
    exact (jwtDecode_iff P _ o _).2 (JwtDecodes.missing u o ho hu)

theorem returned_parsed (w : List Nat) (h : jwtDecode P a o = Outcome.returned w) :
    ∃ d, P.parse d = Parse.ok w := by
  cases (jwtDecode_iff P a o _).1 h with
  | returned u o n part t d w hsel hpad hdec hq => exact ⟨d, hq⟩

/-- The call on a string reads the text only through the piece at the index. -/
theorem jwtDecode_piece (u u' : List Nat) (h : (splitDot u)[partIndex o]? = (splitDot u')[partIndex o]?) :
    jwtDecode P (Arg.str u) o = jwtDecode P (Arg.str u') o := by
  simp only [jwtDecode, h]

-- stretch
theorem rest_ignored (x y c c' : List Nat) (hx : 46 ∉ x) (hy : 46 ∉ y) :
    jwtDecode P (Arg.str (x ++ 46 :: y ++ 46 :: c)) o = jwtDecode P (Arg.str (x ++ 46 :: y ++ 46 :: c')) o := by
  apply jwtDecode_piece
  have e1 : x ++ 46 :: y ++ 46 :: c = x ++ 46 :: (y ++ 46 :: c) := by simp
  have e2 : x ++ 46 :: y ++ 46 :: c' = x ++ 46 :: (y ++ 46 :: c') := by simp
  rw [e1, e2, splitDot_append x _ hx, splitDot_append x _ hx, splitDot_append y _ hy, splitDot_append y _ hy]
  cases o <;> rfl

-- stretch
theorem part_only (u u' : List Nat)
    (h : (o = Opts.headerTrue ∧ u.takeWhile (· != 46) = u'.takeWhile (· != 46)) ∨
      (o ≠ Opts.headerTrue ∧ ∃ x y x' y', 46 ∉ x ∧ 46 ∉ x' ∧ u = x ++ 46 :: y ∧ u' = x' ++ 46 :: y' ∧
        y.takeWhile (· != 46) = y'.takeWhile (· != 46))) :
    jwtDecode P (Arg.str u) o = jwtDecode P (Arg.str u') o := by
  apply jwtDecode_piece
  rcases h with ⟨ho, ht⟩ | ⟨ho, x, y, x', y', hx, hx', hu, hu', ht⟩
  · subst ho
    simp only [partIndex]
    rw [splitDot_head, splitDot_head, ht]
  · have hi : partIndex o = 1 := by cases o <;> simp_all [partIndex]
    rw [hi, hu, hu', splitDot_append x y hx, splitDot_append x' y' hx']
    simp only [List.getElem?_cons_succ]
    rw [splitDot_head, splitDot_head, ht]

end Assure.JwtDecode
