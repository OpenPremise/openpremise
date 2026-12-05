import profiles.ModelWordEntry
import profiles.HttpObservedNosniffRules
import profiles.PgDeclaredSu1Word

/-! One entry for the table of profiles/ModelWordTable.lean, standing in a file of its own as
profiles/ModelWordEntry.lean provides: observed HTTP's `nosniff` group (kernel/profiles/http-observed/nosniff), the
requirement HTTP-NOSNIFF-PRESENT. It holds the entry (`httpNosniffEntry`), the line that shows its ids
(`httpNosniffEntry_ids`), the line that its own rows are the rows of its run that bear their rule ids
(`httpNosniffEntry_own`) and its lines (`httpNosniffEntry_lines`), each decided over this one entry.

THE ENTRY: its run and its own printed term are one list, the seven rows of profiles/HttpObservedNosniffRules.lean
in the rule file's order, which is the scheduler model's order of them (profiles/HttpObservedNosniffLoad.lean,
`scheduled`; the line that the run is the model's schedule is profiles/ModelWordEntryHttpNosniffScheduled.lean,
which this file does not import). Its rows read no other group's rows. Its answer kind is the profile's own,
`hoa.obligation`, held for `HTTP-NOSNIFF-PRESENT` by the row
`profile-entry/http-observed/answer-kind/HTTP-NOSNIFF-PRESENT` of the vocabulary-agreement gate
(ci/spec/vocab/ROWS.json). ITS GAP KINDS AND CAP ARE THE TREE'S: the names
`PgDeclaredSu1.gapKinds` and `PgDeclaredSu1.lookupCap` (profiles/PgDeclaredSu1Word.lean), the vocabulary's one gap
kind (kernel/vocab/SYN-KINDS.json, `syn.gap`) and the evaluator's one cap for a member lookup
(kernel/src/eval/lookup.rs, `MAX_LOOKUP_IDS`), each written there by hand. The cap is held to the evaluator by the
row `pg-declared/lookup-cap`; the gap kinds are a copy that no gate holds to the vocabulary or to this profile yet.

WHAT AN ENTRY SAYS: only that the table's program's word for these ids is the model's word on the facts.

NOT ESTABLISHED HERE: that an evaluator's run of these rows is the model's; that the term is what the evaluator's load
decodes from the group's files; anything of what a word of HTTP-NOSNIFF-PRESENT MEANS. A `deviates` answer of this
profile's rules is now the program's word
`deviates`, a disproven word of the profile among the entry's decided words (`httpObservedDisprovenWords`), and the
theorem that speaks of it is `modelWord_word_sound` (profiles/ModelWordTable.lean). -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- THE NOSNIFF ENTRY: observed HTTP's `nosniff` term, its seven rows its run and its own rows, with its member
lookups and kinds, at the tree's gap kinds and cap, answering with `hoa.obligation`, its decided words the
profile's. -/
def httpNosniffEntry : Entry where
  run := HttpObservedNosniffRules.rules
  own := HttpObservedNosniffRules.rules
  members := HttpObservedNosniffRules.members
  lookups := HttpObservedNosniffRules.lookups
  decls := HttpObservedNosniffRules.makerKinds ++ HttpObservedNosniffRules.answerKinds
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := httpObservedAnswerKind
  decided := httpObservedHoldsWords ++ httpObservedDisprovenWords

/-- THE SHOWING LINE OF THE NOSNIFF ENTRY: the ids computed from its own rules are the one id
`HTTP-NOSNIFF-PRESENT`. -/
theorem httpNosniffEntry_ids : idsOf httpNosniffEntry = ["HTTP-NOSNIFF-PRESENT"] := by decide

/-- The rows of the nosniff entry's run that bear the rule id of a row of its `own` are the list `own`, row for
row. -/
theorem httpNosniffEntry_own : httpNosniffEntry.run.filter (inOwn httpNosniffEntry) = httpNosniffEntry.own := by
  rfl

/-- THE LINES OF THE NOSNIFF ENTRY (`EntryLines`): it passes the check, its own rows are the rows of its run that bear
their rule ids, no row of its run names a copied key or a stamp field `word` or `missing`, and no member lookup of it is
on an answer; and every id a row of its own stamps is stamped by a row of its own that emits its answer kind.
Its decided words hold no repeat and not `neither`. -/
theorem httpNosniffEntry_lines : EntryLines httpNosniffEntry where
  ok := by decide
  own := httpNosniffEntry_own
  answer_names := by
    show ∀ r ∈ httpNosniffEntry.run,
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
      reads := by decide }

/-- `httpNosniffEntry` CARRIES NO COPY: its lookups hold no copy in the one form the model carries, so the
table's word for its ids is the word over the run with no copy filled (`modelWord_of_entry_no_copies`); if this were
false, the corollaries at no copies would not speak of its ids. -/
theorem httpNosniffEntry_copies : httpNosniffEntry.copies = [] := by decide

end Assure.ModelWord
