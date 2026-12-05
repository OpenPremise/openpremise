import profiles.ModelWordEntry
import profiles.HttpObservedCacheStsRules
import profiles.HttpObservedNosniffRules
import profiles.PgDeclaredSu1Word

/-! One entry for the table of profiles/ModelWordTable.lean, standing in a file of its own as
profiles/ModelWordEntry.lean provides: observed HTTP's `cache-sts` group (kernel/profiles/http-observed/cache-sts),
the requirements HTTP-CACHE-NO-STORE and HTTP-STS-PRESENT. It holds the entry (`httpCacheStsEntry`), the line that
shows its ids (`httpCacheStsEntry_ids`), the line that its own rows are the rows of its run that bear their rule ids
(`httpCacheStsEntry_own`) and its lines (`httpCacheStsEntry_lines`), each decided over this one entry.

THE ENTRY: rows of the `cache-sts` term read two kinds, `hoa.admission_part` and `hoa.doc_part`, that rows of the
`nosniff` term emit, so its run is the two groups' rows joined, nineteen rows, written out here in the order in which
the scheduler's model runs them, as the second superuser entry's is. That this list is the `joinedRun` of
profiles/HttpObservedJoined.lean, and that it is the scheduler model's schedule of the two terms joined in the order of
their groups' names (`cache-sts`, then `nosniff`), are lines of profiles/ModelWordEntryHttpCacheStsScheduled.lean, which
this file does not import. Its own rows are the twelve rows of the `cache-sts` term; the run has them in the term's own
order, so `own` is that term's list. Its member lookups and kinds' declarations are the two terms' joined in the order
of the groups' names. THE `cache-sts` TERM'S KIND FILES REPEAT THE `nosniff` TERM'S: its first five makers' kinds are
the five of `nosniff`, its first four member lookups are the four of `nosniff`, and both terms declare the answer
kinds `hoa.admission_part`, `hoa.doc_part` and `hoa.obligation`; so those stand twice in the joined lists (equal, by the
lines `httpCacheSts_makers_repeat`, `httpCacheSts_members_repeat` and `httpCacheSts_answers_repeat` of
profiles/ModelWordEntryHttpCacheStsRepeats.lean, which this file does not import). Its answer kind is the profile's own,
`hoa.obligation`, held for `HTTP-STS-PRESENT` by the row
`profile-entry/http-observed/answer-kind/HTTP-STS-PRESENT` of the vocabulary-agreement gate (ci/spec/vocab/ROWS.json);
`HTTP-CACHE-NO-STORE` has no built claims line: its answer kind has no row, and the change that builds its line adds
the row. ITS GAP KINDS AND CAP ARE THE TREE'S: the names
`PgDeclaredSu1.gapKinds` and `PgDeclaredSu1.lookupCap` (profiles/PgDeclaredSu1Word.lean), the vocabulary's one gap kind
(kernel/vocab/SYN-KINDS.json, `syn.gap`) and the evaluator's one cap for a member lookup (kernel/src/eval/lookup.rs,
`MAX_LOOKUP_IDS`), each written there by hand. The cap is held to the evaluator by the row `pg-declared/lookup-cap`;
the gap kinds are a copy that no gate holds to the vocabulary or to this profile yet.

WHAT AN ENTRY SAYS: only that the table's program's word for these ids is the model's word on the facts.

NOT ESTABLISHED HERE: that an evaluator's run of these rows is the model's, or that it joins the groups in this order;
that either term is what the evaluator's load decodes from its group's files; that this entry's answers rest on its own
rows alone (the `nosniff` rows stand in `run` and not in `own`); anything of what a word of HTTP-CACHE-NO-STORE or
HTTP-STS-PRESENT MEANS. A `deviates` answer of this profile's rules is now the program's word
`deviates`, a disproven word of the profile among the entry's decided words (`httpObservedDisprovenWords`), and the
theorem that speaks of it is `modelWord_word_sound` (profiles/ModelWordTable.lean). -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- THE CACHE-STS ENTRY: observed HTTP's `cache-sts` rows with the `nosniff` rows they read, in the scheduler
model's order, its own rows the `cache-sts` term, at the tree's gap kinds and cap, answering with `hoa.obligation`. -/
def httpCacheStsEntry : Entry where
  run :=
    [
      HttpObservedNosniffRules.rule0, HttpObservedNosniffRules.rule1,
      HttpObservedCacheStsRules.rule0, HttpObservedNosniffRules.rule2,
      HttpObservedCacheStsRules.rule1, HttpObservedCacheStsRules.rule2,
      HttpObservedNosniffRules.rule3, HttpObservedNosniffRules.rule4,
      HttpObservedCacheStsRules.rule3, HttpObservedNosniffRules.rule5,
      HttpObservedCacheStsRules.rule4, HttpObservedCacheStsRules.rule5,
      HttpObservedCacheStsRules.rule6, HttpObservedCacheStsRules.rule7,
      HttpObservedCacheStsRules.rule8, HttpObservedCacheStsRules.rule9,
      HttpObservedNosniffRules.rule6, HttpObservedCacheStsRules.rule10,
      HttpObservedCacheStsRules.rule11]
  own := HttpObservedCacheStsRules.rules
  members := HttpObservedCacheStsRules.members ++ HttpObservedNosniffRules.members
  lookups := HttpObservedCacheStsRules.lookups ++ HttpObservedNosniffRules.lookups
  decls := (HttpObservedCacheStsRules.makerKinds ++ HttpObservedNosniffRules.makerKinds) ++
    (HttpObservedCacheStsRules.answerKinds ++ HttpObservedNosniffRules.answerKinds)
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := httpObservedAnswerKind
  decided := httpObservedHoldsWords ++ httpObservedDisprovenWords

/-- THE SHOWING LINE OF THE CACHE-STS ENTRY: the ids computed from its own rules are `HTTP-CACHE-NO-STORE` and
`HTTP-STS-PRESENT`, in the order its own rows have them in the run. -/
theorem httpCacheStsEntry_ids : idsOf httpCacheStsEntry = ["HTTP-CACHE-NO-STORE", "HTTP-STS-PRESENT"] := by decide

/-- The rows of the cache-sts entry's run that bear the rule id of a row of its `own` are the list `own`, row for
row. -/
theorem httpCacheStsEntry_own : httpCacheStsEntry.run.filter (inOwn httpCacheStsEntry) = httpCacheStsEntry.own := by
  rfl

/-- THE LINES OF THE CACHE-STS ENTRY (`EntryLines`): it passes the check, its own rows are the rows of its run that bear
their rule ids, no row of its run names a copied key or a stamp field `word` or `missing`, and no member lookup of it is
on an answer; and every id a row of its own stamps is stamped by a row of its own that emits its answer kind.
Its decided words hold no repeat and not `neither`. -/
theorem httpCacheStsEntry_lines : EntryLines httpCacheStsEntry where
  ok := by decide
  own := httpCacheStsEntry_own
  answer_names := by
    show ∀ r ∈ httpCacheStsEntry.run,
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

/-- `httpCacheStsEntry` CARRIES NO COPY: its lookups hold no copy in the one form the model carries, so the
table's word for its ids is the word over the run with no copy filled (`modelWord_of_entry_no_copies`); if this were
false, the corollaries at no copies would not speak of its ids. -/
theorem httpCacheStsEntry_copies : httpCacheStsEntry.copies = [] := by decide

end Assure.ModelWord
