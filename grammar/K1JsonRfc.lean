import grammar.K1JsonExact

/-! An RFC 8259 grammar for the JSON model, stated from the RFC and independent of the reader.

`Rfc8259Text cs` is RFC 8259 (December 2017) §2 `JSON-text = ws value ws` over a list of characters, with §2 `ws`,
§3 values and the three literals, §4 objects, §5 arrays, §6 numbers (with fraction and exponent) and §7 strings (the
unescaped range `%x20-21 / %x23-5B / %x5D-10FFFF`, the short escapes and `\uXXXX`). It is built from the RFC's ABNF
alone: nothing here calls the reader's `strBody`, `number`, `literal`, `ws` or `hexVal`. Each derivation also yields
a `Tree` (the parse tree: a number's parts, a string's UTF-16 units, an array's elements, an object's members), and
`Restrictions md cs` is K1's narrowing of the RFC stated over that tree: no fraction or exponent (json.rs refuses a
float), at most 4300 digits, no lone surrogate escape (§7 allows one; json.rs refuses it), every value at most
MAX_DEPTH deep and every container below the mode's nesting limit, and in the unique mode distinct keys in every
object (§4 says names SHOULD be unique; `parse_unique` makes it MUST).

The refinement step `reader = RFC 8259 grammar ∩ Restrictions` is `RefinementGoal`, stated and open; the theorems
below discharge its leaves over all inputs, in both directions (whitespace `ws_split`/`ws_append`/`ws_eq_nil_iff`,
literals `literal_ok_iff`, numbers `number_ok_rfc`/`number_of_rfc`, strings `strBody_ok_rfc`/`strBody_of_rfc`, every
non-container value `scalar_ok_rfc`/`scalar_of_rfc`) and
relate the `intDigits` refusal to the restriction that fails (`number_intDigits_rfc`). -/

namespace Assure.K1Json.Rfc

/-- RFC 8259 §2: `ws = *( %x20 / %x09 / %x0A / %x0D )`. -/
def WsChar (c : Char) : Prop := c = ' ' ∨ c = '\t' ∨ c = '\n' ∨ c = '\r'

/-- RFC 8259 §2 `ws`: a run of the four whitespace characters. -/
inductive WsRun : List Char → Prop
  | nil : WsRun []
  | cons {c : Char} {w : List Char} : WsChar c → WsRun w → WsRun (c :: w)

/-- RFC 8259 §6 `DIGIT` (RFC 5234 B.1: `%x30-39`). -/
def Dig (c : Char) : Prop := '0' ≤ c ∧ c ≤ '9'

/-- RFC 8259 §6 `digit1-9 = %x31-39`. -/
def Dig19 (c : Char) : Prop := '1' ≤ c ∧ c ≤ '9'

/-- RFC 8259 §6 `1*DIGIT` and `*DIGIT`: a list of digits. -/
def Digits (ds : List Char) : Prop := ∀ c ∈ ds, Dig c

/-- RFC 8259 §6 `int = zero / ( digit1-9 *DIGIT )`. -/
inductive IntPart : List Char → Prop
  | zero : IntPart ['0']
  | lead {c : Char} {ds : List Char} : Dig19 c → Digits ds → IntPart (c :: ds)

/-- RFC 8259 §6 `frac = decimal-point 1*DIGIT`, optional: `[]` or `.` and at least one digit. -/
inductive FracPart : List Char → Prop
  | none : FracPart []
  | some {ds : List Char} : ds ≠ [] → Digits ds → FracPart ('.' :: ds)

/-- RFC 8259 §6 `exp = e [ minus / plus ] 1*DIGIT`, optional. -/
inductive ExpPart : List Char → Prop
  | none : ExpPart []
  | some {e : Char} {s ds : List Char} : (e = 'e' ∨ e = 'E') → (s = [] ∨ s = ['-'] ∨ s = ['+']) → ds ≠ [] →
      Digits ds → ExpPart (e :: (s ++ ds))

/-- RFC 8259 §6 `number = [ minus ] int [ frac ] [ exp ]`, with its sign, integer digits, fraction and exponent. -/
inductive Num : List Char → Bool → List Char → List Char → List Char → Prop
  | mk {neg : Bool} {i f e : List Char} : IntPart i → FracPart f → ExpPart e →
      Num ((if neg then ['-'] else []) ++ i ++ f ++ e) neg i f e

/-- RFC 8259 §7 `HEXDIG` (RFC 5234 B.1, case-insensitive), with its value. -/
def hexDigitValue (c : Char) : Option Nat :=
  if '0' ≤ c ∧ c ≤ '9' then some (c.toNat - '0'.toNat)
  else if 'a' ≤ c ∧ c ≤ 'f' then some (c.toNat - 'a'.toNat + 10)
  else if 'A' ≤ c ∧ c ≤ 'F' then some (c.toNat - 'A'.toNat + 10)
  else none

/-- A string unit after §7's escape step: a character written literally or by a short escape, or the 16-bit code
unit of a `\uXXXX` escape (`%x75 4HEXDIG`). -/
inductive SUnit where
  | ch (c : Char)
  | cu (n : Nat)

/-- RFC 8259 §7 `unescaped = %x20-21 / %x23-5B / %x5D-10FFFF`. -/
def Unescaped (c : Char) : Prop := 0x20 ≤ c.toNat ∧ c ≠ '"' ∧ c ≠ '\\'

/-- RFC 8259 §7 `char`: one unescaped character or one escape sequence, and the unit it stands for. -/
inductive SChar : List Char → SUnit → Prop
  | plain {c : Char} : Unescaped c → SChar [c] (.ch c)
  | quote : SChar ['\\', '"'] (.ch '"')
  | rsolidus : SChar ['\\', '\\'] (.ch '\\')
  | solidus : SChar ['\\', '/'] (.ch '/')
  | backspace : SChar ['\\', 'b'] (.ch '\x08')
  | formfeed : SChar ['\\', 'f'] (.ch '\x0c')
  | linefeed : SChar ['\\', 'n'] (.ch '\n')
  | carriage : SChar ['\\', 'r'] (.ch '\r')
  | tab : SChar ['\\', 't'] (.ch '\t')
  | hex {a b c d : Char} {va vb vc vd : Nat} : hexDigitValue a = some va → hexDigitValue b = some vb →
      hexDigitValue c = some vc → hexDigitValue d = some vd →
      SChar ['\\', 'u', a, b, c, d] (.cu (((va * 16 + vb) * 16 + vc) * 16 + vd))

/-- RFC 8259 §7 `*char`: a string's body between its quotation marks, and its units. -/
inductive SBody : List Char → List SUnit → Prop
  | nil : SBody [] []
  | cons {x xs : List Char} {u : SUnit} {us : List SUnit} : SChar x u → SBody xs us → SBody (x ++ xs) (u :: us)

/-- §7's reading of the units as Unicode scalar values: a code unit outside the surrogate range is that scalar
value, a high surrogate followed by a low surrogate (the twelve-character sequence) is the pair's scalar value. A
lone surrogate has no reading: that is K1's narrowing (§7 and §8.2 leave its meaning unpredictable). -/
inductive Decode : List SUnit → List Char → Prop
  | nil : Decode [] []
  | ch {c : Char} {us : List SUnit} {s : List Char} : Decode us s → Decode (.ch c :: us) (c :: s)
  | bmp {n : Nat} {us : List SUnit} {s : List Char} : n < 0xD800 ∨ 0xE000 ≤ n → Decode us s →
      Decode (.cu n :: us) (Char.ofNat n :: s)
  | pair {hi lo : Nat} {us : List SUnit} {s : List Char} : 0xD800 ≤ hi → hi < 0xDC00 → 0xDC00 ≤ lo → lo < 0xE000 →
      Decode us s → Decode (.cu hi :: .cu lo :: us) (Char.ofNat (0x10000 + (hi - 0xD800) * 1024 + (lo - 0xDC00)) :: s)

/-- The parse tree of a §3 value. -/
inductive Tree where
  | null
  | bool (b : Bool)
  | num (neg : Bool) (i f e : List Char)
  | str (us : List SUnit)
  | arr (a : List Tree)
  | obj (m : List (List SUnit × Tree))

mutual
/-- RFC 8259 §3 `value = false / null / true / object / array / number / string`, the characters it spans and its
tree. -/
inductive JValue : List Char → Tree → Prop
  | tru : JValue "true".toList (.bool true)
  | fls : JValue "false".toList (.bool false)
  | nul : JValue "null".toList .null
  | num {cs i f e : List Char} {neg : Bool} : Num cs neg i f e → JValue cs (.num neg i f e)
  | str {b : List Char} {us : List SUnit} : SBody b us → JValue ('"' :: (b ++ ['"'])) (.str us)
  /-- §5 `begin-array ws end-array`: the empty array (`begin-array` and `end-array` carry their own `ws`). -/
  | arrEmpty {w : List Char} : WsRun w → JValue ('[' :: (w ++ [']'])) (.arr [])
  /-- §5 `begin-array [ value *( value-separator value ) ] end-array`. -/
  | arr {es : List Char} {ts : List Tree} : JElems es ts → JValue ('[' :: (es ++ [']'])) (.arr ts)
  | objEmpty {w : List Char} : WsRun w → JValue ('{' :: (w ++ ['}'])) (.obj [])
  /-- §4 `begin-object [ member *( value-separator member ) ] end-object`. -/
  | obj {ms : List Char} {m : List (List SUnit × Tree)} : JMembers ms m → JValue ('{' :: (ms ++ ['}'])) (.obj m)

/-- §5's elements with the whitespace around each value and the separating commas. -/
inductive JElems : List Char → List Tree → Prop
  | one {w1 v w2 : List Char} {t : Tree} : WsRun w1 → JValue v t → WsRun w2 → JElems (w1 ++ v ++ w2) [t]
  | cons {w1 v w2 rest : List Char} {t : Tree} {ts : List Tree} : WsRun w1 → JValue v t → WsRun w2 →
      JElems rest ts → JElems (w1 ++ v ++ w2 ++ ',' :: rest) (t :: ts)

/-- §4 `member = string name-separator value`, with whitespace and separating commas. -/
inductive JMembers : List Char → List (List SUnit × Tree) → Prop
  | one {w1 b w2 w3 v w4 : List Char} {us : List SUnit} {t : Tree} : WsRun w1 → SBody b us → WsRun w2 →
      WsRun w3 → JValue v t → WsRun w4 →
      JMembers (w1 ++ '"' :: (b ++ '"' :: (w2 ++ ':' :: (w3 ++ v ++ w4)))) [(us, t)]
  | cons {w1 b w2 w3 v w4 rest : List Char} {us : List SUnit} {t : Tree} {m : List (List SUnit × Tree)} :
      WsRun w1 → SBody b us → WsRun w2 → WsRun w3 → JValue v t → WsRun w4 → JMembers rest m →
      JMembers (w1 ++ '"' :: (b ++ '"' :: (w2 ++ ':' :: (w3 ++ v ++ w4 ++ ',' :: rest)))) ((us, t) :: m)
end

/-- RFC 8259 §2 `JSON-text = ws value ws`, with the value's tree. -/
def TextTree (cs : List Char) (t : Tree) : Prop :=
  ∃ w1 v w2, WsRun w1 ∧ JValue v t ∧ WsRun w2 ∧ cs = w1 ++ v ++ w2

/-- **The RFC 8259 grammar**: the characters are a JSON text. -/
def Rfc8259Text (cs : List Char) : Prop := ∃ t, TextTree cs t

/-- An object's member names and their §7 readings, in order. -/
inductive DecodeKeys : List (List SUnit × Tree) → List (List Char) → Prop
  | nil : DecodeKeys [] []
  | cons {us : List SUnit} {t : Tree} {k : List Char} {m : List (List SUnit × Tree)} {ks : List (List Char)} :
      Decode us k → DecodeKeys m ks → DecodeKeys ((us, t) :: m) (k :: ks)

/-- K1's narrowing of one tree at depth `d` (the top value is depth 0, a container's members one deeper), from
json.rs: every value at most MAX_DEPTH deep, a container only below the mode's nesting limit, a number with no
fraction and no exponent and at most 4300 integer digits, every string and key read with no lone surrogate, and in
the unique mode an object's decoded keys pairwise distinct. -/
inductive Ok (md : Mode) : Nat → Tree → Prop
  | null {d : Nat} : d ≤ maxDepth → Ok md d .null
  | bool {d : Nat} {b : Bool} : d ≤ maxDepth → Ok md d (.bool b)
  | num {d : Nat} {neg : Bool} {i : List Char} : d ≤ maxDepth → i.length ≤ maxIntDigits → Ok md d (.num neg i [] [])
  | str {d : Nat} {us : List SUnit} {s : List Char} : d ≤ maxDepth → Decode us s → Ok md d (.str us)
  | arr {d : Nat} {a : List Tree} : d ≤ maxDepth → d < md.nesting → (∀ t ∈ a, Ok md (d + 1) t) → Ok md d (.arr a)
  | obj {d : Nat} {m : List (List SUnit × Tree)} (ks : List (List Char)) : d ≤ maxDepth → d < md.nesting →
      DecodeKeys m ks → (md.unique = true → ks.Nodup) →
      (∀ p ∈ m, Ok md (d + 1) p.2) → Ok md d (.obj m)

/-- **K1's restrictions** on an RFC 8259 text: a tree of the text meets `Ok` at depth 0. (§2-§7's grammar is
unambiguous, so this is the text's one tree; the existential form needs no uniqueness lemma in either direction of
`RefinementGoal`.) -/
def Restrictions (md : Mode) (cs : List Char) : Prop := ∃ t, TextTree cs t ∧ Ok md 0 t

/-- **The open model step**: json.rs's reader accepts exactly the RFC 8259 texts that meet K1's restrictions. -/
def RefinementGoal (md : Mode) : Prop := ∀ cs, InGrammar md cs ↔ Rfc8259Text cs ∧ Restrictions md cs

/-! The leaves, over all inputs. -/

theorem isWs_iff (c : Char) : isWs c = true ↔ WsChar c := by
  simp [isWs, WsChar, or_assoc]

/-- **The reader's whitespace step is §2 `ws`**: `ws l` drops the longest §2 whitespace run of `l`. -/
theorem ws_split (l : List Char) :
    ∃ w, WsRun w ∧ l = w ++ ws l ∧ ∀ c r, ws l = c :: r → ¬ WsChar c := by
  induction l with
  | nil => exact ⟨[], .nil, rfl, fun _ _ h => by simp [ws] at h⟩
  | cons c r ih =>
    by_cases hc : isWs c = true
    · obtain ⟨w, hw, hr, hn⟩ := ih
      refine ⟨c :: w, .cons ((isWs_iff c).1 hc) hw, ?_, ?_⟩
      · simp only [ws, hc, ite_true, List.cons_append]; exact congrArg _ hr
      · simpa [ws, hc] using hn
    · refine ⟨[], .nil, by simp [ws, hc], fun c' r' h => ?_⟩
      simp only [ws, hc] at h
      simp only [Bool.false_eq_true, ite_false, List.cons.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      exact fun h' => hc ((isWs_iff _).2 h')

/-- A §2 whitespace run in front is dropped by the reader's whitespace step. -/
theorem ws_append (w l : List Char) (hw : WsRun w) : ws (w ++ l) = ws l := by
  induction hw with
  | nil => rfl
  | @cons c _ hc _ ih =>
    have : isWs c = true := (isWs_iff c).2 hc
    simp [ws, this, ih]

/-- The whitespace step's result is `[]` exactly on a §2 whitespace run. -/
theorem ws_eq_nil_iff (l : List Char) : ws l = [] ↔ WsRun l := by
  constructor
  · intro h
    obtain ⟨w, hw, hl, _⟩ := ws_split l
    rw [h, List.append_nil] at hl; rw [hl]; exact hw
  · intro h; have := ws_append l [] h; simpa [ws] using this

/-- **The reader's literals are §3's**: `literal` succeeds exactly on the literal followed by the rest. -/
theorem literal_ok_iff (w : List Char) (v v' : Value) (l r : List Char) :
    literal w v l = .ok (v', r) ↔ v' = v ∧ l = w ++ r := by
  unfold literal
  split
  · rename_i h
    obtain ⟨t, rfl⟩ := List.isPrefixOf_iff_prefix.1 h
    simp only [List.drop_left, Except.ok.injEq, Prod.mk.injEq, List.append_cancel_left_eq]
    constructor <;> rintro ⟨rfl, rfl⟩ <;> exact ⟨rfl, rfl⟩
  · rename_i h
    simp only [reduceCtorEq, false_iff, not_and]
    rintro - rfl
    exact h (List.isPrefixOf_iff_prefix.2 (List.prefix_append _ _))

theorem isDigit_iff (c : Char) : isDigit c = true ↔ Dig c := by simp [isDigit, Dig]

theorem digits_takeWhile (l : List Char) : Digits (l.takeWhile isDigit) := by
  induction l with
  | nil => simp [Digits]
  | cons c t ih =>
    by_cases h : isDigit c = true
    · simp only [List.takeWhile, h]
      intro x hx
      simp only [List.mem_cons] at hx
      rcases hx with rfl | hx
      · exact (isDigit_iff _).1 h
      · exact ih x hx
    · simp [List.takeWhile, h, Digits]

/-- **The reader's numbers are §6's integers, narrowed**: when json.rs's `number` reads a value, the characters it
consumed are an RFC 8259 §6 number with no fraction and no exponent and at most 4300 integer digits, and the next
character is not `.`, `e` or `E` (it starts no §6 fraction or exponent). -/
theorem number_ok_rfc (l r : List Char) (v : Value) (h : number l = .ok (v, r)) :
    ∃ n neg i, l = n ++ r ∧ Num n neg i [] [] ∧ i.length ≤ maxIntDigits ∧
      r.head? ≠ some '.' ∧ r.head? ≠ some 'e' ∧ r.head? ≠ some 'E' := by
  dsimp only [number] at h
  generalize hneg : decide (l.head? = some '-') = neg at h
  have hl : l = (if neg then ['-'] else []) ++ (if neg then l.drop 1 else l) := by
    cases neg
    · simp
    · simp only [decide_eq_true_eq] at hneg
      cases l with
      | nil => simp at hneg
      | cons c t => simp at hneg; subst hneg; simp
  split at h
  · rename_i r0 heq
    unfold numberTail at h
    split at h
    · simp at h
    · split at h
      · simp at h
      · rename_i h1 h2
        simp only [Except.ok.injEq, Prod.mk.injEq] at h
        obtain ⟨-, rfl⟩ := h
        refine ⟨(if neg then ['-'] else []) ++ ['0'], neg, ['0'], ?_, ?_, by simp [maxIntDigits], ?_⟩
        · rw [hl, heq]; simp
        · have := @Num.mk neg ['0'] [] [] .zero .none .none; simpa using this
        · simp only [not_or] at h1; exact h1
  · rename_i c r0 hne heq
    split at h
    · rename_i hc
      unfold numberTail at h
      split at h
      · simp at h
      · split at h
        · simp at h
        · rename_i h1 h2
          simp only [Except.ok.injEq, Prod.mk.injEq] at h
          obtain ⟨-, rfl⟩ := h
          have hdig : isDigit c = true := by simp [isDigit]; constructor <;> (try exact hc.2) ; exact Char.le_trans (by decide) hc.1
          refine ⟨(if neg then ['-'] else []) ++ (c :: r0).takeWhile isDigit, neg, (c :: r0).takeWhile isDigit,
            ?_, ?_, by omega, ?_⟩
          · rw [hl, heq, List.append_assoc, List.takeWhile_append_dropWhile]
          · have hi : IntPart ((c :: r0).takeWhile isDigit) := by
              rw [List.takeWhile_cons, ite_eq_left hdig]
              exact .lead hc (digits_takeWhile r0)
            have := @Num.mk neg _ [] [] hi .none .none; simpa using this
          · simp only [not_or] at h1; exact h1
    · simp at h
  · simp at h

/-- json.rs's `hex4` digit agrees with §7's `HEXDIG` on every character. -/
theorem hexVal_eq (c : Char) : hexVal c = hexDigitValue c := by
  unfold hexVal hexDigitValue
  by_cases h1 : '0' ≤ c ∧ c ≤ '9'
  · rw [ite_eq_left h1, ite_eq_left h1]; rfl
  rw [ite_eq_right h1, ite_eq_right h1]
  by_cases h2 : 'a' ≤ c ∧ c ≤ 'f'
  · rw [ite_eq_left h2, ite_eq_left h2]
    have : 97 ≤ c.toNat := h2.1
    simp only [Option.some.injEq]; simp; omega
  rw [ite_eq_right h2, ite_eq_right h2]
  by_cases h3 : 'A' ≤ c ∧ c ≤ 'F'
  · rw [ite_eq_left h3, ite_eq_left h3]
    have : 65 ≤ c.toNat := h3.1
    simp only [Option.some.injEq]; simp; omega
  rw [ite_eq_right h3, ite_eq_right h3]

theorem hexQuad_schar (a b c d : Char) (n : Nat) (h : hexQuad a b c d = some n) :
    SChar ['\\', 'u', a, b, c, d] (.cu n) := by
  simp only [hexQuad, hexVal_eq, Option.bind_eq_bind, Option.bind_eq_some_iff, Option.pure_def,
    Option.some.injEq] at h
  obtain ⟨va, ha, vb, hb, vc, hc, vd, hd, rfl⟩ := h
  exact .hex ha hb hc hd

theorem sbody_cons (x xs : List Char) (u : SUnit) (us : List SUnit) (hx : SChar x u) (hs : SBody xs us) :
    SBody (x ++ xs) (u :: us) := .cons hx hs

/-- **The reader's strings are §7's, narrowed**: when json.rs's `string` reads a body, the characters before the
closing quotation mark are an RFC 8259 §7 `*char`, its units have a reading with no lone surrogate, and the string
read is that reading after the characters already read. -/
theorem strBody_ok_rfc (acc l : List Char) :
    ∀ s r, strBody acc l = .ok (s, r) →
      ∃ b us cs, l = b ++ '"' :: r ∧ SBody b us ∧ Decode us cs ∧ s = String.ofList (acc.reverse ++ cs) := by
  fun_induction strBody acc l
  all_goals intro s r h
  all_goals (try (simp only [strBody] at h; simp at h; done))
  all_goals (try (simp_all; done))
  case case2 =>
    simp only [Except.ok.injEq, Prod.mk.injEq] at h
    obtain ⟨rfl, rfl⟩ := h
    exact ⟨[], [], [], rfl, .nil, .nil, by simp⟩
  case case3 =>
    rename_i ih
    obtain ⟨b, us, cs, rfl, hb, hd, rfl⟩ := ih s r h
    refine ⟨_, _, _, ?_, .cons .quote hb, .ch hd, ?_⟩ <;> simp
  case case4 =>
    rename_i ih
    obtain ⟨b, us, cs, rfl, hb, hd, rfl⟩ := ih s r h
    refine ⟨_, _, _, ?_, .cons .rsolidus hb, .ch hd, ?_⟩ <;> simp
  case case5 =>
    rename_i ih
    obtain ⟨b, us, cs, rfl, hb, hd, rfl⟩ := ih s r h
    refine ⟨_, _, _, ?_, .cons .solidus hb, .ch hd, ?_⟩ <;> simp
  case case6 =>
    rename_i ih
    obtain ⟨b, us, cs, rfl, hb, hd, rfl⟩ := ih s r h
    refine ⟨_, _, _, ?_, .cons .backspace hb, .ch hd, ?_⟩ <;> simp
  case case7 =>
    rename_i ih
    obtain ⟨b, us, cs, rfl, hb, hd, rfl⟩ := ih s r h
    refine ⟨_, _, _, ?_, .cons .formfeed hb, .ch hd, ?_⟩ <;> simp
  case case8 =>
    rename_i ih
    obtain ⟨b, us, cs, rfl, hb, hd, rfl⟩ := ih s r h
    refine ⟨_, _, _, ?_, .cons .linefeed hb, .ch hd, ?_⟩ <;> simp
  case case9 =>
    rename_i ih
    obtain ⟨b, us, cs, rfl, hb, hd, rfl⟩ := ih s r h
    refine ⟨_, _, _, ?_, .cons .carriage hb, .ch hd, ?_⟩ <;> simp
  case case10 =>
    rename_i ih
    obtain ⟨b, us, cs, rfl, hb, hd, rfl⟩ := ih s r h
    refine ⟨_, _, _, ?_, .cons .tab hb, .ch hd, ?_⟩ <;> simp
  case case13 =>
    rename_i a1 b1 c1 d1 hi hq1 hhi e1 f1 g1 h1 r0 lo hq2 hlo cp hv hne ih
    obtain ⟨b, us, cs, rfl, hb, hd, rfl⟩ := ih s r h
    exact ⟨['\\', 'u', a1, b1, c1, d1] ++ (['\\', 'u', e1, f1, g1, h1] ++ b), .cu hi :: .cu lo :: us, Char.ofNat cp :: cs,
      by simp, .cons (hexQuad_schar _ _ _ _ _ hq1) (.cons (hexQuad_schar _ _ _ _ _ hq2) hb),
      .pair hhi.1 hhi.2 hlo.1 hlo.2 hd, by simp⟩
  case case19 =>
    rename_i a1 b1 c1 d1 r0 n hq hn1 hn2 hv hne ih
    obtain ⟨b, us, cs, rfl, hb, hd, rfl⟩ := ih s r h
    exact ⟨['\\', 'u', a1, b1, c1, d1] ++ b, .cu n :: us, Char.ofNat n :: cs, by simp,
      .cons (hexQuad_schar _ _ _ _ _ hq) hb, .bmp (by omega) hd, by simp⟩
  case case23 =>
    rename_i hq hb' hc ih
    obtain ⟨b, us, cs, rfl, hb, hd, rfl⟩ := ih s r h
    refine ⟨_, _, _, ?_, .cons (.plain ⟨by omega, hq, hb'⟩) hb, .ch hd, ?_⟩ <;> simp

/-- **The reader's scalar values are §3 values that meet K1's restrictions**: when json.rs's `Parser::value`, at a
depth within MAX_DEPTH and a character `c` that opens no container, reads a value, the characters it consumed are an
RFC 8259 §3 value (a string, a literal or a number) whose tree meets `Ok` at that depth. -/
theorem scalar_ok_rfc (md : Mode) (d : Nat) (hd : d ≤ maxDepth) (c : Char) (r0 r : List Char) (v : Value)
    (h : scalar c r0 = .ok (v, r)) : ∃ x t, c :: r0 = x ++ r ∧ JValue x t ∧ Ok md d t := by
  unfold scalar at h
  split at h
  · rename_i hc; subst hc
    split at h
    · simp at h
    · rename_i s r1 hs
      simp only [Except.ok.injEq, Prod.mk.injEq] at h
      obtain ⟨-, rfl⟩ := h
      obtain ⟨b, us, cs, rfl, hb, hdec, -⟩ := strBody_ok_rfc [] r0 _ _ hs
      exact ⟨'"' :: (b ++ ['"']), .str us, by simp, .str hb, .str hd hdec⟩
  split at h
  · obtain ⟨-, hl⟩ := (literal_ok_iff _ _ _ _ _).1 h
    exact ⟨"true".toList, .bool true, hl, .tru, .bool hd⟩
  split at h
  · obtain ⟨-, hl⟩ := (literal_ok_iff _ _ _ _ _).1 h
    exact ⟨"false".toList, .bool false, hl, .fls, .bool hd⟩
  split at h
  · obtain ⟨-, hl⟩ := (literal_ok_iff _ _ _ _ _).1 h
    exact ⟨"null".toList, .null, hl, .nul, .null hd⟩
  split at h
  · simp at h
  split at h
  · simp at h
  split at h
  · obtain ⟨n, neg, i, hl, hn, hi, -⟩ := number_ok_rfc _ _ _ h
    exact ⟨n, .num neg i [] [], hl, .num hn, .num hd hi⟩
  · simp at h

/-- **json.rs's `intDigits` refusal is the digit restriction failing on a §6 integer**: when `number` refuses with
`intDigits`, the input starts with an RFC 8259 §6 number with no fraction and no exponent and more than 4300 integer
digits. -/
theorem number_intDigits_rfc (l : List Char) (h : number l = .error .intDigits) :
    ∃ n neg i r, l = n ++ r ∧ Num n neg i [] [] ∧ maxIntDigits < i.length := by
  dsimp only [number] at h
  generalize hneg : decide (l.head? = some '-') = neg at h
  have hl : l = (if neg then ['-'] else []) ++ (if neg then l.drop 1 else l) := by
    cases neg
    · simp
    · simp only [decide_eq_true_eq] at hneg
      cases l with
      | nil => simp at hneg
      | cons c t => simp at hneg; subst hneg; simp
  split at h
  · unfold numberTail at h
    split at h
    · simp at h
    · split at h
      · rename_i h2; simp [maxIntDigits] at h2
      · simp at h
  · rename_i c r0 hne heq
    split at h
    · rename_i hc
      unfold numberTail at h
      split at h
      · simp at h
      · split at h
        · rename_i h1 h2
          have hdig : isDigit c = true := by
            simp [isDigit]; constructor <;> (try exact hc.2) ; exact Char.le_trans (by decide) hc.1
          refine ⟨(if neg then ['-'] else []) ++ (c :: r0).takeWhile isDigit, neg, (c :: r0).takeWhile isDigit,
            (c :: r0).dropWhile isDigit, ?_, ?_, by omega⟩
          · rw [hl, heq, List.append_assoc, List.takeWhile_append_dropWhile]
          · have hi : IntPart ((c :: r0).takeWhile isDigit) := by
              rw [List.takeWhile_cons, ite_eq_left hdig]
              exact .lead hc (digits_takeWhile r0)
            have := @Num.mk neg _ [] [] hi .none .none; simpa using this
        · simp at h
    · simp at h
  · simp at h

theorem hexDigitValue_lt (c : Char) (v : Nat) (h : hexDigitValue c = some v) : v < 16 := by
  unfold hexDigitValue at h
  by_cases h1 : '0' ≤ c ∧ c ≤ '9'
  · rw [ite_eq_left h1] at h; have : c.toNat ≤ 57 := h1.2; simp at h; omega
  rw [ite_eq_right h1] at h
  by_cases h2 : 'a' ≤ c ∧ c ≤ 'f'
  · rw [ite_eq_left h2] at h; have : c.toNat ≤ 102 := h2.2; simp at h; omega
  rw [ite_eq_right h2] at h
  by_cases h3 : 'A' ≤ c ∧ c ≤ 'F'
  · rw [ite_eq_left h3] at h; have : c.toNat ≤ 70 := h3.2; simp at h; omega
  rw [ite_eq_right h3] at h; simp at h

theorem hexQuad_of {a b c d : Char} {va vb vc vd : Nat} (ha : hexDigitValue a = some va)
    (hb : hexDigitValue b = some vb) (hc : hexDigitValue c = some vc) (hd : hexDigitValue d = some vd) :
    hexQuad a b c d = some (((va * 16 + vb) * 16 + vc) * 16 + vd) := by
  simp [hexQuad, hexVal_eq, ha, hb, hc, hd]

theorem validCp_pair (hi lo : Nat) (h1 : 0xD800 ≤ hi) (h2 : hi < 0xDC00) (h3 : 0xDC00 ≤ lo) (h4 : lo < 0xE000) :
    validCp (0x10000 + (hi - 0xD800) * 1024 + (lo - 0xDC00)) = true := by
  simp [validCp]; omega

theorem validCp_bmp (n : Nat) (h : n < 0x10000) (hn : n < 0xD800 ∨ 0xE000 ≤ n) : validCp n = true := by
  simp [validCp]; omega

/-- **json.rs's `string` reads every §7 string body with no lone surrogate** (the converse of `strBody_ok_rfc`): a
body `b` of §7 `char`s whose units have a reading `cs`, followed by the closing quotation mark, is read as `cs` after
the characters already read, whatever follows. -/
theorem strBody_of_rfc (us : List SUnit) (cs : List Char) (hd : Decode us cs) :
    ∀ b acc r, SBody b us → strBody acc (b ++ '"' :: r) = .ok (String.ofList (acc.reverse ++ cs), r) := by
  induction hd with
  | nil =>
    intro b acc r hb
    cases hb
    rw [List.nil_append]; conv => lhs; unfold strBody
    simp
  | @ch c us s _ ih =>
    intro b acc r hb
    cases hb with
    | cons hx hs =>
      rename_i x xs
      have key : ∀ acc', strBody acc' (xs ++ '"' :: r) = .ok (String.ofList (acc'.reverse ++ s), r) :=
        fun acc' => ih xs acc' r hs
      cases hx with
      | plain hu =>
        obtain ⟨h20, hq, hbs⟩ := hu
        simp only [List.cons_append, List.nil_append]
        conv => lhs; unfold strBody
        rw [ite_eq_right hq, ite_eq_right hbs, ite_eq_right (by omega), key]; simp
      | quote => simp only [List.cons_append, List.nil_append]; rw [strBody]; simp [key]
      | rsolidus => simp only [List.cons_append, List.nil_append]; rw [strBody]; simp [key]
      | solidus => simp only [List.cons_append, List.nil_append]; rw [strBody]; simp [key]
      | backspace => simp only [List.cons_append, List.nil_append]; rw [strBody]; simp [key]
      | formfeed => simp only [List.cons_append, List.nil_append]; rw [strBody]; simp [key]
      | linefeed => simp only [List.cons_append, List.nil_append]; rw [strBody]; simp [key]
      | carriage => simp only [List.cons_append, List.nil_append]; rw [strBody]; simp [key]
      | tab => simp only [List.cons_append, List.nil_append]; rw [strBody]; simp [key]
  | @bmp n us s hn _ ih =>
    intro b acc r hb
    cases hb with
    | cons hx hs =>
      rename_i x xs
      cases hx with
      | @hex a b' c d va vb vc vd ha hb2 hc hd =>
        have hq := hexQuad_of ha hb2 hc hd
        have l1 := hexDigitValue_lt _ _ ha; have l2 := hexDigitValue_lt _ _ hb2
        have l3 := hexDigitValue_lt _ _ hc; have l4 := hexDigitValue_lt _ _ hd
        simp only [List.cons_append, List.nil_append]
        conv => lhs; unfold strBody
        simp only [hq, ↓reduceIte]
        have e1 : ¬ (55296 ≤ ((va * 16 + vb) * 16 + vc) * 16 + vd ∧ ((va * 16 + vb) * 16 + vc) * 16 + vd < 56320) := by
          omega
        have e2 : ¬ (56320 ≤ ((va * 16 + vb) * 16 + vc) * 16 + vd ∧ ((va * 16 + vb) * 16 + vc) * 16 + vd < 57344) := by
          omega
        rw [ite_eq_right e1, ite_eq_right e2, ite_eq_left (validCp_bmp _ (by omega) hn), ih xs _ r hs]
        simp
  | @pair hi lo us s h1 h2 h3 h4 _ ih =>
    intro b acc r hb
    cases hb with
    | cons hx hs =>
      rename_i x xs
      cases hs with
      | cons hy hs =>
        rename_i y ys
        cases hx with
        | @hex a b' c d va vb vc vd ha hb2 hc hd =>
          cases hy with
          | @hex e f g h ve vf vg vh he hf hg hh =>
            have hq := hexQuad_of ha hb2 hc hd
            have hq' := hexQuad_of he hf hg hh
            simp only [List.cons_append, List.nil_append]
            conv => lhs; unfold strBody
            simp only [hq, ↓reduceIte]
            have e1 : 0xD800 ≤ ((va * 16 + vb) * 16 + vc) * 16 + vd ∧ ((va * 16 + vb) * 16 + vc) * 16 + vd < 0xDC00 :=
              ⟨h1, h2⟩
            have e2 : 0xDC00 ≤ ((ve * 16 + vf) * 16 + vg) * 16 + vh ∧ ((ve * 16 + vf) * 16 + vg) * 16 + vh < 0xE000 :=
              ⟨h3, h4⟩
            rw [ite_eq_left e1]
            simp only [hq']
            rw [ite_eq_left e2, ite_eq_left (validCp_pair _ _ h1 h2 h3 h4), ih ys _ r hs]
            simp

theorem digits_split_rfc (ds r : List Char) (hds : Digits ds) (hr : ∀ c, r.head? = some c → ¬ Dig c) :
    (ds ++ r).takeWhile isDigit = ds ∧ (ds ++ r).dropWhile isDigit = r := by
  induction ds with
  | nil =>
    cases r with
    | nil => simp
    | cons c r' =>
      have : isDigit c = false := by
        cases h : isDigit c
        · rfl
        · exact absurd ((isDigit_iff c).1 h) (hr c rfl)
      simp [this]
  | cons d ds ih =>
    have hd : isDigit d = true := (isDigit_iff d).2 (hds d (by simp))
    have := ih (fun c hc => hds c (by simp [hc]))
    simp [hd, this.1, this.2]

/-- **json.rs's `number` reads every §6 integer within K1's restrictions** (the converse of `number_ok_rfc`): an
RFC 8259 §6 number with no fraction, no exponent and at most 4300 integer digits, followed by a character that is not
a digit, `.`, `e` or `E` (or by nothing), is read as an integer and leaves exactly what follows it. -/
theorem number_of_rfc (n r : List Char) (neg : Bool) (i : List Char) (hn : Num n neg i [] [])
    (hi : i.length ≤ maxIntDigits) (hr : ∀ c, r.head? = some c → ¬ Dig c ∧ c ≠ '.' ∧ c ≠ 'e' ∧ c ≠ 'E') :
    ∃ s, number (n ++ r) = .ok (.int s, r) := by
  cases hn with
  | mk hI _ _ =>
  have hr' : ¬ (r.head? = some '.' ∨ r.head? = some 'e' ∨ r.head? = some 'E') := by
    rintro (h | h | h) <;> have := hr _ h <;> simp_all
  have hdig : ∀ c, r.head? = some c → ¬ Dig c := fun c h => (hr c h).1
  cases hI with
  | zero =>
    cases neg <;> simp [number, numberTail, hr', maxIntDigits]
  | @lead c ds hc hds =>
    obtain ⟨h1, h2⟩ := digits_split_rfc ds r hds hdig
    have hcd : isDigit c = true := by
      simp [isDigit]; constructor <;> (try exact hc.2) ; exact Char.le_trans (by decide) hc.1
    have hc0 : c ≠ '0' := by rintro rfl; exact absurd hc.1 (by decide)
    have hcm : c ≠ '-' := by rintro rfl; exact absurd hc.1 (by decide)
    have hc' : '1' ≤ c ∧ c ≤ '9' := hc
    have hl' : ¬ maxIntDigits < ds.length + 1 := by simp only [List.length_cons] at hi; omega
    cases neg <;> simp [number, numberTail, hr', hc0, hcm, List.takeWhile, List.dropWhile, hcd, h1, h2] <;>
      rw [ite_eq_left hc', ite_eq_right hl'] <;> exact ⟨_, rfl⟩

/-- The three literal names as characters (§3; bounded: each is `String.toList` of one literal, by `decide`). -/
theorem lit_true : "true".toList = ['t', 'r', 'u', 'e'] := by decide
theorem lit_false : "false".toList = ['f', 'a', 'l', 's', 'e'] := by decide
theorem lit_null : "null".toList = ['n', 'u', 'l', 'l'] := by decide

theorem ne_of_toNat_ne {c d : Char} (h : c.toNat ≠ d.toNat) : c ≠ d := fun e => h (e ▸ rfl)

/-- **json.rs's `Parser::value` reads every §3 non-container value within K1's restrictions** (the converse of
`scalar_ok_rfc`): an RFC 8259 string, literal or number whose tree meets `Ok` at its depth, followed by a character
that is not a digit, `.`, `e` or `E` (or by nothing), is read by `scalar` at its first character, leaving exactly
what follows. -/
theorem scalar_of_rfc (md : Mode) (d : Nat) (x : List Char) (t : Tree) (hx : JValue x t) (ht : Ok md d t)
    (hna : ∀ a, t ≠ .arr a) (hno : ∀ m, t ≠ .obj m) (r : List Char)
    (hr : ∀ c, r.head? = some c → ¬ Dig c ∧ c ≠ '.' ∧ c ≠ 'e' ∧ c ≠ 'E') :
    ∃ c r0 v, x ++ r = c :: r0 ∧ scalar c r0 = .ok (v, r) := by
  cases hx with
  | tru =>
    refine ⟨'t', ['r', 'u', 'e'] ++ r, .bool true, ?_, ?_⟩
    · exact congrArg (· ++ r) lit_true
    · simp only [scalar]; simp; exact (literal_ok_iff _ _ _ _ _).2 ⟨rfl, congrArg (· ++ r) lit_true⟩
  | fls =>
    refine ⟨'f', ['a', 'l', 's', 'e'] ++ r, .bool false, ?_, ?_⟩
    · exact congrArg (· ++ r) lit_false
    · simp only [scalar]; simp; exact (literal_ok_iff _ _ _ _ _).2 ⟨rfl, congrArg (· ++ r) lit_false⟩
  | nul =>
    refine ⟨'n', ['u', 'l', 'l'] ++ r, .null, ?_, ?_⟩
    · exact congrArg (· ++ r) lit_null
    · simp only [scalar]; simp; exact (literal_ok_iff _ _ _ _ _).2 ⟨rfl, congrArg (· ++ r) lit_null⟩
  | @str b us hb =>
    cases ht with
    | @str _ _ cs _ hdec =>
      refine ⟨'"', b ++ '"' :: r, .str (String.ofList ([].reverse ++ cs)), by simp, ?_⟩
      have := strBody_of_rfc _ _ hdec b [] r hb
      simp [scalar, this]
  | @num cs i f e neg hn =>
    cases ht with
    | num _ hi =>
      obtain ⟨s, hs⟩ := number_of_rfc _ r _ _ hn hi hr
      cases hn with
      | mk hI _ _ =>
        cases hI with
        | zero =>
          cases neg
          · exact ⟨'0', r, .int s, by simp, by simp at hs; simp [scalar, isDigit, hs]⟩
          · exact ⟨'-', '0' :: r, .int s, by simp, by simp at hs; simp [scalar, hs]⟩
        | @lead c ds hc hds =>
          have h1 : 49 ≤ c.toNat := hc.1
          have h2 : c.toNat ≤ 57 := hc.2
          have n1 : c ≠ '"' := ne_of_toNat_ne (by simp; omega)
          have n2 : c ≠ 't' := ne_of_toNat_ne (by simp; omega)
          have n3 : c ≠ 'f' := ne_of_toNat_ne (by simp; omega)
          have n4 : c ≠ 'n' := ne_of_toNat_ne (by simp; omega)
          have n5 : c ≠ 'N' := ne_of_toNat_ne (by simp; omega)
          have n6 : c ≠ 'I' := ne_of_toNat_ne (by simp; omega)
          have n7 : c ≠ '-' := ne_of_toNat_ne (by simp; omega)
          have hcd : isDigit c = true := by
            simp [isDigit]; constructor <;> (try exact hc.2) ; exact Char.le_trans (by decide) hc.1
          cases neg
          · exact ⟨c, ds ++ r, .int s, by simp, by simp at hs; simp [scalar, n1, n2, n3, n4, n5, n6, n7, hcd, hs]⟩
          · exact ⟨'-', c :: (ds ++ r), .int s, by simp, by simp at hs; simp [scalar, n6, hs]⟩
  | arrEmpty _ => exact absurd rfl (hna _)
  | arr _ => exact absurd rfl (hna _)
  | objEmpty _ => exact absurd rfl (hno _)
  | obj _ => exact absurd rfl (hno _)

/-! Conformance: the small JSON texts of RFC 8259 §13 (`"Hello world!"`, `42`, `true`), as `example`s over closed
character lists (evidence, not certificates). -/

example : Rfc8259Text ['4', '2'] := ⟨_, [], _, [], .nil, .num (Num.mk (neg := false) (IntPart.lead (c := '4') (ds := ['2']) (by unfold Dig19; decide) (by unfold Digits Dig; decide)) .none .none), .nil, rfl⟩

example : Rfc8259Text "true".toList := ⟨_, [], _, [], .nil, .tru, .nil, rfl⟩

example : Restrictions ⟨true, declarationMaxNesting⟩ ['4', '2'] :=
  ⟨_, ⟨[], _, [], .nil, .num (Num.mk (neg := false) (IntPart.lead (c := '4') (ds := ['2']) (by unfold Dig19; decide) (by unfold Digits Dig; decide)) .none .none), .nil, rfl⟩, .num (by decide) (by decide)⟩

/-- `1.5` is an RFC 8259 text (§6 allows a fraction) whose tree K1's restrictions refuse (`Ok.num` needs `f = []`). -/
example : Rfc8259Text ['1', '.', '5'] :=
  ⟨_, [], _, [], .nil,
    .num (Num.mk (neg := false) (IntPart.lead (c := '1') (ds := []) (by unfold Dig19; decide) (by unfold Digits; simp))
      (FracPart.some (ds := ['5']) (by simp) (by unfold Digits Dig; decide)) .none), .nil, rfl⟩

end Assure.K1Json.Rfc
