import grammar.OpsEach
import grammar.OpsLookup

/-! A rule set of the fourteenth operator and its run over a document of facts, as a profile's statement takes them:
definitions of this file's own, beside the operator model (grammar/OpsEach.lean) and changing nothing in it. The
tree models the rows' order (grammar/E1Sched.lean) and one row's operator (`decideEach`), and no run of a rule set;
the composition here (`compose`) is this file's definition, and a statement that speaks of the evaluator's run takes
`RunIs` as given and names it.

Here: one row of the operator as a rule file carries it (`EachRule`); a member lookup a kind declares (`Member`) and
what a statement takes as given of the read's fill of it (`Member.Written`, `FillWritten`), with the text a side of
its key reads (`KeySide.text`) and the sentence at a key of one pair of operands (`Member.written_single`); a
condition on a document that is decided from the document, the rule set and the lookups alone
(`DocumentCondition`); the composition of the rows (`compose`); and the proposition that the evaluator's run is
that composition (`RunIs`).

TAKEN AS GIVEN WHERE A STATEMENT NAMES THEM, AND NOT PROVED:
- `FillWritten`: the operator model has no statement of the read's fill of a lookup (kernel/src/eval/lookup.rs
  `fill`); the work that would prove it stands at the claim kernel/lookup-member.
- `RunIs`: the work that would prove it is a definition of a rule set's run in the operator model, and its tie.

A document is taken as the rows see it: each fact with the read's fills after its own values
(kernel/src/eval/run.rs `with_fills`, `SeenAs`). The run's own facts do not carry the fills: they are the document's
facts as written, then the rows' answers, and `RunIs` says so. -/

namespace Assure.RuleSet

open Assure.Vocab Assure.Ops

/-! ## The fill of a member lookup -/

/-- What a member lookup's declaration says makes the list it looks in whole: nothing; always; or an operand of the
asker at one word. -/
inductive Whole where
  | unsaid
  | always
  | at (operand word : String)
  deriving DecidableEq, Repr

/-- One member lookup a kind declares (a kinds file's `lookups`, way `member`): the kind that asks and its identity
operands, the lookup's name on the asker's fact, the kind looked in, the key as a list of pairs in the declaration's
order: the asker's side, an operand or a literal, and the operand of the kind looked in (grammar/OpsLookup.lean,
`KeySide`), the two words, and what the declaration says makes the list looked in whole. -/
structure Member where
  asker : String
  identity : List String
  name : String
  inKind : String
  key : List (KeySide × String)
  someWord : String
  noneWord : String
  whole : Whole
  deriving DecidableEq, Repr

end Assure.RuleSet

namespace Assure.Ops

/-- The text a side of a key reads on an asker's fact: an operand's text on the fact (`Fact.getV`), nothing where
the fact reads none; or the literal's own rendering, which a null literal does not have. -/
def KeySide.text (s : KeySide) (f : Fact) : Option String :=
  match s with
  | .operand n => f.getV n
  | .literal v => v.render

end Assure.Ops

namespace Assure.RuleSet

open Assure.Vocab Assure.Ops

/-! THE LIMIT: the sentence is in texts (`Fact.getV`, `Value.render`), as a row reads a text; the model's fill compares
values (grammar/OpsLookup.lean, `pairOf`). For a pair whose two sides are not of one declared type whose rendering
is one to one (a text operand against a boolean literal that renders alike, say), the model's fill writes the none
word where the two VALUES differ, and this sentence, which asks the two TEXTS to differ, can then be FALSE of the
filled document. So `FillWritten` is to be taken as given only of members every pair of which is so typed. The
members of a term are so typed wherever its load file decides `MembersDeclared` of it (each pair is then two
declared text operands), and `fillWritten_of_model` (profiles/RuleSetFill.lean) is proved only of members every pair
of which is an operand side of a declared text operand against a declared text operand (`Member.DeclaredIn`). The
work left: a decidable typed condition on every pair as a part of `Member.DeclaredIn`, and `fillWritten_of_model`
under it for literal sides and boolean operands; it is the next unit and is not in this one. -/

/-- A member lookup's word was written from the document, one way, word to document: on an asker's fact every side
of whose key reads a text (an operand's text on the fact, or the literal's own), where the some word stands, a known
fact of the kind looked in reads on each pair's operand the text of that pair's asker side; and where the none word
stands, every fact of the kind looked in reads, on some pair's operand, another text or none. Where the lookup reads
neither word, or a side reads no text, nothing is said. That the list looked in was read whole is not said here: it
is the asker's own whole operand, a maker's word. -/
def Member.Written (m : Member) (doc : List Fact) : Prop :=
  ∀ f ∈ doc, f.kind = m.asker → (∀ p ∈ m.key, ∃ v : String, p.1.text f = some v) →
    (f.getV m.name = some m.someWord →
      ∃ g ∈ doc, g.kind = m.inKind ∧ g.status = .known ∧ ∀ p ∈ m.key, g.getV p.2 = p.1.text f) ∧
    (f.getV m.name = some m.noneWord →
      ∀ g ∈ doc, g.kind = m.inKind → ∃ p ∈ m.key, g.getV p.2 ≠ p.1.text f)

/-- AT A KEY OF ONE PAIR OF OPERANDS THE SENTENCE IS THE ONE IT WAS: a member lookup keyed on the asker's operand
`k` against the looked-in operand `ik` was written from a document exactly where, on an asker's fact whose operand
`k` reads a text, where the some word stands a known fact of the kind looked in reads that text on `ik`, and where
the none word stands no fact of the kind looked in does. -/
theorem Member.written_single (a : String) (ids : List String) (n inK k ik s w : String) (wh : Whole)
    (doc : List Fact) :
    (⟨a, ids, n, inK, [(.operand k, ik)], s, w, wh⟩ : Member).Written doc ↔
      ∀ f ∈ doc, f.kind = a → ∀ v : String, f.getV k = some v →
        (f.getV n = some s → ∃ g ∈ doc, g.kind = inK ∧ g.status = .known ∧ g.getV ik = some v) ∧
        (f.getV n = some w → ∀ g ∈ doc, g.kind = inK → g.getV ik ≠ some v) := by
  simp only [Member.Written, List.mem_singleton, forall_eq, exists_eq_left, KeySide.text]
  constructor
  · intro h f hf hk v hv
    have h1 := h f hf hk ⟨v, hv⟩
    rw [hv] at h1
    exact h1
  · rintro h f hf hk ⟨v, hv⟩
    rw [hv]
    exact h f hf hk v hv

/-- THE FILL, TAKEN AS GIVEN AND NOT PROVED: every member lookup's word on every asker's fact of the document was
written from the document. -/
def FillWritten (members : List Member) (doc : List Fact) : Prop :=
  ∀ m ∈ members, m.Written doc

/-! ## The rule set -/

/-- One row of the fourteenth operator as a rule file carries it, in the model's own types: the row's columns; the
kinds the row reads (its input kinds and its bindings' kinds); the kind and the order of the relation its `relation`
parameter names; its other parameters, the key, the table, the stamp and the expected list; and its cap. -/
structure EachRule where
  row : Row
  reads : List String
  relation : String
  order : RelOrder
  keys : List IdentityKey
  table : PrecedenceTable
  stamp : FieldMap
  expects : List Expected
  cap : Nat
  deriving Repr

/-- A CONDITION ON THE DOCUMENT, decided from the document, the rule set and the member lookups alone, in two
clauses: no fact of the document is of a kind a row of the rule set emits; and no two facts of one kind that asks a
member lookup read the same text on every identity operand of the kind. BOTH CLAUSES ARE REFUSALS OF THE EVALUATOR'S
OWN READ, not assumptions about a customer's server: the read refuses a document that holds a fact of a kind the
evaluator writes (kernel/src/eval/values.rs) and one that holds two facts of one kind that asks a lookup, or is
looked in, that agree on every identity operand (kernel/src/eval/lookup.rs, one test and two lines; the case
ASKER-TWICE of kernel/cases/group-key shows one). The two
refusals are the read's, made before any operator runs, and are held where the read is held: the ledger's row
P-E1-EVAL-CONFORMS, which speaks of the evaluator over the facts that the read admits. The fourteenth operator's
conformance to its model is no premise of the ledger: it is the listed work of the claim kernel/decide-each, and a
statement carries it by `RunIs`, which it takes as given. The operator model states neither refusal, so each is a
condition a statement puts on the document and no item a statement lists as unproved; that the read refuses a
document that fails one rests on that row, whose evidence is no proof. -/
structure DocumentCondition (rules : List EachRule) (members : List Member) (doc : List Fact) : Prop where
  no_answer_kind : ∀ f ∈ doc, ∀ r ∈ rules, f.kind ≠ r.row.emit
  asker_once : ∀ m ∈ members, (doc.filter (fun f => f.kind == m.asker)).Pairwise
    (fun f g => ¬ ∀ o ∈ m.identity, ∃ s : String, f.getV o = some s ∧ g.getV o = some s)

/-! ## The composition -/

/-- The run as far as it has gone: its facts (the document's, then each row's answers, in order) and the kinds
withheld from the rows still to run (the kinds the document's gaps withhold, then the emit kind of each covered
row). -/
structure Progress where
  facts : List Fact
  withheld : List String

/-- A row is covered where it reads a withheld kind. -/
def EachRule.covered (r : EachRule) (withheld : List String) : Bool :=
  r.reads.any (fun k => withheld.contains k)

/-- A row's answers over the run's facts: the operator model's `decideEach` over the facts of the kind its relation
names, in the run's order. This is the operator where the run reads no relation whole and empty
(grammar/OpsFoldPart.lean, `decideEachE_nil`): a rule set some kind of which declares an `empty` is not this
composition's. -/
def EachRule.answers (r : EachRule) (facts : List Fact) : List Fact :=
  (decideEach r.row ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.table r.stamp r.expects
    r.cap).facts

/-- One row's step: a covered row writes no answer and its emit kind is withheld from the rows after it; any other
row's answers join the run's facts. -/
def step (p : Progress) (r : EachRule) : Progress :=
  if r.covered p.withheld then ⟨p.facts, p.withheld ++ [r.row.emit]⟩
  else ⟨p.facts ++ r.answers p.facts, p.withheld⟩

/-- THE COMPOSITION, THIS FILE'S OWN DEFINITION: the rows in the rule file's order, each over the document's facts
joined with the answers of the rows before it; `withheld` is the kinds the document's gaps withhold, handed in, since
the gaps' reading is the run's and is not modelled. A row a gap covers writes no answer, and neither does a row that
reads the kind such a row emits. -/
def compose (rules : List EachRule) (withheld : List String) (doc : List Fact) : List Fact :=
  (rules.foldl step ⟨doc, withheld⟩).facts

/-- A fact as the rows see it: the fact as the document writes it, with further values after its own. In the
evaluator the further values are the read's fills of its kind's lookups (kernel/src/eval/run.rs `with_fills`); that
they are those fills is not said here, so the proposition holds of more than the evaluator's reading, and a statement
over it holds of all of that. -/
def SeenAs (written seen : Fact) : Prop :=
  ∃ fills : List (String × Value), seen = { written with values := written.values ++ fills }

/-- A document as the rows see it: fact by fact, in the document's order, the document as written. -/
def SeenDocument (written doc : List Fact) : Prop :=
  written.length = doc.length ∧ ∀ p ∈ written.zip doc, SeenAs p.1 p.2

/-- THE RUN IS THIS COMPOSITION, TAKEN AS GIVEN AND NOT PROVED: the facts the evaluator's run of the rule set holds
are the document's facts as written, then the facts the rows wrote; and the rows wrote what `compose` appends to the
document as the rows see it, for some list of withheld kinds (the kinds the document's gaps withhold; a statement
over `RunIs` holds whatever the list). The run's own facts do not carry the fills (kernel/src/eval/run.rs, "The
run's own facts are not changed"), so the run's list is not `compose`'s list: the two agree after the document's
facts, and the document's facts stand in the run as written and in `compose` as seen. It speaks of a run the
evaluator completes: a run it refuses (a document its read refuses, or an answer whose id a fact of the run already
holds) holds no facts, and nothing is said of it.

THREE THINGS OF A RULE SET ALONE CAN STAND BETWEEN ITS RUNS AND THIS COMPOSITION, and a rule set written as a term
is held to each beside its term, by a statement the kernel decides: the evaluator's schedule runs the rows in another
order than the rule file's (the composition folds them in the file's order; the statement beside the term is of the
scheduler's model); a kind a row emits asks a member lookup or is looked in by one (the evaluator's check of the
kinds' lookups refuses such a list and completes no run, kernel/src/eval/lookup.rs `check_list`; a term's tie to what
the evaluator loads is not established, so the term is held to it by a statement of its own); a kind declares an
`empty` (the composition is then not the run where a relation is read whole and empty, see `EachRule.answers`). -/
def RunIs (rules : List EachRule) (doc run : List Fact) : Prop :=
  ∃ (withheld : List String) (written : List Fact), SeenDocument written doc ∧
    run = written ++ (compose rules withheld doc).drop doc.length

end Assure.RuleSet
