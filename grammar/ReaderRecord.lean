import grammar.ReaderReadBack
import grammar.ReaderLoad
import grammar.Sha256

/-! THE RECORD the reader's record word writes: one canonical JSON document (keys sorted at every level,
grammar/K1Json.lean `canonical`, then one line feed) of four keys, a closed list:
- `schema`: the text `assure-core.reader-record/v1`;
- `sentences_sha256`: the SHA-256 of each sentences file's bytes (grammar/Sha256.lean), 64 lower-case hex, in the
  order handed in;
- `declaration_rows_sha256`: the SHA-256 of the declaration rows file's bytes;
- `items`: one item for each item handed in, in the order handed in, each obligation at most once.
AN ITEM IS OF AN OBLIGATION AND OF NO LINE. An item (`item`, the one place to change its form) says only that this
text, read as a sentence of this obligation's kind under these files, reads back to this claim: a fact of the text,
the same in every run. It is an object of three keys: `obligation`, `text_sha256` (the SHA-256 of the text's UTF-8
bytes) and `claim`: the read-back's claim as its members' JSON (`claimJson`: the same members and values the parse
word writes, but with its keys sorted by the canonical print, where the parse word writes them in the kind's order),
or null. The claim is null where the text reads to no claim, where the item's kind is unreadable
(grammar/ReaderLoad.lean, `Unreadable`), and where the text is over the bound; none of these refuses the file. No
item names a line: the kernel binds readings to lines itself, and one item serves every line of its obligation. No
item, and nothing of the record, rests on a requirements file, and the record holds no sum of one.
The schema text is the one of the earlier form, which held a line's sum in each item and the requirements file's
sum at the top; no record of that form was ever pinned or served.
Also the handed items' form and bounds: at most `maxItems` items (more is refused), each text read only where it is
at most `maxText` bytes, and a document of at most `maxDoc` bytes (more is refused). No theorem is stated about this
file's documents. -/

namespace Assure.Reader

open Assure.K1Json

/-- The record's schema text. -/
def recordSchema : String := "assure-core.reader-record/v1"

/-- The most items one items list may hold. -/
def maxItems : Nat := 1024

/-- The most bytes a text is read at: one item's text in the record word, and the text of `kind-parse`
(grammar/ReaderMain.lean); one constant for both words. -/
def maxText : Nat := 1024

/-- The most bytes the written record may hold (4 MiB, 4,194,304). No kernel file holds it as a bound on this
record at this head (where the figure stands in the kernel, it bounds other documents): the kernel's grade word WILL
hold the same figure as its bound on the record it takes, in a later change of the kernel, and a row of the tree's
constants gate will then hold the two equal (that row is a later change too, and none is written here). -/
def maxDoc : Nat := 4194304

/-- A text's SHA-256, 64 lower-case hex. -/
def sumOf (b : ByteArray) : String := Assure.Sha256.hex (Assure.Sha256.digest b.toList)

/-- A value's text from its bytes (the empty text where they are not UTF-8, which no pattern takes). -/
def textOf (v : Bytes) : String := (String.fromUTF8? (ByteArray.mk v.toArray)).getD ""

/-- A claim's JSON: an object of its members in the kind's order, each parameter's name and the list of its values;
a parameter with no place absent; null for no claim. -/
def claimJson (k : Kind) : Option Claim → Value
  | none => .null
  | some c => .obj (c.map fun m => (k.params.getD m.1 "", .arr (m.2.map fun v => .str (textOf v))))

/-- AN ITEM of the record: the obligation, the sum of the text read and the claim's JSON; of no line. -/
def item (obligation textSum : String) (claim : Value) : Value :=
  .obj [("claim", claim), ("obligation", .str obligation), ("text_sha256", .str textSum)]

/-- THE RECORD's value from the sentences files' sums, the declaration rows file's sum and its items. -/
def record (sentSums : List String) (rowsSum : String) (items : List Value) : Value :=
  .obj [("declaration_rows_sha256", .str rowsSum), ("items", .arr items), ("schema", .str recordSchema),
    ("sentences_sha256", .arr (sentSums.map .str))]

/-- A document's bytes: the value printed canonically, then one line feed. -/
def docBytes (v : Value) : ByteArray := (canonical v).push 10

/-- One handed item: an object of exactly the keys `obligation` and `text`, each a text (a text over `maxText`
bytes is taken, and its item's claim is null). An object of any other keys is refused, among them one that holds
`line_sha256` (the earlier form). -/
def loadItem (v : Value) : Except String (String × String) := do
  let m ← need "items: an item that is not an object" (asObj v)
  let keys := m.map (·.1)
  if !(keys.length == 2 && ["obligation", "text"].all keys.contains) then
    throw "items: an item whose keys are not exactly obligation and text"
  let ob ← mapErr (s!"items: {·}") (strKey m "obligation")
  let text ← mapErr (s!"items: {·}") (strKey m "text")
  pure (ob, text)

/-- Whether a list of obligation ids holds one id twice. -/
def twice : List String → Bool
  | [] => false
  | a :: r => r.contains a || twice r

/-- The handed items list: a JSON list of at most `maxItems` items, no obligation twice (one item an obligation). -/
def loadItems (b : ByteArray) : Except String (List (String × String)) := do
  let v ← match parseUnique b with
    | .ok v => pure v
    | .error e => throw s!"items: not one JSON document: {e.reason}"
  let a ← need "items: not a list" (asArr v)
  if a.length > maxItems then throw "items: more items than the bound"
  let its ← a.mapM loadItem
  if twice (its.map (·.1)) then throw "items: an obligation twice"
  pure its

/-- The record's items, in the order handed: each obligation's item, its claim the read-back of its text for the
obligation's kind; null where the kind is unreadable or the text is over the bound. -/
def recordItems (ks : List Loaded) (its : List (String × String)) : Except String (List Value) :=
  its.mapM fun (ob, text) => do
    let l ← findKind ks ob
    let tb := text.toUTF8
    let claim := match l.read with
      | .ok k => if tb.size > maxText then Value.null else claimJson k (readBack k tb.toList)
      | .error _ => Value.null
    pure (item ob (sumOf tb) claim)

end Assure.Reader
