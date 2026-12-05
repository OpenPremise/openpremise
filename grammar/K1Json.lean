import grammar.Utf8

/-! A model of K1's JSON reader and writer over UTF-8 bytes, stated from kernel/src/json.rs.

The grammar is RFC 8259 (December 2017) as json.rs reads it: §2 whitespace (space, tab, line feed, carriage return)
and the literals `true`, `false`, `null`; §4 objects; §5 arrays; §6 numbers, of which only the integer part is
accepted (a fraction or an exponent, and json.loads' `NaN`, `Infinity`, `-Infinity`, are refused as a float); §7
strings with the short escapes and `\uXXXX`, a UTF-16 surrogate pair (§7, the twelve-character sequence) joined into
one scalar value and a lone surrogate refused; §8.1 the text is UTF-8, decided by M-UTF8 (`Assure.Utf8.WellFormed`,
through `String.fromUTF8?_isSome_iff`). The refusal set and the reason texts are json.rs's `ParseError` and
`ParseError::reason`; the limits are json.rs's MAX_DEPTH (2^16), DECLARATION_MAX_NESTING (256) and MAX_INT_DIGITS
(4300, CPython's default int_max_str_digits).

The model reads the decoded characters rather than json.rs's byte indices: every byte json.rs tests is ASCII, and a
UTF-8 lead or continuation byte is never ASCII (RFC 3629 §3), so on well-formed bytes a byte test at a character
boundary is the same test on the character, and a run json.rs copies is a run of whole characters. That equality is
part of the Rust-semantics child (M-RUST-SEM), not of this file.

The writer is json.rs's `write`: json.dumps with separators (',', ':') and ensure_ascii=False; `canonical` sorts
keys at every level (sort_keys=True), `ordered` keeps them. -/

namespace Assure.K1Json

/-- json.rs `Value`: `int` holds validated decimal text ("-0" read as "0"); `obj` keeps insertion order. -/
inductive Value where
  | null
  | bool (b : Bool)
  | int (s : String)
  | str (s : String)
  | arr (a : List Value)
  | obj (m : List (String × Value))
deriving Inhabited

/-- json.rs `ParseError`: why a document was refused. -/
inductive ParseError where
  | notUtf8
  | notJson
  | float
  | surrogate
  | depth
  | duplicateKey
  | intDigits
deriving DecidableEq, Repr

/-- json.rs `ParseError::reason`. -/
def ParseError.reason : ParseError → String
  | .notUtf8 => "not UTF-8"
  | .notJson => "not valid JSON"
  | .float => "a JSON number with a fraction or an exponent (a float)"
  | .surrogate => "a lone surrogate escape"
  | .depth => "nested too deep"
  | .duplicateKey => "an object with a duplicate key"
  | .intDigits => "an integer of more than 4300 digits"

/-- json.rs MAX_DEPTH. -/
def maxDepth : Nat := 65536
/-- json.rs DECLARATION_MAX_NESTING: containers nested deeper are refused by `parse_unique`. -/
def declarationMaxNesting : Nat := 256
/-- json.rs MAX_INT_DIGITS. -/
def maxIntDigits : Nat := 4300
/-- `usize::MAX` on the 64-bit targets the kernel builds for: `parse`'s nesting limit. -/
def usizeMax : Nat := 2 ^ 64 - 1

/-- RFC 8259 §2 whitespace. -/
def isWs (c : Char) : Bool := c == ' ' || c == '\t' || c == '\n' || c == '\r'

/-- json.rs `Parser::ws`. -/
def ws : List Char → List Char
  | [] => []
  | c :: r => if isWs c then ws r else c :: r

def isDigit (c : Char) : Bool := decide ('0' ≤ c ∧ c ≤ '9')

/-- One hexadecimal digit of json.rs `hex4`. -/
def hexVal (c : Char) : Option Nat :=
  if '0' ≤ c ∧ c ≤ '9' then some (c.toNat - 48)
  else if 'a' ≤ c ∧ c ≤ 'f' then some (c.toNat - 87)
  else if 'A' ≤ c ∧ c ≤ 'F' then some (c.toNat - 55)
  else none

/-- json.rs `hex4` on four characters. -/
def hexQuad (a b c d : Char) : Option Nat := do
  let a ← hexVal a
  let b ← hexVal b
  let c ← hexVal c
  let d ← hexVal d
  pure (((a * 16 + b) * 16 + c) * 16 + d)

/-- A code point json.rs's `char::from_u32` accepts (a Unicode scalar value). -/
def validCp (n : Nat) : Bool := decide (n < 0xD800 ∨ (0xDFFF < n ∧ n < 0x110000))

/-- json.rs `Parser::string` after the opening quote: the characters read so far (reversed) and the rest. -/
def strBody (acc : List Char) : List Char → Except ParseError (String × List Char)
  | [] => .error .notJson
  | c :: r =>
    if c = '"' then .ok (String.ofList acc.reverse, r)
    else if c = '\\' then
      match r with
      | '"' :: r => strBody ('"' :: acc) r
      | '\\' :: r => strBody ('\\' :: acc) r
      | '/' :: r => strBody ('/' :: acc) r
      | 'b' :: r => strBody ('\x08' :: acc) r
      | 'f' :: r => strBody ('\x0c' :: acc) r
      | 'n' :: r => strBody ('\n' :: acc) r
      | 'r' :: r => strBody ('\r' :: acc) r
      | 't' :: r => strBody ('\t' :: acc) r
      | 'u' :: a :: b :: c :: d :: r =>
        match hexQuad a b c d with
        | none => .error .notJson
        | some hi =>
          if 0xD800 ≤ hi ∧ hi < 0xDC00 then
            match r with
            | '\\' :: 'u' :: e :: f :: g :: h :: r =>
              match hexQuad e f g h with
              | none => .error .notJson
              | some lo =>
                if 0xDC00 ≤ lo ∧ lo < 0xE000 then
                  let cp := 0x10000 + (hi - 0xD800) * 1024 + (lo - 0xDC00)
                  if validCp cp then strBody (Char.ofNat cp :: acc) r else .error .surrogate
                else .error .surrogate
            | '\\' :: 'u' :: _ => .error .notJson
            | _ => .error .surrogate
          else if 0xDC00 ≤ hi ∧ hi < 0xE000 then .error .surrogate
          else if validCp hi then strBody (Char.ofNat hi :: acc) r else .error .surrogate
      | _ => .error .notJson
    else if c.toNat < 0x20 then .error .notJson
    else strBody (c :: acc) r

/-- json.rs `Parser::number` after its digits: the float check, then the digit limit. -/
def numberTail (neg : Bool) (ds rest : List Char) : Except ParseError (Value × List Char) :=
  if rest.head? = some '.' ∨ rest.head? = some 'e' ∨ rest.head? = some 'E' then .error .float
  else if ds.length > maxIntDigits then .error .intDigits
  else .ok (.int (if neg ∧ ds = ['0'] then "0" else String.ofList ((if neg then ['-'] else []) ++ ds)), rest)

/-- json.rs `Parser::number`, at a `-` or a digit. -/
def number (l : List Char) : Except ParseError (Value × List Char) :=
  let neg := decide (l.head? = some '-')
  match (if neg then l.drop 1 else l) with
  | '0' :: r => numberTail neg ['0'] r
  | c :: r =>
    if '1' ≤ c ∧ c ≤ '9' then numberTail neg ((c :: r).takeWhile isDigit) ((c :: r).dropWhile isDigit)
    else .error .notJson
  | [] => .error .notJson

/-- json.rs `Parser::literal`. -/
def literal (word : List Char) (v : Value) (l : List Char) : Except ParseError (Value × List Char) :=
  if word.isPrefixOf l then .ok (v, l.drop word.length) else .error .notJson

/-- json.rs's object insertion: the first equal key is refused (`unique`) or keeps its place with the new value. -/
def insert (unique : Bool) : List (String × Value) → String → Value → Option (List (String × Value))
  | [], k, v => some [(k, v)]
  | (k', v') :: m, k, v =>
    if k' = k then (if unique then none else some ((k, v) :: m))
    else (insert unique m k v).map ((k', v') :: ·)

/-- The reader's mode: `parse` is (false, usize::MAX), `parse_unique` is (true, 256). -/
structure Mode where
  unique : Bool
  nesting : Nat

mutual
/-- json.rs `Parser::value` (with a fuel bound; see `parseChars`). -/
def value (md : Mode) : Nat → Nat → List Char → Except ParseError (Value × List Char)
  | 0, _, _ => .error .notJson
  | f + 1, depth, l =>
    if depth > maxDepth then .error .depth else
    match ws l with
    | [] => .error .notJson
    | c :: r =>
      if (c = '{' ∨ c = '[') ∧ depth ≥ md.nesting then .error .depth
      else if c = '{' then members md f depth [] true r
      else if c = '[' then elements md f depth [] true r
      else if c = '"' then
        match strBody [] r with
        | .error e => .error e
        | .ok (s, r) => .ok (.str s, r)
      else if c = 't' then literal "true".toList (.bool true) (c :: r)
      else if c = 'f' then literal "false".toList (.bool false) (c :: r)
      else if c = 'n' then literal "null".toList .null (c :: r)
      else if c = 'N' ∨ c = 'I' then .error .float
      else if c = '-' ∧ r.head? = some 'I' then .error .float
      else if c = '-' ∨ isDigit c then number (c :: r)
      else .error .notJson

/-- json.rs `Parser::object` after `{`: `first` is the place where `}` may close the empty object. -/
def members (md : Mode) : Nat → Nat → List (String × Value) → Bool → List Char → Except ParseError (Value × List Char)
  | 0, _, _, _, _ => .error .notJson
  | f + 1, depth, m, first, l =>
    match ws l with
    | '}' :: r => if first then .ok (.obj [], r) else .error .notJson
    | '"' :: r =>
      match strBody [] r with
      | .error e => .error e
      | .ok (key, r) =>
        match ws r with
        | ':' :: r =>
          match value md f (depth + 1) r with
          | .error e => .error e
          | .ok (v, r) =>
            match insert md.unique m key v with
            | none => .error .duplicateKey
            | some m =>
              match ws r with
              | ',' :: r => members md f depth m false r
              | '}' :: r => .ok (.obj m, r)
              | _ => .error .notJson
        | _ => .error .notJson
    | _ => .error .notJson

/-- json.rs `Parser::array` after `[`. -/
def elements (md : Mode) : Nat → Nat → List Value → Bool → List Char → Except ParseError (Value × List Char)
  | 0, _, _, _, _ => .error .notJson
  | f + 1, depth, a, first, l =>
    match first, ws l with
    | true, ']' :: r => .ok (.arr [], r)
    | _, _ =>
      match value md f (depth + 1) l with
      | .error e => .error e
      | .ok (v, r) =>
        match ws r with
        | ',' :: r => elements md f depth (a ++ [v]) false r
        | ']' :: r => .ok (.arr (a ++ [v]), r)
        | _ => .error .notJson
end

/-- json.rs `parse_with` after the UTF-8 check: one value, then only whitespace. Each nested call consumes a
character or is one of at most two calls in a row that do not, so `3 * length + 3` fuel is never the bound that
stops the reader (the lemma `fuel_enough` NOTES.md names as open). -/
def parseChars (md : Mode) (cs : List Char) : Except ParseError Value :=
  match value md (3 * cs.length + 3) 0 cs with
  | .error e => .error e
  | .ok (v, r) => if ws r = [] then .ok v else .error .notJson

/-- json.rs `parse_with`: `std::str::from_utf8`, refused as `NotUtf8`, then the reader. -/
def parseWith (md : Mode) (d : ByteArray) : Except ParseError Value :=
  match String.fromUTF8? d with
  | none => .error .notUtf8
  | some s => parseChars md s.toList

/-- json.rs `parse`. -/
def parse (d : ByteArray) : Except ParseError Value := parseWith ⟨false, usizeMax⟩ d
/-- json.rs `parse_unique`. -/
def parseUnique (d : ByteArray) : Except ParseError Value := parseWith ⟨true, declarationMaxNesting⟩ d

/-! The writer. -/

def hexDigit (n : Nat) : Char := if n < 10 then Char.ofNat (48 + n) else Char.ofNat (87 + n)

/-- json.rs `write_str`'s per-character escape. -/
def escChar (c : Char) : List Char :=
  if c = '"' then ['\\', '"']
  else if c = '\\' then ['\\', '\\']
  else if c = '\n' then ['\\', 'n']
  else if c = '\r' then ['\\', 'r']
  else if c = '\t' then ['\\', 't']
  else if c = '\x08' then ['\\', 'b']
  else if c = '\x0c' then ['\\', 'f']
  else if c.toNat < 0x20 then ['\\', 'u', '0', '0', hexDigit (c.toNat / 16), hexDigit (c.toNat % 16)]
  else [c]

/-- json.rs `write_str`. -/
def writeStr (s : String) : List Char := '"' :: (s.toList.flatMap escChar ++ ['"'])

mutual
/-- json.rs `write` with key order as given. -/
def write : Value → List Char
  | .null => "null".toList
  | .bool true => "true".toList
  | .bool false => "false".toList
  | .int s => s.toList
  | .str s => writeStr s
  | .arr a => '[' :: (writeElems a ++ [']'])
  | .obj m => '{' :: (writeEntries m ++ ['}'])

def writeElems : List Value → List Char
  | [] => []
  | x :: xs => write x ++ writeElemsRest xs

def writeElemsRest : List Value → List Char
  | [] => []
  | x :: xs => ',' :: (write x ++ writeElemsRest xs)

def writeEntries : List (String × Value) → List Char
  | [] => []
  | (k, x) :: m => writeStr k ++ ':' :: (write x ++ writeEntriesRest m)

def writeEntriesRest : List (String × Value) → List Char
  | [] => []
  | (k, x) :: m => ',' :: (writeStr k ++ ':' :: (write x ++ writeEntriesRest m))
end

/-- Rust's stable `sort_by` on `String` keys: code point order, which `String`'s `≤` is. -/
def keyLe (a b : String × Value) : Bool := decide (a.1 ≤ b.1)

def sortEntries (m : List (String × Value)) : List (String × Value) := m.mergeSort keyLe

mutual
/-- json.rs `write`'s `sorted` flag, applied first: every object's entries sorted by key, at every level. -/
def sortRec : Value → Value
  | .arr a => .arr (sortList a)
  | .obj m => .obj (sortEntries (sortObj m))
  | v => v

def sortList : List Value → List Value
  | [] => []
  | x :: xs => sortRec x :: sortList xs

def sortObj : List (String × Value) → List (String × Value)
  | [] => []
  | (k, x) :: m => (k, sortRec x) :: sortObj m
end

def toBytes (cs : List Char) : ByteArray := (String.ofList cs).toUTF8

/-- json.rs `canonical`. -/
def canonical (v : Value) : ByteArray := toBytes (write (sortRec v))
/-- json.rs `ordered`. -/
def ordered (v : Value) : ByteArray := toBytes (write v)

/-! The reader's theorems. -/

/-- The errors the reader can report once the bytes are UTF-8: never `notUtf8`, and `duplicateKey` only in the
unique mode. -/
def ReaderErr (md : Mode) (e : ParseError) : Prop := e ≠ .notUtf8 ∧ (md.unique = false → e ≠ .duplicateKey)

/-- A string body is refused only as not JSON or as a lone surrogate. -/
theorem strBody_err (acc l : List Char) : ∀ e, strBody acc l = .error e → e = .notJson ∨ e = .surrogate := by
  fun_induction strBody acc l <;> intro e h <;> (try simp only [strBody] at h) <;> (try simp_all) <;> (try (cases h <;> simp))

/-- A number is refused only as not JSON, as a float, or for more than 4300 digits. -/
theorem number_err (l : List Char) (e : ParseError) (h : number l = .error e) :
    e = .notJson ∨ e = .float ∨ e = .intDigits := by
  dsimp only [number] at h
  split at h <;> (try split at h) <;> (try simp only [numberTail] at h) <;> (try split at h) <;> (try split at h) <;>
    simp at h <;> simp [← h]

theorem literal_err (w : List Char) (v : Value) (l : List Char) (e : ParseError)
    (h : literal w v l = .error e) : e = .notJson := by
  unfold literal at h; split at h <;> simp_all

theorem insert_unique_false (m : List (String × Value)) (k : String) (v : Value) : insert false m k v ≠ none := by
  induction m with
  | nil => simp [insert]
  | cons p m ih => obtain ⟨k', v'⟩ := p; unfold insert; split <;> simp_all

theorem readerErr_of {md : Mode} {e : ParseError} (h : e = .notJson ∨ e = .surrogate ∨ e = .float ∨ e = .intDigits ∨ e = .depth) :
    ReaderErr md e := by
  rcases h with h | h | h | h | h <;> subst h <;> simp [ReaderErr]

/-- **The reader's refusal set after the UTF-8 check**, over every fuel, depth and character list. -/
theorem reader_err (md : Mode) (f : Nat) :
    (∀ d l e, value md f d l = .error e → ReaderErr md e) ∧
    (∀ d m b l e, members md f d m b l = .error e → ReaderErr md e) ∧
    (∀ d a b l e, elements md f d a b l = .error e → ReaderErr md e) := by
  induction f with
  | zero => exact ⟨fun _ _ _ h => by simp [value] at h; simp [← h, ReaderErr],
      fun _ _ _ _ _ h => by simp [members] at h; simp [← h, ReaderErr],
      fun _ _ _ _ _ h => by simp [elements] at h; simp [← h, ReaderErr]⟩
  | succ f ih =>
    obtain ⟨h1, h2, h3⟩ := ih
    refine ⟨fun d l e h => ?_, fun d m b l e h => ?_, fun d a b l e h => ?_⟩
    · unfold value at h
      repeat' split at h
      all_goals (try (simp only [Except.error.injEq] at h; subst h))
      all_goals first
        | (simp at h; done)
        | (simp [ReaderErr]; done)
        | exact h1 _ _ _ ‹_›
        | exact h2 _ _ _ _ _ ‹_›
        | exact h3 _ _ _ _ _ ‹_›
        | (rcases strBody_err _ _ _ ‹_› with h' | h' <;> subst h' <;> simp [ReaderErr])
        | (have h' := literal_err _ _ _ _ h; subst h'; simp [ReaderErr])
        | (rcases number_err _ _ h with h' | h' | h' <;> subst h' <;> simp [ReaderErr])
        | (simp only [ReaderErr]; refine ⟨by simp, fun hu => ?_⟩
           rename_i hins; rw [hu] at hins; exact absurd hins (insert_unique_false _ _ _))
    · unfold members at h
      repeat' split at h
      all_goals (try (simp only [Except.error.injEq] at h; subst h))
      all_goals first
        | (simp at h; done)
        | (simp [ReaderErr]; done)
        | exact h1 _ _ _ ‹_›
        | exact h2 _ _ _ _ _ ‹_›
        | exact h3 _ _ _ _ _ ‹_›
        | (rcases strBody_err _ _ _ ‹_› with h' | h' <;> subst h' <;> simp [ReaderErr])
        | (have h' := literal_err _ _ _ _ h; subst h'; simp [ReaderErr])
        | (rcases number_err _ _ h with h' | h' | h' <;> subst h' <;> simp [ReaderErr])
        | (simp only [ReaderErr]; refine ⟨by simp, fun hu => ?_⟩
           rename_i hins; rw [hu] at hins; exact absurd hins (insert_unique_false _ _ _))
    · unfold elements at h
      repeat' split at h
      all_goals (try (simp only [Except.error.injEq] at h; subst h))
      all_goals first
        | (simp at h; done)
        | (simp [ReaderErr]; done)
        | exact h1 _ _ _ ‹_›
        | exact h2 _ _ _ _ _ ‹_›
        | exact h3 _ _ _ _ _ ‹_›
        | (rcases strBody_err _ _ _ ‹_› with h' | h' <;> subst h' <;> simp [ReaderErr])
        | (have h' := literal_err _ _ _ _ h; subst h'; simp [ReaderErr])
        | (rcases number_err _ _ h with h' | h' | h' <;> subst h' <;> simp [ReaderErr])
        | (simp only [ReaderErr]; refine ⟨by simp, fun hu => ?_⟩
           rename_i hins; rw [hu] at hins; exact absurd hins (insert_unique_false _ _ _))

theorem parseChars_err (md : Mode) (cs : List Char) (e : ParseError) (h : parseChars md cs = .error e) :
    ReaderErr md e := by
  unfold parseChars at h
  split at h
  · simp only [Except.error.injEq] at h; subst h; exact (reader_err md _).1 _ _ _ ‹_›
  · split at h <;> simp at h; subst h; simp [ReaderErr]

/-- **`NotUtf8` is exactly M-UTF8's ill-formedness**: on every byte string, the reader reports `NotUtf8` if and only
if the bytes are not well-formed UTF-8 (`Assure.Utf8.WellFormed`, RFC 3629 §4 and Unicode §3.9 D92). -/
theorem parseWith_notUtf8_iff (md : Mode) (d : ByteArray) :
    parseWith md d = .error .notUtf8 ↔ ¬ Utf8.WellFormed d.toList := by
  rw [← Utf8.fromUTF8?_isSome_iff]
  unfold parseWith
  split
  · rename_i hs; simp [hs]
  · rename_i s hs; simp only [hs, Option.isSome_some, not_true_eq_false, iff_false]
    intro h; exact (parseChars_err md _ _ h).1 rfl

/-- A value is read only from well-formed UTF-8. -/
theorem parseWith_ok_wellFormed (md : Mode) (d : ByteArray) (v : Value) (h : parseWith md d = .ok v) :
    Utf8.WellFormed d.toList := by
  rw [← Utf8.fromUTF8?_isSome_iff]
  unfold parseWith at h
  split at h
  · simp at h
  · rename_i s hs; simp [hs]

/-- **`parse` never refuses a duplicate key** (it keeps the first place and the last value). -/
theorem parse_ne_duplicateKey (d : ByteArray) : parse d ≠ .error .duplicateKey := by
  intro h
  unfold parse parseWith at h
  split at h
  · simp at h
  · exact (parseChars_err _ _ _ h).2 rfl rfl

/-- **The reason texts tell the refusals apart**: `ParseError::reason` is injective (a case split over the seven
constructors; the string inequalities are decided by `simp`, NOTES.md names this bounded step). -/
theorem reason_injective (a b : ParseError) (h : a.reason = b.reason) : a = b := by
  cases a <;> cases b <;> simp_all [ParseError.reason]

/-- Containers nested at most `k` deep (an array or object at the top is 1). -/
inductive NestLe : Nat → Value → Prop
  | null (k : Nat) : NestLe k .null
  | bool (k : Nat) (b : Bool) : NestLe k (.bool b)
  | int (k : Nat) (s : String) : NestLe k (.int s)
  | str (k : Nat) (s : String) : NestLe k (.str s)
  | arr (k : Nat) (a : List Value) : (∀ x ∈ a, NestLe k x) → NestLe (k + 1) (.arr a)
  | obj (k : Nat) (m : List (String × Value)) : (∀ p ∈ m, NestLe k p.2) → NestLe (k + 1) (.obj m)

theorem literal_ok (w : List Char) (v v' : Value) (l r : List Char) (h : literal w v l = .ok (v', r)) : v' = v := by
  unfold literal at h; split at h <;> simp_all

theorem number_ok (l r : List Char) (v : Value) (h : number l = .ok (v, r)) : ∃ s, v = .int s := by
  dsimp only [number] at h
  split at h <;> (try split at h) <;> (try simp only [numberTail] at h) <;> (try split at h) <;> (try split at h) <;>
    simp at h <;> exact ⟨_, h.1.symm⟩

theorem insert_all (P : Value → Prop) (u : Bool) (m m' : List (String × Value)) (k : String) (v : Value)
    (hm : ∀ p ∈ m, P p.2) (hv : P v) (h : insert u m k v = some m') : ∀ p ∈ m', P p.2 := by
  induction m generalizing m' with
  | nil => simp [insert] at h; subst h; simpa using hv
  | cons q m ih =>
    obtain ⟨k', v'⟩ := q
    unfold insert at h
    split at h
    · split at h
      · simp at h
      · simp at h; subst h; intro p hp; simp at hp
        rcases hp with hp | hp
        · subst hp; exact hv
        · exact hm p (by simp [hp])
    · cases h' : insert u m k v with
      | none => simp [h'] at h
      | some m'' =>
        simp [h'] at h; subst h; intro p hp; simp at hp
        rcases hp with hp | hp
        · subst hp; exact hm _ (by simp)
        · exact ih m'' (fun p hp => hm p (by simp [hp])) h' p (by simpa using hp)

/-- The nesting invariant: a value read at depth `d` nests at most `nesting - d` deep. -/
theorem reader_nest (md : Mode) (f : Nat) :
    (∀ d l v r, value md f d l = .ok (v, r) → NestLe (md.nesting - d) v) ∧
    (∀ d m b l v r, members md f d m b l = .ok (v, r) → d < md.nesting →
      (∀ p ∈ m, NestLe (md.nesting - (d + 1)) p.2) → NestLe (md.nesting - d) v) ∧
    (∀ d a b l v r, elements md f d a b l = .ok (v, r) → d < md.nesting →
      (∀ x ∈ a, NestLe (md.nesting - (d + 1)) x) → NestLe (md.nesting - d) v) := by
  induction f with
  | zero => exact ⟨fun _ _ _ _ h => by simp [value] at h, fun _ _ _ _ _ _ h => by simp [members] at h,
      fun _ _ _ _ _ _ h => by simp [elements] at h⟩
  | succ f ih =>
    obtain ⟨h1, h2, h3⟩ := ih
    refine ⟨fun d l v r h => ?_, fun d m b l v r h hd hm => ?_, fun d a b l v r h hd ha => ?_⟩
    · unfold value at h
      repeat' split at h
      all_goals (try (simp only [Except.ok.injEq, Prod.mk.injEq] at h; obtain ⟨rfl, rfl⟩ := h))
      all_goals first
        | (simp at h; done)
        | exact NestLe.str _ _
        | (have := literal_ok _ _ _ _ _ h; subst this; constructor)
        | (obtain ⟨s, rfl⟩ := number_ok _ _ _ h; constructor)
        | (exact h2 _ _ _ _ _ _ h (by clear h1 h2 h3 h; simp_all <;> omega) (by simp))
        | (exact h3 _ _ _ _ _ _ h (by clear h1 h2 h3 h; simp_all <;> omega) (by simp))
        | skip
    · unfold members at h
      repeat' split at h
      all_goals (try (simp only [Except.ok.injEq, Prod.mk.injEq] at h; obtain ⟨rfl, rfl⟩ := h))
      all_goals first
        | (simp at h; done)
        | (rw [show md.nesting - d = md.nesting - (d + 1) + 1 by omega]; refine NestLe.obj _ _ ?_; intro p hp; simp at hp; done)
        | (rw [show md.nesting - d = md.nesting - (d + 1) + 1 by omega]
           exact NestLe.obj _ _ (insert_all _ _ _ _ _ _ hm (h1 _ _ _ _ ‹_›) ‹_›))
        | (exact h2 _ _ _ _ _ _ h hd (insert_all _ _ _ _ _ _ hm (h1 _ _ _ _ ‹_›) ‹_›))
        | skip
    · unfold elements at h
      repeat' split at h
      all_goals (try (simp only [Except.ok.injEq, Prod.mk.injEq] at h; obtain ⟨rfl, rfl⟩ := h))
      all_goals first
        | (simp at h; done)
        | (rw [show md.nesting - d = md.nesting - (d + 1) + 1 by omega]; refine NestLe.arr _ _ ?_; intro p hp; simp at hp; done)
        | (rw [show md.nesting - d = md.nesting - (d + 1) + 1 by omega]
           refine NestLe.arr _ _ (fun x hx => ?_); simp at hx
           rcases hx with hx | hx
           · exact ha x hx
           · subst hx; exact h1 _ _ _ _ ‹_›)
        | (refine h3 _ _ _ _ _ _ h hd (fun x hx => ?_); simp at hx
           rcases hx with hx | hx
           · exact ha x hx
           · subst hx; exact h1 _ _ _ _ ‹_›)
        | skip

theorem parseChars_nest (md : Mode) (cs : List Char) (v : Value) (h : parseChars md cs = .ok v) :
    NestLe md.nesting v := by
  unfold parseChars at h
  split at h
  · simp at h
  · split at h
    · simp only [Except.ok.injEq] at h; subst h
      have := (reader_nest md _).1 _ _ _ _ ‹_›
      simpa using this
    · simp at h

/-- **`parse_unique` keeps the declaration's nesting limit**: every value it returns nests containers at most
`declarationMaxNesting` (256) deep. -/
theorem parseUnique_nest (d : ByteArray) (v : Value) (h : parseUnique d = .ok v) :
    NestLe declarationMaxNesting v := by
  unfold parseUnique parseWith at h
  split at h
  · simp at h
  · exact parseChars_nest _ _ _ h

theorem insert_keys (u : Bool) (m m' : List (String × Value)) (k : String) (v : Value)
    (h : insert u m k v = some m') : ∀ p ∈ m', p.1 ∈ m.map Prod.fst ∨ p.1 = k := by
  induction m generalizing m' with
  | nil => simp [insert] at h; subst h; simp
  | cons q m ih =>
    obtain ⟨k', v'⟩ := q
    unfold insert at h
    split at h
    · split at h
      · simp at h
      · simp at h; subst h; intro p hp; simp at hp
        rcases hp with hp | hp
        · subst hp; simp
        · left; simp; exact Or.inr ⟨p.2, hp⟩
    · cases h' : insert u m k v with
      | none => simp [h'] at h
      | some m'' =>
        simp [h'] at h; subst h; intro p hp; simp at hp
        rcases hp with hp | hp
        · subst hp; simp
        · rcases ih m'' h' p (by simpa using hp) with h2 | h2
          · left; simp at h2 ⊢; exact Or.inr h2
          · right; exact h2

/-- json.rs's insertion keeps an object's keys distinct. -/
theorem insert_nodup (u : Bool) (m m' : List (String × Value)) (k : String) (v : Value)
    (hm : (m.map Prod.fst).Nodup) (h : insert u m k v = some m') : (m'.map Prod.fst).Nodup := by
  induction m generalizing m' with
  | nil => simp [insert] at h; subst h; simp
  | cons q m ih =>
    obtain ⟨k', v'⟩ := q
    simp only [List.map_cons, List.nodup_cons] at hm
    unfold insert at h
    split at h
    · split at h
      · simp at h
      · simp at h; subst h; rename_i hk _; subst hk; simpa using hm
    · cases h' : insert u m k v with
      | none => simp [h'] at h
      | some m'' =>
        simp [h'] at h; subst h
        simp only [List.map_cons, List.nodup_cons]
        refine ⟨fun hk => ?_, ih m'' hm.2 h'⟩
        simp at hk
        obtain ⟨b, hb⟩ := hk
        rcases insert_keys _ _ _ _ _ h' _ hb with h2 | h2
        · exact hm.1 h2
        · rename_i hne; exact hne h2

/-- Every object, at every level, has pairwise distinct keys. -/
inductive KeysDistinct : Value → Prop
  | null : KeysDistinct .null
  | bool (b : Bool) : KeysDistinct (.bool b)
  | int (s : String) : KeysDistinct (.int s)
  | str (s : String) : KeysDistinct (.str s)
  | arr (a : List Value) : (∀ x ∈ a, KeysDistinct x) → KeysDistinct (.arr a)
  | obj (m : List (String × Value)) : (∀ p ∈ m, KeysDistinct p.2) → (m.map Prod.fst).Nodup → KeysDistinct (.obj m)

/-- The distinct-keys invariant of the reader. -/
theorem reader_keys (md : Mode) (f : Nat) :
    (∀ d l v r, value md f d l = .ok (v, r) → KeysDistinct v) ∧
    (∀ d m b l v r, members md f d m b l = .ok (v, r) →
      (∀ p ∈ m, KeysDistinct p.2) → (m.map Prod.fst).Nodup → KeysDistinct v) ∧
    (∀ d a b l v r, elements md f d a b l = .ok (v, r) → (∀ x ∈ a, KeysDistinct x) → KeysDistinct v) := by
  induction f with
  | zero => exact ⟨fun _ _ _ _ h => by simp [value] at h, fun _ _ _ _ _ _ h => by simp [members] at h,
      fun _ _ _ _ _ _ h => by simp [elements] at h⟩
  | succ f ih =>
    obtain ⟨h1, h2, h3⟩ := ih
    refine ⟨fun d l v r h => ?_, fun d m b l v r h hm hn => ?_, fun d a b l v r h ha => ?_⟩
    · unfold value at h
      repeat' split at h
      all_goals (try (simp only [Except.ok.injEq, Prod.mk.injEq] at h; obtain ⟨rfl, rfl⟩ := h))
      all_goals first
        | (simp at h; done)
        | exact KeysDistinct.str _
        | (have := literal_ok _ _ _ _ _ h; subst this; constructor)
        | (obtain ⟨s, rfl⟩ := number_ok _ _ _ h; constructor)
        | (exact h2 _ _ _ _ _ _ h (by simp) (by simp))
        | (exact h3 _ _ _ _ _ _ h (by simp))
    · unfold members at h
      repeat' split at h
      all_goals (try (simp only [Except.ok.injEq, Prod.mk.injEq] at h; obtain ⟨rfl, rfl⟩ := h))
      all_goals first
        | (simp at h; done)
        | (refine KeysDistinct.obj _ ?_ (by simp); intro p hp; simp at hp; done)
        | (exact KeysDistinct.obj _ (insert_all _ _ _ _ _ _ hm (h1 _ _ _ _ ‹_›) ‹_›) (insert_nodup _ _ _ _ _ hn ‹_›))
        | (exact h2 _ _ _ _ _ _ h (insert_all _ _ _ _ _ _ hm (h1 _ _ _ _ ‹_›) ‹_›) (insert_nodup _ _ _ _ _ hn ‹_›))
    · unfold elements at h
      repeat' split at h
      all_goals (try (simp only [Except.ok.injEq, Prod.mk.injEq] at h; obtain ⟨rfl, rfl⟩ := h))
      all_goals first
        | (simp at h; done)
        | (refine KeysDistinct.arr _ ?_; intro p hp; simp at hp; done)
        | (refine KeysDistinct.arr _ (fun x hx => ?_); simp at hx
           rcases hx with hx | hx
           · exact ha x hx
           · subst hx; exact h1 _ _ _ _ ‹_›)
        | (refine h3 _ _ _ _ _ _ h (fun x hx => ?_); simp at hx
           rcases hx with hx | hx
           · exact ha x hx
           · subst hx; exact h1 _ _ _ _ ‹_›)

/-- **Every value either reader returns has distinct keys in every object** (`parse` keeps a repeated key's first
place with its last value; `parse_unique` refuses it). -/
theorem parseWith_keysDistinct (md : Mode) (d : ByteArray) (v : Value) (h : parseWith md d = .ok v) :
    KeysDistinct v := by
  unfold parseWith parseChars at h
  split at h
  · simp at h
  · split at h
    · simp at h
    · split at h
      · simp only [Except.ok.injEq] at h; subst h
        exact (reader_keys md _).1 _ _ _ _ ‹_›
      · simp at h

theorem keyLe_trans (a b c : String × Value) (h1 : keyLe a b = true) (h2 : keyLe b c = true) : keyLe a c = true := by
  simp only [keyLe, decide_eq_true_eq] at *; exact String.le_trans h1 h2

theorem keyLe_total (a b : String × Value) : (keyLe a b || keyLe b a) = true := by
  simp only [keyLe, Bool.or_eq_true, decide_eq_true_eq]; exact String.le_total _ _

/-- **`canonical` writes every object's entries in key order**: `sortEntries` is ordered by `≤` on keys. -/
theorem sortEntries_sorted (m : List (String × Value)) : (sortEntries m).Pairwise (fun a b => a.1 ≤ b.1) := by
  exact (List.pairwise_mergeSort keyLe_trans keyLe_total m).imp (fun h => by simpa [keyLe] using h)

/-- `canonical` drops and adds no entry: `sortEntries` is a permutation. -/
theorem sortEntries_perm (m : List (String × Value)) : (sortEntries m).Perm m := List.mergeSort_perm m keyLe

/-- **`ordered` keeps key order**: an object is written as its entries in the order the value holds them. -/
theorem ordered_obj (m : List (String × Value)) : ordered (.obj m) = toBytes ('{' :: (writeEntries m ++ ['}'])) := by
  simp [ordered, write]

theorem canonical_obj (m : List (String × Value)) :
    canonical (.obj m) = toBytes ('{' :: (writeEntries (sortEntries (sortObj m)) ++ ['}'])) := by
  simp [canonical, sortRec, write]

/-- The keys `sortObj` leaves are the object's keys, in place. -/
theorem sortObj_keys (m : List (String × Value)) : (sortObj m).map Prod.fst = m.map Prod.fst := by
  induction m with
  | nil => simp [sortObj]
  | cons p m ih => obtain ⟨k, x⟩ := p; simp [sortObj, ih]

/-- The writers' output is the UTF-8 encoding of the written characters, so it is well-formed (M-UTF8). -/
theorem toBytes_wellFormed (cs : List Char) : Utf8.WellFormed (toBytes cs).toList := by
  rw [← Utf8.validateUTF8_iff, ByteArray.validateUTF8_eq_true_iff, toBytes, String.toUTF8_eq_toByteArray]
  exact (String.ofList cs).isValidUTF8
/-! The string round trip. -/

/-- `hexDigit` and `hexVal` agree on the sixteen digits (a case split over `k < 16`, each case a closed `rfl`). -/
theorem hexVal_hexDigit (k : Nat) (hk : k < 16) : hexVal (hexDigit k) = some k := by
  match k, hk with
  | 0, _ | 1, _ | 2, _ | 3, _ | 4, _ | 5, _ | 6, _ | 7, _ | 8, _ | 9, _ | 10, _ | 11, _ | 12, _ | 13, _ | 14, _
  | 15, _ => rfl
  | _ + 16, h => omega

/-- **Each written character reads back as itself**: json.rs's `string` undoes `write_str`'s escape of `c`. -/
theorem strBody_escChar (c : Char) (acc r : List Char) : strBody acc (escChar c ++ r) = strBody (c :: acc) r := by
  unfold escChar
  by_cases h1 : c = '"'
  · subst h1; simp [strBody]
  by_cases h2 : c = '\\'
  · subst h2; simp [strBody]
  by_cases h3 : c = '\n'
  · subst h3; simp [strBody]
  by_cases h4 : c = '\r'
  · subst h4; simp [strBody]
  by_cases h5 : c = '\t'
  · subst h5; simp [strBody]
  by_cases h6 : c = '\x08'
  · subst h6; simp [strBody]
  by_cases h7 : c = '\x0c'
  · subst h7; simp [strBody]
  simp only [h1, h2, h3, h4, h5, h6, h7, ite_false]
  by_cases h8 : c.toNat < 0x20
  · simp only [h8, ite_true]
    have hq : hexQuad '0' '0' (hexDigit (c.toNat / 16)) (hexDigit (c.toNat % 16)) = some c.toNat := by
      simp only [hexQuad, hexVal_hexDigit _ (by omega : c.toNat / 16 < 16), hexVal_hexDigit _ (by omega : c.toNat % 16 < 16)]
      simp [hexVal]; omega
    simp [strBody, hq]
    rw [ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_left (by simp [validCp]; omega)]
  · simp only [h8, ite_false, List.singleton_append]
    conv => lhs; unfold strBody
    simp [h1, h2, h8]

/-- **The reader reads back what the writer writes for a string**: over every string body and continuation. -/
theorem strBody_writeStr_tail (cs acc r : List Char) :
    strBody acc (cs.flatMap escChar ++ '"' :: r) = .ok (String.ofList (acc.reverse ++ cs), r) := by
  induction cs generalizing acc with
  | nil =>
    simp only [List.flatMap_nil, List.nil_append, List.append_nil]
    conv => lhs; unfold strBody
    simp
  | cons c cs ih => rw [List.flatMap_cons, List.append_assoc, strBody_escChar, ih]; simp

/-- The written string, opening quote and all, read by json.rs's `string` (the `"` seen by `value`). -/
theorem strBody_writeStr (s : String) (r : List Char) :
    strBody [] ((writeStr s).tail ++ r) = .ok (s, r) := by
  simp [writeStr, List.append_assoc, strBody_writeStr_tail]

/-- **`write_str` is injective**: two strings with the same written form are equal. -/
theorem writeStr_inj (s t : String) (h : writeStr s = writeStr t) : s = t := by
  have hs := strBody_writeStr s []
  rw [h, strBody_writeStr t []] at hs
  simp only [Except.ok.injEq, Prod.mk.injEq] at hs
  exact hs.1.symm

/-- **A written string reads back as that string value**, at every depth within MAX_DEPTH, every fuel and in either
mode, whatever follows it. -/
theorem value_writeStr (md : Mode) (f d : Nat) (s : String) (r : List Char) (hd : d ≤ maxDepth) :
    value md (f + 1) d (writeStr s ++ r) = .ok (.str s, r) := by
  have h := strBody_writeStr s r
  simp only [writeStr, List.tail_cons, List.append_assoc, List.singleton_append] at h
  simp only [value, writeStr, List.cons_append, ws, isWs]
  rw [ite_eq_right (by omega)]
  simp [h]
end Assure.K1Json
