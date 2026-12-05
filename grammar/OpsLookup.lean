import grammar.Ops
import grammar.OpsCoverExtent

/-! The reference model's fill of a member lookup: a membership's word (a key of several pairs, a literal side, facts
that are not known, gaps that withhold the kind looked in, and the cap), and the fills of a kind every lookup of
which is a membership. Definitions and their statements, added beside the operator model (grammar/Ops.lean) and the
row operator's file (grammar/OpsEach.lean) and changing nothing in either. A membership is a value the read computes
for each fact of a kind that declares it, before any row runs, from the facts of the same document; the run's facts
do not carry it, and a row of the fourteenth operator reads each fact of the document with its fills after its own
values.

WHAT THE COMMENTS ARE. A comment of this file that describes the Rust is a description held by the paths, lines and
sums it names and is no proof, and no theorem of this file is about that code unless its statement says so. A
citation is a path, a colon and lines, and more lines of the same file may follow it; a file named without its folder
is under kernel/src/eval. The lines are those of the files whose bytes have these sums:
  kernel/src/eval/lookup.rs  sha256 548bb7c0de81769df5bd784ebde6c3ba5951ba8a8067cbfd58ec3c7d1204c94b
  kernel/src/eval/run.rs     sha256 906614b281df5e651ce89008432546a92c9fdad1fadbbba053faaaaad0b395c2
  kernel/src/eval/kinds.rs   sha256 4a7f2879037eb1d564fd7a935a85d3f4e32394df6aee9d47f6f24b6142f6efea
  kernel/src/eval/types.rs   sha256 5264c508ef10e35337330f3bdf82ec9bad614c9cf5d5af8183a37ab8981ec03a
  kernel/src/eval/values.rs  sha256 6684757fbd341c91ec8c517c60696be001a11a409e5af6af5770ded3598ed290
  kernel/src/json.rs         sha256 7ce4e7191e77c706ce186a8c8547dc290d6f4ec403a165f884cf185856144ccb
No gate holds the lines or the sums.

WHICH KINDS ASK THEIR GAPS. The code's `withholding` (lookup.rs:1164-1182) takes no list of kinds: every kind asks
the gaps that withhold it, whatever its listing, and so does `withholding` here. Whether a kind's list is read from
source (`Listing::Source`, lookup.rs:119-128) is asked by none of the lines that fill a membership
(lookup.rs:1076-1092, 1101-1182 and 1282-1299); the load asks it of a membership's `whole` (lookup.rs:854-864, in
`check_list`), and the fill asks it only of a copy and a count (lookup.rs:1186-1188, `listed_withheld`). And
`fill_at` refuses no document for a gap that withholds a kind that declares its listing: neither of the two checks
it adds asks a gap (lookup.rs:991-1028), and a count's refusal over a gap (lookup.rs:1359-1362) is not asked where
the list looked in declares its listing and a gap withholds it (lookup.rs:1341, with 1186-1188). Into any kind that
a kind-wide gap withholds, whatever its listing, the code's membership reads null or its some word and never its
none word (lookup.rs:1287-1298), and so does the word here where its two words differ
(`Membership.word_none`).

WHICH GAPS WITHHOLD. Of the gaps that hold the kind's id under their withheld operand the code counts each that is
kind-wide (`kind_wide`, lookup.rs:1101-1103, the negation of `named_fact`, lookup.rs:1122-1162). A gap whose extent
operand does not hold `fact` is kind-wide. A gap at the extent `fact` is kind-wide too, unless all of this holds:
its kind declares exactly one reference to the withheld fact (a reference operand whose kind operand is the
withheld-kind operand, the ground apart), and the gap holds a text on it; that text is the id of exactly one fact
of the document, and that fact is of the withheld kind; and that fact is not known, or is known and holds null or no
value on an operand its kind declares. THE TEST HERE IS THE COVER'S OWN (grammar/OpsCoverExtent.lean,
`Cover.kindWide`), asked of the gap as data (`GapKind.named`, `GapKind.gapOf`, `GapKind.kindWide`): one Lean test
for the row's cover and the lookup's withholding, as one function serves both in the code. WHAT IT DOES NOT
TRANSCRIBE: (i) of a known named fact the code asks a null or no value on an operand its kind declares
(lookup.rs:1153-1161), and the test asks a null among the values the fact carries; (ii) the code reads the gap as
kind-wide where the named fact's kind is in no checked list (lookup.rs:1153-1156), which the test does not ask;
(iii) the gap kinds are handed in, each with its operands, and are not derived from a checked list. On (i) and (ii)
the two part only on a document the read refuses: it refuses a fact of a declared kind that does not carry exactly
its kind's operands (kernel/src/eval/values.rs:339-347), and a withheld kind is a kind of the list
(kernel/src/eval/kinds.rs:412-415, with values.rs:393-397). Where no fact of the document is of a gap kind of the
checked list the code counts no gap (lookup.rs:1172-1175); where none is of a kind of the handed list this file
counts none (`withholding_no_gap_kind`); the two conditions are one where the handed list is the checked list's.

AN EARLIER TEST counted a gap only where its extent was not the text `fact`, and read no document. It is kept as a
private definition for one statement, `Membership.word_of_earlier`: a word here is null or is the word that test
gave. So that test never read null where this one reads a some word or a none word; where this one reads
null it may have read either.

A PAIR IS READ ON VALUES, NOT ON RENDERED TEXTS. The evaluator compares two values (lookup.rs:974-980): they agree
where they are of one type and the same. A row reads a rendered text (`Fact.getV`). The two part where the types
part: the string `true` and the boolean true are two values with one text, so a pair of them differs here and would
agree on texts.

Here: the asker's side of a pair (`KeySide`), a membership (`Membership`), a pair's reading (`pairOf`), a gap kind
with the test of a kind-wide gap (`GapKind`, `GapKind.kindWide`), the gaps of a document that withhold a kind
(`withholds`, `withholding`), the facts a membership meets (`Membership.agreeing`, `Membership.mayAgree`,
`Membership.met`), its word on one asker fact at a cap (`Membership.word`), and the document as the rows see it
(`filledFact`, `filledDocument`); then what the test of a kind-wide gap says (`GapKind.kindWide_eq`,
`withholds_of_wider`, `withholds_at_fact_iff`), what a word means (`Membership.word_cases`, `Membership.word_some`,
`Membership.word_none`, `Membership.word_null`) and what the rows see (`filledDocument_seen`, `filledFact_fixed`,
`filledFact_word`); that the cap does not matter from what a document's memberships meet (`metBound`,
`filledDocument_metBound`) and that a document with no fact of a gap kind is seen as with no gap kind at all
(`filledDocument_no_gap_kind`); and, in the last section, the earlier test's one statement. Two lists are handed in
and read as they are: the gap kinds, each with its operands; and each kind's memberships. A gap's part in a
membership's word is taken from the first and the document by `withholds` and `withholding`. No statement here takes
a hypothesis about a document's gaps but those that say what follows where no fact of the document is of a gap
kind; `GapKind.kindWide_of_wider`, `withholds_of_wider` and `withholds_at_fact_iff` take, of one gap, its gap
kind, its withheld value and its extent.

NOT MODELLED: the ways copy and count, and so a kind one of whose lookups is a copy or a count (a later membership of
such a kind may be keyed on the copy's fill, lookup.rs:1035-1045); the record a fill keeps (lookup.rs:914-922: the
ids met, or past the cap the cap's name and no id); a membership's `whole` (lookup.rs:148), which the fill's value
does not read; what the test of a kind-wide gap does not transcribe, said above; a gap's other parts (the run's
covering of rows by gaps,
kernel/src/eval/run.rs:372-433, `covering`, and the read's check of a gap against its construct,
kernel/src/eval/values.rs:487-538, `check_gap`); the run's two ways with a kind that declares an `empty`, neither
of which reads a fill: a relation read whole and empty (kernel/src/eval/run.rs:731-738, with lookup.rs:1190-1210,
`whole_empty`), and a row of the fourteenth operator withheld, with each later row that reads the kind it emits, by
the fact its relation's kind's `empty` names (kernel/src/eval/run.rs:739-763, with lookup.rs:1237-1274, `withheld`);
and every refusal that leaves no fill: the load's of a declaration (lookup.rs:552-705, `parse_lookups`, and
lookup.rs:719-868, `check_list`), the read's of a document (kernel/src/eval/run.rs:252-269, `read_facts`, with
kernel/src/eval/values.rs:417-463, `check_document`),
the two checks `fill_at` adds (lookup.rs:991-1028: two facts that agree on every identity operand, of a kind some
lookup looks in or of a kind that declares a lookup; a count below zero), and a count's own while it fills
(lookup.rs:1335-1377, `count`). The model is total: it gives a word where the evaluator gives none, and it gives one
for a declaration the load refuses (an empty key, a key of more than four pairs, a null literal, two equal words, a
lookup into a gap kind). The cap is a parameter: no figure is fixed here, and the evaluator's own (lookup.rs:76,
`MAX_LOOKUP_IDS`) stands in no caps file the model declares (grammar/Vocab.lean, `EvalCap`).

NOT ESTABLISHED: that the evaluator's fill is this one, on any document; nor that the two lists handed in are those
of the list of kinds the evaluator checked. The work that would establish the first is the tie of this model to
kernel/src/eval/lookup.rs, the requirement kernel/lookup-member of kernel/requirements.md, which is not met. -/

namespace Assure.Ops

open Assure.Vocab

/-! ## A key and its pairs -/

/-- The asker's side of a key's pair: an operand's name, or a literal value (lookup.rs:112-117, `Left`). -/
inductive KeySide where
  | operand (name : String)
  | literal (value : Value)
  deriving DecidableEq, Repr

/-- The asker's side read on a fact: the fact's value of the operand's name, `none` for a name it does not carry;
or the literal (lookup.rs:954-963, `left_of`, over lookup.rs:950-952, `value_of`, which is `Fact.value?`). -/
def KeySide.read (s : KeySide) (f : Fact) : Option Value :=
  match s with
  | .operand n => f.value? n
  | .literal v => some v

/-- A membership a kind declares: its name, the kind looked in, its key as a list of pairs (the asker's side, an
operand of the kind looked in) in the declaration's order, the word it reads where a fact agrees and the word where
none is written (lookup.rs:137-149, `Member`, at the way `Member`). The Rust's `way` is that one way, and its `whole`
is not read by the fill's value: neither is a field here. -/
structure Membership where
  name : String
  inKind : String
  key : List (KeySide × String)
  someWord : String
  noneWord : String
  deriving DecidableEq, Repr

/-- The three readings of a pair of two values (lookup.rs:965-972, `Pair`). -/
inductive PairReading where
  | agree | differ | unknown
  deriving DecidableEq, Repr

/-- The literal list of characters taken off both ends of a text before testing for the collector's withheld markers:
the twenty-five code points of Unicode's White_Space property (Unicode 16.0.0) and the four ASCII separators U+001C
to U+001F, matching `kernel/src/po/repl_doc.rs:124` (`char::is_whitespace` or U+001C to U+001F). Written as a literal
list so no library predicate's reach is assumed. -/
def withheldTrimSet : List Char :=
  ['\u0009', '\u000A', '\u000B', '\u000C', '\u000D',
   '\u001C', '\u001D', '\u001E', '\u001F', '\u0020',
   '\u0085', '\u00A0', '\u1680',
   '\u2000', '\u2001', '\u2002', '\u2003', '\u2004', '\u2005',
   '\u2006', '\u2007', '\u2008', '\u2009', '\u200A',
   '\u2028', '\u2029', '\u202F', '\u205F', '\u3000']

/-- THE WITHHELD TEXT: whether a text is one the collector writes where it withholds a value. With the characters of
`withheldTrimSet` taken off its two ends, the text begins `<withheld` (no colon follows in the test) or begins
`[collect_pg:`. The set is Unicode's White_Space property and the four separators U+001C to U+001F, listed literally
in `withheldTrimSet`, and no library trim is called. The evaluator's own test trims by the same set
(`kernel/src/eval/lookup.rs`, matching `kernel/src/po/repl_doc.rs:124`). What writes the text is the collector: its
whole-value markers `<withheld: structured value>` (a setting's value withheld whole) and `<withheld option>` (an
option withheld whole), and others of the same beginnings, among them `<withheld>`, `<withheld: value>`,
`<withheld: path>` and `[collect_pg: withheld]`. A text that begins with a character outside `withheldTrimSet`, a
zero-width space (U+200B) among them, is an ordinary text. -/
def isWithheldText (s : String) : Bool :=
  let cs := ((s.toList.dropWhile (· ∈ withheldTrimSet)).reverse.dropWhile (· ∈ withheldTrimSet)).reverse
  "<withheld".toList.isPrefixOf cs || "[collect_pg:".toList.isPrefixOf cs

/-- The reading of a pair of two optional values, in the Rust's order of arms: unknown where either is absent or
null; unknown where either is a string that is the withheld text (`isWithheldText`), as a null side is read; agree
where the two are the same value, which is of one type and the same; differ otherwise (lookup.rs:974-980, `pair`).
The evaluator's own change for the withheld text makes the same arms; the lines cited are those of the file before
it. The comparison is of values and not of their rendered texts. The Rust holds an integer
as its decimal text and compares the texts (kernel/src/eval/types.rs:363-370); the model holds the integer. The
document's reader keeps one text for each integer (kernel/src/json.rs:227-250, with 107-116, 194-201 and 216-223
for what may follow a value), and over such texts the two comparisons are one. -/
def pairOf : Option Value → Option Value → PairReading
  | none, _ => .unknown
  | _, none => .unknown
  | some .null, _ => .unknown
  | _, some .null => .unknown
  | some x, some y =>
    if (match x with | .str s => isWithheldText s | _ => false) ||
        (match y with | .str t => isWithheldText t | _ => false) then .unknown
    else if x = y then .agree else .differ

/-- Whether some pair's asker side is null or absent on the asker fact, or is a string that is the withheld text
(`isWithheldText`), as a null side is read (lookup.rs:1276-1280, `left_null`). The evaluator's own change for the
withheld text makes the same arm; the lines cited are those of the file before it. -/
def Membership.leftNull (m : Membership) (f : Fact) : Bool :=
  m.key.any (fun p =>
    match p.1.read f with
    | none => true
    | some .null => true
    | some (.str s) => isWithheldText s
    | some _ => false)

/-- The readings of a key's pairs on an asker fact and a fact looked at, in the key's order: each pair's asker side
read on the asker against the pair's operand read on the other (lookup.rs:1077 and 1080, in `meet`). -/
def Membership.readings (m : Membership) (f g : Fact) : List PairReading :=
  m.key.map (fun p => pairOf (p.1.read f) (g.value? p.2))

/-! ## The gaps that withhold a kind -/

/-- A gap kind as the model's fill reads it: the kind's id, the operand that holds the withheld kind's id and the
operand that holds the extent. In the Rust a kind is a gap kind where one of its operands carries both a
`construct_kind_operand` and a `construct_extent_operand` (lookup.rs:711-716, `is_gap_kind`); `withheld` is the
first `construct_kind_operand` among its operands and `extent` the first `construct_extent_operand`
(lookup.rs:1052-1059, `withheld_operand` and `extent_operand`). The list handed in holds one entry for each kind of
the checked list that is a gap kind, in the list's order. `refs` is the names of its operands of type reference
whose kind operand is the withheld-kind operand, in the declaration's order, and `ground` the name of its ground
operand where it declares one: the two things more the code reads of a gap kind to say whether a gap is kind-wide
(lookup.rs:1134-1141). -/
structure GapKind where
  kind : String
  withheld : String
  extent : String
  refs : List String
  ground : Option String
  deriving DecidableEq, Repr

/-- The id of the fact a gap names: where the gap kind's references to the withheld fact, the ground apart, are
exactly one and the gap holds a text under it, that text; else none (lookup.rs:1134-1145, in `named_fact`). -/
def GapKind.named (k : GapKind) (g : Fact) : Option String :=
  match k.refs.filter (fun r => some r != k.ground) with
  | [r] =>
    match g.value? r with
    | some (.str id) => some id
    | _ => none
  | _ => none

/-- A gap as the cover's test reads it (grammar/OpsCoverExtent.lean, `Cover.Gap`), for a kind handed in: that kind,
the gap's extent and the id it names. `withholds` hands the kind the gap holds under its withheld operand; the gap's
own value under that operand is not read here. None where the gap's value under the extent operand is no text; the
code asks only whether that value is the text `fact` (lookup.rs:1127-1129). -/
def GapKind.gapOf (k : GapKind) (kind : String) (g : Fact) : Option Cover.Gap :=
  match g.value? k.extent with
  | some (.str e) => some ⟨kind, e, k.named g⟩
  | _ => none

/-- Whether a gap is KIND-WIDE over a document, for a kind handed in: the cover's own test (`Cover.kindWide`, the
model of lookup.rs:1101-1103, `kind_wide`, the negation of lookup.rs:1122-1162, `named_fact`) of the gap as data;
and true where the extent is no text, where the code finds no named fact either. The code reads the withheld kind
from the gap (lookup.rs:1130-1133); this is its test where the kind handed in is the one the gap holds under its
withheld operand, as `withholds` hands it, and at another kind it is not. One Lean test serves the row's cover and
the lookup's withholding, as one function serves both in the code. NOT TRANSCRIBED: the code asks,
of a known named fact, a null or no value on an operand its kind declares (lookup.rs:1153-1161), and the test asks a
null among the values the fact carries; and the code reads the gap as kind-wide where the named fact's kind is in no
checked list (lookup.rs:1153-1156), which the test does not ask. The read refuses a fact of a declared kind that
does not carry exactly its kind's operands (kernel/src/eval/values.rs:339-347), and a withheld kind is a kind of the
list (kernel/src/eval/kinds.rs:412-415 with values.rs:393-397): the two part only on documents the read refuses. -/
def GapKind.kindWide (k : GapKind) (doc : List Fact) (kind : String) (g : Fact) : Bool :=
  match k.gapOf kind g with
  | some c => Cover.kindWide doc c
  | none => true

/-- Whether a fact is a gap that withholds a kind, over a document: there is a first gap kind of the fact's kind,
the fact's value under that gap kind's withheld operand is the kind's id as a string, and the gap is kind-wide over
the document (lookup.rs:1171-1180, in `withholding`). The fact's status is not asked here; the test of a kind-wide
gap asks a status only of the fact a gap names (lookup.rs:1150). The Rust takes the first kind of the checked list
with the fact's kind id and asks whether it is a gap kind (lookup.rs:1172-1175); a checked list holds no kind id
twice (kernel/src/eval/kinds.rs:670-671, 719-720 and 839-843), and over such a list that is the first gap kind of
the id. -/
def withholds (gaps : List GapKind) (doc : List Fact) (kind : String) (g : Fact) : Bool :=
  match gaps.find? (fun k => k.kind == g.kind) with
  | some k => g.value? k.withheld == some (.str kind) && k.kindWide doc kind g
  | none => false

/-- The gaps of a document that withhold a kind, in the document's order: every fact of it that withholds the kind
by `withholds` (lookup.rs:1164-1182, `withholding`). Every kind asks the gaps that withhold it, whatever its
listing: no list of kinds is handed, as the code takes none. -/
def withholding (gaps : List GapKind) (kind : String) (doc : List Fact) : List Fact :=
  doc.filter (withholds gaps doc kind)

/-- THE EARLIER TEST, kept for one statement (`Membership.word_of_earlier`): a gap withheld a kind where its extent
was not the text `fact`, whatever the document held. It is used by `withholds_of_earlier` and
`Membership.wordEarlier`, both for that statement, and no other declaration may use it. -/
private def withholdsEarlier (gaps : List GapKind) (kind : String) (g : Fact) : Bool :=
  match gaps.find? (fun k => k.kind == g.kind) with
  | some k => g.value? k.withheld == some (.str kind) && g.value? k.extent != some (.str Cover.factExtent)
  | none => false

/-! ## What a membership meets -/

/-- A fact looked at agrees with an asker: it is known and every pair reads agree (lookup.rs:1084). -/
def Membership.agrees (m : Membership) (f g : Fact) : Bool :=
  g.status == .known && (m.readings f g).all (fun r => r == .agree)

/-- The facts of the kind looked in that agree with an asker, in the document's order: no pair reads differ, the
fact is known and every pair reads agree (lookup.rs:1079-1085, in `meet`, the list `agree`). -/
def Membership.agreeing (m : Membership) (doc : List Fact) (f : Fact) : List Fact :=
  doc.filter (fun g => g.kind == m.inKind && !(m.readings f g).contains .differ && m.agrees f g)

/-- The facts of the kind looked in that may agree with an asker, in the document's order: no pair reads differ, and
the fact is not known or some pair does not read agree (lookup.rs:1079-1088, in `meet`, the list `may`). -/
def Membership.mayAgree (m : Membership) (doc : List Fact) (f : Fact) : List Fact :=
  doc.filter (fun g => g.kind == m.inKind && !(m.readings f g).contains .differ && !m.agrees f g)

/-- What a membership meets on an asker fact: the facts that agree, the facts that may agree, the gaps that withhold
the kind looked in (lookup.rs:1070-1074, `Met::ids`, which takes their ids, and lookup.rs:1090, which takes the gaps
from `withholding`). The evaluator's record counts the three in this order where the asker is known, no key side of
it is null, absent or the withheld text and the cap is not passed; elsewhere it asks no fact or records no id. Where the gap kinds
handed in are the checked list's and the read passes the document, this list is what it would have met: reasoned,
not proved. -/
def Membership.met (m : Membership) (gaps : List GapKind) (doc : List Fact) (f : Fact) :
    List Fact :=
  m.agreeing doc f ++ m.mayAgree doc f ++ withholding gaps m.inKind doc

/-- A membership's word on one asker fact at a cap, in the Rust's order of tests: null where the asker is not known
or a key side of it is null, absent or the withheld text; null where what the membership meets is more than the cap; the some word
where a fact agrees; the none word where it meets nothing; null otherwise (lookup.rs:1282-1299, `member`, the value
of its pair; the record is not modelled). What is met is `Membership.met`. -/
def Membership.word (m : Membership) (gaps : List GapKind) (cap : Nat) (doc : List Fact)
    (f : Fact) : Value :=
  if f.status != .known || m.leftNull f then .null
  else if (m.met gaps doc f).length > cap then .null
  else if !(m.agreeing doc f).isEmpty then .str m.someWord
  else if (m.met gaps doc f).isEmpty then .str m.noneWord
  else .null

/-! ## The fills and the document as the rows see it -/

/-- The memberships of a kind: those of the first entry of the kind's id, none where no entry has it
(lookup.rs:1031-1037). `lookups` holds an entry only for a kind every lookup of which is a membership, in the checked
list's order: the kind's id and its memberships in declared order. A kind that declares a copy or a count is not
answered for here. -/
def membershipsOf (lookups : List (String × List Membership)) (kind : String) : List Membership :=
  match lookups.find? (fun e => e.1 == kind) with
  | some e => e.2
  | none => []

/-- A fact's fills: one value for each membership of its kind, under the membership's name, in declared order, each
the membership's word on the fact over the document handed in (lookup.rs:1029-1049, the last loop of `fill_at`, for a
kind every lookup of which is a membership). -/
def lookupFills (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) (f : Fact) : List (String × Value) :=
  (membershipsOf lookups f.kind).map (fun m => (m.name, m.word gaps cap doc f))

/-- A fact of the document as a row of the fourteenth operator sees it: the fact with its fills after its own values
(kernel/src/eval/run.rs:468-478, `with_fills`). -/
def filledFact (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) (f : Fact) : Fact :=
  { f with values := f.values ++ lookupFills gaps lookups cap doc f }

/-- The document's own facts as a row of the fourteenth operator reads them: each fact of the written document with
its fills, in the document's order, the fills computed over the written document (lookup.rs:982-988, `fill` and
`fill_at`, and kernel/src/eval/run.rs:685 and 726; a run's cap is `MAX_LOOKUP_IDS`). A row of another operator reads
the facts as written, and the answers of earlier rows stand after the document's facts with no fill (run.rs:726,
810). -/
def filledDocument (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) : List Fact :=
  doc.map (filledFact gaps lookups cap doc)

/-! ## The laws of a pair -/

/-- A pair of two values neither of which is null or the withheld text reads agree where they are the same and
differ where they are not. -/
theorem pairOf_some (x y : Value) (hx : x ≠ .null) (hy : y ≠ .null)
    (hwx : ∀ s, x = .str s → isWithheldText s = false) (hwy : ∀ s, y = .str s → isWithheldText s = false) :
    pairOf (some x) (some y) = if x = y then .agree else .differ := by
  cases x <;> cases y <;> simp_all [pairOf]

/-- A pair reads unknown exactly where a side is absent, null or the withheld text. -/
theorem pairOf_unknown (a b : Option Value) :
    pairOf a b = .unknown ↔ a = none ∨ a = some .null ∨ (∃ s, a = some (.str s) ∧ isWithheldText s = true) ∨
      b = none ∨ b = some .null ∨ (∃ s, b = some (.str s) ∧ isWithheldText s = true) := by
  rcases a with _ | (s | i | c | _) <;> rcases b with _ | (t | j | d | _) <;> simp [pairOf]
  all_goals try exact eq_comm
  all_goals ((repeat' split) <;> (try (cases hs : isWithheldText s)) <;> (try (cases ht : isWithheldText t)) <;>
    simp_all <;> (intro e; subst e; simp_all))

/-- A pair reads agree exactly where the two sides hold one value that is not null and not the withheld text. -/
theorem pairOf_agree (a b : Option Value) :
    pairOf a b = .agree ↔
      ∃ v, a = some v ∧ b = some v ∧ v ≠ .null ∧ ∀ s, v = .str s → isWithheldText s = false := by
  rcases a with _ | (s | i | c | _) <;> rcases b with _ | (t | j | d | _) <;> simp [pairOf]
  all_goals try exact eq_comm
  all_goals ((repeat' split) <;> (try (cases hs : isWithheldText s)) <;> (try (cases ht : isWithheldText t)) <;>
    simp_all <;> (intro e; subst e; simp_all))

/-- A pair reads differ exactly where the two sides hold two values, neither null nor the withheld text, that are
not the same. -/
theorem pairOf_differ (a b : Option Value) :
    pairOf a b = .differ ↔ ∃ x y, a = some x ∧ b = some y ∧ x ≠ .null ∧ y ≠ .null ∧ x ≠ y ∧
      (∀ s, x = .str s → isWithheldText s = false) ∧ (∀ s, y = .str s → isWithheldText s = false) := by
  rcases a with _ | (s | i | c | _) <;> rcases b with _ | (t | j | d | _) <;> simp [pairOf]
  all_goals try exact eq_comm
  all_goals ((repeat' split) <;> (try (cases hs : isWithheldText s)) <;> (try (cases ht : isWithheldText t)) <;>
    simp_all <;> (intro e; subst e; simp_all))

/-! ## The laws of what a membership meets -/

/-- No key side of the asker is null, absent or the withheld text exactly where every pair's asker side reads a
value that is not null and not the withheld text. -/
theorem Membership.leftNull_false (m : Membership) (f : Fact) :
    m.leftNull f = false ↔
      ∀ p ∈ m.key, ∃ v, p.1.read f = some v ∧ v ≠ .null ∧ ∀ s, v = .str s → isWithheldText s = false := by
  unfold Membership.leftNull
  rw [List.any_eq_false]
  constructor
  · intro h p hp
    have hq := h p hp
    cases hr : p.1.read f with
    | none => simp [hr] at hq
    | some v =>
      cases v with
      | null => simp [hr] at hq
      | str s => exact ⟨_, rfl, by simp, by simpa [hr] using hq⟩
      | int n => exact ⟨_, rfl, by simp, by simp⟩
      | bool b => exact ⟨_, rfl, by simp, by simp⟩
  · intro h p hp
    obtain ⟨v, hr, hv, hw⟩ := h p hp
    rw [hr]
    cases v with
    | null => exact absurd rfl hv
    | str s => simp [hw s rfl]
    | int n => simp
    | bool b => simp

/-- Every pair's reading is agree exactly where every pair of the key reads agree. -/
theorem Membership.readings_all_agree (m : Membership) (f g : Fact) :
    (m.readings f g).all (fun r => r == .agree) = true ↔
      ∀ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) = .agree := by
  unfold Membership.readings
  rw [List.all_eq_true]
  constructor
  · intro h p hp
    simpa using h _ (List.mem_map.mpr ⟨p, hp, rfl⟩)
  · intro h r hr
    obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hr
    simpa using h p hp

/-- Some pair's reading is differ exactly where some pair of the key reads differ. -/
theorem Membership.readings_differ (m : Membership) (f g : Fact) :
    .differ ∈ m.readings f g ↔ ∃ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) = .differ :=
  List.mem_map

/-- A fact agrees with an asker exactly where it is a known fact of the document, of the kind looked in, and every
pair of the key reads agree. -/
theorem Membership.mem_agreeing (m : Membership) (doc : List Fact) (f g : Fact) :
    g ∈ m.agreeing doc f ↔ g ∈ doc ∧ g.kind = m.inKind ∧ g.status = .known ∧
      ∀ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) = .agree := by
  unfold Membership.agreeing
  rw [List.mem_filter]
  constructor
  · rintro ⟨hd, h⟩
    simp only [Bool.and_eq_true, beq_iff_eq, Membership.agrees] at h
    exact ⟨hd, h.1.1, h.2.1, (m.readings_all_agree f g).mp h.2.2⟩
  · rintro ⟨hd, hk, hs, ha⟩
    refine ⟨hd, ?_⟩
    have hall := (m.readings_all_agree f g).mpr ha
    have hnd : PairReading.differ ∉ m.readings f g := by
      intro hc
      obtain ⟨p, hp, hpd⟩ := (m.readings_differ f g).mp hc
      have hpa := ha p hp
      rw [hpd] at hpa
      cases hpa
    simp [Membership.agrees, hk, hs, hall, hnd]

/-- A fact may agree with an asker exactly where it is a fact of the document, of the kind looked in, no pair of
the key reads differ, and it is not known or some pair reads unknown. -/
theorem Membership.mem_mayAgree (m : Membership) (doc : List Fact) (f g : Fact) :
    g ∈ m.mayAgree doc f ↔ g ∈ doc ∧ g.kind = m.inKind ∧
      (∀ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) ≠ .differ) ∧
      (g.status ≠ .known ∨ ∃ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) = .unknown) := by
  unfold Membership.mayAgree
  rw [List.mem_filter]
  constructor
  · rintro ⟨hd, h⟩
    simp only [Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true'] at h
    obtain ⟨⟨hk, hnd⟩, hna⟩ := h
    have hno : ∀ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) ≠ .differ := by
      intro p hp hpd
      have hc := List.contains_iff_mem.mpr ((m.readings_differ f g).mpr ⟨p, hp, hpd⟩)
      rw [hnd] at hc
      cases hc
    refine ⟨hd, hk, hno, ?_⟩
    by_cases hs : g.status = .known
    · right
      apply Classical.byContradiction
      intro hex
      have hall : ∀ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) = .agree := by
        intro p hp
        cases hr : pairOf (p.1.read f) (g.value? p.2) with
        | agree => rfl
        | differ => exact absurd hr (hno p hp)
        | unknown => exact absurd ⟨p, hp, hr⟩ hex
      have := (m.readings_all_agree f g).mpr hall
      simp [Membership.agrees, hs, this] at hna
    · exact Or.inl hs
  · rintro ⟨hd, hk, hno, hor⟩
    refine ⟨hd, ?_⟩
    have hnd : PairReading.differ ∉ m.readings f g := by
      intro hc
      obtain ⟨p, hp, hpd⟩ := (m.readings_differ f g).mp hc
      exact absurd hpd (hno p hp)
    have hna : m.agrees f g = false := by
      cases ha : m.agrees f g with
      | false => rfl
      | true =>
        simp only [Membership.agrees, Bool.and_eq_true, beq_iff_eq] at ha
        rcases hor with hs | ⟨p, hp, hpu⟩
        · exact absurd ha.1 hs
        · have hpa := (m.readings_all_agree f g).mp ha.2 p hp
          rw [hpu] at hpa
          cases hpa
    simp [hk, hnd, hna]

/-- A fact that agrees with an asker holds, on each pair's operand, the value the asker's side reads, and that value
is not null and not the withheld text. -/
theorem Membership.agreeing_value (m : Membership) (doc : List Fact) (f g : Fact) (h : g ∈ m.agreeing doc f) :
    ∀ p ∈ m.key, ∃ v, p.1.read f = some v ∧ g.value? p.2 = some v ∧ v ≠ .null ∧
      ∀ s, v = .str s → isWithheldText s = false :=
  fun p hp => (pairOf_agree _ _).mp (((m.mem_agreeing doc f g).mp h).2.2.2 p hp)

/-- No fact agrees and none may agree exactly where every fact of the document of the kind looked in differs from
the asker on some pair. -/
theorem Membership.none_meets (m : Membership) (doc : List Fact) (f : Fact) :
    (m.agreeing doc f = [] ∧ m.mayAgree doc f = []) ↔
      ∀ g ∈ doc, g.kind = m.inKind → ∃ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) = .differ := by
  unfold Membership.agreeing Membership.mayAgree
  rw [List.filter_eq_nil_iff, List.filter_eq_nil_iff]
  constructor
  · rintro ⟨h1, h2⟩ g hg hk
    have h1g := h1 g hg
    have h2g := h2 g hg
    apply (m.readings_differ f g).mp
    apply Classical.byContradiction
    intro hc
    cases ha : m.agrees f g with
    | true => simp [hk, hc, ha] at h1g
    | false => simp [hk, hc, ha] at h2g
  · intro h
    refine ⟨fun g hg => ?_, fun g hg => ?_⟩
    · by_cases hk : g.kind = m.inKind
      · have := (m.readings_differ f g).mpr (h g hg hk)
        simp [this]
      · simp [hk]
    · by_cases hk : g.kind = m.inKind
      · have := (m.readings_differ f g).mpr (h g hg hk)
        simp [this]
      · simp [hk]

/-- A fact is one of the gaps that withhold a kind exactly where it is of the document and holds, under the withheld
operand of the first gap kind of its kind, the kind's id, and is kind-wide over the document. -/
theorem mem_withholding (gaps : List GapKind) (kind : String) (doc : List Fact) (g : Fact) :
    g ∈ withholding gaps kind doc ↔ g ∈ doc ∧
      ∃ k, gaps.find? (fun k => k.kind == g.kind) = some k ∧ g.value? k.withheld = some (.str kind) ∧
        k.kindWide doc kind g = true := by
  unfold withholding
  rw [List.mem_filter]
  constructor
  · rintro ⟨hd, hw⟩
    refine ⟨hd, ?_⟩
    unfold withholds at hw
    split at hw
    · rename_i k hk
      simp only [Bool.and_eq_true, beq_iff_eq] at hw
      exact ⟨k, hk, hw.1, hw.2⟩
    · cases hw
  · rintro ⟨hd, k, hk, hw, hx⟩
    refine ⟨hd, ?_⟩
    unfold withholds
    rw [hk]
    simp [hw, hx]

/-- THE TEST OF A KIND-WIDE GAP ON THE VALUE: a gap is kind-wide unless its value under the extent operand is the
text `fact` and the fact it names is of a shape read with care (grammar/OpsCoverExtent.lean, `Cover.namedWithCare`,
which does not read the gap's extent). -/
theorem GapKind.kindWide_eq (k : GapKind) (doc : List Fact) (kind : String) (g : Fact) :
    k.kindWide doc kind g =
      !(g.value? k.extent == some (.str Cover.factExtent) &&
        Cover.namedWithCare doc ⟨kind, Cover.factExtent, k.named g⟩) := by
  unfold GapKind.kindWide GapKind.gapOf
  cases hv : g.value? k.extent with
  | none => rfl
  | some v =>
    cases v with
    | str e =>
      by_cases he : e = Cover.factExtent
      · subst he
        simp [Cover.kindWide]
      · have hne : (some (Value.str e) == some (Value.str Cover.factExtent)) = false := by
          simp [he]
        simp [Cover.kindWide, he, hne]
    | int n => rfl
    | bool b => rfl
    | null => rfl

/-- A gap whose extent is not the text `fact` is kind-wide, whatever the document and the kind handed in. -/
theorem GapKind.kindWide_of_wider (k : GapKind) (doc : List Fact) (kind : String) (g : Fact)
    (h : g.value? k.extent ≠ some (.str Cover.factExtent)) : k.kindWide doc kind g = true := by
  rw [k.kindWide_eq doc kind g]
  have hne : (g.value? k.extent == some (Value.str Cover.factExtent)) = false := by
    simpa using h
  simp [hne]

/-- A gap of a gap kind that holds the kind's id and whose extent is not the text `fact` withholds the kind,
whatever the document. -/
theorem withholds_of_wider (gaps : List GapKind) (doc : List Fact) (kind : String) (g : Fact) (k : GapKind)
    (hk : gaps.find? (fun k => k.kind == g.kind) = some k) (hw : g.value? k.withheld = some (.str kind))
    (he : g.value? k.extent ≠ some (.str Cover.factExtent)) : withholds gaps doc kind g = true := by
  unfold withholds
  rw [hk]
  simp [hw, k.kindWide_of_wider doc kind g he]

/-- At the extent `fact`, a gap of a gap kind that holds the kind's id withholds the kind exactly where the fact it
names is not of a shape read with care: it names no id, or no one fact of the document has the id, or that fact is
of another kind, or it is known and holds no null (grammar/OpsCoverExtent.lean, `Cover.kindWide_false_iff`). -/
theorem withholds_at_fact_iff (gaps : List GapKind) (doc : List Fact) (kind : String) (g : Fact) (k : GapKind)
    (hk : gaps.find? (fun k => k.kind == g.kind) = some k) (hw : g.value? k.withheld = some (.str kind))
    (he : g.value? k.extent = some (.str Cover.factExtent)) :
    withholds gaps doc kind g = true ↔
      Cover.namedWithCare doc ⟨kind, Cover.factExtent, k.named g⟩ = false := by
  unfold withholds
  simp only [hk, k.kindWide_eq doc kind g, hw, he]
  simp

/-- Every gap the earlier test counted, this one counts. -/
private theorem withholds_of_earlier (gaps : List GapKind) (doc : List Fact) (kind : String) (g : Fact)
    (h : withholdsEarlier gaps kind g = true) : withholds gaps doc kind g = true := by
  unfold withholdsEarlier at h
  split at h
  · rename_i k hk
    simp only [Bool.and_eq_true, beq_iff_eq, bne_iff_ne, ne_eq] at h
    exact withholds_of_wider gaps doc kind g k hk h.1 h.2
  · cases h

/-- A membership meets nothing exactly where no fact agrees, none may agree and no gap withholds the kind looked
in. -/
theorem Membership.met_nil (m : Membership) (gaps : List GapKind) (doc : List Fact)
    (f : Fact) :
    m.met gaps doc f = [] ↔
      m.agreeing doc f = [] ∧ m.mayAgree doc f = [] ∧ withholding gaps m.inKind doc = [] := by
  simp [Membership.met]

/-- What a membership meets is as many as the facts that agree, the facts that may agree and the gaps that withhold
the kind looked in, together: the figure the cap is set against. -/
theorem Membership.met_length (m : Membership) (gaps : List GapKind) (doc : List Fact)
    (f : Fact) :
    (m.met gaps doc f).length =
      (m.agreeing doc f).length + (m.mayAgree doc f).length + (withholding gaps m.inKind doc).length := by
  simp [Membership.met, Nat.add_assoc]

/-! ## What a word means -/

/-- The outcomes of `Membership.word`, each under its tests in their order: null where the asker is not known or a
key side of it is null, absent or the withheld text; else null where what the membership meets is more than the cap; else the some
word where a fact agrees; else the none word where it meets nothing, and null where it meets something. -/
theorem Membership.word_branches (m : Membership) (gaps : List GapKind) (cap : Nat)
    (doc : List Fact) (f : Fact) :
    (f.status ≠ .known ∨ m.leftNull f = true → m.word gaps cap doc f = .null) ∧
    (f.status = .known → m.leftNull f = false →
      (cap < (m.met gaps doc f).length → m.word gaps cap doc f = .null) ∧
      ((m.met gaps doc f).length ≤ cap →
        (m.agreeing doc f ≠ [] → m.word gaps cap doc f = .str m.someWord) ∧
        (m.agreeing doc f = [] →
          (m.met gaps doc f = [] → m.word gaps cap doc f = .str m.noneWord) ∧
          (m.met gaps doc f ≠ [] → m.word gaps cap doc f = .null)))) := by
  unfold Membership.word
  refine ⟨fun h => ?_, fun hs hl => ?_⟩
  · have hc : (f.status != .known || m.leftNull f) = true := by
      rcases h with h | h
      · simp [h]
      · simp [h]
    simp only [hc, ↓reduceIte]
  · have hc : (f.status != .known || m.leftNull f) = false := by simp [hs, hl]
    simp only [hc, Bool.false_eq_true, ↓reduceIte]
    refine ⟨fun hcap => ?_, fun hcap => ?_⟩
    · have h2 : (m.met gaps doc f).length > cap := hcap
      simp only [h2, ↓reduceIte]
    · have h2 : ¬ (m.met gaps doc f).length > cap := by omega
      simp only [h2, ↓reduceIte]
      refine ⟨fun ha => ?_, fun ha => ?_⟩
      · have h3 : (!(m.agreeing doc f).isEmpty) = true := by simp [ha]
        simp only [h3, ↓reduceIte]
      · have h3 : (!(m.agreeing doc f).isEmpty) = false := by simp [ha]
        simp only [h3, Bool.false_eq_true, ↓reduceIte]
        refine ⟨fun hm => ?_, fun hm => ?_⟩
        · have h4 : (m.met gaps doc f).isEmpty = true := by simp [hm]
          simp only [h4, ↓reduceIte]
        · have h4 : (m.met gaps doc f).isEmpty = false := by simp [hm]
          simp only [h4, Bool.false_eq_true, ↓reduceIte]

/-- A membership's word is null, the some word or the none word. -/
theorem Membership.word_values (m : Membership) (gaps : List GapKind) (cap : Nat)
    (doc : List Fact) (f : Fact) :
    m.word gaps cap doc f = .null ∨ m.word gaps cap doc f = .str m.someWord ∨
      m.word gaps cap doc f = .str m.noneWord := by
  unfold Membership.word
  split
  · exact Or.inl rfl
  · split
    · exact Or.inl rfl
    · split
      · exact Or.inr (Or.inl rfl)
      · split
        · exact Or.inr (Or.inr rfl)
        · exact Or.inl rfl

/-- A membership's word renders to a text exactly where it is that text as a string. -/
theorem Membership.word_render (m : Membership) (gaps : List GapKind) (cap : Nat)
    (doc : List Fact) (f : Fact) (w : String) :
    (m.word gaps cap doc f).render = some w ↔ m.word gaps cap doc f = .str w := by
  rcases m.word_values gaps cap doc f with h | h | h <;> rw [h] <;> simp [Value.render]

/-- A known fact of the document, of the kind looked in, agrees with the asker on every pair exactly where the list
of the facts that agree is not empty. -/
theorem Membership.agreeing_ne_nil (m : Membership) (doc : List Fact) (f : Fact) :
    m.agreeing doc f ≠ [] ↔ ∃ g ∈ doc, g.kind = m.inKind ∧ g.status = .known ∧
      ∀ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) = .agree := by
  constructor
  · intro hne
    cases hl : m.agreeing doc f with
    | nil => exact absurd hl hne
    | cons g rest =>
      have hg : g ∈ m.agreeing doc f := by rw [hl]; exact List.mem_cons_self
      obtain ⟨hd, hk, hs, ha⟩ := (m.mem_agreeing doc f g).mp hg
      exact ⟨g, hd, hk, hs, ha⟩
  · rintro ⟨g, hg, hk, hs, ha⟩ he
    have hmem := (m.mem_agreeing doc f g).mpr ⟨hg, hk, hs, ha⟩
    rw [he] at hmem
    cases hmem

/-- **What a null means**: a membership's word is null exactly where the asker is not known, or a key side of it is
null, absent or the withheld text, or what the membership meets is more than the cap, or no fact agrees while some fact may agree or
some gap withholds the kind looked in. -/
theorem Membership.word_null (m : Membership) (gaps : List GapKind) (cap : Nat)
    (doc : List Fact) (f : Fact) :
    m.word gaps cap doc f = .null ↔
      f.status ≠ .known ∨ m.leftNull f = true ∨ cap < (m.met gaps doc f).length ∨
        (m.agreeing doc f = [] ∧ (m.mayAgree doc f ≠ [] ∨ withholding gaps m.inKind doc ≠ [])) := by
  obtain ⟨hb1, hb2⟩ := m.word_branches gaps cap doc f
  by_cases hs : f.status = .known
  · by_cases hl : m.leftNull f = true
    · exact ⟨fun _ => Or.inr (Or.inl hl), fun _ => hb1 (Or.inr hl)⟩
    · have hlf : m.leftNull f = false := by simpa using hl
      obtain ⟨hb3, hb4⟩ := hb2 hs hlf
      by_cases hc : cap < (m.met gaps doc f).length
      · exact ⟨fun _ => Or.inr (Or.inr (Or.inl hc)), fun _ => hb3 hc⟩
      · obtain ⟨hb5, hb6⟩ := hb4 (by omega)
        by_cases ha : m.agreeing doc f = []
        · obtain ⟨hb7, hb8⟩ := hb6 ha
          by_cases hm : m.met gaps doc f = []
          · obtain ⟨-, hma, hg⟩ := (m.met_nil gaps doc f).mp hm
            constructor
            · intro h
              rw [hb7 hm] at h
              cases h
            · rintro (h | h | h | ⟨-, h | h⟩)
              · exact absurd hs h
              · exact absurd h hl
              · exact absurd h hc
              · exact absurd hma h
              · exact absurd hg h
          · refine ⟨fun _ => Or.inr (Or.inr (Or.inr ⟨ha, ?_⟩)), fun _ => hb8 hm⟩
            apply Classical.byContradiction
            intro hn
            apply hm
            refine (m.met_nil gaps doc f).mpr ⟨ha, ?_, ?_⟩
            · apply Classical.byContradiction
              intro h
              exact hn (Or.inl h)
            · apply Classical.byContradiction
              intro h
              exact hn (Or.inr h)
        · constructor
          · intro h
            rw [hb5 ha] at h
            cases h
          · rintro (h | h | h | ⟨h, -⟩)
            · exact absurd hs h
            · exact absurd h hl
            · exact absurd h hc
            · exact absurd h ha
  · exact ⟨fun _ => Or.inl hs, fun _ => hb1 (Or.inl hs)⟩

/-- **Where the two words differ, the some word**: the word is the some word exactly where the asker is known, no
key side of it is null, absent or the withheld text, what the membership meets is within the cap, and a known fact of the document, of
the kind looked in, agrees with the asker on every pair. -/
theorem Membership.word_some (m : Membership) (gaps : List GapKind) (cap : Nat)
    (doc : List Fact) (f : Fact) (hw : m.someWord ≠ m.noneWord) :
    m.word gaps cap doc f = .str m.someWord ↔
      f.status = .known ∧ m.leftNull f = false ∧ (m.met gaps doc f).length ≤ cap ∧
        ∃ g ∈ doc, g.kind = m.inKind ∧ g.status = .known ∧
          ∀ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) = .agree := by
  rw [← m.agreeing_ne_nil doc f]
  obtain ⟨hb1, hb2⟩ := m.word_branches gaps cap doc f
  by_cases hs : f.status = .known
  · by_cases hl : m.leftNull f = true
    · constructor
      · intro h
        rw [hb1 (Or.inr hl)] at h
        cases h
      · rintro ⟨-, h, -⟩
        rw [hl] at h
        cases h
    · have hlf : m.leftNull f = false := by simpa using hl
      obtain ⟨hb3, hb4⟩ := hb2 hs hlf
      by_cases hc : cap < (m.met gaps doc f).length
      · constructor
        · intro h
          rw [hb3 hc] at h
          cases h
        · rintro ⟨-, -, h, -⟩
          omega
      · have hle : (m.met gaps doc f).length ≤ cap := by omega
        obtain ⟨hb5, hb6⟩ := hb4 hle
        by_cases ha : m.agreeing doc f = []
        · obtain ⟨hb7, hb8⟩ := hb6 ha
          constructor
          · intro h
            by_cases hm : m.met gaps doc f = []
            · rw [hb7 hm] at h
              exact absurd (Value.str.inj h).symm hw
            · rw [hb8 hm] at h
              cases h
          · rintro ⟨-, -, -, h⟩
            exact absurd ha h
        · exact ⟨fun _ => ⟨hs, hlf, hle, ha⟩, fun _ => hb5 ha⟩
  · constructor
    · intro h
      rw [hb1 (Or.inl hs)] at h
      cases h
    · rintro ⟨h, -⟩
      exact absurd h hs

/-- **Where the two words differ, the none word**: the word is the none word exactly where the asker is known, no
key side of it is null, absent or the withheld text, every fact of the document of the kind looked in differs from the asker on some
pair, and no gap withholds the kind looked in. The cap is not passed there: the membership meets nothing. -/
theorem Membership.word_none (m : Membership) (gaps : List GapKind) (cap : Nat)
    (doc : List Fact) (f : Fact) (hw : m.someWord ≠ m.noneWord) :
    m.word gaps cap doc f = .str m.noneWord ↔
      f.status = .known ∧ m.leftNull f = false ∧
        (∀ g ∈ doc, g.kind = m.inKind → ∃ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) = .differ) ∧
        withholding gaps m.inKind doc = [] := by
  rw [← m.none_meets doc f]
  obtain ⟨hb1, hb2⟩ := m.word_branches gaps cap doc f
  by_cases hs : f.status = .known
  · by_cases hl : m.leftNull f = true
    · constructor
      · intro h
        rw [hb1 (Or.inr hl)] at h
        cases h
      · rintro ⟨-, h, -⟩
        rw [hl] at h
        cases h
    · have hlf : m.leftNull f = false := by simpa using hl
      obtain ⟨hb3, hb4⟩ := hb2 hs hlf
      by_cases hc : cap < (m.met gaps doc f).length
      · constructor
        · intro h
          rw [hb3 hc] at h
          cases h
        · rintro ⟨-, -, ⟨ha, hma⟩, hg⟩
          rw [(m.met_nil gaps doc f).mpr ⟨ha, hma, hg⟩] at hc
          exact absurd hc (Nat.not_lt_zero cap)
      · obtain ⟨hb5, hb6⟩ := hb4 (by omega)
        by_cases ha : m.agreeing doc f = []
        · obtain ⟨hb7, hb8⟩ := hb6 ha
          by_cases hm : m.met gaps doc f = []
          · obtain ⟨-, hma, hg⟩ := (m.met_nil gaps doc f).mp hm
            exact ⟨fun _ => ⟨hs, hlf, ⟨ha, hma⟩, hg⟩, fun _ => hb7 hm⟩
          · constructor
            · intro h
              rw [hb8 hm] at h
              cases h
            · rintro ⟨-, -, ⟨-, hma⟩, hg⟩
              exact absurd ((m.met_nil gaps doc f).mpr ⟨ha, hma, hg⟩) hm
        · constructor
          · intro h
            rw [hb5 ha] at h
            exact absurd (Value.str.inj h) hw
          · rintro ⟨-, -, ⟨h, -⟩, -⟩
            exact absurd h ha
  · constructor
    · intro h
      rw [hb1 (Or.inl hs)] at h
      cases h
    · rintro ⟨h, -⟩
      exact absurd h hs

/-- **`word_cases`**: whatever the word is, it is null; or it is the some word, the asker is known, no key side of
it is null, absent or the withheld text, and a known fact of the document, of the kind looked in, agrees with the asker on every pair;
or it is the none word, the asker is known, no key side of it is null, absent or the withheld text, every fact of the document of the
kind looked in differs from the asker on some pair, and no gap withholds the kind looked in. -/
theorem Membership.word_cases (m : Membership) (gaps : List GapKind) (cap : Nat)
    (doc : List Fact) (f : Fact) :
    m.word gaps cap doc f = .null ∨
    (m.word gaps cap doc f = .str m.someWord ∧ f.status = .known ∧ m.leftNull f = false ∧
      ∃ g ∈ doc, g.kind = m.inKind ∧ g.status = .known ∧
        ∀ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) = .agree) ∨
    (m.word gaps cap doc f = .str m.noneWord ∧ f.status = .known ∧ m.leftNull f = false ∧
      (∀ g ∈ doc, g.kind = m.inKind → ∃ p ∈ m.key, pairOf (p.1.read f) (g.value? p.2) = .differ) ∧
      withholding gaps m.inKind doc = []) := by
  obtain ⟨hb1, hb2⟩ := m.word_branches gaps cap doc f
  by_cases hs : f.status = .known
  · by_cases hl : m.leftNull f = true
    · exact Or.inl (hb1 (Or.inr hl))
    · have hlf : m.leftNull f = false := by simpa using hl
      obtain ⟨hb3, hb4⟩ := hb2 hs hlf
      by_cases hc : cap < (m.met gaps doc f).length
      · exact Or.inl (hb3 hc)
      · obtain ⟨hb5, hb6⟩ := hb4 (by omega)
        by_cases ha : m.agreeing doc f = []
        · obtain ⟨hb7, hb8⟩ := hb6 ha
          by_cases hm : m.met gaps doc f = []
          · obtain ⟨-, hma, hg⟩ := (m.met_nil gaps doc f).mp hm
            exact Or.inr (Or.inr ⟨hb7 hm, hs, hlf, (m.none_meets doc f).mp ⟨ha, hma⟩, hg⟩)
          · exact Or.inl (hb8 hm)
        · exact Or.inr (Or.inl ⟨hb5 ha, hs, hlf, (m.agreeing_ne_nil doc f).mp ha⟩)
  · exact Or.inl (hb1 (Or.inl hs))

/-! ## What the rows see -/

/-- Each pair of a list zipped with its image under a function holds an element and that element's image. -/
theorem zip_map_image {α β : Type} (h : α → β) : ∀ (l : List α), ∀ p ∈ l.zip (l.map h), p.2 = h p.1
  | [], _, hp => by simp at hp
  | a :: l, p, hp => by
    simp only [List.map_cons, List.zip_cons_cons, List.mem_cons] at hp
    rcases hp with rfl | hp
    · rfl
    · exact zip_map_image h l p hp

/-- The document the rows see is of the written document's length. -/
theorem filledDocument_length (gaps : List GapKind)
    (lookups : List (String × List Membership)) (cap : Nat) (doc : List Fact) :
    (filledDocument gaps lookups cap doc).length = doc.length := by
  simp [filledDocument]

/-- The fact the rows see at each place is the written fact at that place as the rows see it. -/
theorem filledDocument_at (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) (i : Nat) :
    (filledDocument gaps lookups cap doc)[i]? = (doc[i]?).map (filledFact gaps lookups cap doc) := by
  simp [filledDocument]

/-- A fact is of the document the rows see exactly where it is a written fact as the rows see it. -/
theorem mem_filledDocument (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) (g : Fact) :
    g ∈ filledDocument gaps lookups cap doc ↔ ∃ w ∈ doc, filledFact gaps lookups cap doc w = g := by
  simp [filledDocument]

/-- Place by place, the fact the rows see is the written fact as the rows see it. -/
theorem filledDocument_zip (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) :
    ∀ p ∈ doc.zip (filledDocument gaps lookups cap doc), p.2 = filledFact gaps lookups cap doc p.1 :=
  zip_map_image (filledFact gaps lookups cap doc) doc

/-- **The document the rows see is the written one with further values**: the two are of one length, and each fact
the rows see is, place by place, the written fact with further values after its own. -/
theorem filledDocument_seen (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) :
    doc.length = (filledDocument gaps lookups cap doc).length ∧
    ∀ p ∈ doc.zip (filledDocument gaps lookups cap doc),
      ∃ fills : List (String × Value), p.2 = { p.1 with values := p.1.values ++ fills } :=
  ⟨(filledDocument_length gaps lookups cap doc).symm, fun p hp =>
    ⟨lookupFills gaps lookups cap doc p.1, filledDocument_zip gaps lookups cap doc p hp⟩⟩

/-- A fact the rows see has the written fact's id, kind, status, reason, certificate, evidence and producer. -/
theorem filledFact_fixed (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) (f : Fact) :
    (filledFact gaps lookups cap doc f).id = f.id ∧
    (filledFact gaps lookups cap doc f).kind = f.kind ∧
    (filledFact gaps lookups cap doc f).status = f.status ∧
    (filledFact gaps lookups cap doc f).reason = f.reason ∧
    (filledFact gaps lookups cap doc f).certificate = f.certificate ∧
    (filledFact gaps lookups cap doc f).evidence = f.evidence ∧
    (filledFact gaps lookups cap doc f).producer = f.producer :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- `Fact.get`, the read of the six fixed names, gives on a fact the rows see what it gives on the written fact. -/
theorem filledFact_get (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) (f : Fact) (n : String) :
    (filledFact gaps lookups cap doc f).get n = f.get n := by
  unfold Fact.get
  split <;> rfl

/-- A fact of a kind with no entry, or with an entry of no membership, is seen by the rows as it is written. -/
theorem filledFact_no_lookups (gaps : List GapKind)
    (lookups : List (String × List Membership)) (cap : Nat) (doc : List Fact) (f : Fact)
    (h : membershipsOf lookups f.kind = []) : filledFact gaps lookups cap doc f = f := by
  simp [filledFact, lookupFills, h]

/-- A fact the rows see carries, under a name, the written fact's value of that name where it has one, else the
value its fills carry under that name. -/
theorem filledFact_value (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) (f : Fact) (n : String) :
    (filledFact gaps lookups cap doc f).value? n =
      (f.value? n).or ((lookupFills gaps lookups cap doc f).lookup n) := by
  simp [filledFact, Fact.value?, List.lookup_append]

/-- A value the written fact carries under a name is the value the rows see under that name. -/
theorem filledFact_value_own (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) (f : Fact) (n : String) (v : Value) (h : f.value? n = some v) :
    (filledFact gaps lookups cap doc f).value? n = some v := by
  rw [filledFact_value, h]
  rfl

/-- Among memberships no two of which share a name, the first value under a membership's name, in the list of each
membership's name with a value made from it, is the value made from that membership. -/
theorem lookup_membership (w : Membership → Value) : ∀ (ms : List Membership) (m : Membership),
    (ms.map (·.name)).Nodup → m ∈ ms → (ms.map (fun x => (x.name, w x))).lookup m.name = some (w m)
  | [], _, _, h => by simp at h
  | x :: ms, m, hnd, h => by
    simp only [List.map_cons, List.nodup_cons] at hnd
    simp only [List.map_cons, List.lookup]
    rcases List.mem_cons.mp h with h | h
    · subst h
      simp
    · have hne : m.name ≠ x.name := by
        intro e
        exact hnd.1 (e ▸ List.mem_map.mpr ⟨m, h, rfl⟩)
      have hb : (m.name == x.name) = false := by simp [hne]
      rw [hb]
      exact lookup_membership w ms m hnd.2 h

/-- **A fill is its membership's word**: for a membership of the written fact's kind, where no two memberships of
that kind share a name and the written fact carries no value of the membership's name, the value the rows see under
that name is the membership's word on the written fact over the written document. -/
theorem filledFact_word (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) (f : Fact) (m : Membership) (hm : m ∈ membershipsOf lookups f.kind)
    (hd : ((membershipsOf lookups f.kind).map (·.name)).Nodup) (hf : f.value? m.name = none) :
    (filledFact gaps lookups cap doc f).value? m.name = some (m.word gaps cap doc f) := by
  rw [filledFact_value, hf]
  unfold lookupFills
  rw [lookup_membership (fun x => x.word gaps cap doc f) _ m hd hm]
  rfl

/-- The rows read a name the written fact carries, or one of the six fixed names, as the written fact reads it. -/
theorem filledFact_getV_own (gaps : List GapKind) (lookups : List (String × List Membership))
    (cap : Nat) (doc : List Fact) (f : Fact) (n : String) (h : n ∈ fixedNames ∨ (f.value? n).isSome = true) :
    (filledFact gaps lookups cap doc f).getV n = f.getV n := by
  unfold Fact.getV
  rw [filledFact_get]
  split
  · rfl
  · rename_i hfix
    rcases h with h | h
    · exact absurd (List.contains_iff_mem.mpr h) hfix
    · obtain ⟨v, hv⟩ := Option.isSome_iff_exists.mp h
      rw [filledFact_value_own gaps lookups cap doc f n v hv, hv]

/-- **The text the rows read under a membership's name**: under the conditions of `filledFact_word`, and where the
membership's name is none of the six fixed names, the rows read the rendering of the membership's word: its text
where it is the some word or the none word, and no text where it is null. -/
theorem filledFact_getV_word (gaps : List GapKind)
    (lookups : List (String × List Membership)) (cap : Nat) (doc : List Fact) (f : Fact) (m : Membership)
    (hm : m ∈ membershipsOf lookups f.kind) (hd : ((membershipsOf lookups f.kind).map (·.name)).Nodup)
    (hf : f.value? m.name = none) (hn : m.name ∉ fixedNames) :
    (filledFact gaps lookups cap doc f).getV m.name = (m.word gaps cap doc f).render := by
  unfold Fact.getV
  have hc : fixedNames.contains m.name = false := by
    cases h : fixedNames.contains m.name with
    | false => rfl
    | true => exact absurd (List.contains_iff_mem.mp h) hn
  rw [hc, filledFact_word gaps lookups cap doc f m hm hd hf]
  rfl

/-! ## The cap above what is met, and a document with no fact of a gap kind -/

/-- A number that is at most a start, or is one of a list's numbers, is at most the largest of the start and the
list's numbers. -/
theorem le_foldl_max : ∀ (l : List Nat) (a n : Nat), n ≤ a ∨ n ∈ l → n ≤ l.foldl max a
  | [], _, _, h => by
    rcases h with h | h
    · exact h
    · cases h
  | x :: l, a, n, h => by
    rw [List.foldl_cons]
    refine le_foldl_max l (max a x) n ?_
    rcases h with h | h
    · exact Or.inl (Nat.le_trans h (Nat.le_max_left a x))
    · rcases List.mem_cons.mp h with h | h
      · exact Or.inl (h ▸ Nat.le_max_right a x)
      · exact Or.inr h

/-- **The cap does not matter above what is met**: a membership's word on an asker fact is the same at any two caps
that are each at least the number of things the membership meets on that fact. Where the asker is not known, or a
key side of it is null, absent or the withheld text, the word is null at every cap, and the condition asks more than is needed. -/
theorem Membership.word_cap (m : Membership) (gaps : List GapKind) (c c' : Nat)
    (doc : List Fact) (f : Fact) (hc : (m.met gaps doc f).length ≤ c)
    (hc' : (m.met gaps doc f).length ≤ c') :
    m.word gaps c doc f = m.word gaps c' doc f := by
  unfold Membership.word
  have h1 : ¬ (m.met gaps doc f).length > c := by omega
  have h2 : ¬ (m.met gaps doc f).length > c' := by omega
  simp only [h1, h2, ↓reduceIte]

/-- A fact's fills are the same at any two caps that are each at least a bound, where every membership of the fact's
kind meets on the fact, over the document, at most the bound. -/
theorem lookupFills_cap (gaps : List GapKind) (lookups : List (String × List Membership))
    (b c c' : Nat) (doc : List Fact) (f : Fact)
    (hb : ∀ m ∈ membershipsOf lookups f.kind, (m.met gaps doc f).length ≤ b) (hc : b ≤ c) (hc' : b ≤ c') :
    lookupFills gaps lookups c doc f = lookupFills gaps lookups c' doc f := by
  unfold lookupFills
  refine List.map_congr_left (fun m hm => ?_)
  rw [m.word_cap gaps c c' doc f (Nat.le_trans (hb m hm) hc) (Nat.le_trans (hb m hm) hc')]

/-- A fact as the rows see it is the same at any two caps that are each at least a bound, where every membership of
the fact's kind meets on the fact, over the document, at most the bound. -/
theorem filledFact_cap (gaps : List GapKind) (lookups : List (String × List Membership))
    (b c c' : Nat) (doc : List Fact) (f : Fact)
    (hb : ∀ m ∈ membershipsOf lookups f.kind, (m.met gaps doc f).length ≤ b) (hc : b ≤ c) (hc' : b ≤ c') :
    filledFact gaps lookups c doc f = filledFact gaps lookups c' doc f := by
  unfold filledFact
  rw [lookupFills_cap gaps lookups b c c' doc f hb hc hc']

/-- The document the rows see is the same at any two caps that are each at least a bound, where every membership of
the kind of every fact of the document meets on that fact, over the document, at most the bound. -/
theorem filledDocument_cap (gaps : List GapKind) (lookups : List (String × List Membership))
    (b c c' : Nat) (doc : List Fact)
    (hb : ∀ f ∈ doc, ∀ m ∈ membershipsOf lookups f.kind, (m.met gaps doc f).length ≤ b) (hc : b ≤ c)
    (hc' : b ≤ c') :
    filledDocument gaps lookups c doc = filledDocument gaps lookups c' doc := by
  unfold filledDocument
  exact List.map_congr_left (fun f hf => filledFact_cap gaps lookups b c c' doc f (hb f hf) hc hc')

/-- The most that is met over a document: the largest, over every fact of the document and every membership of the
fact's kind, of the number of things the membership meets on the fact over the document; zero where no fact's kind
has a membership. The things met include the gaps that withhold the kind looked in, so the figure depends on the gap
kinds handed in. Every fact is counted, one that is not known or one a key side of which is null, absent or the withheld text among
them, though the word on such a fact is null at every cap. -/
def metBound (gaps : List GapKind) (lookups : List (String × List Membership))
    (doc : List Fact) : Nat :=
  (doc.flatMap (fun f => (membershipsOf lookups f.kind).map (fun m => (m.met gaps doc f).length))).foldl
    max 0

/-- Every membership of the kind of a fact of the document meets on that fact, over the document, at most
`metBound`. -/
theorem met_le_metBound (gaps : List GapKind) (lookups : List (String × List Membership))
    (doc : List Fact) (f : Fact) (hf : f ∈ doc) (m : Membership) (hm : m ∈ membershipsOf lookups f.kind) :
    (m.met gaps doc f).length ≤ metBound gaps lookups doc := by
  unfold metBound
  exact le_foldl_max _ 0 _ (Or.inr (List.mem_flatMap.mpr ⟨f, hf, List.mem_map.mpr ⟨m, hm, rfl⟩⟩))

/-- **The document the rows see is one from `metBound` up**: it is the same at any two caps that are each at least
the most that is met over the document. -/
theorem filledDocument_metBound (gaps : List GapKind)
    (lookups : List (String × List Membership)) (c c' : Nat) (doc : List Fact)
    (hc : metBound gaps lookups doc ≤ c) (hc' : metBound gaps lookups doc ≤ c') :
    filledDocument gaps lookups c doc = filledDocument gaps lookups c' doc :=
  filledDocument_cap gaps lookups (metBound gaps lookups doc) c c' doc
    (fun f hf m hm => met_le_metBound gaps lookups doc f hf m hm) hc hc'

/-- A fact whose kind is the id of no gap kind of the list withholds no kind. -/
theorem withholds_no_gap_kind (gaps : List GapKind) (doc : List Fact) (kind : String) (g : Fact)
    (h : ∀ k ∈ gaps, k.kind ≠ g.kind) : withholds gaps doc kind g = false := by
  have hn : gaps.find? (fun k => k.kind == g.kind) = none :=
    List.find?_eq_none.mpr (fun k hk => by simpa using h k hk)
  unfold withholds
  rw [hn]

/-- **No gap kind, no gap**: where every gap kind's id differs from the kind of every fact of the document, no fact
of the document withholds any kind. -/
theorem withholding_no_gap_kind (gaps : List GapKind) (kind : String) (doc : List Fact)
    (h : ∀ k ∈ gaps, ∀ g ∈ doc, k.kind ≠ g.kind) : withholding gaps kind doc = [] := by
  unfold withholding
  refine List.filter_eq_nil_iff.mpr (fun g hg => ?_)
  rw [withholds_no_gap_kind gaps doc kind g (fun k hk => h k hk g hg)]
  exact Bool.false_ne_true

/-- Where every gap kind's id differs from the kind of every fact of the document, a membership meets on an asker
fact what it meets with the empty list of gap kinds. -/
theorem Membership.met_no_gap_kind (m : Membership) (gaps : List GapKind) (doc : List Fact)
    (f : Fact) (h : ∀ k ∈ gaps, ∀ g ∈ doc, k.kind ≠ g.kind) : m.met gaps doc f = m.met [] doc f := by
  unfold Membership.met
  rw [withholding_no_gap_kind gaps m.inKind doc h,
    withholding_no_gap_kind [] m.inKind doc (fun _ hk => nomatch hk)]

/-- Where every gap kind's id differs from the kind of every fact of the document, a membership's word on an asker
fact is its word with the empty list of gap kinds. -/
theorem Membership.word_no_gap_kind (m : Membership) (gaps : List GapKind) (cap : Nat)
    (doc : List Fact) (f : Fact) (h : ∀ k ∈ gaps, ∀ g ∈ doc, k.kind ≠ g.kind) :
    m.word gaps cap doc f = m.word [] cap doc f := by
  unfold Membership.word
  rw [m.met_no_gap_kind gaps doc f h]

/-- Where every gap kind's id differs from the kind of every fact of the document, a fact's fills are its fills with
the empty list of gap kinds. -/
theorem lookupFills_no_gap_kind (gaps : List GapKind)
    (lookups : List (String × List Membership)) (cap : Nat) (doc : List Fact) (f : Fact)
    (h : ∀ k ∈ gaps, ∀ g ∈ doc, k.kind ≠ g.kind) :
    lookupFills gaps lookups cap doc f = lookupFills [] lookups cap doc f := by
  unfold lookupFills
  refine List.map_congr_left (fun m _ => ?_)
  rw [m.word_no_gap_kind gaps cap doc f h]

/-- Where every gap kind's id differs from the kind of every fact of the document, a fact as the rows see it is the
fact as they see it with the empty list of gap kinds. -/
theorem filledFact_no_gap_kind (gaps : List GapKind)
    (lookups : List (String × List Membership)) (cap : Nat) (doc : List Fact) (f : Fact)
    (h : ∀ k ∈ gaps, ∀ g ∈ doc, k.kind ≠ g.kind) :
    filledFact gaps lookups cap doc f = filledFact [] lookups cap doc f := by
  unfold filledFact
  rw [lookupFills_no_gap_kind gaps lookups cap doc f h]

/-- **A document with no fact of a gap kind is seen as with no gap kind at all**: where every gap kind's id differs
from the kind of every fact of the document, the document the rows see is the document they see with the empty list
of gap kinds. -/
theorem filledDocument_no_gap_kind (gaps : List GapKind)
    (lookups : List (String × List Membership)) (cap : Nat) (doc : List Fact)
    (h : ∀ k ∈ gaps, ∀ g ∈ doc, k.kind ≠ g.kind) :
    filledDocument gaps lookups cap doc = filledDocument [] lookups cap doc := by
  unfold filledDocument
  exact List.map_congr_left (fun f _ => filledFact_no_gap_kind gaps lookups cap doc f h)

/-- Where every gap kind's id differs from the kind of every fact of the document, the most that is met over the
document is the most that is met over it with the empty list of gap kinds. -/
theorem metBound_no_gap_kind (gaps : List GapKind)
    (lookups : List (String × List Membership)) (doc : List Fact) (h : ∀ k ∈ gaps, ∀ g ∈ doc, k.kind ≠ g.kind) :
    metBound gaps lookups doc = metBound [] lookups doc := by
  unfold metBound
  have e : ∀ (f : Fact) (m : Membership), (m.met gaps doc f).length = (m.met [] doc f).length :=
    fun f m => by rw [m.met_no_gap_kind gaps doc f h]
  simp only [e]

/-! ## The earlier test and this one -/

/-- The word the earlier test gave: `Membership.word` with the gaps of `withholdsEarlier` in the place of the gaps
of `withholding`. Kept for the one statement below and for nothing else; no other declaration may use it. -/
private def Membership.wordEarlier (m : Membership) (gaps : List GapKind) (cap : Nat) (doc : List Fact)
    (f : Fact) : Value :=
  if f.status != .known || m.leftNull f then .null
  else if (m.agreeing doc f ++ m.mayAgree doc f ++ doc.filter (withholdsEarlier gaps m.inKind)).length > cap then
    .null
  else if !(m.agreeing doc f).isEmpty then .str m.someWord
  else if (m.agreeing doc f ++ m.mayAgree doc f ++ doc.filter (withholdsEarlier gaps m.inKind)).isEmpty then
    .str m.noneWord
  else .null

/-- **WHICH WAY THE EARLIER TEST PARTED FROM THIS ONE**: on every document and asker, a membership's word is null, or
it is the word the earlier test gave. The earlier test counted a gap only where its extent was not the text `fact`;
this one counts those and, at the extent `fact`, each gap that names no fact with care. More gaps met can turn a
word to null and to nothing else. So wherever this word is not null, the earlier test's word
(`Membership.wordEarlier`: the word under the earlier test where every kind asked its gaps) is this word: the
earlier test never read null where this one reads a some word or a none word. That it read a some word or a none
word on a document where this one reads null is stated by no theorem of this file. -/
theorem Membership.word_of_earlier (m : Membership) (gaps : List GapKind) (cap : Nat) (doc : List Fact) (f : Fact) :
    m.word gaps cap doc f = .null ∨ m.word gaps cap doc f = m.wordEarlier gaps cap doc f := by
  have hsub : (doc.filter (withholdsEarlier gaps m.inKind)).Sublist (withholding gaps m.inKind doc) := by
    unfold withholding
    have hall : ∀ g ∈ doc.filter (withholdsEarlier gaps m.inKind), withholds gaps doc m.inKind g = true :=
      fun g hg => withholds_of_earlier gaps doc m.inKind g (List.mem_filter.mp hg).2
    have hs := (List.filter_sublist (p := withholdsEarlier gaps m.inKind) (l := doc)).filter
      (withholds gaps doc m.inKind)
    rw [List.filter_eq_self.mpr hall] at hs
    exact hs
  have hlen := hsub.length_le
  unfold Membership.word Membership.wordEarlier Membership.met
  by_cases h1 : (f.status != .known || m.leftNull f) = true
  · left
    rw [ite_eq_left h1]
  · rw [ite_eq_right h1, ite_eq_right h1]
    by_cases h2 : (m.agreeing doc f ++ m.mayAgree doc f ++ withholding gaps m.inKind doc).length > cap
    · left
      rw [ite_eq_left h2]
    · have h2' : ¬ (m.agreeing doc f ++ m.mayAgree doc f ++
          doc.filter (withholdsEarlier gaps m.inKind)).length > cap := by
        simp only [List.length_append] at h2 ⊢
        omega
      rw [ite_eq_right h2, ite_eq_right h2']
      by_cases h3 : (!(m.agreeing doc f).isEmpty) = true
      · right
        rw [ite_eq_left h3, ite_eq_left h3]
      · rw [ite_eq_right h3, ite_eq_right h3]
        by_cases h4 : (m.agreeing doc f ++ m.mayAgree doc f ++ withholding gaps m.inKind doc).isEmpty = true
        · right
          have h4' : (m.agreeing doc f ++ m.mayAgree doc f ++
              doc.filter (withholdsEarlier gaps m.inKind)).isEmpty = true := by
            simp only [List.isEmpty_iff, List.append_eq_nil_iff] at h4 ⊢
            refine ⟨h4.1, ?_⟩
            have hs := hsub
            rw [h4.2] at hs
            exact List.sublist_nil.mp hs
          rw [ite_eq_left h4, ite_eq_left h4']
        · left
          rw [ite_eq_right h4]

end Assure.Ops
