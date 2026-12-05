import profiles.RuleSet
import grammar.OpsLookup

/-! The model's fill of a member lookup (grammar/OpsLookup.lean) set under a rule set's run (profiles/RuleSet.lean):
definitions and their statements of this file's own, of any rule set and any member lookups, changing nothing in
either file. A statement over profiles/RuleSet.lean takes two things of the evaluator as given where it names them,
`FillWritten` and `RunIs`. Here the first is proved of the model's fill under two conditions, one decided of a term
and one decided of a document; and one hypothesis about the run is put in the place of the two, which gives the
second at the model's fill.

WHAT THE COMMENTS ARE. A comment of this file that describes the Rust is a description held by the paths, lines and
sums it names and is no proof, and no theorem of this file is about that code unless its statement says so. A
citation is a path, a colon and lines; a file named without its folder is under kernel/src/eval. The lines are those
of the files whose bytes have these sums:
  kernel/src/eval/lookup.rs  sha256 548bb7c0de81769df5bd784ebde6c3ba5951ba8a8067cbfd58ec3c7d1204c94b
  kernel/src/eval/run.rs     sha256 906614b281df5e651ce89008432546a92c9fdad1fadbbba053faaaaad0b395c2
  kernel/src/eval/values.rs  sha256 6684757fbd341c91ec8c517c60696be001a11a409e5af6af5770ded3598ed290

WHAT THE RUN HYPOTHESIS IS OF. `RunIsFilled` is of the run at the fill of grammar/OpsLookup.lean, in which every
kind asks the gaps that withhold it and a gap withholds a kind where it is kind-wide over the document (that file's
`withholds`). Under an earlier test of that file, a gap withheld where its extent was not the text `fact`, for the
kinds of a list handed in. The two hypotheses are one for a document in which no gap at the extent `fact` withholds
a kind looked in, where that list held every kind looked in; elsewhere they may be two. THAT THE EVALUATOR'S RUNS
MEET THIS ONE IS NOT SHOWN, as it was not shown of the other.

Here: a profile's member lookup as a membership of the model (`Member.membership`) and a list of them in the form
the model's fill takes (`lookupsOf`); the document as the rows see it by the model's fill, for given gap kinds and
cap (`seenByModel`); a second condition on the written document, that each fact of a declared kind is valid for its
declaration (`WrittenValid`); what is decided of a term, its member lookups against its kind declarations
(`MembersDeclared`); THE LEMMA (`fillWritten_of_model`): under those two, the model's fill of the written document
satisfies `FillWritten`, whatever the gap kinds and the cap; the one run hypothesis (`RunIsFilled`: the run is the
written document followed by what `compose` appends to the model's fill of it) with the proof that it gives `RunIs`
at the model's fill (`runIs_of_filled`); and two steps that carry a statement's other hypotheses from the written
document to the one the rows see (`seen_getV`, `documentCondition_seen`).

WHY A SECOND CONDITION ON THE DOCUMENT. The model reads a key's pair on values, as the evaluator compares values;
`FillWritten` speaks of rendered texts, as a row reads a text. The two part where the types part: the string `true`
and the boolean true are two values with one text. The none word says that every fact of the kind looked in differs
from the asker in value; that none of them reads the asker's text follows only where a text determines the value.
Here it does: `MembersDeclared` holds both operands of every pair of the key to a type whose values are strings
(so no side of the key is a literal), and `WrittenValid` holds each fact's values to the types its kind declares.

NO HYPOTHESIS IS TAKEN OF THE GAPS OR OF THE CAP. The list of gap kinds and the cap are parameters, and each
statement here holds whatever they are. No figure of the cap is fixed here, and the
model declares none to take: its declaration of the evaluator's caps (grammar/Vocab.lean, `EvalCap`, the caps of
kernel/vocab/EVALUATOR-CAPS.json) holds the two bounds of the value form and none for a lookup, whose figure stands
in the evaluator's own code only (kernel/src/eval/lookup.rs:76, `MAX_LOOKUP_IDS`).

WHAT IS UNPROVED ABOUT THE EVALUATOR is the same in substance as before and is now said in one place: its run is the
model's run, fill included (`RunIsFilled`). Before, it was said in two: that the fill was written from the document
(`FillWritten`) and that the run is the composition (`RunIs`).

NOT ESTABLISHED HERE: `RunIsFilled` of any run of the evaluator, with the gap kinds, the member lookups and the cap
the evaluator's own; and that the evaluator's read refuses a document that fails `WrittenValid`. The model's test
of which gaps withhold a kind follows the evaluator's (kernel/src/eval/lookup.rs:1164-1182) but for what
grammar/OpsLookup.lean says it does not transcribe; that the two give one word on a document is not proved. The
work that would establish the first: the tie of the model's fill to
kernel/src/eval/lookup.rs (the requirement kernel/lookup-member), and a definition of a rule set's run in the
operator model with its tie. The work that would establish the second: the tie of the model's check of a fact
(grammar/Ops.lean, `Fact.valid`) to kernel/src/eval/values.rs (the requirement kernel/e1-values). Only member
lookups are in this file's form: of a kind that also declares a copy or a count the membership fill of
grammar/OpsLookup.lean says nothing, and nothing is said here. One form of a copy, a text literal keyed copy with no
`whole`, is filled after a fact's membership fills by profiles/RuleSetCopy.lean (`copiedFact`), which uses this file's
fill unchanged; every other copy and every count is filled by no model. -/

namespace Assure.RuleSet

open Assure.Vocab Assure.Ops

/-! ## Member lookups in the model's form -/

/-- A member lookup as a membership of the model: its name, the kind looked in, its key as it is (the same list of
pairs, in the same order) and its two words. The asking kind, its identity operands and the lookup's `whole` are no
part of a membership. -/
def Member.membership (m : Member) : Membership :=
  ⟨m.name, m.inKind, m.key, m.someWord, m.noneWord⟩

/-- The kinds that ask a member lookup of a list, each once, in the order in which each first asks. -/
def askers (members : List Member) : List String :=
  (members.map (fun m => m.asker)).eraseDups

/-- The member lookups of a list in the form the model's fill takes: one entry for each asking kind, in the order
in which each first asks, the kind's id with the memberships of its member lookups in the list's order. -/
def lookupsOf (members : List Member) : List (String × List Membership) :=
  (askers members).map (fun a => (a, (members.filter (fun m => m.asker == a)).map Member.membership))

/-- THE DOCUMENT AS THE ROWS SEE IT BY THE MODEL'S FILL: for given gap kinds, member lookups and cap, each fact of
the written document with the model's fills of its kind's member lookups after its own values, in the document's
order (grammar/OpsLookup.lean, `filledDocument`). -/
def seenByModel (gaps : List GapKind) (members : List Member) (cap : Nat)
    (written : List Fact) : List Fact :=
  filledDocument gaps (lookupsOf members) cap written

/-! ## The second condition on the document, and what is decided of a term -/

/-- THE SECOND CONDITION ON THE DOCUMENT: every fact of the written document whose kind one of the declarations
handed in declares is valid for that declaration, the first of its kind (`kindOf`, `Fact.valid`). A fact of a kind
no declaration declares is not constrained. The declaration is taken from the list (`k ∈ decls`): that adds
nothing, since `kindOf` gives a declaration of the list, and it makes the proposition one the kernel decides of a
document given as a term. The condition stands on the footing of the document's condition (`DocumentCondition`):
it is decided from the document and the declarations alone, and it is a refusal of the evaluator's own read, which
holds each fact of a declared kind to the operands its kind declares, before any operator runs
(kernel/src/eval/values.rs:417-463, `check_document`, with values.rs:320-353, `check_fact`, and values.rs:355-410,
`check_value`; kernel/src/eval/run.rs:252-269, `read_facts`, asks it, and `evaluate` asks that first, run.rs:683).
So it is a condition a statement puts on the document and no item a statement lists as unproved; that the read
refuses a document that fails it is not proved. -/
def WrittenValid (decls : List KindDecl) (written : List Fact) : Prop :=
  ∀ f ∈ written, ∀ k ∈ decls, kindOf decls f = some k → f.valid k = true

/-- Whether a declaration's operand of a name holds strings: the first operand of the declaration that bears the
name is of type string, kind or reference, the three types whose values are the strings (`Value.fits`). False where
no operand bears the name. -/
def stringOperand (k : KindDecl) (n : String) : Bool :=
  match k.operands.find? (fun o => o.name == n) with
  | some o => o.type == .string || o.type == .kind || o.type == .reference
  | none => false

/-- Whether an asker's side of a key is an operand side whose operand of a declaration holds strings
(`stringOperand`) and is none of the six fixed names; a literal side is not. -/
def textSide (k : KindDecl) : KeySide → Bool
  | .operand n => stringOperand k n && !fixedNames.contains n
  | .literal _ => false

/-- What is decided of one member lookup against the kind declarations handed in, of EVERY pair of its key:
- the asking kind is declared once, and so is the kind looked in. `WrittenValid` holds a fact to the first
  declaration of its kind, and of a kind declared once that is the only one;
- every pair's asker side is an operand side, an operand of the asking kind that holds strings, and every pair's
  operand looked in is one of the kind looked in that holds strings (`textSide`, `stringOperand`). A rendered text
  then determines the value, so two values that differ read two texts. A MEMBER WITH A LITERAL SIDE IS NOT DECLARED
  IN under this condition: of a literal the text need not determine the value (profiles/RuleSet.lean, the limit
  beside `Member.Written`), and its condition is the next unit's work;
- the lookup's name is no operand of the asking kind. A valid fact then carries no value of that name, and the rows
  read the fill under it;
- none of the lookup's name, any pair's asker operand and any pair's operand looked in is one of the six fixed
  names. `Fact.getV` reads a fixed name from the fact's fixed fields, where the fill reads and writes values;
- the two words differ. A word then says one thing. -/
def Member.DeclaredIn (m : Member) (decls : List KindDecl) : Prop :=
  (∃ k ∈ decls, decls.filter (fun d => d.kind == m.asker) = [k] ∧ (∀ p ∈ m.key, textSide k p.1 = true) ∧
    m.name ∉ k.operands.map (fun o => o.name)) ∧
  (∃ k ∈ decls, decls.filter (fun d => d.kind == m.inKind) = [k] ∧
    ∀ p ∈ m.key, stringOperand k p.2 = true ∧ p.2 ∉ fixedNames) ∧
  m.name ∉ fixedNames ∧ m.someWord ≠ m.noneWord

/-- WHAT IS DECIDED OF A TERM FOR THE LEMMA, of its member lookups against its kind declarations: each member lookup
is declared in them (`Member.DeclaredIn`), and no two member lookups of one asking kind share a name, since the
rows read the first value a fact carries under a name. It unfolds to a proposition the kernel decides of lists given
as terms. The evaluator's load refuses a list of kinds for like faults (kernel/src/eval/lookup.rs:552-705,
`parse_lookups`, and lookup.rs:719-868, `check_list`: a name taken, the name `id` on a side of the key, two words
that are one, a kind or an operand not declared, two sides of two types). This condition is the one the lemma's
proof takes; it is not that check, and no statement here holds one to the other. -/
def MembersDeclared (decls : List KindDecl) (members : List Member) : Prop :=
  ∀ m ∈ members, m.DeclaredIn decls ∧
    ((members.filter (fun x => x.asker == m.asker)).map (fun x => x.name)).Nodup

/-! ## What a valid fact carries -/

/-- A fact valid for a declaration carries a value under each operand name of the declaration. -/
theorem valid_carries {k : KindDecl} {f : Fact} (h : f.valid k = true) {n : String}
    (hn : n ∈ k.operands.map (fun o => o.name)) : (f.value? n).isSome = true := by
  rw [← valid_names k f h] at hn
  obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hn
  exact List.lookup_isSome_iff.mpr ⟨p, hp, BEq.rfl⟩

/-- A fact valid for a declaration carries no value under a name that is no operand name of the declaration. -/
theorem valid_absent {k : KindDecl} {f : Fact} (h : f.valid k = true) {n : String}
    (hn : n ∉ k.operands.map (fun o => o.name)) : f.value? n = none := by
  rw [← valid_names k f h] at hn
  refine List.lookup_eq_none_iff.mpr (fun p hp => ?_)
  have hne : n ≠ p.1 := by
    intro e
    apply hn
    rw [e]
    exact List.mem_map.mpr ⟨p, hp, rfl⟩
  simpa using hne

/-- A name whose operand of a declaration holds strings is an operand name of the declaration. -/
theorem stringOperand_declared {k : KindDecl} {n : String} (hs : stringOperand k n = true) :
    n ∈ k.operands.map (fun o => o.name) := by
  unfold stringOperand at hs
  split at hs
  · rename_i o ho
    exact List.mem_map.mpr ⟨o, List.mem_of_find?_eq_some ho, by simpa using List.find?_some ho⟩
  · cases hs

/-- A value that is not null, carried by a fact valid for a declaration under a name whose operand of the
declaration holds strings, is a string. -/
theorem valid_string {k : KindDecl} {f : Fact} (h : f.valid k = true) {n : String} (hs : stringOperand k n = true)
    {x : Value} (hx : f.value? n = some x) (hnull : x ≠ .null) : ∃ s : String, x = .str s := by
  obtain ⟨o, ho, hfit⟩ := valid_value_fits k f n x h hx hnull
  unfold stringOperand at hs
  rw [ho] at hs
  simp only [Bool.or_eq_true, beq_iff_eq] at hs
  rcases hs with (ht | ht) | ht <;> rw [ht] at hfit <;> cases x <;>
    first | exact ⟨_, rfl⟩ | (simp [Value.fits] at hfit)

/-- The first declaration of a fact's kind is the kind's one declaration, where the declarations of that kind
handed in are that one. -/
theorem kindOf_once {decls : List KindDecl} {k : KindDecl} {f : Fact} {a : String}
    (h : decls.filter (fun d => d.kind == a) = [k]) (hf : f.kind = a) : kindOf decls f = some k := by
  unfold kindOf
  rw [hf, ← List.head?_filter, h]
  rfl

/-- Under a name that is none of the six fixed names, `Fact.getV` reads the rendering of the fact's value of that
name, and nothing where the fact carries none or carries null. -/
theorem getV_rendered (f : Fact) {n : String} (hn : n ∉ fixedNames) :
    f.getV n = (f.value? n).bind Value.render := by
  simp [Fact.getV, hn]

/-! ## The lookups in the model's form, and the document the rows see -/

/-- In the model's form of a list of member lookups, the memberships of a kind are those of the list's member
lookups that the kind asks, in the list's order; none for a kind that asks none. -/
theorem membershipsOf_lookupsOf (members : List Member) (kind : String) :
    membershipsOf (lookupsOf members) kind =
      (members.filter (fun m => m.asker == kind)).map Member.membership := by
  unfold membershipsOf lookupsOf
  rw [List.find?_map]
  split
  · rename_i e he
    obtain ⟨a, ha, rfl⟩ := Option.map_eq_some_iff.mp he
    have hak : a = kind := by simpa using List.find?_some ha
    rw [hak]
  · rename_i he
    have hnone := List.find?_eq_none.mp (Option.map_eq_none_iff.mp he)
    have hfil : members.filter (fun m => m.asker == kind) = [] := by
      rw [List.filter_eq_nil_iff]
      intro m hm hmk
      have hin : m.asker ∈ askers members := List.mem_eraseDups.mpr (List.mem_map.mpr ⟨m, hm, rfl⟩)
      exact hnone m.asker hin (by simpa using hmk)
    rw [hfil]
    rfl

/-- A fact is of the document the rows see by the model's fill exactly where it is a fact of the written document
with the model's fills after its own values. -/
theorem mem_seenByModel (gaps : List GapKind) (members : List Member) (cap : Nat)
    (written : List Fact) (g : Fact) :
    g ∈ seenByModel gaps members cap written ↔
      ∃ w ∈ written, filledFact gaps (lookupsOf members) cap written w = g :=
  mem_filledDocument gaps (lookupsOf members) cap written g

/-- The document the rows see by the model's fill is the written document as the rows see it (`SeenDocument`): fact
by fact and in order, the written fact with further values after its own. -/
theorem seenByModel_seen (gaps : List GapKind) (members : List Member) (cap : Nat)
    (written : List Fact) : SeenDocument written (seenByModel gaps members cap written) :=
  filledDocument_seen gaps (lookupsOf members) cap written

/-! ## The lemma -/

/-- THE LEMMA: THE MODEL'S FILL IS WRITTEN FROM THE DOCUMENT. For kind declarations and member lookups that meet
`MembersDeclared` (every pair of every key two declared text operands) and a written document that meets
`WrittenValid`, the document as the rows see it by the model's fill satisfies `FillWritten`: on an asker's fact
every side of whose key reads a text, where a member lookup reads its some word a known fact of the kind looked in
reads on each pair's operand the text of that pair's asker side, and where it reads its none word every fact of the
kind looked in reads, on some pair's operand, another text or none. It holds for every list of gap kinds and every
cap. -/
theorem fillWritten_of_model (decls : List KindDecl) (members : List Member) (gaps : List GapKind)
    (cap : Nat) (written : List Fact) (hterm : MembersDeclared decls members)
    (hvalid : WrittenValid decls written) : FillWritten members (seenByModel gaps members cap written) := by
  intro m hm f hf hfk hall
  obtain ⟨w, hw, rfl⟩ := (mem_seenByModel gaps members cap written f).mp hf
  obtain ⟨⟨⟨ka, hkam, hka, hkey, hname⟩, ⟨kb, hkbm, hkb, hinkey⟩, hfn, hwords⟩, hnd⟩ := hterm m hm
  have hwk : w.kind = m.asker := hfk
  have hwv : w.valid ka = true := hvalid w hw ka hkam (kindOf_once hka hwk)
  -- each pair's asker side is an operand holding a string on the written fact, and the rows read that string
  have hside : ∀ p ∈ m.key, ∃ n s : String, p.1 = .operand n ∧ w.value? n = some (.str s) ∧
      p.1.text (filledFact gaps (lookupsOf members) cap written w) = some s := by
    intro p hp
    obtain ⟨v, hv⟩ := hall p hp
    have ht := hkey p hp
    obtain ⟨side, ik⟩ := p
    cases side with
    | literal x => cases ht
    | operand n =>
      obtain ⟨hs, hc⟩ := Bool.and_eq_true_iff.mp ht
      have hfix : n ∉ fixedNames := fun hn => by
        rw [List.contains_iff_mem.mpr hn] at hc
        cases hc
      have hcarry := valid_carries hwv (stringOperand_declared hs)
      obtain ⟨x, hx⟩ := Option.isSome_iff_exists.mp hcarry
      simp only [KeySide.text] at hv
      rw [filledFact_getV_own gaps (lookupsOf members) cap written w n (Or.inr hcarry), getV_rendered w hfix,
        hx] at hv
      have hxn : x ≠ .null := by
        intro e
        rw [e] at hv
        cases hv
      obtain ⟨s, rfl⟩ := valid_string hwv hs hx hxn
      refine ⟨n, s, rfl, hx, ?_⟩
      simp only [KeySide.text]
      rw [filledFact_getV_own gaps (lookupsOf members) cap written w n (Or.inr hcarry), getV_rendered w hfix, hx]
      rfl
  -- the text the rows read under the lookup's name is the rendering of the membership's word
  have hmem : m.membership ∈ membershipsOf (lookupsOf members) w.kind := by
    rw [membershipsOf_lookupsOf]
    exact List.mem_map.mpr ⟨m, List.mem_filter.mpr ⟨hm, by simp [hwk]⟩, rfl⟩
  have hnames : ((membershipsOf (lookupsOf members) w.kind).map (fun x => x.name)).Nodup := by
    rw [membershipsOf_lookupsOf, hwk, List.map_map]
    exact hnd
  have hword : (filledFact gaps (lookupsOf members) cap written w).getV m.name =
      (m.membership.word gaps cap written w).render :=
    filledFact_getV_word gaps (lookupsOf members) cap written w m.membership hmem hnames
      (valid_absent hwv hname) hfn
  refine ⟨fun hsome => ?_, fun hnone => ?_⟩
  · -- the some word: a known fact agrees in value on every pair, so it carries each asker string, and the rows read
    -- its text
    rw [hword] at hsome
    have hw1 := (m.membership.word_render gaps cap written w m.someWord).mp hsome
    obtain ⟨-, -, -, g, hg, hgk, hgs, hag⟩ := (m.membership.word_some gaps cap written w hwords).mp hw1
    refine ⟨filledFact gaps (lookupsOf members) cap written g,
      (mem_seenByModel gaps members cap written _).mpr ⟨g, hg, rfl⟩, hgk, hgs, fun p hp => ?_⟩
    obtain ⟨n, s, hpn, hx, htext⟩ := hside p hp
    obtain ⟨val, hval, hgval, -⟩ := (pairOf_agree _ _).mp (hag p hp)
    rw [hpn] at hval
    have hvx : val = .str s := Option.some.inj (hval.symm.trans hx)
    subst hvx
    rw [htext, filledFact_getV_own gaps (lookupsOf members) cap written g p.2
      (Or.inr (Option.isSome_iff_exists.mpr ⟨_, hgval⟩)), getV_rendered g (hinkey p hp).2, hgval]
    rfl
  · -- the none word: every fact looked at differs in value on some pair; a valid one carries a string there, so its
    -- text differs
    rw [hword] at hnone
    have hw1 := (m.membership.word_render gaps cap written w m.noneWord).mp hnone
    obtain ⟨-, -, hdiff, -⟩ := (m.membership.word_none gaps cap written w hwords).mp hw1
    intro g' hg' hg'k
    obtain ⟨g, hg, rfl⟩ := (mem_seenByModel gaps members cap written g').mp hg'
    obtain ⟨p, hp, hpd⟩ := hdiff g hg hg'k
    refine ⟨p, hp, fun hg'v => ?_⟩
    obtain ⟨n, s, hpn, hx, htext⟩ := hside p hp
    rw [hpn] at hpd
    obtain ⟨x', y, hx', hy, -, hyn, hne, -, -⟩ := (pairOf_differ _ _).mp hpd
    have hxs : x' = .str s := Option.some.inj (hx'.symm.trans hx)
    subst hxs
    have hgv : g.valid kb = true := hvalid g hg kb hkbm (kindOf_once hkb hg'k)
    obtain ⟨t, rfl⟩ := valid_string hgv (hinkey p hp).1 hy hyn
    rw [htext, filledFact_getV_own gaps (lookupsOf members) cap written g p.2
      (Or.inr (Option.isSome_iff_exists.mpr ⟨_, hy⟩)), getV_rendered g (hinkey p hp).2, hy] at hg'v
    have hts : t = s := Option.some.inj hg'v
    exact hne (by rw [hts])

/-! ## The one run hypothesis -/

/-- THE ONE RUN HYPOTHESIS, TAKEN AS GIVEN AND NOT PROVED: for given gap kinds, member lookups and cap, the facts
the evaluator's run of the rule set holds are the written document's facts, then what
`compose` appends to the model's fill of the written document, for some list of withheld kinds. It is `RunIs` at
the model's fill with the written document named: `RunIs` says that the run begins with some document the rows see
as the one handed in, and here that document is the written one, from which the model's fill is made. Like `RunIs`
it speaks of a run the evaluator completes, and a statement over it holds whatever the list of withheld kinds. -/
def RunIsFilled (rules : List EachRule) (gaps : List GapKind) (members : List Member)
    (cap : Nat) (written run : List Fact) : Prop :=
  ∃ withheld : List String, run = written ++
    (compose rules withheld (seenByModel gaps members cap written)).drop
      (seenByModel gaps members cap written).length

/-- THE ONE HYPOTHESIS IS NO LESS THAN THE TWO, the run's half: `RunIsFilled` gives `RunIs` at the model's fill of
the written document, by the same list of withheld kinds and the written document itself. The fill's half is
`fillWritten_of_model`, which gives `FillWritten` there under its two conditions and takes nothing of the run. -/
theorem runIs_of_filled {rules : List EachRule} {gaps : List GapKind}
    {members : List Member} {cap : Nat} {written run : List Fact}
    (h : RunIsFilled rules gaps members cap written run) :
    RunIs rules (seenByModel gaps members cap written) run :=
  let ⟨withheld, hrun⟩ := h
  ⟨withheld, written, seenByModel_seen gaps members cap written, hrun⟩

/-! ## From the written document to the one the rows see -/

/-- The rows read a name on a fact with the model's fills as the written fact reads it, where no membership of the
fact's kind bears that name. -/
theorem filledFact_getV_unfilled (gaps : List GapKind)
    (lookups : List (String × List Membership)) (cap : Nat) (doc : List Fact) (f : Fact) (n : String)
    (h : ∀ m ∈ membershipsOf lookups f.kind, m.name ≠ n) :
    (filledFact gaps lookups cap doc f).getV n = f.getV n := by
  have hnone : (lookupFills gaps lookups cap doc f).lookup n = none := by
    refine List.lookup_eq_none_iff.mpr (fun p hp => ?_)
    obtain ⟨m, hm, rfl⟩ := List.mem_map.mp hp
    simpa using Ne.symm (h m hm)
  have hv : (filledFact gaps lookups cap doc f).value? n = f.value? n := by
    rw [filledFact_value, hnone, Option.or_none]
  unfold Fact.getV
  rw [filledFact_get, hv]

/-- Whether no member lookup of a list that a kind asks bears a name. -/
def noFillNamed (members : List Member) (kind name : String) : Bool :=
  members.all (fun m => m.asker != kind || m.name != name)

/-- ONE READ, FROM THE WRITTEN FACT TO THE ONE THE ROWS SEE: by the model's fill the rows read a name on a fact as
the written fact reads it, where the written fact carries a value of that name or no member lookup that the fact's
kind asks bears it. -/
theorem seen_getV (gaps : List GapKind) (members : List Member) (cap : Nat)
    (written : List Fact) (f : Fact) (n : String)
    (h : (f.value? n).isSome = true ∨ noFillNamed members f.kind n = true) :
    (filledFact gaps (lookupsOf members) cap written f).getV n = f.getV n := by
  rcases h with h | h
  · exact filledFact_getV_own gaps (lookupsOf members) cap written f n (Or.inr h)
  · refine filledFact_getV_unfilled gaps (lookupsOf members) cap written f n (fun mm hmm => ?_)
    rw [membershipsOf_lookupsOf] at hmm
    obtain ⟨m, hm, rfl⟩ := List.mem_map.mp hmm
    obtain ⟨hm1, hm2⟩ := List.mem_filter.mp hm
    have hno := List.all_eq_true.mp h m hm1
    intro hname
    have hm3 : m.asker = f.kind := by simpa using hm2
    have hname' : m.name = n := hname
    simp [hm3, hname'] at hno

/-- Whether no identity operand of a member lookup of a list is the name of a member lookup of the list that the
same kind asks. -/
def identityUnfilled (members : List Member) : Bool :=
  members.all (fun m => m.identity.all (fun o => noFillNamed members m.asker o))

/-- THE DOCUMENT'S CONDITION, FROM THE WRITTEN DOCUMENT TO THE ONE THE ROWS SEE: where no identity operand of a
member lookup is the name of a member lookup that the same kind asks, `DocumentCondition` of the written document
gives `DocumentCondition` of the document as the rows see it by the model's fill. A fact's kind is the written
fact's, and the rows read each identity operand as the written fact reads it. -/
theorem documentCondition_seen (rules : List EachRule) (members : List Member) (gaps : List GapKind)
    (cap : Nat) (written : List Fact) (hid : identityUnfilled members = true)
    (h : DocumentCondition rules members written) :
    DocumentCondition rules members (seenByModel gaps members cap written) := by
  refine ⟨fun f hf r hr => ?_, fun m hm => ?_⟩
  · obtain ⟨w, hw, rfl⟩ := (mem_seenByModel gaps members cap written f).mp hf
    exact h.no_answer_kind w hw r hr
  · have hpw := h.asker_once m hm
    unfold seenByModel filledDocument
    rw [List.filter_map, List.pairwise_map]
    refine List.Pairwise.imp_of_mem (fun {a b} ha hb hab hall => hab (fun o ho => ?_)) hpw
    obtain ⟨s, hs1, hs2⟩ := hall o ho
    have hak : a.kind = m.asker := of_decide_eq_true (List.mem_filter.mp ha).2
    have hbk : b.kind = m.asker := of_decide_eq_true (List.mem_filter.mp hb).2
    have hno : noFillNamed members m.asker o = true :=
      List.all_eq_true.mp (List.all_eq_true.mp hid m hm) o ho
    refine ⟨s, ?_, ?_⟩
    · rw [← seen_getV gaps members cap written a o (Or.inr (by rw [hak]; exact hno))]
      exact hs1
    · rw [← seen_getV gaps members cap written b o (Or.inr (by rw [hbk]; exact hno))]
      exact hs2

end Assure.RuleSet
