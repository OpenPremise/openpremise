import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.HttpObservedNosniffRules
import profiles.HttpObservedStsSyntaxRules
import profiles.PgDeclaredSu1Word

/-! One entry for the table of profiles/ModelWordTable.lean, standing in a file of its own as
profiles/ModelWordEntry.lean provides: observed HTTP's `sts-syntax` group (kernel/profiles/http-observed/sts-syntax),
the requirements HTTP-STS-GRAMMAR and HTTP-STS-MULTIPLICITY. It holds the entry (`httpStsSyntaxEntry`), the line that
shows its ids (`httpStsSyntaxEntry_ids`), the line that its own rows are the rows of its run that bear their rule ids
(`httpStsSyntaxEntry_own`), the three parts of its `reads` line (`httpStsSyntaxEntry_keys`,
`httpStsSyntaxEntry_tests`, `httpStsSyntaxEntry_stamps`), its lines (`httpStsSyntaxEntry_lines`), and its line that it
carries no copy (`httpStsSyntaxEntry_copies`), each decided over this one entry.

THE ENTRY: rows of the `sts-syntax` term read two kinds, `hoa.admission_part` and `hoa.doc_part`, that rows of the
`nosniff` term emit, so its run is the two groups' rows joined, seventeen rows, written out here in the order in which
the scheduler's model runs them, as the `cache-sts` entry's is. That this list is the `joinedRun` of
profiles/HttpObservedStsSyntaxJoined.lean, and that it is the scheduler model's schedule of the two terms joined in the
order of their groups' names (`nosniff`, then `sts-syntax`), are lines of
profiles/ModelWordEntryHttpStsSyntaxScheduled.lean, which this file does not import. Its own rows are the ten rows of
the `sts-syntax` term; the run has them in the term's own order, so `own` is that term's list. Its member lookups,
lookups and kinds' declarations are the two terms' joined in the order of the groups' names. Both terms declare the
makers' kind `ho.withheld` and the answer kinds `hoa.admission_part`, `hoa.doc_part` and `hoa.obligation`, and their
member lookups are disjoint (equal declarations and disjoint members by the lines of
profiles/ModelWordEntryHttpStsSyntaxRepeats.lean, which this file does not import). Its answer kind is the profile's
own, `hoa.obligation`, held for both ids by the rows `profile-entry/http-observed/answer-kind/HTTP-STS-GRAMMAR` and
`profile-entry/http-observed/answer-kind/HTTP-STS-MULTIPLICITY` of the vocabulary-agreement gate
(ci/spec/vocab/ROWS.json). ITS GAP KINDS AND CAP ARE THE TREE'S: the names `PgDeclaredSu1.gapKinds` and
`PgDeclaredSu1.lookupCap` (profiles/PgDeclaredSu1Word.lean), the vocabulary's one gap kind (kernel/vocab/SYN-KINDS.json,
`syn.gap`) and the evaluator's one cap for a member lookup (kernel/src/eval/lookup.rs, `MAX_LOOKUP_IDS`), each written
there by hand. The cap is held to the evaluator by the row `pg-declared/lookup-cap`; the gap kinds are a copy that no
gate holds to the vocabulary or to this profile yet.

WHAT AN ENTRY SAYS: only that the table's program's word for these ids is the model's word on the facts.

NOT ESTABLISHED HERE: that an evaluator's run of these rows is the model's, or that it joins the groups in this order;
that either term is what the evaluator's load decodes from its group's files; that this entry's answers rest on its own
rows alone (the `nosniff` rows stand in `run` and not in `own`); anything of what a word of HTTP-STS-GRAMMAR or
HTTP-STS-MULTIPLICITY MEANS. A `deviates` answer of this profile's rules is the program's word `deviates`, a disproven
word of the profile among the entry's decided words (`httpObservedDisprovenWords`), and the theorem that speaks of it
is `modelWord_word_sound` (profiles/ModelWordTable.lean). -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- THE STS-SYNTAX ENTRY: observed HTTP's `sts-syntax` rows with the `nosniff` rows they read, in the scheduler model's
order, its own rows the `sts-syntax` term, at the tree's gap kinds and cap, answering with `hoa.obligation`. -/
def httpStsSyntaxEntry : Entry where
  run :=
    [
      HttpObservedNosniffRules.rule0, HttpObservedNosniffRules.rule1,
      HttpObservedNosniffRules.rule2, HttpObservedStsSyntaxRules.rule0,
      HttpObservedStsSyntaxRules.rule1, HttpObservedNosniffRules.rule3,
      HttpObservedNosniffRules.rule4, HttpObservedStsSyntaxRules.rule2,
      HttpObservedNosniffRules.rule5, HttpObservedStsSyntaxRules.rule3,
      HttpObservedStsSyntaxRules.rule4, HttpObservedStsSyntaxRules.rule5,
      HttpObservedStsSyntaxRules.rule6, HttpObservedStsSyntaxRules.rule7,
      HttpObservedNosniffRules.rule6, HttpObservedStsSyntaxRules.rule8,
      HttpObservedStsSyntaxRules.rule9]
  own := HttpObservedStsSyntaxRules.rules
  members := HttpObservedNosniffRules.members ++ HttpObservedStsSyntaxRules.members
  lookups := HttpObservedNosniffRules.lookups ++ HttpObservedStsSyntaxRules.lookups
  decls := (HttpObservedNosniffRules.makerKinds ++ HttpObservedStsSyntaxRules.makerKinds) ++
    (HttpObservedNosniffRules.answerKinds ++ HttpObservedStsSyntaxRules.answerKinds)
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := httpObservedAnswerKind
  decided := httpObservedHoldsWords ++ httpObservedDisprovenWords

/-- THE SHOWING LINE OF THE STS-SYNTAX ENTRY: the ids computed from its own rules are `HTTP-STS-GRAMMAR` and
`HTTP-STS-MULTIPLICITY`, in the order its own rows have them in the run. -/
theorem httpStsSyntaxEntry_ids :
    idsOf httpStsSyntaxEntry = ["HTTP-STS-GRAMMAR", "HTTP-STS-MULTIPLICITY"] := by
  decide

/-- The rows of the sts-syntax entry's run that bear the rule id of a row of its `own` are the list `own`, row for
row. -/
theorem httpStsSyntaxEntry_own :
    httpStsSyntaxEntry.run.filter (inOwn httpStsSyntaxEntry) = httpStsSyntaxEntry.own := by
  rfl

/-- Every name a row of the sts-syntax entry's run keys on is taken for a key on its relation's facts. -/
theorem httpStsSyntaxEntry_keys :
    ∀ r ∈ httpStsSyntaxEntry.run, ∀ n ∈ keyNames r, KeyTaken httpStsSyntaxEntry r.relation n := by
  decide +kernel

/-- Every name a row of the sts-syntax entry's run tests in its table's rows is written on its relation's facts. -/
theorem httpStsSyntaxEntry_tests :
    ∀ r ∈ httpStsSyntaxEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
      NameWritten httpStsSyntaxEntry r.relation p.field.name := by
  decide +kernel

/-- Every name an expected entry of a row of the sts-syntax entry's run stamps is written on its relation's facts. -/
theorem httpStsSyntaxEntry_stamps :
    ∀ r ∈ httpStsSyntaxEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp,
      NameWritten httpStsSyntaxEntry r.relation p.1 := by
  decide +kernel

/-- THE LINES OF THE STS-SYNTAX ENTRY (`EntryLines`): it passes the check, its own rows are the rows of its run that
bear their rule ids, no row of its run names a copied key or a stamp field `word` or `missing`, and no member lookup
of it is on an answer; every id a row of its own stamps is stamped by a row of its own that emits its answer kind;
its decided words hold no repeat and not `neither`; and its lookups hold the six lines of `LookupLines`, the line
`reads` from its three parts (`reads_of_parts`, profiles/ModelWordEntryReads.lean). -/
theorem httpStsSyntaxEntry_lines : EntryLines httpStsSyntaxEntry where
  ok := by decide
  own := httpStsSyntaxEntry_own
  answer_names := by
    show ∀ r ∈ httpStsSyntaxEntry.run,
      "word" ∉ answerLeadNames r.keys r.stamp r.expects ∧ "missing" ∉ answerLeadNames r.keys r.stamp r.expects
    decide
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := fun r hr =>
        reads_of_parts (httpStsSyntaxEntry_keys r hr) (httpStsSyntaxEntry_tests r hr)
          (httpStsSyntaxEntry_stamps r hr) }

/-- `httpStsSyntaxEntry` CARRIES NO COPY: its lookups hold no copy in the one form the model carries, so the table's
word for its ids is the word over the run with no copy filled (`modelWord_of_entry_no_copies`); if this were false, the
corollaries at no copies would not speak of its ids. -/
theorem httpStsSyntaxEntry_copies : httpStsSyntaxEntry.copies = [] := by decide

end Assure.ModelWord
