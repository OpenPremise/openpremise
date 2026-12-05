/-! The patterns a value of a kind's sentence is held to, over a text's bytes: the closed list the reader knows
(`name_dot_hyphen_64` alone in this reader, as the kernel's declaration arm defines it) and a stated fallback.
NO LOAD ASSIGNS THE FALLBACK TO A PARAMETER: the load (grammar/ReaderLoad.lean) makes a kind whose parameter's
document has no `matches` row of the one shape unreadable instead, since a value must be held to the pattern its
document's `matches` row names, and the fallback takes texts `name_dot_hyphen_64` refuses (a digit-led name, an at
sign, a direction-override character), among them texts that other patterns of the kernel allow.
WHAT THE LOAD READS OF THE DECLARATION ROWS: a document's `matches` row ALONE. Rows of other keywords for the same
document (a bound on a value's length, a list of members and the like) are the kernel's to hold when it checks a
declaration, so a value such a row would refuse can read here to a claim.
WHERE THE FALLBACK IS USED ALL THE SAME: `Kind.pat` (grammar/ReaderSentences.lean) gives it past the end of a kind's
pattern list, and `Clear` (grammar/ReaderRoundTrip.lean) reads the pattern at index 0, so FOR A KIND WITH NO
PARAMETER `Clear` IS DECIDED OVER THE FALLBACK; such a kind with two sentences may therefore be reported not `Clear`
by `kinds-check` although both sentences read back. No value is ever judged by the fallback, since a kind with no
parameter has no place.
The fallback's definitions and lemmas stay, and every theorem over any pattern covers it; with the proof that a text
either pattern takes is not empty and holds no space, comma, semicolon, colon, slash, bracket, quote, brace or
control byte, and so never the join text `, `.

What this file does NOT establish: that the kernel's arm (kernel/src/declaration/mod.rs) computes this predicate;
it is written from that arm's text, and the agreement is shown by runs, not by a theorem. -/

namespace Assure.Reader

/-- A text as the reader handles it: its UTF-8 bytes in order. -/
abbrev Bytes := List UInt8

/-- The join text the printer puts between two values of one place: a comma, then a space. -/
def joinText : Bytes := [44, 32]

/-- An ASCII letter, upper or lower case. -/
def isLetter (b : UInt8) : Bool := (65 ≤ b.toNat && b.toNat ≤ 90) || (97 ≤ b.toNat && b.toNat ≤ 122)

/-- An ASCII decimal digit. -/
def isDigit (b : UInt8) : Bool := 48 ≤ b.toNat && b.toNat ≤ 57

/-- The first character of a `name_dot_hyphen_64` text: an ASCII letter or `_`. -/
def identStart (b : UInt8) : Bool := isLetter b || b.toNat == 95

/-- A later character of a `name_dot_hyphen_64` text: an ASCII letter, an ASCII digit, `_`, `.` or `-`. -/
def nameRest (b : UInt8) : Bool := isLetter b || isDigit b || b.toNat == 95 || b.toNat == 46 || b.toNat == 45

/-- `name_dot_hyphen_64`: 1 to 64 characters, the first `identStart`, each later one `nameRest`. -/
def nameDotHyphen64 : Bytes → Bool
  | [] => false
  | b :: bs => identStart b && bs.all nameRest && bs.length + 1 ≤ 64

/-- The bytes the fallback refuses outright: space, `,` `;` `:` `(` `)` `/` `[` `]` `<` `>`, the three quotes, the
two braces, and the byte 0xC2 that leads every character from U+0080 to U+00BF (the second set of control
characters among them). -/
def fallbackBanned : List Nat := [32, 44, 59, 58, 40, 41, 47, 91, 93, 60, 62, 34, 39, 96, 123, 125, 0xC2]

/-- A byte the fallback allows: not below 0x21, not 0x7F, and not one of `fallbackBanned`. -/
def fallbackByte (b : UInt8) : Bool := 33 ≤ b.toNat && b.toNat != 127 && !(fallbackBanned.contains b.toNat)

/-- The fallback predicate: a non-empty text of allowed bytes that is well-formed UTF-8. -/
def fallback (v : Bytes) : Bool := !v.isEmpty && v.all fallbackByte && (ByteArray.mk v.toArray).validateUTF8

/-- The closed list of patterns the reader knows: `name_dot_hyphen_64`, and the fallback, which no load assigns. -/
inductive Pat where
  | nameDotHyphen64
  | fallback
deriving DecidableEq, Repr, Inhabited

/-- A pattern from its name in a declaration row's `literal`: only `name_dot_hyphen_64` is known. -/
def Pat.ofName (s : String) : Option Pat := if s = "name_dot_hyphen_64" then some .nameDotHyphen64 else none

/-- The bytes a pattern allows in a text: the characters a run of a word of the fixed text is made of. -/
def Pat.allows : Pat → UInt8 → Bool
  | .nameDotHyphen64 => nameRest
  | .fallback => fallbackByte

/-- Whether a text satisfies the pattern, decided. -/
def Pat.ok : Pat → Bytes → Bool
  | .nameDotHyphen64 => Assure.Reader.nameDotHyphen64
  | .fallback => Assure.Reader.fallback

/-- The bytes no value may hold: below 0x20, 0x7F, space, `,` `;` `:` `/`, the brackets `(` `)` `[` `]`, the
quotes `"` and `'`, and the braces. -/
def Barred (b : UInt8) : Prop :=
  b.toNat < 32 ∨ b.toNat = 127 ∨ b.toNat ∈ [32, 44, 59, 58, 47, 40, 41, 91, 93, 34, 39, 123, 125]

/-- Each byte a pattern allows is none of the barred bytes. -/
theorem allows_clear (p : Pat) (b : UInt8) (h : p.allows b = true) : ¬ Barred b := by
  have hb := b.toNat_lt
  cases p <;>
    simp [Pat.allows, nameRest, isLetter, isDigit, fallbackByte, fallbackBanned, Barred] at h ⊢ <;> omega

/-- A text a pattern takes holds only bytes that pattern allows, and is not empty. -/
theorem ok_allows (p : Pat) (v : Bytes) (h : p.ok v = true) : v ≠ [] ∧ ∀ b ∈ v, p.allows b = true := by
  cases p
  · cases v with
    | nil => simp [Pat.ok, Assure.Reader.nameDotHyphen64] at h
    | cons b bs =>
      simp only [Pat.ok, Assure.Reader.nameDotHyphen64, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
      refine ⟨by simp, ?_⟩
      intro x hx
      simp only [List.mem_cons] at hx
      rcases hx with rfl | hx
      · simp only [Pat.allows, nameRest]
        simp only [identStart, Bool.or_eq_true] at h
        rcases h.1.1 with h1 | h1 <;> simp [h1]
      · exact h.1.2 x hx
  · simp only [Pat.ok, Assure.Reader.fallback, Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff,
      List.all_eq_true] at h
    exact ⟨h.1.1, fun b hb => by simpa [Pat.allows] using h.1.2 b hb⟩

/-- A text a pattern takes is not empty and holds no barred byte: no space, comma, semicolon, colon, slash, bracket,
quote, brace or control byte. -/
theorem ok_safe (p : Pat) (v : Bytes) (h : p.ok v = true) : v ≠ [] ∧ ∀ b ∈ v, ¬ Barred b :=
  ⟨(ok_allows p v h).1, fun b hb => allows_clear p b ((ok_allows p v h).2 b hb)⟩

/-- A text a pattern takes never holds the join text, since it holds no comma. -/
theorem ok_no_join (p : Pat) (v : Bytes) (h : p.ok v = true) : ¬ joinText.IsInfix v := by
  intro hi
  have h44 : (44 : UInt8) ∈ v := hi.subset (by simp [joinText])
  exact (ok_safe p v h).2 44 h44 (by simp [Barred])

end Assure.Reader
