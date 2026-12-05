import profiles.ModelWordEntry
import profiles.HttpObservedFramingCookieRules
import profiles.HttpObservedNosniffRules
import profiles.PgDeclaredSu1Word

/-! One entry for the table of profiles/ModelWordTable.lean, standing in a file of its own as
profiles/ModelWordEntry.lean provides: observed HTTP's `framing-cookie` group
(kernel/profiles/http-observed/framing-cookie), the requirements HTTP-FRAMING-CL-TE, HTTP-FRAMING-TE-STATUS,
HTTP-FRAMING-CL-STATUS and HTTP-NO-SET-COOKIE. It holds the entry (`httpFramingCookieEntry`), the line that shows its
ids (`httpFramingCookieEntry_ids`), the line that its own rows are the rows of its run that bear their rule ids
(`httpFramingCookieEntry_own`), its lines (`httpFramingCookieEntry_lines`), and its line that it carries no copy
(`httpFramingCookieEntry_copies`), each decided over this one entry.

THE ENTRY: rows of the `framing-cookie` term read two kinds, `hoa.admission_part` and `hoa.doc_part`, that rows of the
`nosniff` term emit, so its run is the two groups' rows joined, twenty-seven rows, written out here in the order in
which the scheduler's model runs them, as the `cache-sts` entry's is. That this list is the `joinedRun` of
profiles/HttpObservedFramingCookieJoined.lean, and that it is the scheduler model's schedule of the two terms joined in
the order of their groups' names (`framing-cookie`, then `nosniff`), are lines of
profiles/ModelWordEntryHttpFramingCookieScheduled.lean, which this file does not import. Its own rows are the twenty
rows of the `framing-cookie` term; the run has them in the term's own order, so `own` is that term's list. Its member
lookups, lookups and kinds' declarations are the two terms' joined in the order of the groups' names. Both terms
declare the makers' kind `ho.withheld` and the answer kinds `hoa.admission_part`, `hoa.doc_part` and `hoa.obligation`,
and their member lookups are disjoint (equal declarations and disjoint members by the lines of
profiles/ModelWordEntryHttpFramingCookieRepeats.lean, which this file does not import). Its answer kind is the
profile's own, `hoa.obligation`, held for all four ids by the rows
`profile-entry/http-observed/answer-kind/HTTP-FRAMING-CL-TE`,
`profile-entry/http-observed/answer-kind/HTTP-FRAMING-TE-STATUS`,
`profile-entry/http-observed/answer-kind/HTTP-FRAMING-CL-STATUS` and
`profile-entry/http-observed/answer-kind/HTTP-NO-SET-COOKIE` of the vocabulary-agreement gate (ci/spec/vocab/ROWS.json).
ITS GAP KINDS AND CAP ARE THE TREE'S: the names `PgDeclaredSu1.gapKinds` and `PgDeclaredSu1.lookupCap`
(profiles/PgDeclaredSu1Word.lean), the vocabulary's one gap kind (kernel/vocab/SYN-KINDS.json, `syn.gap`) and the
evaluator's one cap for a member lookup (kernel/src/eval/lookup.rs, `MAX_LOOKUP_IDS`), each written there by hand. The
cap is held to the evaluator by the row `pg-declared/lookup-cap`; the gap kinds are a copy that no gate holds to the
vocabulary or to this profile yet.

WHAT AN ENTRY SAYS: only that the table's program's word for these ids is the model's word on the facts.

NOT ESTABLISHED HERE: that an evaluator's run of these rows is the model's, or that it joins the groups in this order;
that either term is what the evaluator's load decodes from its group's files; that this entry's answers rest on its own
rows alone (the `nosniff` rows stand in `run` and not in `own`); anything of what a word of HTTP-FRAMING-CL-TE,
HTTP-FRAMING-TE-STATUS, HTTP-FRAMING-CL-STATUS or HTTP-NO-SET-COOKIE MEANS. A `deviates` answer of this profile's rules
is the program's word `deviates`, a disproven word of the profile among the entry's decided words
(`httpObservedDisprovenWords`), and the theorem that speaks of it is `modelWord_word_sound`
(profiles/ModelWordTable.lean). -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- THE FRAMING-COOKIE ENTRY: observed HTTP's `framing-cookie` rows with the `nosniff` rows they read, in the scheduler
model's order, its own rows the `framing-cookie` term, at the tree's gap kinds and cap, answering with
`hoa.obligation`. -/
def httpFramingCookieEntry : Entry where
  run :=
    [
      HttpObservedNosniffRules.rule0, HttpObservedNosniffRules.rule1,
      HttpObservedFramingCookieRules.rule0, HttpObservedNosniffRules.rule2,
      HttpObservedFramingCookieRules.rule1, HttpObservedFramingCookieRules.rule2,
      HttpObservedFramingCookieRules.rule3, HttpObservedNosniffRules.rule3,
      HttpObservedNosniffRules.rule4, HttpObservedNosniffRules.rule5,
      HttpObservedFramingCookieRules.rule4, HttpObservedFramingCookieRules.rule5,
      HttpObservedFramingCookieRules.rule6, HttpObservedFramingCookieRules.rule7,
      HttpObservedFramingCookieRules.rule8, HttpObservedFramingCookieRules.rule9,
      HttpObservedFramingCookieRules.rule10, HttpObservedFramingCookieRules.rule11,
      HttpObservedFramingCookieRules.rule12, HttpObservedFramingCookieRules.rule13,
      HttpObservedFramingCookieRules.rule14, HttpObservedFramingCookieRules.rule15,
      HttpObservedNosniffRules.rule6, HttpObservedFramingCookieRules.rule16,
      HttpObservedFramingCookieRules.rule17, HttpObservedFramingCookieRules.rule18,
      HttpObservedFramingCookieRules.rule19]
  own := HttpObservedFramingCookieRules.rules
  members := HttpObservedFramingCookieRules.members ++ HttpObservedNosniffRules.members
  lookups := HttpObservedFramingCookieRules.lookups ++ HttpObservedNosniffRules.lookups
  decls := (HttpObservedFramingCookieRules.makerKinds ++ HttpObservedNosniffRules.makerKinds) ++
    (HttpObservedFramingCookieRules.answerKinds ++ HttpObservedNosniffRules.answerKinds)
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := httpObservedAnswerKind
  decided := httpObservedHoldsWords ++ httpObservedDisprovenWords

/-- THE SHOWING LINE OF THE FRAMING-COOKIE ENTRY: the ids computed from its own rules are `HTTP-FRAMING-CL-TE`,
`HTTP-FRAMING-TE-STATUS`, `HTTP-FRAMING-CL-STATUS` and `HTTP-NO-SET-COOKIE`, in the order its own rows have them in the
run. -/
theorem httpFramingCookieEntry_ids :
    idsOf httpFramingCookieEntry =
      ["HTTP-FRAMING-CL-TE", "HTTP-FRAMING-TE-STATUS", "HTTP-FRAMING-CL-STATUS", "HTTP-NO-SET-COOKIE"] := by
  decide

/-- The rows of the framing-cookie entry's run that bear the rule id of a row of its `own` are the list `own`, row for
row. -/
theorem httpFramingCookieEntry_own :
    httpFramingCookieEntry.run.filter (inOwn httpFramingCookieEntry) = httpFramingCookieEntry.own := by
  rfl

/-- THE LINES OF THE FRAMING-COOKIE ENTRY (`EntryLines`): it passes the check, its own rows are the rows of its run
that bear their rule ids, no row of its run names a copied key or a stamp field `word` or `missing`, and no member
lookup of it is on an answer; and every id a row of its own stamps is stamped by a row of its own that emits its answer
kind. Its decided words hold no repeat and not `neither`. -/
theorem httpFramingCookieEntry_lines : EntryLines httpFramingCookieEntry where
  ok := by decide
  own := httpFramingCookieEntry_own
  answer_names := by
    show ∀ r ∈ httpFramingCookieEntry.run,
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

/-- `httpFramingCookieEntry` CARRIES NO COPY: its lookups hold no copy in the one form the model carries, so the
table's word for its ids is the word over the run with no copy filled (`modelWord_of_entry_no_copies`); if this were
false, the corollaries at no copies would not speak of its ids. -/
theorem httpFramingCookieEntry_copies : httpFramingCookieEntry.copies = [] := by decide

end Assure.ModelWord
