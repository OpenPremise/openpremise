/-
M-GUNICORN-BODY-FRAMING: gunicorn's body framing of a parsed request, at 23.0.0 and 26.2.0.

The behaviour of `Message.set_body_reader`, as the override `Request.set_body_reader` calls it at the end of
the constructor `gunicorn.http.message.Request(cfg, unreader, peer_addr)`: a scan of the header fields in
order, then the version test, the test for a kept length beside chunked, and the choice of a reader.

The statement is in `premises/nodes/M-GUNICORN-BODY-FRAMING/CITATION.json`; the clause numbers in the
comments below are its clause numbers. This node has no parameter: every call the decision makes is a
builtin of the interpreter or a constructor or method of the release whose lines are cited.
-/

namespace Assure.GunicornBodyFraming

/-! ## Types -/

/-- The header an `InvalidHeader` names in its `hdr` attribute. -/
inductive Hdr where
  | contentLength      -- the str CONTENT-LENGTH
  | transferEncoding   -- the str TRANSFER-ENCODING
  deriving Repr, DecidableEq

/-- A header field's name, by the three the domain allows. -/
inductive Name where
  | contentLength      -- CONTENT-LENGTH
  | transferEncoding   -- TRANSFER-ENCODING
  | other              -- X-PAD
  deriving Repr, DecidableEq

/-- One header field as the parse leaves it: its name and its value's code points. -/
structure Field where
  name : Name
  value : List Nat
  deriving Repr, DecidableEq

/-- What the decision reads: the version (1, minor) and the header fields in their order. -/
structure Req where
  minor : Nat
  fields : List Field
  deriving Repr, DecidableEq

inductive Outcome where
  | invalidHeader (h : Hdr)              -- clauses 2, 4, 7, 8 and 10: InvalidHeader with that hdr
  | unsupported (value : List Nat)       -- clause 5: UnsupportedTransferCoding, hdr the whole field value
  | chunked (mustClose : Bool)           -- clause 9: a ChunkedReader, and must_close
  | length (n : Nat) (mustClose : Bool)  -- clauses 11 and 12: a LengthReader of that length, and must_close
  deriving Repr, DecidableEq

/-- Clause 3: how one piece of a TRANSFER-ENCODING value reads. -/
inductive Coding where
  | chunked            -- chunked
  | identity           -- identity
  | compressed         -- compress, deflate or gzip
  | unknown            -- any other piece
  deriving Repr, DecidableEq

/-- Clause 3: the value cut at each byte `sep`, as the interpreter's `str.split` cuts, empty pieces kept. -/
def splitOn (sep : Nat) : List Nat → List (List Nat)
  | [] => [[]]
  | c :: r =>
    if c = sep then [] :: splitOn sep r
    else match splitOn sep r with
      | [] => [[c]]
      | l :: ls => (c :: l) :: ls

/-- The white space a piece of a value in the domain can hold: tab and space. -/
def isBlank (c : Nat) : Bool := c == 9 || c == 32

/-- Clause 3: `str.strip` with no argument, on a piece of a value in the domain. -/
def strip (e : List Nat) : List Nat :=
  ((e.dropWhile isBlank).reverse.dropWhile isBlank).reverse

/-- Clause 3: `str.lower` on a byte of a value in the domain. -/
def lowerAscii (c : Nat) : Nat := if 65 ≤ c ∧ c ≤ 90 then c + 32 else c

/-- Clause 3 as a function: the piece stripped and lowered, against the five coding names. -/
def codingOf (e : List Nat) : Coding :=
  let w := (strip e).map lowerAscii
  if w = [99, 104, 117, 110, 107, 101, 100] then Coding.chunked
  else if w = [105, 100, 101, 110, 116, 105, 116, 121] then Coding.identity
  else if w = [99, 111, 109, 112, 114, 101, 115, 115] ∨ w = [100, 101, 102, 108, 97, 116, 101]
      ∨ w = [103, 122, 105, 112] then Coding.compressed
  else Coding.unknown

/-- Clauses 10 and 11 as a function: `str.isnumeric` and `int` on a value in the domain, which holds no
    byte above 126; a nonempty run of the digits 0 to 9 gives its decimal value, anything else none. -/
def digitsValue (v : List Nat) : Option Nat :=
  if v ≠ [] ∧ v.all (fun c => decide (48 ≤ c) && decide (c ≤ 57)) = true then
    some (v.foldl (fun a c => 10 * a + (c - 48)) 0)
  else none

/-! ## The program, from the control flow of `Message.set_body_reader` and `Request.set_body_reader` -/

/-- The scan's state across the loop: the method's two locals `chunked` and `content_length` (`none` for
    None), and whether a call of `force_close` on the object has set `must_close` to True. -/
structure Scan where
  chunked : Bool
  contentLength : Option (List Nat)
  closed : Bool
  deriving Repr, DecidableEq

/-- Where the loop stands: going on with the scan's state, or ended by a raise. -/
inductive Step where
  | go (s : Scan)
  | raised (o : Outcome)
  deriving Repr, DecidableEq

/-- The inner loop `for val in vals` over the pieces of one TRANSFER-ENCODING value `value`. -/
def readPieces (value : List Nat) : Scan → List (List Nat) → Step
  | s, [] => Step.go s
  | s, e :: es =>
    match codingOf e with
    | Coding.chunked =>
      if s.chunked then Step.raised (Outcome.invalidHeader Hdr.transferEncoding)
      else readPieces value ⟨true, s.contentLength, s.closed⟩ es
    | Coding.identity =>
      if s.chunked then Step.raised (Outcome.invalidHeader Hdr.transferEncoding)
      else readPieces value s es
    | Coding.compressed =>
      if s.chunked then Step.raised (Outcome.invalidHeader Hdr.transferEncoding)
      else readPieces value ⟨s.chunked, s.contentLength, true⟩ es
    | Coding.unknown => Step.raised (Outcome.unsupported value)

/-- The outer loop `for (name, value) in self.headers`. -/
def readFields : Scan → List Field → Step
  | s, [] => Step.go s
  | s, f :: fs =>
    match f.name with
    | Name.contentLength =>
      match s.contentLength with
      | some _ => Step.raised (Outcome.invalidHeader Hdr.contentLength)
      | none => readFields ⟨s.chunked, some f.value, s.closed⟩ fs
    | Name.transferEncoding =>
      match readPieces f.value s (splitOn 44 f.value) with
      | Step.raised o => Step.raised o
      | Step.go s' => readFields s' fs
    | Name.other => readFields s fs

/-- The body framing: the loop from `chunked = False`, `content_length = None` and `must_close` False,
    then the tests after it, and the override's replacement of an `EOFReader` by a `LengthReader` of 0. -/
def bodyFraming (r : Req) : Outcome :=
  match readFields ⟨false, none, false⟩ r.fields with
  | Step.raised o => o
  | Step.go s =>
    if s.chunked then
      if r.minor < 1 then Outcome.invalidHeader Hdr.transferEncoding
      else match s.contentLength with
        | some _ => Outcome.invalidHeader Hdr.contentLength
        | none => Outcome.chunked s.closed
    else match s.contentLength with
      | some v =>
        match digitsValue v with
        | some n => Outcome.length n s.closed
        | none => Outcome.invalidHeader Hdr.contentLength
      | none => Outcome.length 0 s.closed

/-! ## The Prop, from the statement's clauses -/

/-- The five coding names of clause 3, by code points. -/
def wordChunked : List Nat := [99, 104, 117, 110, 107, 101, 100]
def wordIdentity : List Nat := [105, 100, 101, 110, 116, 105, 116, 121]
def wordCompress : List Nat := [99, 111, 109, 112, 114, 101, 115, 115]
def wordDeflate : List Nat := [100, 101, 102, 108, 97, 116, 101]
def wordGzip : List Nat := [103, 122, 105, 112]

/-- Clause 3: a piece, white space taken off both ends and lowered, reads as one coding. -/
inductive PieceReads : List Nat → Coding → Prop where
  /-- Clause 3: the piece reads as chunked. -/
  | chunked (e : List Nat) : (strip e).map lowerAscii = wordChunked → PieceReads e Coding.chunked
  /-- Clause 3: the piece reads as identity. -/
  | identity (e : List Nat) : (strip e).map lowerAscii = wordIdentity → PieceReads e Coding.identity
  /-- Clause 3: the piece reads as compress. -/
  | compress (e : List Nat) : (strip e).map lowerAscii = wordCompress → PieceReads e Coding.compressed
  /-- Clause 3: the piece reads as deflate. -/
  | deflate (e : List Nat) : (strip e).map lowerAscii = wordDeflate → PieceReads e Coding.compressed
  /-- Clause 3: the piece reads as gzip. -/
  | gzip (e : List Nat) : (strip e).map lowerAscii = wordGzip → PieceReads e Coding.compressed
  /-- Clause 3: the piece is none of the five names, and reads as no known coding. -/
  | unknown (e : List Nat) :
      (strip e).map lowerAscii ≠ wordChunked → (strip e).map lowerAscii ≠ wordIdentity →
      (strip e).map lowerAscii ≠ wordCompress → (strip e).map lowerAscii ≠ wordDeflate →
      (strip e).map lowerAscii ≠ wordGzip → PieceReads e Coding.unknown

/-- The decimal value of a run of digits: each digit times ten to the count of digits after it. -/
def decimalValue : List Nat → Nat
  | [] => 0
  | c :: r => (c - 48) * 10 ^ r.length + decimalValue r

/-- Clauses 10 and 11: a value that is a nonempty run of the digits 0 to 9, and its decimal value. -/
def DigitsRead (v : List Nat) (n : Nat) : Prop :=
  v ≠ [] ∧ (∀ c ∈ v, 48 ≤ c ∧ c ≤ 57) ∧ n = decimalValue v

/-- Where the scan of clause 1 stands at its end: done with whether a piece read as chunked, the kept
    length value and whether `force_close` was called, or ended at a field or piece with an outcome. -/
inductive ScanEnd where
  | done (chunked : Bool) (kept : Option (List Nat)) (closed : Bool)
  | ended (o : Outcome)

/-- Clauses 3 to 6: the pieces of the TRANSFER-ENCODING value `v`, read in order from the scan's state
    (whether a piece read as chunked, the kept length, whether `force_close` was called). -/
inductive PiecesScan (v : List Nat) : Bool → Option (List Nat) → Bool → List (List Nat) → ScanEnd → Prop where
  /-- Clause 3: no piece is left, and the state is what the earlier pieces left. -/
  | nil (ch : Bool) (k : Option (List Nat)) (cl : Bool) : PiecesScan v ch k cl [] (ScanEnd.done ch k cl)
  /-- Clause 4: a piece that reads as chunked, identity or a compression after chunked was recorded. -/
  | afterChunked (k : Option (List Nat)) (cl : Bool) (e : List Nat) (es : List (List Nat)) (c : Coding) :
      PieceReads e c → c ≠ Coding.unknown →
      PiecesScan v true k cl (e :: es) (ScanEnd.ended (Outcome.invalidHeader Hdr.transferEncoding))
  /-- Clause 5: a piece that reads as no known coding, whatever came before it. -/
  | unknown (ch : Bool) (k : Option (List Nat)) (cl : Bool) (e : List Nat) (es : List (List Nat)) :
      PieceReads e Coding.unknown → PiecesScan v ch k cl (e :: es) (ScanEnd.ended (Outcome.unsupported v))
  /-- Clause 6: a piece that reads as chunked before any chunked one is recorded. -/
  | firstChunked (k : Option (List Nat)) (cl : Bool) (e : List Nat) (es : List (List Nat)) (res : ScanEnd) :
      PieceReads e Coding.chunked → PiecesScan v true k cl es res → PiecesScan v false k cl (e :: es) res
  /-- Clause 6: a piece that reads as identity before any chunked one changes nothing. -/
  | identity (k : Option (List Nat)) (cl : Bool) (e : List Nat) (es : List (List Nat)) (res : ScanEnd) :
      PieceReads e Coding.identity → PiecesScan v false k cl es res → PiecesScan v false k cl (e :: es) res
  /-- Clause 6: a compression before any chunked piece calls `force_close`. -/
  | compressed (k : Option (List Nat)) (cl : Bool) (e : List Nat) (es : List (List Nat)) (res : ScanEnd) :
      PieceReads e Coding.compressed → PiecesScan v false k true es res →
      PiecesScan v false k cl (e :: es) res

/-- Clauses 1 and 2: the fields read one at a time in order, from the scan's state. -/
inductive FieldsScan : Bool → Option (List Nat) → Bool → List Field → ScanEnd → Prop where
  /-- Clause 1: no field is left. -/
  | nil (ch : Bool) (k : Option (List Nat)) (cl : Bool) : FieldsScan ch k cl [] (ScanEnd.done ch k cl)
  /-- Clause 1: a field of another name is passed over. -/
  | other (ch : Bool) (k : Option (List Nat)) (cl : Bool) (f : Field) (fs : List Field) (res : ScanEnd) :
      f.name = Name.other → FieldsScan ch k cl fs res → FieldsScan ch k cl (f :: fs) res
  /-- Clause 1: the first CONTENT-LENGTH field's value is kept. -/
  | firstLength (ch : Bool) (cl : Bool) (f : Field) (fs : List Field) (res : ScanEnd) :
      f.name = Name.contentLength → FieldsScan ch (some f.value) cl fs res →
      FieldsScan ch none cl (f :: fs) res
  /-- Clause 2: a CONTENT-LENGTH field after an earlier one. -/
  | secondLength (ch : Bool) (w : List Nat) (cl : Bool) (f : Field) (fs : List Field) :
      f.name = Name.contentLength →
      FieldsScan ch (some w) cl (f :: fs) (ScanEnd.ended (Outcome.invalidHeader Hdr.contentLength))
  /-- Clauses 1 and 3 to 6: a TRANSFER-ENCODING field whose pieces end at none of them; the scan goes on. -/
  | coding (ch : Bool) (k : Option (List Nat)) (cl : Bool) (f : Field) (fs : List Field)
      (ch' : Bool) (k' : Option (List Nat)) (cl' : Bool) (res : ScanEnd) :
      f.name = Name.transferEncoding → PiecesScan f.value ch k cl (splitOn 44 f.value) (ScanEnd.done ch' k' cl') →
      FieldsScan ch' k' cl' fs res → FieldsScan ch k cl (f :: fs) res
  /-- Clauses 4 and 5: a TRANSFER-ENCODING field one of whose pieces ends the scan. -/
  | codingEnded (ch : Bool) (k : Option (List Nat)) (cl : Bool) (f : Field) (fs : List Field) (o : Outcome) :
      f.name = Name.transferEncoding → PiecesScan f.value ch k cl (splitOn 44 f.value) (ScanEnd.ended o) →
      FieldsScan ch k cl (f :: fs) (ScanEnd.ended o)

/-- Clauses 0 to 12: the outcome of the constructor's last step on the request's version and fields. -/
inductive FramesBody (r : Req) : Outcome → Prop where
  /-- Clauses 2, 4 and 5: the scan ends at a field or a piece. -/
  | scanEnded (o : Outcome) : FieldsScan false none false r.fields (ScanEnd.ended o) → FramesBody r o
  /-- Clause 7: chunked, and the version is below 1.1. -/
  | oldVersion (k : Option (List Nat)) (cl : Bool) :
      FieldsScan false none false r.fields (ScanEnd.done true k cl) → r.minor < 1 →
      FramesBody r (Outcome.invalidHeader Hdr.transferEncoding)
  /-- Clause 8: chunked at 1.1 or above, with a CONTENT-LENGTH field kept. -/
  | lengthBesideChunked (w : List Nat) (cl : Bool) :
      FieldsScan false none false r.fields (ScanEnd.done true (some w) cl) → 1 ≤ r.minor →
      FramesBody r (Outcome.invalidHeader Hdr.contentLength)
  /-- Clause 9: chunked at 1.1 or above with no CONTENT-LENGTH field: a ChunkedReader, and must_close. -/
  | chunked (cl : Bool) :
      FieldsScan false none false r.fields (ScanEnd.done true none cl) → 1 ≤ r.minor →
      FramesBody r (Outcome.chunked cl)
  /-- Clause 10: no chunked piece, and a kept length that is not a run of digits. -/
  | badLength (w : List Nat) (cl : Bool) :
      FieldsScan false none false r.fields (ScanEnd.done false (some w) cl) → (∀ n, ¬ DigitsRead w n) →
      FramesBody r (Outcome.invalidHeader Hdr.contentLength)
  /-- Clause 11: no chunked piece, and a kept length of digits: a LengthReader of their value. -/
  | length (w : List Nat) (n : Nat) (cl : Bool) :
      FieldsScan false none false r.fields (ScanEnd.done false (some w) cl) → DigitsRead w n →
      FramesBody r (Outcome.length n cl)
  /-- Clause 12: no chunked piece and no CONTENT-LENGTH field: the EOFReader replaced by a length of 0. -/
  | noLength (cl : Bool) :
      FieldsScan false none false r.fields (ScanEnd.done false none cl) → FramesBody r (Outcome.length 0 cl)

/-! ## The join -/

theorem pieceReads_iff (e : List Nat) (k : Coding) : PieceReads e k ↔ codingOf e = k := by
  constructor
  · intro h
    cases h with
    | chunked h => simp [codingOf, h, wordChunked]
    | identity h => simp [codingOf, h, wordIdentity]
    | compress h => simp [codingOf, h, wordCompress]
    | deflate h => simp [codingOf, h, wordDeflate]
    | gzip h => simp [codingOf, h, wordGzip]
    | unknown h1 h2 h3 h4 h5 =>
      simp only [wordChunked, wordIdentity, wordCompress, wordDeflate, wordGzip] at h1 h2 h3 h4 h5
      simp [codingOf, h1, h2, h3, h4, h5]
  · intro h
    subst h
    unfold codingOf
    simp only
    split
    · next h => exact PieceReads.chunked e h
    · split
      · next h => exact PieceReads.identity e h
      · split
        · next h =>
          rcases h with h | h | h
          · exact PieceReads.compress e h
          · exact PieceReads.deflate e h
          · exact PieceReads.gzip e h
        · next h1 h2 h3 =>
          apply PieceReads.unknown e h1 h2
          · exact fun h => h3 (Or.inl h)
          · exact fun h => h3 (Or.inr (Or.inl h))
          · exact fun h => h3 (Or.inr (Or.inr h))

theorem foldl_decimal (v : List Nat) (a : Nat) :
    v.foldl (fun a c => 10 * a + (c - 48)) a = a * 10 ^ v.length + decimalValue v := by
  induction v generalizing a with
  | nil => simp [decimalValue]
  | cons c r ih =>
    rw [List.foldl_cons, ih]
    simp only [decimalValue, List.length_cons, Nat.pow_succ]
    rw [Nat.add_mul, ← Nat.add_assoc, Nat.mul_comm 10 a, Nat.mul_assoc, Nat.mul_comm (10 ^ r.length) 10]

theorem digitsRead_iff (v : List Nat) (n : Nat) : DigitsRead v n ↔ digitsValue v = some n := by
  unfold DigitsRead digitsValue
  constructor
  · rintro ⟨hne, hall, rfl⟩
    have hall' : v.all (fun c => decide (48 ≤ c) && decide (c ≤ 57)) = true := by
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq]
      exact hall
    simp [hne, hall', foldl_decimal]
  · intro h
    split at h
    · next hc =>
      obtain ⟨hne, hall⟩ := hc
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hall
      cases h
      exact ⟨hne, hall, by simp [foldl_decimal]⟩
    · cases h

/-- The program's loop state read as the Prop's end of a scan. -/
def endOf : Step → ScanEnd
  | Step.go s => ScanEnd.done s.chunked s.contentLength s.closed
  | Step.raised o => ScanEnd.ended o

theorem readPieces_sound (v : List Nat) (es : List (List Nat)) (s : Scan) :
    PiecesScan v s.chunked s.contentLength s.closed es (endOf (readPieces v s es)) := by
  induction es generalizing s with
  | nil => exact PiecesScan.nil _ _ _
  | cons e es ih =>
    obtain ⟨ch, k, cl⟩ := s
    have hr := (pieceReads_iff e (codingOf e)).mpr rfl
    unfold readPieces
    revert hr
    cases hc : codingOf e with
    | chunked =>
      intro hr
      cases ch with
      | true => exact PiecesScan.afterChunked k cl e es _ hr (by simp)
      | false => exact PiecesScan.firstChunked k cl e es _ hr (ih ⟨true, k, cl⟩)
    | identity =>
      intro hr
      cases ch with
      | true => exact PiecesScan.afterChunked k cl e es _ hr (by simp)
      | false => exact PiecesScan.identity k cl e es _ hr (ih ⟨false, k, cl⟩)
    | compressed =>
      intro hr
      cases ch with
      | true => exact PiecesScan.afterChunked k cl e es _ hr (by simp)
      | false => exact PiecesScan.compressed k cl e es _ hr (ih ⟨false, k, true⟩)
    | unknown =>
      intro hr
      exact PiecesScan.unknown ch k cl e es hr

theorem readPieces_complete (v : List Nat) (ch : Bool) (k : Option (List Nat)) (cl : Bool)
    (es : List (List Nat)) (res : ScanEnd) (h : PiecesScan v ch k cl es res) :
    endOf (readPieces v ⟨ch, k, cl⟩ es) = res := by
  induction h with
  | nil => rfl
  | afterChunked k cl e es c hr hu =>
    have hc := (pieceReads_iff e c).mp hr
    unfold readPieces
    cases c with
    | chunked => simp [hc, endOf]
    | identity => simp [hc, endOf]
    | compressed => simp [hc, endOf]
    | unknown => exact absurd rfl hu
  | unknown ch k cl e es hr =>
    have hc := (pieceReads_iff e _).mp hr
    unfold readPieces
    simp [hc, endOf]
  | firstChunked k cl e es res hr _ ih =>
    have hc := (pieceReads_iff e _).mp hr
    unfold readPieces
    simp [hc, ih]
  | identity k cl e es res hr _ ih =>
    have hc := (pieceReads_iff e _).mp hr
    unfold readPieces
    simp [hc, ih]
  | compressed k cl e es res hr _ ih =>
    have hc := (pieceReads_iff e _).mp hr
    unfold readPieces
    simp [hc, ih]

theorem readFields_sound (fs : List Field) (s : Scan) :
    FieldsScan s.chunked s.contentLength s.closed fs (endOf (readFields s fs)) := by
  induction fs generalizing s with
  | nil => exact FieldsScan.nil _ _ _
  | cons f fs ih =>
    obtain ⟨ch, k, cl⟩ := s
    unfold readFields
    cases hn : f.name with
    | contentLength =>
      cases k with
      | some w => exact FieldsScan.secondLength ch w cl f fs hn
      | none => exact FieldsScan.firstLength ch cl f fs _ hn (ih ⟨ch, some f.value, cl⟩)
    | transferEncoding =>
      have hp := readPieces_sound f.value (splitOn 44 f.value) ⟨ch, k, cl⟩
      simp only
      revert hp
      cases readPieces f.value ⟨ch, k, cl⟩ (splitOn 44 f.value) with
      | raised o =>
        intro hp
        exact FieldsScan.codingEnded ch k cl f fs o hn hp
      | go s' =>
        intro hp
        exact FieldsScan.coding ch k cl f fs _ _ _ _ hn hp (ih s')
    | other => exact FieldsScan.other ch k cl f fs _ hn (ih ⟨ch, k, cl⟩)

theorem readFields_complete (ch : Bool) (k : Option (List Nat)) (cl : Bool) (fs : List Field)
    (res : ScanEnd) (h : FieldsScan ch k cl fs res) : endOf (readFields ⟨ch, k, cl⟩ fs) = res := by
  induction h with
  | nil => rfl
  | other ch k cl f fs res hn _ ih =>
    unfold readFields
    simp [hn, ih]
  | firstLength ch cl f fs res hn _ ih =>
    unfold readFields
    simp [hn, ih]
  | secondLength ch w cl f fs hn =>
    unfold readFields
    simp [hn, endOf]
  | coding ch k cl f fs ch' k' cl' res hn hp _ ih =>
    have hq := readPieces_complete _ _ _ _ _ _ hp
    unfold readFields
    simp only [hn]
    revert hq
    cases readPieces f.value ⟨ch, k, cl⟩ (splitOn 44 f.value) with
    | raised o => intro hq; cases hq
    | go s' =>
      intro hq
      obtain ⟨a, b, c⟩ := s'
      simp only [endOf] at hq
      cases hq
      exact ih
  | codingEnded ch k cl f fs o hn hp =>
    have hq := readPieces_complete _ _ _ _ _ _ hp
    unfold readFields
    simp only [hn]
    revert hq
    cases readPieces f.value ⟨ch, k, cl⟩ (splitOn 44 f.value) with
    | raised o' => intro hq; cases hq; rfl
    | go s' => intro hq; cases hq

/-- The join: the program computes the Prop, on every request. -/
theorem bodyFraming_iff (r : Req) (o : Outcome) : bodyFraming r = o ↔ FramesBody r o := by
  constructor
  · intro h
    subst h
    have hs := readFields_sound r.fields ⟨false, none, false⟩
    unfold bodyFraming
    revert hs
    cases readFields ⟨false, none, false⟩ r.fields with
    | raised o => intro hs; exact FramesBody.scanEnded o hs
    | go s =>
      intro hs
      obtain ⟨ch, k, cl⟩ := s
      simp only [endOf] at hs
      cases ch with
      | true =>
        simp only [ite_true]
        by_cases hm : r.minor < 1
        · simp only [hm, ite_true]; exact FramesBody.oldVersion k cl hs hm
        · simp only [hm, ite_false]
          have hm' : 1 ≤ r.minor := by omega
          cases k with
          | some w => exact FramesBody.lengthBesideChunked w cl hs hm'
          | none => exact FramesBody.chunked cl hs hm'
      | false =>
        simp only [Bool.false_eq_true, ite_false]
        cases k with
        | none => exact FramesBody.noLength cl hs
        | some w =>
          simp only
          cases hd : digitsValue w with
          | some n => exact FramesBody.length w n cl hs ((digitsRead_iff w n).mpr hd)
          | none =>
            refine FramesBody.badLength w cl hs ?_
            intro n hn
            rw [(digitsRead_iff w n).mp hn] at hd
            cases hd
  · intro h
    cases h with
    | scanEnded o hs =>
      have hq := readFields_complete _ _ _ _ _ hs
      unfold bodyFraming
      revert hq
      cases readFields ⟨false, none, false⟩ r.fields with
      | raised o' => intro hq; cases hq; rfl
      | go s => intro hq; cases hq
    | oldVersion k cl hs hm =>
      have hq := readFields_complete _ _ _ _ _ hs
      unfold bodyFraming
      revert hq
      cases readFields ⟨false, none, false⟩ r.fields with
      | raised o' => intro hq; cases hq
      | go s =>
        intro hq; obtain ⟨a, b, c⟩ := s; simp only [endOf] at hq; cases hq
        simp [hm]
    | lengthBesideChunked w cl hs hm =>
      have hq := readFields_complete _ _ _ _ _ hs
      unfold bodyFraming
      revert hq
      cases readFields ⟨false, none, false⟩ r.fields with
      | raised o' => intro hq; cases hq
      | go s =>
        intro hq; obtain ⟨a, b, c⟩ := s; simp only [endOf] at hq; cases hq
        have hm' : ¬ r.minor < 1 := by omega
        simp [hm']
    | chunked cl hs hm =>
      have hq := readFields_complete _ _ _ _ _ hs
      unfold bodyFraming
      revert hq
      cases readFields ⟨false, none, false⟩ r.fields with
      | raised o' => intro hq; cases hq
      | go s =>
        intro hq; obtain ⟨a, b, c⟩ := s; simp only [endOf] at hq; cases hq
        have hm' : ¬ r.minor < 1 := by omega
        simp [hm']
    | badLength w cl hs hn =>
      have hq := readFields_complete _ _ _ _ _ hs
      unfold bodyFraming
      revert hq
      cases readFields ⟨false, none, false⟩ r.fields with
      | raised o' => intro hq; cases hq
      | go s =>
        intro hq; obtain ⟨a, b, c⟩ := s; simp only [endOf] at hq; cases hq
        cases hd : digitsValue w with
        | none => simp [hd]
        | some n => exact absurd ((digitsRead_iff w n).mpr hd) (hn n)
    | length w n cl hs hn =>
      have hq := readFields_complete _ _ _ _ _ hs
      unfold bodyFraming
      revert hq
      cases readFields ⟨false, none, false⟩ r.fields with
      | raised o' => intro hq; cases hq
      | go s =>
        intro hq; obtain ⟨a, b, c⟩ := s; simp only [endOf] at hq; cases hq
        simp [(digitsRead_iff w n).mp hn]
    | noLength cl hs =>
      have hq := readFields_complete _ _ _ _ _ hs
      unfold bodyFraming
      revert hq
      cases readFields ⟨false, none, false⟩ r.fields with
      | raised o' => intro hq; cases hq
      | go s =>
        intro hq; obtain ⟨a, b, c⟩ := s; simp only [endOf] at hq; cases hq
        simp

/-! ## The entry point -/

/-- The request's lines: its bytes cut at each carriage return and line feed pair, as `bytes.split` cuts at
    that pair; a request that ends in the pair leaves an empty last line. -/
def splitCRLF : List Nat → List (List Nat)
  | [] => [[]]
  | 13 :: 10 :: r => [] :: splitCRLF r
  | c :: r =>
    match splitCRLF r with
    | [] => [[c]]
    | l :: ls => (c :: l) :: ls

/-- The three header names the domain allows, and the request line before its last byte, by code points. -/
def contentLengthName : List Nat := [67, 79, 78, 84, 69, 78, 84, 45, 76, 69, 78, 71, 84, 72]
def transferEncodingName : List Nat := [84, 82, 65, 78, 83, 70, 69, 82, 45, 69, 78, 67, 79, 68, 73, 78, 71]
def padName : List Nat := [88, 45, 80, 65, 68]
def requestLinePrefix : List Nat := [71, 69, 84, 32, 47, 32, 72, 84, 84, 80, 47, 49, 46]

def nameOf (n : List Nat) : Name :=
  if n = contentLengthName then Name.contentLength
  else if n = transferEncodingName then Name.transferEncoding
  else Name.other

/-- One header line in the domain's form: the name before the first colon; the value after that colon and
    the one space that follows it. -/
def fieldOf (line : List Nat) : Field :=
  let n := line.takeWhile (fun c => c != 58)
  { name := nameOf n, value := line.drop (n.length + 2) }

/-- The header lines: every line after the request line, up to the first empty one. -/
def fieldsOf : List (List Nat) → List Field
  | [] => []
  | [] :: _ => []
  | (c :: l) :: ls => fieldOf (c :: l) :: fieldsOf ls

/-- The entry's decoding of a request in the domain's form into what the parse leaves for the decision: the
    minor version digit and the header fields in their order. -/
def decode (request : List Nat) : Req :=
  match splitCRLF request with
  | [] => { minor := 0, fields := [] }
  | l0 :: ls => { minor := l0.getLastD 48 - 48, fields := fieldsOf ls }

/-- The entry point. This node has no parameter, so it is `some` of the program on the decoded request. -/
def bodyFramingRun (request : List Nat) : Option Outcome :=
  some (bodyFraming (decode request))

theorem bodyFramingRun_sound (request : List Nat) (o : Outcome) (h : bodyFramingRun request = some o) :
    bodyFraming (decode request) = o := by
  unfold bodyFramingRun at h
  cases h
  rfl

/-! ## The domain -/

def valueByteOk (c : Nat) : Bool := c == 9 || (decide (32 ≤ c) && decide (c ≤ 126))
def edgeOk (c : Nat) : Bool := c != 9 && c != 32

/-- A header value in the domain: 1 to 256 bytes, each a tab or a byte from 32 to 126, the first and the last
    neither a space nor a tab. -/
def valueOk (v : List Nat) : Bool :=
  decide (1 ≤ v.length) && decide (v.length ≤ 256) && v.all valueByteOk &&
    edgeOk (v.headD 32) && edgeOk (v.getLastD 32)

/-- A header line in the domain: one of the three names, a colon, one space, and a value in the domain. -/
def lineOk (l : List Nat) : Bool :=
  [contentLengthName, transferEncodingName, padName].any
    (fun n => l.take (n.length + 2) == n ++ [58, 32] && valueOk (l.drop (n.length + 2)))

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample
    counts. Read from the input alone. The request is the line GET / HTTP/1. and one digit, then at most 32
    header lines of the form `lineOk` gives, then an empty line, each line ended by a carriage return and a
    line feed, and nothing after the empty line. -/
def inDomain (request : List Nat) : Bool :=
  match splitCRLF request with
  | [] => false
  | l0 :: ls =>
    decide (l0.length = 14) && l0.take 13 == requestLinePrefix &&
      decide (48 ≤ l0.getLastD 0) && decide (l0.getLastD 0 ≤ 57) &&
      decide (2 ≤ ls.length) && decide (ls.length ≤ 34) &&
      ls.drop (ls.length - 2) == [[], []] && (ls.take (ls.length - 2)).all lineOk

/-! ## Lemmas over the scan -/

theorem readPieces_raised (v : List Nat) (s : Scan) (es : List (List Nat)) (o : Outcome)
    (h : readPieces v s es = Step.raised o) :
    o = Outcome.invalidHeader Hdr.transferEncoding ∨
      (o = Outcome.unsupported v ∧ ∃ e ∈ es, codingOf e = Coding.unknown) := by
  induction es generalizing s with
  | nil => cases h
  | cons e es ih =>
    unfold readPieces at h
    split at h
    · split at h
      · cases h; exact Or.inl rfl
      · rcases ih _ h with h1 | ⟨h1, e', he', hc⟩
        · exact Or.inl h1
        · exact Or.inr ⟨h1, e', List.mem_cons_of_mem e he', hc⟩
    · split at h
      · cases h; exact Or.inl rfl
      · rcases ih _ h with h1 | ⟨h1, e', he', hc⟩
        · exact Or.inl h1
        · exact Or.inr ⟨h1, e', List.mem_cons_of_mem e he', hc⟩
    · split at h
      · cases h; exact Or.inl rfl
      · rcases ih _ h with h1 | ⟨h1, e', he', hc⟩
        · exact Or.inl h1
        · exact Or.inr ⟨h1, e', List.mem_cons_of_mem e he', hc⟩
    · next hc =>
      cases h
      exact Or.inr ⟨rfl, e, List.mem_cons_self, hc⟩

theorem readPieces_go (v : List Nat) (s s' : Scan) (es : List (List Nat))
    (h : readPieces v s es = Step.go s') :
    s'.contentLength = s.contentLength ∧ (s.chunked = true → s'.chunked = true) ∧
      (s'.chunked = false → ∀ e ∈ es, codingOf e ≠ Coding.chunked) := by
  induction es generalizing s with
  | nil =>
    cases h
    exact ⟨rfl, id, fun _ e he => by cases he⟩
  | cons e es ih =>
    unfold readPieces at h
    split at h
    · next hc =>
      split at h
      · cases h
      · next hch =>
        obtain ⟨h1, h2, _⟩ := ih _ h
        refine ⟨h1, fun hh => absurd hh hch, fun hf => ?_⟩
        rw [h2 rfl] at hf
        cases hf
    · next hc =>
      split at h
      · cases h
      · next hch =>
        obtain ⟨h1, h2, h3⟩ := ih _ h
        refine ⟨h1, h2, fun hf e' he' => ?_⟩
        cases he' with
        | head => rw [hc]; simp
        | tail _ hm => exact h3 hf e' hm
    · next hc =>
      split at h
      · cases h
      · next hch =>
        obtain ⟨h1, h2, h3⟩ := ih _ h
        refine ⟨h1, fun hh => absurd hh hch, fun hf e' he' => ?_⟩
        cases he' with
        | head => rw [hc]; simp
        | tail _ hm => exact h3 hf e' hm
    · cases h

theorem readFields_raised (s : Scan) (fs : List Field) (o : Outcome) (h : readFields s fs = Step.raised o) :
    o = Outcome.invalidHeader Hdr.contentLength ∨ o = Outcome.invalidHeader Hdr.transferEncoding ∨
      ∃ f ∈ fs, f.name = Name.transferEncoding ∧ o = Outcome.unsupported f.value ∧
        ∃ e ∈ splitOn 44 f.value, codingOf e = Coding.unknown := by
  induction fs generalizing s with
  | nil => cases h
  | cons f fs ih =>
    unfold readFields at h
    split at h
    · split at h
      · cases h; exact Or.inl rfl
      · rcases ih _ h with h1 | h1 | ⟨f', hf', h2⟩
        · exact Or.inl h1
        · exact Or.inr (Or.inl h1)
        · exact Or.inr (Or.inr ⟨f', List.mem_cons_of_mem f hf', h2⟩)
    · next hn =>
      split at h
      · next o' hp =>
        cases h
        rcases readPieces_raised _ _ _ _ hp with h1 | ⟨h1, e, he, hc⟩
        · exact Or.inr (Or.inl h1)
        · exact Or.inr (Or.inr ⟨f, List.mem_cons_self, hn, h1, e, he, hc⟩)
      · rcases ih _ h with h1 | h1 | ⟨f', hf', h2⟩
        · exact Or.inl h1
        · exact Or.inr (Or.inl h1)
        · exact Or.inr (Or.inr ⟨f', List.mem_cons_of_mem f hf', h2⟩)
    · rcases ih _ h with h1 | h1 | ⟨f', hf', h2⟩
      · exact Or.inl h1
      · exact Or.inr (Or.inl h1)
      · exact Or.inr (Or.inr ⟨f', List.mem_cons_of_mem f hf', h2⟩)

theorem readFields_go (s s' : Scan) (fs : List Field) (h : readFields s fs = Step.go s') :
    (s'.contentLength = none ↔ s.contentLength = none ∧ ∀ f ∈ fs, f.name ≠ Name.contentLength) ∧
    (∀ w, s'.contentLength = some w →
      s.contentLength = some w ∨ ∃ f ∈ fs, f.name = Name.contentLength ∧ f.value = w) ∧
    (s'.chunked = false → s.chunked = false ∧
      ∀ f ∈ fs, f.name = Name.transferEncoding → ∀ e ∈ splitOn 44 f.value, codingOf e ≠ Coding.chunked) ∧
    (fs.countP (fun f => decide (f.name = Name.contentLength)) +
      (match s.contentLength with | some _ => 1 | none => 0) ≤ 1) := by
  induction fs generalizing s with
  | nil =>
    cases h
    refine ⟨by simp, fun w hw => Or.inl hw, fun hf => ⟨hf, fun f hf => by cases hf⟩, ?_⟩
    cases s'.contentLength <;> simp
  | cons f fs ih =>
    unfold readFields at h
    split at h
    · next hn =>
      split at h
      · cases h
      · next hk =>
        obtain ⟨h1, h2, h3, h4⟩ := ih _ h
        simp only at h1 h2 h3 h4
        refine ⟨?_, ?_, ?_, ?_⟩
        · simp [h1, hk, hn]
        · intro w hw
          rcases h2 w hw with hw' | ⟨f', hf', h5⟩
          · cases hw'; exact Or.inr ⟨f, List.mem_cons_self, hn, rfl⟩
          · exact Or.inr ⟨f', List.mem_cons_of_mem f hf', h5⟩
        · intro hf
          obtain ⟨h5, h6⟩ := h3 hf
          refine ⟨h5, fun f' hf' hn' => ?_⟩
          cases hf' with
          | head => rw [hn] at hn'; cases hn'
          | tail _ hm => exact h6 f' hm hn'
        · simp [hn] at h4 ⊢
          omega
    · next hn =>
      split at h
      · cases h
      · next s'' hp =>
        obtain ⟨p1, p2, p3⟩ := readPieces_go _ _ _ _ hp
        obtain ⟨h1, h2, h3, h4⟩ := ih _ h
        rw [p1] at h1 h2 h4
        refine ⟨?_, ?_, ?_, ?_⟩
        · rw [h1]
          constructor
          · rintro ⟨ha, hb⟩
            refine ⟨ha, fun f' hf' => ?_⟩
            cases hf' with
            | head => rw [hn]; simp
            | tail _ hm => exact hb f' hm
          · rintro ⟨ha, hb⟩
            exact ⟨ha, fun f' hf' => hb f' (List.mem_cons_of_mem f hf')⟩
        · intro w hw
          rcases h2 w hw with hw' | ⟨f', hf', h5⟩
          · exact Or.inl hw'
          · exact Or.inr ⟨f', List.mem_cons_of_mem f hf', h5⟩
        · intro hf
          obtain ⟨h5, h6⟩ := h3 hf
          have h7 : s.chunked = false := by
            cases hc : s.chunked with
            | false => rfl
            | true => rw [p2 hc] at h5; cases h5
          refine ⟨h7, fun f' hf' hn' => ?_⟩
          cases hf' with
          | head => exact p3 h5
          | tail _ hm => exact h6 f' hm hn'
        · simp [hn] at h4 ⊢
          exact h4
    · next hn =>
      obtain ⟨h1, h2, h3, h4⟩ := ih _ h
      refine ⟨?_, ?_, ?_, ?_⟩
      · rw [h1]
        constructor
        · rintro ⟨ha, hb⟩
          refine ⟨ha, fun f' hf' => ?_⟩
          cases hf' with
          | head => rw [hn]; simp
          | tail _ hm => exact hb f' hm
        · rintro ⟨ha, hb⟩
          exact ⟨ha, fun f' hf' => hb f' (List.mem_cons_of_mem f hf')⟩
      · intro w hw
        rcases h2 w hw with hw' | ⟨f', hf', h5⟩
        · exact Or.inl hw'
        · exact Or.inr ⟨f', List.mem_cons_of_mem f hf', h5⟩
      · intro hf
        obtain ⟨h5, h6⟩ := h3 hf
        refine ⟨h5, fun f' hf' hn' => ?_⟩
        cases hf' with
        | head => rw [hn] at hn'; cases hn'
        | tail _ hm => exact h6 f' hm hn'
      · simp [hn] at h4 ⊢
        exact h4

/-- The program's outcome on a request whose scan ends at no field. -/
theorem bodyFraming_go (r : Req) (s : Scan) (h : readFields ⟨false, none, false⟩ r.fields = Step.go s) :
    bodyFraming r =
      if s.chunked then
        if r.minor < 1 then Outcome.invalidHeader Hdr.transferEncoding
        else match s.contentLength with
          | some _ => Outcome.invalidHeader Hdr.contentLength
          | none => Outcome.chunked s.closed
      else match s.contentLength with
        | some v =>
          match digitsValue v with
          | some n => Outcome.length n s.closed
          | none => Outcome.invalidHeader Hdr.contentLength
        | none => Outcome.length 0 s.closed := by
  unfold bodyFraming
  rw [h]

/-! ## The named theorems -/

/-- Clause 8: no request is framed as chunked while it carries a CONTENT-LENGTH field. -/
theorem chunked_without_content_length (r : Req) (c : Bool) (h : bodyFraming r = Outcome.chunked c) :
    ∀ f ∈ r.fields, f.name ≠ Name.contentLength := by
  cases hs : readFields ⟨false, none, false⟩ r.fields with
  | raised o =>
    unfold bodyFraming at h
    rw [hs] at h
    subst h
    rcases readFields_raised _ _ _ hs with h1 | h1 | ⟨_, _, _, h1, _⟩ <;> cases h1
  | go s =>
    rw [bodyFraming_go r s hs] at h
    obtain ⟨h1, _, _, _⟩ := readFields_go _ _ _ hs
    split at h
    · split at h
      · cases h
      · split at h
        · cases h
        · next hk => exact (h1.mp hk).2
    · split at h
      · split at h <;> cases h
      · cases h

/-- Clause 7: chunked framing only at version 1.1 or above. -/
theorem chunked_needs_minor (r : Req) (c : Bool) (h : bodyFraming r = Outcome.chunked c) : 1 ≤ r.minor := by
  cases hs : readFields ⟨false, none, false⟩ r.fields with
  | raised o =>
    unfold bodyFraming at h
    rw [hs] at h
    subst h
    rcases readFields_raised _ _ _ hs with h1 | h1 | ⟨_, _, _, h1, _⟩ <;> cases h1
  | go s =>
    rw [bodyFraming_go r s hs] at h
    split at h
    · split at h
      · cases h
      · next hm => omega
    · split at h
      · split at h <;> cases h
      · cases h

/-- Clauses 9, 11 and 12: a length framing only where no piece of any TRANSFER-ENCODING field reads
    chunked. -/
theorem length_without_chunked (r : Req) (n : Nat) (c : Bool) (h : bodyFraming r = Outcome.length n c) :
    ∀ f ∈ r.fields, f.name = Name.transferEncoding →
      ∀ e ∈ splitOn 44 f.value, codingOf e ≠ Coding.chunked := by
  cases hs : readFields ⟨false, none, false⟩ r.fields with
  | raised o =>
    unfold bodyFraming at h
    rw [hs] at h
    subst h
    rcases readFields_raised _ _ _ hs with h1 | h1 | ⟨_, _, _, h1, _⟩ <;> cases h1
  | go s =>
    rw [bodyFraming_go r s hs] at h
    obtain ⟨_, _, h3, _⟩ := readFields_go _ _ _ hs
    split at h
    · split at h
      · cases h
      · split at h <;> cases h
    · next hc =>
      have hc' : s.chunked = false := by simpa using hc
      exact (h3 hc').2

/-- Clauses 11 and 12: the length is 0 with no CONTENT-LENGTH field, and otherwise a CONTENT-LENGTH
    value's digits. -/
theorem length_value (r : Req) (n : Nat) (c : Bool) (h : bodyFraming r = Outcome.length n c) :
    (n = 0 ∧ ∀ f ∈ r.fields, f.name ≠ Name.contentLength) ∨
    ∃ f ∈ r.fields, f.name = Name.contentLength ∧ digitsValue f.value = some n := by
  cases hs : readFields ⟨false, none, false⟩ r.fields with
  | raised o =>
    unfold bodyFraming at h
    rw [hs] at h
    subst h
    rcases readFields_raised _ _ _ hs with h1 | h1 | ⟨_, _, _, h1, _⟩ <;> cases h1
  | go s =>
    rw [bodyFraming_go r s hs] at h
    obtain ⟨h1, h2, _, _⟩ := readFields_go _ _ _ hs
    split at h
    · split at h
      · cases h
      · split at h <;> cases h
    · split at h
      · next v hk =>
        split at h
        · next m hd =>
          cases h
          rcases h2 v hk with hv | ⟨f, hf, hn, hfv⟩
          · cases hv
          · exact Or.inr ⟨f, hf, hn, by rw [hfv]; exact hd⟩
        · cases h
      · next hk =>
        cases h
        exact Or.inl ⟨rfl, (h1.mp hk).2⟩

/-- Clause 2: two CONTENT-LENGTH fields are never framed, whatever else the request holds. -/
theorem duplicate_content_length_refused (r : Req)
    (h : 2 ≤ r.fields.countP (fun f => decide (f.name = Name.contentLength))) :
    (∀ c, bodyFraming r ≠ Outcome.chunked c) ∧ (∀ n c, bodyFraming r ≠ Outcome.length n c) := by
  cases hs : readFields ⟨false, none, false⟩ r.fields with
  | raised o =>
    have hb : bodyFraming r = o := by unfold bodyFraming; rw [hs]
    rw [hb]
    rcases readFields_raised _ _ _ hs with h1 | h1 | ⟨_, _, _, h1, _⟩ <;> subst h1 <;>
      exact And.intro (fun _ hh => by cases hh) (fun _ _ hh => by cases hh)
  | go s =>
    obtain ⟨_, _, _, h4⟩ := readFields_go _ _ _ hs
    simp only at h4
    omega

/-- Clause 5: the refused value is a whole TRANSFER-ENCODING value holding a piece of no known coding. -/
theorem unsupported_value (r : Req) (v : List Nat) (h : bodyFraming r = Outcome.unsupported v) :
    ∃ f ∈ r.fields, f.name = Name.transferEncoding ∧ f.value = v ∧
      ∃ e ∈ splitOn 44 v, codingOf e = Coding.unknown := by
  cases hs : readFields ⟨false, none, false⟩ r.fields with
  | raised o =>
    unfold bodyFraming at h
    rw [hs] at h
    subst h
    rcases readFields_raised _ _ _ hs with h1 | h1 | ⟨f, hf, hn, h1, e, he, hc⟩
    · cases h1
    · cases h1
    · cases h1
      exact ⟨f, hf, hn, rfl, e, he, hc⟩
  | go s =>
    rw [bodyFraming_go r s hs] at h
    split at h
    · split at h
      · cases h
      · split at h <;> cases h
    · split at h
      · split at h <;> cases h
      · cases h

end Assure.GunicornBodyFraming
