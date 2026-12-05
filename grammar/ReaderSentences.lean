import grammar.ReaderPattern

/-! A kind's sentences as Lean data: a sentence is its parts in order, each a fixed text or the place of a parameter
(by its index in the kind's list); a kind is its id, its parameters' names, each parameter's pattern and its
sentences. Also the reading of a sentence's template text into parts (`{name}` a place, any other brace refused)
and `Loadable`, the decidable condition the load holds every kind to before the reader's functions see it.

What this file does NOT establish: that a template read here has the parts the kernel's loader gives it
(kernel/src/sentences/mod.rs, `template`); it is written from that function's text and shown by runs. -/

namespace Assure.Reader

/-- A part of a sentence: a fixed text, or the place of the parameter of that index. -/
inductive Part where
  | text (t : Bytes)
  | place (i : Nat)
deriving DecidableEq, Repr, Inhabited

/-- One sentence of a kind: its parts in order. -/
structure Sentence where
  parts : List Part
deriving DecidableEq, Repr, Inhabited

/-- A kind as the reader holds it: its id, its parameters' names in order, a pattern for each and its sentences. -/
structure Kind where
  id : String
  params : List String
  pats : List Pat
  sentences : List Sentence
deriving Repr, Inhabited

/-- The pattern of parameter `i`; the fallback past the list's end. No load assigns the fallback to a parameter,
and `Loadable` rules out a place past the list's end, so no value is ever judged by it. But `Clear`
(grammar/ReaderRoundTrip.lean) reads the pattern at index 0, so FOR A KIND WITH NO PARAMETER (an empty list) `Clear`
IS DECIDED OVER THE FALLBACK: such a kind with two sentences may be reported not `Clear` by `kinds-check` although
both sentences read back. -/
def Kind.pat (k : Kind) (i : Nat) : Pat := k.pats.getD i .fallback

/-- Whether a part is the place of parameter `i`. -/
def Part.isPlace (i : Nat) : Part → Bool
  | .place j => j == i
  | .text _ => false

/-- Whether a part is a place, of any parameter. -/
def Part.anyPlace : Part → Bool
  | .place _ => true
  | .text _ => false

/-- The parameter indices of a part's place: one for a place, none for a fixed text. -/
def Part.placeIdx : Part → List Nat
  | .place j => [j]
  | .text _ => []

/-- Whether a sentence has a place of parameter `i`. -/
def Sentence.has (s : Sentence) (i : Nat) : Bool := s.parts.any (Part.isPlace i)

/-- The parameters of a kind of `n` parameters that a sentence has a place of, in the kind's order. -/
def Sentence.places (s : Sentence) (n : Nat) : List Nat := (List.range n).filter s.has

/-- The fixed texts of a sentence, in order. -/
def Sentence.fixed (s : Sentence) : List Bytes :=
  s.parts.filterMap fun p => match p with
    | .text t => some t
    | .place _ => none

/-- Whether no two parts stand side by side as two places (a fixed text stands between any two places). -/
def noTwoPlaces : List Part → Bool
  | [] => true
  | [_] => true
  | a :: b :: r => !(a.anyPlace && b.anyPlace) && noTwoPlaces (b :: r)

/-- THE LOAD's CONDITION on a kind: one pattern for each parameter; each place names a parameter; no sentence holds
two places of one parameter; no two places stand side by side; and no fixed part is the empty text. -/
def Loadable (k : Kind) : Prop :=
  k.pats.length = k.params.length ∧
  ∀ s ∈ k.sentences, (∀ i ∈ s.parts.flatMap Part.placeIdx, i < k.params.length) ∧
    (s.parts.flatMap Part.placeIdx).Nodup ∧ noTwoPlaces s.parts = true ∧ Part.text [] ∉ s.parts

/-- `Loadable` is decided. -/
instance (k : Kind) : Decidable (Loadable k) := by unfold Loadable; infer_instance

/-- A text's UTF-8 bytes. -/
def bytesOf (s : String) : Bytes := s.toUTF8.toList

/-- The index of a name in a list of names, where it stands there. -/
def indexOf (ps : List String) (n : String) : Option Nat := ps.findIdx? (· == n)

/-- A fixed run, written backwards in `fx`, put before the parts written backwards in `out` (none where empty). -/
def flush (fx : List Char) (out : List Part) : List Part :=
  if fx.isEmpty then out else .text (bytesOf (String.ofList fx.reverse)) :: out

/-- The template reader's step: in a place (`inPlace`) its name so far backwards in `nm`, else the fixed run so far
backwards in `fx`; the parts so far backwards in `out`; the refusal is the kernel's own words. -/
def tmplGo (ps : List String) : Bool → List Char → List Char → List Part → List Char → Except String (List Part)
  | false, _, fx, out, [] => .ok (flush fx out).reverse
  | true, _, _, _, [] => .error "a brace that opens or closes no place"
  | false, _, fx, out, c :: r =>
    if c = '}' then .error "a brace that opens or closes no place"
    else if c = '{' then tmplGo ps true [] [] (flush fx out) r
    else tmplGo ps false [] (c :: fx) out r
  | true, nm, fx, out, c :: r =>
    if c = '{' then .error "a brace that opens or closes no place"
    else if c = '}' then
      match indexOf ps (String.ofList nm.reverse) with
      | some i => tmplGo ps false [] [] (.place i :: out) r
      | none => .error "a place that names no parameter of the obligation"
    else tmplGo ps true (c :: nm) fx out r

/-- A v2 or v3 sentence's template read into parts over the parameters' names. -/
def template (ps : List String) (text : String) : Except String (List Part) := tmplGo ps false [] [] [] text.toList

/-- A v1 sentence's parts: its whole text one fixed part (none where it is empty); its braces are no places. -/
def plainParts (text : String) : List Part := if text.isEmpty then [] else [.text (bytesOf text)]

end Assure.Reader
