import profiles.ModelWordEntry
import profiles.FactsWordCopies
import profiles.PgDeclaredSu1WordGeneral
import profiles.PgDeclaredSuperuser24Rules
import profiles.ModelWordEntryPgLogicalReplication
import profiles.ModelWordEntryPgPhysicalReplication
import profiles.ModelWordEntryPgPrivileges
import profiles.ModelWordEntryMysqlConn
import profiles.ModelWordEntryHttpNosniff
import profiles.ModelWordEntryHttpCacheSts
import profiles.ModelWordEntryFastapi
import profiles.ModelWordEntryDjango
import profiles.ModelWordEntryStdlibHttp
import profiles.ModelWordEntryPgObservedBaseline
import profiles.ModelWordEntryHttpFramingCookie
import profiles.ModelWordEntryHttpStsSyntax
import profiles.ModelWordEntryPgTls
import profiles.ModelWordEntryPgRls
import profiles.ModelWordEntryPgHba
import profiles.ModelWordEntryFlask
import profiles.ModelWordEntryPgSearchPath
import profiles.ModelWordEntryDjangoTokens
import profiles.ModelWordEntryExpress
import profiles.ModelWordEntryNextjs
import profiles.ModelWordEntryDjangoPack
import profiles.ModelWordEntryDjangoSecondFactor
import profiles.ModelWordEntryFlaskPack
import profiles.AdmittedEntryWord

/-! Lookup binds a profile/requirement pair to its scheduled rules, declared operands,
gap files, and decided words. The table gives an outer none for an unknown pair and
an inner none when the facts cannot be admitted. A decided answer agrees with the
entry's positional reference and the wide evaluator, including typed empty relations,
copies and zero-key counts. The table maps the observed PostgreSQL copy forms, declared PostgreSQL TLS, row security
and host access, four search-path keys, all built Django and Flask obligations, and EXPRESS-AUTH-1. The
copyless search-path entry can use typed completeness; the copyless legacy corollaries
therefore carry an explicit scope condition. Missing documents and rejected facts are
distinct from an admitted document for which the rules cannot decide a word.

The model consumes written facts. Each emitter's source
semantics and each executable's correspondence with the model are separate obligations. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-! ## The entries -/

/-- THE FIRST ENTRY: declared PostgreSQL, the printed rule set of profiles/PgDeclaredSuperuserRules.lean with its
member lookups and the kinds of the group's two kinds files, at the gap kinds and the cap that
profiles/PgDeclaredSu1Word.lean fixes. Its run and its own printed term are one list: its rows read no other
group's rows. -/
def su1Entry : Entry where
  run := PgDeclaredSuperuserRules.rules
  own := PgDeclaredSuperuserRules.rules
  members := PgDeclaredSuperuserRules.members
  lookups := PgDeclaredSuperuserRules.lookups
  decls := PgDeclaredSuperuserRules.makerKinds ++ PgDeclaredSuperuserRules.answerKinds
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pgDeclaredAnswerKind
  decided := pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords

/-- THE SHOWING LINE OF THE FIRST ENTRY: the ids computed from its own rules are the one id `SU-1`. -/
theorem su1Entry_ids : idsOf su1Entry = ["SU-1"] := by decide

/-- The rows of the first entry's run that bear the rule id of a row of its `own` are the list `own`, row for
row. -/
theorem su1Entry_own : su1Entry.run.filter (inOwn su1Entry) = su1Entry.own := by
  rfl

/-- THE LINES OF THE FIRST ENTRY (`EntryLines`): it passes the check, its own rows are the rows of its run that bear
their rule ids, no row of its run names a copied key or a stamp field `word` or `missing`, and no member lookup of it is
on an answer; and every id a row of its own stamps is stamped by a row of its own that emits its answer kind. Each line
is decided over this one entry, or is the line that stands.
Its decided words hold no repeat and not `neither`. -/
theorem su1Entry_lines : EntryLines su1Entry where
  ok := by decide
  own := su1Entry_own
  answer_names := by
    show ∀ r ∈ su1Entry.run,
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

/-- `su1Entry` CARRIES NO COPY: its lookups hold no copy in the two forms the model carries, so the
table's word for its ids is the word over the run with no copy filled (`modelWord_of_entry_no_copies`); if this were
false, the corollaries at no copies would not speak of its ids. -/
theorem su1Entry_copies : su1Entry.copies = [] := by decide

/-- THE SECOND ENTRY: declared PostgreSQL, the requirements whose rows are the second printed term
(profiles/PgDeclaredSuperuser24Rules.lean, twenty rows). Those rows read kinds that rows of the first printed term
(profiles/PgDeclaredSuperuserRules.lean) write, so the rule set the model runs (`run`) is the rows of the two terms
joined, thirty-three rows, written out here in the order in which the scheduler's model runs them; that this list
is the given `joinedRun`, and that it is the scheduler model's schedule of the two terms joined in the order of
their groups' names, are lines of profiles/ModelWordScheduled.lean (`su24Entry_run`, `su24Entry_scheduled`), which
this file does not import. Its own printed term (`own`) is the twenty rows of the second term IN THE ORDER THE RUN
HAS THEM, not in the term's own order: the scheduler's model runs the term's three fold rows `rule8`, `rule13` and
`rule19` after the rows they read. Its member lookups are the two terms' joined; its kinds' declarations are the
two terms' makers' kinds joined, then the two terms' answer kinds joined, each in the order of the groups' names.
THREE ANSWER KINDS STAND TWICE in that list, `pda.premr_part`, `pda.b67p_m7` and `pda.b67p_m7_k2`: both terms
declare them, with one text. The word's function reads a kind's first declaration, and a written document that
meets the document's condition holds no fact of a kind a row of the run emits, as rows of the run emit all three;
so nothing of a word reads the repeat. Its gap kinds and cap are the first entry's (profiles/PgDeclaredSu1Word.lean,
`gapKinds` and `lookupCap`). The gap kind is the vocabulary's and no one profile's (kernel/vocab/SYN-KINDS.json,
`syn.gap`). The cap is the evaluator's one figure for a member lookup (kernel/src/eval/lookup.rs,
`MAX_LOOKUP_IDS`); that file's own text calls the figure the first served rule set's line, which the operators'
file does not carry yet. The entry takes the figure the evaluator has; a rule set given a line of its own would
need the entry's cap to follow it. No id stands in the entry: its ids are computed from `own`, and THE ORDER OF ITS
IDS IS THE RUN'S; nothing looks an id up by its place in a list. -/
def su24Entry : Entry where
  run :=
    [
      PgDeclaredSuperuserRules.rule0, PgDeclaredSuperuser24Rules.rule0,
      PgDeclaredSuperuserRules.rule1, PgDeclaredSuperuser24Rules.rule1,
      PgDeclaredSuperuserRules.rule2, PgDeclaredSuperuser24Rules.rule2,
      PgDeclaredSuperuserRules.rule3, PgDeclaredSuperuser24Rules.rule3,
      PgDeclaredSuperuserRules.rule4, PgDeclaredSuperuserRules.rule5,
      PgDeclaredSuperuserRules.rule6, PgDeclaredSuperuserRules.rule7,
      PgDeclaredSuperuser24Rules.rule4, PgDeclaredSuperuser24Rules.rule5,
      PgDeclaredSuperuser24Rules.rule6, PgDeclaredSuperuser24Rules.rule7,
      PgDeclaredSuperuserRules.rule8, PgDeclaredSuperuserRules.rule9,
      PgDeclaredSuperuser24Rules.rule9, PgDeclaredSuperuserRules.rule10,
      PgDeclaredSuperuser24Rules.rule10, PgDeclaredSuperuserRules.rule11,
      PgDeclaredSuperuser24Rules.rule11, PgDeclaredSuperuser24Rules.rule12,
      PgDeclaredSuperuser24Rules.rule14, PgDeclaredSuperuser24Rules.rule15,
      PgDeclaredSuperuser24Rules.rule16, PgDeclaredSuperuser24Rules.rule17,
      PgDeclaredSuperuser24Rules.rule18, PgDeclaredSuperuser24Rules.rule8,
      PgDeclaredSuperuserRules.rule12, PgDeclaredSuperuser24Rules.rule13,
      PgDeclaredSuperuser24Rules.rule19]
  own :=
    [
      PgDeclaredSuperuser24Rules.rule0, PgDeclaredSuperuser24Rules.rule1,
      PgDeclaredSuperuser24Rules.rule2, PgDeclaredSuperuser24Rules.rule3,
      PgDeclaredSuperuser24Rules.rule4, PgDeclaredSuperuser24Rules.rule5,
      PgDeclaredSuperuser24Rules.rule6, PgDeclaredSuperuser24Rules.rule7,
      PgDeclaredSuperuser24Rules.rule9, PgDeclaredSuperuser24Rules.rule10,
      PgDeclaredSuperuser24Rules.rule11, PgDeclaredSuperuser24Rules.rule12,
      PgDeclaredSuperuser24Rules.rule14, PgDeclaredSuperuser24Rules.rule15,
      PgDeclaredSuperuser24Rules.rule16, PgDeclaredSuperuser24Rules.rule17,
      PgDeclaredSuperuser24Rules.rule18, PgDeclaredSuperuser24Rules.rule8,
      PgDeclaredSuperuser24Rules.rule13, PgDeclaredSuperuser24Rules.rule19]
  members := PgDeclaredSuperuserRules.members ++ PgDeclaredSuperuser24Rules.members
  lookups := PgDeclaredSuperuserRules.lookups ++ PgDeclaredSuperuser24Rules.lookups
  decls := (PgDeclaredSuperuserRules.makerKinds ++ PgDeclaredSuperuser24Rules.makerKinds) ++
    (PgDeclaredSuperuserRules.answerKinds ++ PgDeclaredSuperuser24Rules.answerKinds)
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pgDeclaredAnswerKind
  decided := pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords

/-- THE SHOWING LINE OF THE SECOND ENTRY: the ids computed from its own rules are `SU-2`, `SU-3` and `SU-4`, in
the order its own rows have them in the run. -/
theorem su24Entry_ids : idsOf su24Entry = ["SU-2", "SU-3", "SU-4"] := by decide

/-- The rows of the second entry's run that bear the rule id of a row of its `own` are the list `own`, row for
row. -/
theorem su24Entry_own : su24Entry.run.filter (inOwn su24Entry) = su24Entry.own := by
  rfl

/-- THE LINES OF THE SECOND ENTRY (`EntryLines`): it passes the check, its own rows are the rows of its run that bear
their rule ids, no row of its run names a copied key or a stamp field `word` or `missing`, and no member lookup of it is
on an answer; and every id a row of its own stamps is stamped by a row of its own that emits its answer kind. Each line
is decided over this one entry, or is the line that stands.
Its decided words hold no repeat and not `neither`. -/
theorem su24Entry_lines : EntryLines su24Entry where
  ok := by decide
  own := su24Entry_own
  answer_names := by
    show ∀ r ∈ su24Entry.run,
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

/-- `su24Entry` CARRIES NO COPY: its lookups hold no copy in the two forms the model carries, so the
table's word for its ids is the word over the run with no copy filled (`modelWord_of_entry_no_copies`); if this were
false, the corollaries at no copies would not speak of its ids. -/
theorem su24Entry_copies : su24Entry.copies = [] := by decide

/-- THE SECOND ENTRY'S OWN ROWS ARE THE SECOND PRINTED TERM'S ROWS, REORDERED: the list `own` is a permutation of
the rows of profiles/PgDeclaredSuperuser24Rules.lean, row for row, no row added and none dropped. It is a line of
rows, not of rule ids, built from the two lists as they are written: the eight rows `rule0` to `rule7` stand first
in both; then the row `rule8` is moved from after `rule18` to before `rule9`, and the row `rule13` from after
`rule8` to before `rule14`. -/
theorem su24Entry_own_perm : su24Entry.own.Perm PgDeclaredSuperuser24Rules.rules := by
  have h13 : List.Perm
      ([PgDeclaredSuperuser24Rules.rule14, PgDeclaredSuperuser24Rules.rule15, PgDeclaredSuperuser24Rules.rule16,
        PgDeclaredSuperuser24Rules.rule17, PgDeclaredSuperuser24Rules.rule18] ++
        PgDeclaredSuperuser24Rules.rule13 :: [PgDeclaredSuperuser24Rules.rule19])
      (PgDeclaredSuperuser24Rules.rule13 ::
        ([PgDeclaredSuperuser24Rules.rule14, PgDeclaredSuperuser24Rules.rule15, PgDeclaredSuperuser24Rules.rule16,
          PgDeclaredSuperuser24Rules.rule17, PgDeclaredSuperuser24Rules.rule18] ++
          [PgDeclaredSuperuser24Rules.rule19])) :=
    List.perm_middle
  have h8 : List.Perm
      ([PgDeclaredSuperuser24Rules.rule9, PgDeclaredSuperuser24Rules.rule10, PgDeclaredSuperuser24Rules.rule11,
        PgDeclaredSuperuser24Rules.rule12, PgDeclaredSuperuser24Rules.rule14, PgDeclaredSuperuser24Rules.rule15,
        PgDeclaredSuperuser24Rules.rule16, PgDeclaredSuperuser24Rules.rule17, PgDeclaredSuperuser24Rules.rule18] ++
        PgDeclaredSuperuser24Rules.rule8 :: [PgDeclaredSuperuser24Rules.rule13, PgDeclaredSuperuser24Rules.rule19])
      (PgDeclaredSuperuser24Rules.rule8 ::
        ([PgDeclaredSuperuser24Rules.rule9, PgDeclaredSuperuser24Rules.rule10, PgDeclaredSuperuser24Rules.rule11,
          PgDeclaredSuperuser24Rules.rule12, PgDeclaredSuperuser24Rules.rule14, PgDeclaredSuperuser24Rules.rule15,
          PgDeclaredSuperuser24Rules.rule16, PgDeclaredSuperuser24Rules.rule17, PgDeclaredSuperuser24Rules.rule18] ++
          [PgDeclaredSuperuser24Rules.rule13, PgDeclaredSuperuser24Rules.rule19])) :=
    List.perm_middle
  have hrest := h8.trans (List.Perm.cons PgDeclaredSuperuser24Rules.rule8
    (List.Perm.append_left
      [PgDeclaredSuperuser24Rules.rule9, PgDeclaredSuperuser24Rules.rule10, PgDeclaredSuperuser24Rules.rule11,
        PgDeclaredSuperuser24Rules.rule12] h13))
  exact List.Perm.cons _ (List.Perm.cons _ (List.Perm.cons _ (List.Perm.cons _
    (List.Perm.cons _ (List.Perm.cons _ (List.Perm.cons _ (List.Perm.cons _ hrest)))))))

/-- THE TABLE: the entries, in order, each paired with its profile's word, the word kernel/lists/PROFILE-WORDS.json
lists for the profile and its HEAD.json holds in `profile`, taken by name from profiles/ModelWordProfiles.lean. A
requirement is added by putting its pair in this list. -/
def entries : List (String × Entry) :=
  [(pgDeclaredWord, su1Entry), (pgDeclaredWord, su24Entry),
    (pgDeclaredWord, pgLogicalReplicationEntry), (pgDeclaredWord, pgPhysicalReplicationEntry),
    (pgDeclaredWord, pgPrivilegesEntry), (mysqlDeclaredWord, mysqlConnEntry),
    (httpObservedWord, httpNosniffEntry), (httpObservedWord, httpCacheStsEntry),
    (pythonFastapiWord, fastapiEntry), (pythonDjangoWord, djangoEntry), (pythonStdlibHttpWord, stdlibHttpEntry),
    (pgObservedWord, pgObservedBaselineEntry),
    (httpObservedWord, httpFramingCookieEntry), (httpObservedWord, httpStsSyntaxEntry),
    (pgDeclaredWord, pgDeclaredTlsEntry), (pgDeclaredWord, pgDeclaredRlsEntry),
    (pgDeclaredWord, pgDeclaredHbaEntry), (pythonFlaskWord, flaskEntry), (pgDeclaredWord, sdEntry),
    (pythonDjangoWord, djangoTokensEntry), (expressWord, expressEntry),
    (nextjsWord, nextjsEntry),
    (pythonDjangoWord, djangoRoleGuardEntry),
    (pythonDjangoWord, djangoSignOutEntry),
    (pythonDjangoWord, djangoElevationEntry),
    (pythonDjangoWord, djangoPrincipalReadEntry),
    (pythonDjangoWord, djangoChainEntry),
    (pythonDjangoWord, djangoOptionalEntry),
    (pythonDjangoWord, djangoSecondFactorEntry),
    (pythonFlaskWord, flaskRoleGuardEntry),
    (pythonFlaskWord, flaskSecondFactorEntry),
    (pythonFlaskWord, flaskSignOutEntry),
    (pythonFlaskWord, flaskElevationEntry),
    (pythonFlaskWord, flaskBearerTokenEntry),
    (pythonFlaskWord, flaskPrincipalReadEntry),
    (pythonFlaskWord, flaskSigningKeyEntry)]

/-- THE KEYS A PAIR OF THE TABLE STAMPS: for each id the entry's own rules stamp, in their order, the pair of the
profile's word the entry is listed under and that id. -/
def keysOf (p : String × Entry) : List (String × String) :=
  (idsOf p.2).map (fun (req : String) => (p.1, req))

set_option maxRecDepth 8192 in
set_option maxHeartbeats 2000000 in
/-- NO KEY IS STAMPED TWICE IN THE TABLE: the pairs of a profile's word and an id that all the entries stamp, taken
together in the table's order, hold no repeat. -/
theorem ids_distinct : (entries.flatMap keysOf).Nodup := by
  simp only [entries, keysOf, List.flatMap_cons, List.flatMap_nil, List.append_nil,
    su1Entry_ids, su24Entry_ids, pgLogicalReplicationEntry_ids, pgPhysicalReplicationEntry_ids,
    pgPrivilegesEntry_ids, mysqlConnEntry_ids, httpNosniffEntry_ids, httpCacheStsEntry_ids,
    fastapiEntry_ids, djangoEntry_ids, stdlibHttpEntry_ids, pgObservedBaselineEntry_ids,
    httpFramingCookieEntry_ids, httpStsSyntaxEntry_ids, pgDeclaredTlsEntry_ids, pgDeclaredRlsEntry_ids,
    pgDeclaredHbaEntry_ids, flaskEntry_ids, sdEntry_ids, djangoTokensEntry_ids, expressEntry_ids,
    nextjsEntry_ids,
    djangoRoleGuardEntry_ids,
    djangoSignOutEntry_ids,
    djangoElevationEntry_ids,
    djangoPrincipalReadEntry_ids,
    djangoChainEntry_ids,
    djangoOptionalEntry_ids,
    djangoSecondFactorEntry_ids,
    flaskRoleGuardEntry_ids,
    flaskSecondFactorEntry_ids,
    flaskSignOutEntry_ids,
    flaskElevationEntry_ids,
    flaskBearerTokenEntry_ids,
    flaskPrincipalReadEntry_ids,
    flaskSigningKeyEntry_ids]
  decide

/-- EVERY ENTRY OF THE TABLE HAS ITS LINES: for every pair of the table, the entry's `EntryLines` hold, each case
being the line that entry proves of itself. -/
theorem entries_lines : ∀ p ∈ entries, EntryLines p.2 := by
  intro p hp
  simp only [entries, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h <;> subst h
  · exact su1Entry_lines
  · exact su24Entry_lines
  · exact pgLogicalReplicationEntry_lines
  · exact pgPhysicalReplicationEntry_lines
  · exact pgPrivilegesEntry_lines
  · exact mysqlConnEntry_lines
  · exact httpNosniffEntry_lines
  · exact httpCacheStsEntry_lines
  · exact fastapiEntry_lines
  · exact djangoEntry_lines
  · exact stdlibHttpEntry_lines
  · exact pgObservedBaselineEntry_lines
  · exact httpFramingCookieEntry_lines
  · exact httpStsSyntaxEntry_lines
  · exact pgDeclaredTlsEntry_lines
  · exact pgDeclaredRlsEntry_lines
  · exact pgDeclaredHbaEntry_lines
  · exact flaskEntry_lines
  · exact sdEntry_lines
  · exact djangoTokensEntry_lines
  · exact expressEntry_lines
  · exact nextjsEntry_lines
  · exact djangoRoleGuardEntry_lines
  · exact djangoSignOutEntry_lines
  · exact djangoElevationEntry_lines
  · exact djangoPrincipalReadEntry_lines
  · exact djangoChainEntry_lines
  · exact djangoOptionalEntry_lines
  · exact djangoSecondFactorEntry_lines
  · exact flaskRoleGuardEntry_lines
  · exact flaskSecondFactorEntry_lines
  · exact flaskSignOutEntry_lines
  · exact flaskElevationEntry_lines
  · exact flaskBearerTokenEntry_lines
  · exact flaskPrincipalReadEntry_lines
  · exact flaskSigningKeyEntry_lines

/-- EVERY ENTRY OF THE TABLE PASSES THE CHECK: each row of its run that emits the entry's own answer kind names its
answer by one literal; each such row that stamps an id the entry answers for bears the rule id of a row of `own`;
and the rule ids of its run hold no repeat. -/
theorem entries_ok : ∀ p ∈ entries, EntryOk p.2 :=
  fun p hp => (entries_lines p hp).ok

/-- THE OWN ROWS ARE ROWS OF THE RUN, AS THE SAME ROWS: for every entry of the table, the rows of its run that bear
the rule id of a row of `own` are the list `own`, row for row. -/
theorem entries_own : ∀ p ∈ entries, p.2.run.filter (inOwn p.2) = p.2.own :=
  fun p hp => (entries_lines p hp).own

/-- NO ROW OF ANY ENTRY'S RUN NAMES A COPIED KEY OR A STAMP FIELD `word` OR `missing`: for every entry of the table
and every row of its run, the names that lead an answer the row builds (grammar/OpsEach.lean, `answerLeadNames`)
hold neither `word` nor `missing` (`AnswerNamesDistinct`). So the word read by its name from such an answer is its
case's word (grammar/OpsEach.lean, `answer_word`), and no row writes `word` itself. -/
theorem entries_answer_names : ∀ p ∈ entries, ∀ r ∈ p.2.run, AnswerNamesDistinct r.keys r.stamp r.expects :=
  fun p hp => (entries_lines p hp).answer_names

/-- NO MEMBER LOOKUP OF AN ENTRY IS ON AN ANSWER: for every entry of the table, every member lookup of the entry
and every row of its run, the lookup is not asked by the kind the row emits and does not look in it. -/
theorem entries_answers_unasked : ∀ p ∈ entries, ∀ m ∈ p.2.members, ∀ r ∈ p.2.run,
    m.asker ≠ r.row.emit ∧ m.inKind ≠ r.row.emit :=
  fun p hp => (entries_lines p hp).answers_unasked

/-- EVERY ENTRY'S DECIDED WORDS HOLD `holds`: for every entry of the table the word `holds` is among its decided
words; if this were false, the kept theorem of the word `fails` could not say that the run answers `holds` not. Each
case is decided over that one entry. -/
theorem entries_decided_holds : ∀ p ∈ entries, "holds" ∈ p.2.decided := by
  intro p hp
  simp only [entries, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h <;> subst h <;> decide

/-- EVERY ENTRY'S DECIDED WORDS ARE CLOSED: for every entry of the table its decided words hold no repeat and
`neither` is none of them (`EntryLines`, `decided_closed`). -/
theorem entries_decided_closed : ∀ p ∈ entries, p.2.decided.Nodup ∧ "neither" ∉ p.2.decided :=
  fun p hp => (entries_lines p hp).decided_closed

/-- EVERY ENTRY'S LOOKUPS MEET THE CLOSED LINE: for every entry of the table its lookups meet `LookupLines`
(`EntryLines`, `lookups`); if this were false, an entry could be listed whose rows read a field no lookup the model
carries writes. -/
theorem entries_lookups : ∀ p ∈ entries, LookupLines p.2 :=
  fun p hp => (entries_lines p hp).lookups

/-- EVERY ENTRY'S EMPTY DECLARATIONS MEET THE CLOSED LINE: for every entry of the table its empty declarations meet
`EmptyLines` (`EntryLines`, `empties`). -/
theorem entries_empties : ∀ p ∈ entries, EmptyLines p.2 :=
  fun p hp => (entries_lines p hp).empties

/-- EVERY ENTRY'S ZERO-KEY COUNTS MEET THE CLOSED LINE: for every entry of the table its zero-key counts meet
`CountLines` (`EntryLines`, `counts`). -/
theorem entries_counts : ∀ p ∈ entries, CountLines p.2 :=
  fun p hp => (entries_lines p hp).counts

/-- EVERY ENTRY OF THE TABLE OTHER THAN `pgDeclaredRlsEntry` CARRIES NO COUNT: all other entries carry
`counts = []`. -/
theorem entries_counts_of_ne_rls :
    ∀ p ∈ entries, p ≠ (pgDeclaredWord, pgDeclaredRlsEntry) → p.2.counts = [] := by
  intro p hp hne
  simp only [entries, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h <;> subst h
  all_goals first | rfl | exact absurd rfl hne

/-- EVERY ENTRY OF THE TABLE WITH NO COPY ALSO CARRIES NO COUNT: derived from `entries_counts_of_ne_rls`, as
`pgDeclaredRlsEntry` carries nineteen copies (`pgDeclaredRlsEntry_copies`). -/
theorem entries_counts_of_no_copies : ∀ p ∈ entries, p.2.copies = [] → p.2.counts = [] := by
  intro p hp hc
  by_cases hrls : p = (pgDeclaredWord, pgDeclaredRlsEntry)
  · subst hrls
    rw [pgDeclaredRlsEntry_copies] at hc
    cases hc
  · exact entries_counts_of_ne_rls p hp hrls

/-- Only TLS, RLS, host access and search path can carry typed empties. -/
theorem entries_empties_of_ne_tls_rls_hba_sd :
    ∀ p ∈ entries, p ≠ (pgDeclaredWord, pgDeclaredTlsEntry) → p ≠ (pgDeclaredWord, pgDeclaredRlsEntry) →
      p ≠ (pgDeclaredWord, pgDeclaredHbaEntry) → p ≠ (pgDeclaredWord, sdEntry) → p.2.empties = [] := by
  intro p hp hntls hnrls hnhba hnsd
  simp only [entries, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h <;> subst h
  all_goals first | rfl | exact absurd rfl hntls | exact absurd rfl hnrls | exact absurd rfl hnhba | exact absurd rfl hnsd

/-- A copyless entry outside search path has no empty declarations. -/
theorem entries_empties_of_no_copies : ∀ p ∈ entries, p.2.copies = [] → p ≠ (pgDeclaredWord, sdEntry) → p.2.empties = [] := by
  intro p hp hc hnsd
  by_cases htls : p = (pgDeclaredWord, pgDeclaredTlsEntry)
  · subst htls
    rw [pgDeclaredTlsEntry_copies] at hc
    cases hc
  · by_cases hrls : p = (pgDeclaredWord, pgDeclaredRlsEntry)
    · subst hrls
      rw [pgDeclaredRlsEntry_copies] at hc
      cases hc
    · by_cases hhba : p = (pgDeclaredWord, pgDeclaredHbaEntry)
      · subst hhba
        rw [pgDeclaredHbaEntry_copies] at hc
        cases hc
      · exact entries_empties_of_ne_tls_rls_hba_sd p hp htls hrls hhba hnsd

/-- EVERY ENTRY'S DECIDED WORDS ARE ITS OWN PROFILE'S: for every pair of the table, the entry's decided words are
`profileDecided` of the word it is listed under; if this were false, an entry could answer under one profile's word
with another profile's decided words, and a run that answers that profile's other disproving word would read
`neither` with no line failing. Each case is decided over that one pair. -/
theorem entries_decided_profile : ∀ p ∈ entries, p.2.decided = profileDecided p.1 := by
  intro p hp
  simp only [entries, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h <;> subst h <;> decide

/-! ## The entry an id is answered from -/

/-- The first entry of a list listed under a profile's word whose own rules stamp an id; none where no entry of the
list listed under that word does. -/
def firstFor (profile req : String) : List (String × Entry) → Option Entry
  | [] => none
  | p :: rest => if p.1 = profile ∧ req ∈ idsOf p.2 then some p.2 else firstFor profile req rest

/-- THE ENTRY AN ID IS ANSWERED FROM, UNDER A PROFILE'S WORD: the first entry of the table listed under that word
whose own rules stamp the id; none where no entry of the table listed under that word does. -/
def entryFor (profile req : String) : Option Entry := firstFor profile req entries

/-- Over a list one pair longer: the entry put first where it is listed under the profile's word and its own rules
stamp the id, and else the first of the shorter list that is. -/
theorem firstFor_cons (profile req : String) (p : String × Entry) (rest : List (String × Entry)) :
    firstFor profile req (p :: rest) =
      if p.1 = profile ∧ req ∈ idsOf p.2 then some p.2 else firstFor profile req rest := by
  first
    | rfl
    | simp only [firstFor]

/-- Where the first pair of a list is listed under the profile's word and its entry stamps an id, that entry is the
first of the list that is. -/
theorem firstFor_head {profile req : String} {p : String × Entry} {rest : List (String × Entry)}
    (h : p.1 = profile ∧ req ∈ idsOf p.2) : firstFor profile req (p :: rest) = some p.2 := by
  rw [firstFor_cons]
  split
  · rfl
  · rename_i hn
    exact absurd h hn

/-- Where the first pair of a list is not listed under the profile's word or its entry does not stamp an id, the
first that is is the first of the rest that is. -/
theorem firstFor_tail {profile req : String} {p : String × Entry} {rest : List (String × Entry)}
    (h : ¬ (p.1 = profile ∧ req ∈ idsOf p.2)) : firstFor profile req (p :: rest) = firstFor profile req rest := by
  rw [firstFor_cons]
  split
  · rename_i hc
    exact absurd hc h
  · rfl

/-- The first entry of a list listed under a profile's word that stamps an id is listed in the list under that
word, and its own rules stamp the id. -/
theorem firstFor_mem (profile req : String) : ∀ (l : List (String × Entry)) (e : Entry),
    firstFor profile req l = some e → (profile, e) ∈ l ∧ req ∈ idsOf e := by
  intro l
  induction l with
  | nil =>
    intro e h
    have h' : (none : Option Entry) = some e := h
    cases h'
  | cons x rest ih =>
    intro e h
    rw [firstFor_cons] at h
    split at h
    · rename_i hx
      have hsame : x.2 = e := Option.some.inj h
      have hx' : x = (profile, e) := by
        rw [← hx.1, ← hsame]
      rw [← hx']
      exact ⟨List.Mem.head _, hsame ▸ hx.2⟩
    · have hr := ih e h
      exact ⟨List.Mem.tail _ hr.1, hr.2⟩

/-- Where an entry listed in a list under a profile's word stamps an id, the list has a first entry listed under
that word that stamps it. -/
theorem firstFor_of_mem (profile req : String) : ∀ (l : List (String × Entry)) (e : Entry), (profile, e) ∈ l →
    req ∈ idsOf e → ∃ e' : Entry, firstFor profile req l = some e' ∧ req ∈ idsOf e' := by
  intro l
  induction l with
  | nil =>
    intro e he _
    cases he
  | cons x rest ih =>
    intro e he hreq
    by_cases hx : x.1 = profile ∧ req ∈ idsOf x.2
    · exact ⟨x.2, firstFor_head hx, hx.2⟩
    · rcases List.mem_cons.mp he with hex | hrest
      · rw [← hex] at hx
        exact absurd ⟨rfl, hreq⟩ hx
      · obtain ⟨e', h1, h2⟩ := ih e hrest hreq
        exact ⟨e', (firstFor_tail hx).trans h1, h2⟩

/-- AN ID IS ANSWERED ONLY FROM AN ENTRY THAT STAMPS IT: where an id is answered under a profile's word from an
entry, that entry is listed in the table under that word and its own rules stamp the id. -/
theorem entryFor_mem {profile req : String} {e : Entry} (h : entryFor profile req = some e) :
    (profile, e) ∈ entries ∧ req ∈ idsOf e :=
  firstFor_mem profile req entries e h

/-- EVERY STAMPED ID IS ANSWERED: where the own rules of an entry listed in the table under a profile's word stamp
an id, the id is answered under that word from an entry whose own rules stamp it. -/
theorem entryFor_of_mem {profile req : String} {e : Entry} (he : (profile, e) ∈ entries) (hreq : req ∈ idsOf e) :
    ∃ e' : Entry, entryFor profile req = some e' ∧ req ∈ idsOf e' :=
  firstFor_of_mem profile req entries e he hreq

/-- Entries outside TLS, RLS, host access and search path have no typed empty declarations. -/
theorem entryFor_empties_of_ne_tls_rls_hba_sd {profile req : String} {e : Entry} (h : entryFor profile req = some e)
    (hntls : (profile, e) ≠ (pgDeclaredWord, pgDeclaredTlsEntry))
    (hnrls : (profile, e) ≠ (pgDeclaredWord, pgDeclaredRlsEntry))
    (hnhba : (profile, e) ≠ (pgDeclaredWord, pgDeclaredHbaEntry))
    (hnsd : (profile, e) ≠ (pgDeclaredWord, sdEntry)) : e.empties = [] :=
  entries_empties_of_ne_tls_rls_hba_sd (profile, e) (entryFor_mem h).1 hntls hnrls hnhba hnsd

/-- EVERY ENTRY AN ID IS ANSWERED FROM UNDER `pg-observed` CARRIES NO EMPTY DECLARATION (`pgObservedBaselineEntry`). -/
theorem entryFor_empties_of_pgObserved {req : String} {e : Entry} (h : entryFor pgObservedWord req = some e) :
    e.empties = [] :=
  entryFor_empties_of_ne_tls_rls_hba_sd h (fun heq => absurd (Prod.mk.inj heq).1 (by decide))
    (fun heq => absurd (Prod.mk.inj heq).1 (by decide))
    (fun heq => absurd (Prod.mk.inj heq).1 (by decide))
    (fun heq => absurd (Prod.mk.inj heq).1 (by decide))

/-- The copyless search-path entry still evaluates four typed empty relations. -/
def OutsideSearchPath (profile req : String) : Prop :=
  ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf sdEntry)

/-- Outside search path, a copyless entry has no typed empty declarations. -/
theorem entryFor_empties_of_no_copies {profile req : String} {e : Entry} (h : entryFor profile req = some e)
    (hc : e.copies = []) (hout : OutsideSearchPath profile req) : e.empties = [] := by
  apply entries_empties_of_no_copies (profile, e) (entryFor_mem h).1 hc
  intro eq
  obtain ⟨rfl, rfl⟩ := Prod.mk.inj eq
  exact hout ⟨rfl, (entryFor_mem h).2⟩

/-- EVERY ENTRY AN ID IS ANSWERED FROM OTHER THAN `pgDeclaredRlsEntry` CARRIES NO COUNT. -/
theorem entryFor_counts_of_ne_rls {profile req : String} {e : Entry} (h : entryFor profile req = some e)
    (hne : (profile, e) ≠ (pgDeclaredWord, pgDeclaredRlsEntry)) : e.counts = [] :=
  entries_counts_of_ne_rls (profile, e) (entryFor_mem h).1 hne

/-- EVERY ENTRY AN ID IS ANSWERED FROM UNDER `pg-observed` CARRIES NO COUNT (`pgObservedBaselineEntry`). -/
theorem entryFor_counts_of_pgObserved {req : String} {e : Entry} (h : entryFor pgObservedWord req = some e) :
    e.counts = [] :=
  entryFor_counts_of_ne_rls h (fun heq => absurd (Prod.mk.inj heq).1 (by decide))

/-- EVERY ENTRY AN ID IS ANSWERED FROM WITH NO COPY ALSO CARRIES NO COUNT. -/
theorem entryFor_counts_of_no_copies {profile req : String} {e : Entry} (h : entryFor profile req = some e)
    (hc : e.copies = []) : e.counts = [] :=
  entries_counts_of_no_copies (profile, e) (entryFor_mem h).1 hc

/-- EVERY ENTRY AN ID IS ANSWERED FROM OUTSIDE `pg-observed` AND THE DECLARED POSTGRESQL TLS, ROW-SECURITY, AND
HOST-ACCESS IDS CARRIES NO COPY: for every profile's word other than `pg-observed` and every id outside
`pg-declared`'s TLS (`TLS-1` through `TLS-5`), row-security (`RLS-1` through `RLS-4`), and host-access (`HBA-1` through
`HBA-6`) groups, the entry the id is answered from (`entryFor`) has no copies. -/
theorem entryFor_copies_of_copyless {profile req : String} {e : Entry} (h : entryFor profile req = some e)
    (hne : profile ≠ pgObservedWord) (hnt : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredTlsEntry))
    (hnr : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredRlsEntry))
    (hnh : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredHbaEntry)) :
    e.copies = [] := by
  obtain ⟨hmem, hreq⟩ := entryFor_mem h
  simp only [entries, List.mem_cons, List.not_mem_nil, or_false] at hmem
  rcases hmem with h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1 | h1
  · rw [(Prod.mk.inj h1).2]; exact su1Entry_copies
  · rw [(Prod.mk.inj h1).2]; exact su24Entry_copies
  · rw [(Prod.mk.inj h1).2]; exact pgLogicalReplicationEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact pgPhysicalReplicationEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact pgPrivilegesEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact mysqlConnEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact httpNosniffEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact httpCacheStsEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact fastapiEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact djangoEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact stdlibHttpEntry_copies
  · exact absurd (Prod.mk.inj h1).1 hne
  · rw [(Prod.mk.inj h1).2]; exact httpFramingCookieEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact httpStsSyntaxEntry_copies
  · obtain ⟨hp1, he1⟩ := Prod.mk.inj h1
    rw [he1] at hreq
    exact absurd ⟨hp1, hreq⟩ hnt
  · obtain ⟨hp1, he1⟩ := Prod.mk.inj h1
    rw [he1] at hreq
    exact absurd ⟨hp1, hreq⟩ hnr
  · obtain ⟨hp1, he1⟩ := Prod.mk.inj h1
    rw [he1] at hreq
    exact absurd ⟨hp1, hreq⟩ hnh
  · rw [(Prod.mk.inj h1).2]; exact flaskEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact sdEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact djangoTokensEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact expressEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact nextjsEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact djangoRoleGuardEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact djangoSignOutEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact djangoElevationEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact djangoPrincipalReadEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact djangoChainEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact djangoOptionalEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact djangoSecondFactorEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact flaskRoleGuardEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact flaskSecondFactorEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact flaskSignOutEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact flaskElevationEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact flaskBearerTokenEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact flaskPrincipalReadEntry_copies
  · rw [(Prod.mk.inj h1).2]; exact flaskSigningKeyEntry_copies

/-- EVERY ENTRY AN ID IS ANSWERED FROM UNDER `pg-observed` CARRIES THE FIVE COPIES OF OBSERVED POSTGRESQL's BASELINE
ENTRY: for every id, the entry the id is answered from under `pg-observed` (`entryFor`) is the twelfth entry of the
table, and its copies are the list `pgObservedBaselineEntry_copies` states, each other case closed by its word; if
this were false, an id of `pg-observed` would be answered from an entry with other copies than the five its term
declares. -/
theorem entryFor_copies_of_pgObserved {req : String} {e : Entry} (h : entryFor pgObservedWord req = some e) :
    e.copies =
      [⟨"po.release_num", "pre_2026_2006", "po.cve_precondition", .literal "CVE-2026-2006", "cve", "word"⟩,
        ⟨"po.release_num", "pre_2026_2003", "po.cve_precondition", .literal "CVE-2026-2003", "cve", "word"⟩,
        ⟨"po.release_num", "pre_2023_5869", "po.cve_precondition", .literal "CVE-2023-5869", "cve", "word"⟩,
        ⟨"po.release_num", "pre_2023_5868", "po.cve_precondition", .literal "CVE-2023-5868", "cve", "word"⟩,
        ⟨"po.repl_doc", "privilege", "po.collection_privilege", .literal "snapshot", "doc", "word"⟩] := by
  have hmem := (entryFor_mem h).1
  simp only [entries, List.mem_cons, List.not_mem_nil, or_false] at hmem
  rcases hmem with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h <;>
    first
      | exact absurd (Prod.mk.inj h).1 (by decide)
      | (rw [(Prod.mk.inj h).2]
         exact pgObservedBaselineEntry_copies)

/-- In a list of pairs whose keys, taken together, hold no repeat: an entry that stands after another under the
same profile's word stamps no id the other stamps. -/
theorem ids_apart : ∀ (pre : List (String × Entry)) (a : String × Entry) (post : List (String × Entry)),
    ((pre ++ a :: post).flatMap keysOf).Nodup →
      ∀ b ∈ post, b.1 = a.1 → ∀ req : String, req ∈ idsOf a.2 → req ∉ idsOf b.2 := by
  intro pre
  induction pre with
  | nil =>
    intro a post hd b hb hword req ha hrb
    rw [List.nil_append, List.flatMap_cons, List.nodup_append] at hd
    have hka : (a.1, req) ∈ keysOf a := List.mem_map.mpr ⟨req, ha, rfl⟩
    have hkb : (a.1, req) ∈ post.flatMap keysOf := by
      refine List.mem_flatMap.mpr ⟨b, hb, ?_⟩
      rw [← hword]
      exact List.mem_map.mpr ⟨req, hrb, rfl⟩
    exact hd.2.2 (a.1, req) hka (a.1, req) hkb rfl
  | cons p pre ih =>
    intro a post hd
    rw [List.cons_append, List.flatMap_cons, List.nodup_append] at hd
    exact ih a post hd.2.1

/-- NO OTHER ENTRY UNDER THE SAME WORD STAMPS AN ID, from `ids_distinct`: two entries standing at two different
places of the table under one profile's word share no id. Stated without an equation of entries: where the table is
a list `pre`, then a pair `a`, then a list `post`, no entry of `post` listed under `a`'s word stamps an id that `a`
stamps. Of two different places one is the earlier, so this is said of every two. -/
theorem entry_of_id_unique {pre post : List (String × Entry)} {a b : String × Entry}
    (hplace : entries = pre ++ a :: post) (hb : b ∈ post) (hword : b.1 = a.1) {req : String}
    (ha : req ∈ idsOf a.2) : req ∉ idsOf b.2 := by
  have hd : ((pre ++ a :: post).flatMap keysOf).Nodup := by
    rw [← hplace]
    exact ids_distinct
  exact ids_apart pre a post hd b hb hword req ha

/-- The id `SU-1` is answered under `pg-declared` from the first entry: by the showing line, the first entry of the
table, listed under that word, stamps it. -/
theorem entryFor_su1 : entryFor "pg-declared" "SU-1" = some su1Entry := by
  have hmem : "SU-1" ∈ idsOf su1Entry := by
    rw [su1Entry_ids]
    exact List.Mem.head _
  show firstFor "pg-declared" "SU-1" entries = some su1Entry
  exact firstFor_head (p := (pgDeclaredWord, su1Entry)) ⟨rfl, hmem⟩

/-- The first entry stamps none of the ids `SU-2`, `SU-3` and `SU-4`: by its showing line, it stamps `SU-1`
alone. -/
theorem su1Entry_not_su24 : ∀ req ∈ ["SU-2", "SU-3", "SU-4"], ¬ req ∈ idsOf su1Entry := by
  rw [su1Entry_ids]
  decide

/-- An id of `SU-2`, `SU-3` and `SU-4` is answered under `pg-declared` from the second entry: the first entry does
not stamp it, and by its showing line the second entry, listed under that word, does. -/
theorem entryFor_su24_of {req : String} (hreq : req ∈ ["SU-2", "SU-3", "SU-4"]) :
    entryFor "pg-declared" req = some su24Entry := by
  have hmem : req ∈ idsOf su24Entry := by
    rw [su24Entry_ids]
    exact hreq
  have hnot : ¬ (((pgDeclaredWord, su1Entry) : String × Entry).1 = "pg-declared" ∧
      req ∈ idsOf ((pgDeclaredWord, su1Entry) : String × Entry).2) :=
    fun h => su1Entry_not_su24 req hreq h.2
  show firstFor "pg-declared" req entries = some su24Entry
  exact (firstFor_tail (p := (pgDeclaredWord, su1Entry)) hnot).trans
    (firstFor_head (p := (pgDeclaredWord, su24Entry)) ⟨rfl, hmem⟩)

/-- The id `SU-2` is answered under `pg-declared` from the second entry: the first entry does not stamp it, and by
its showing line the second entry does. -/
theorem entryFor_su2 : entryFor "pg-declared" "SU-2" = some su24Entry := entryFor_su24_of (by decide)

/-- The id `SU-3` is answered under `pg-declared` from the second entry: the first entry does not stamp it, and by
its showing line the second entry does. -/
theorem entryFor_su3 : entryFor "pg-declared" "SU-3" = some su24Entry := entryFor_su24_of (by decide)

/-- The id `SU-4` is answered under `pg-declared` from the second entry: the first entry does not stamp it, and by
its showing line the second entry does. -/
theorem entryFor_su4 : entryFor "pg-declared" "SU-4" = some su24Entry := entryFor_su24_of (by decide)

/-! ## The word -/

/-- Dispatch first. At a registered key the entry checks the entire document and reconciles scheduled words. -/
def modelWord (profile req : String) (factsBytes : ByteArray) : Option (Option String) :=
  match entryFor profile req with
  | some e =>
    some (e.admittedWord req factsBytes)
  | none => none

/-- A supported pair returns its entry and the result of byte-level admission. -/
theorem modelWord_some {profile req : String} {factsBytes : ByteArray} {w : Option String}
    (h : modelWord profile req factsBytes = some w) :
    ∃ e : Entry, entryFor profile req = some e ∧
      w = e.admittedWord req factsBytes := by
  unfold modelWord at h
  split at h
  · rename_i e he
    exact ⟨e, he, (Option.some.inj h).symm⟩
  · exact absurd h (by simp)

/-- Once dispatch selects an entry, its admitted word is the production result. -/
theorem modelWord_of_entry {profile req : String} {e : Entry} (factsBytes : ByteArray)
    (h : entryFor profile req = some e) :
    modelWord profile req factsBytes =
      some (e.admittedWord req factsBytes) := by
  unfold modelWord
  cases hE : entryFor profile req with
  | none => exact absurd (hE.symm.trans h) (by simp)
  | some e' =>
    have hsame : e' = e := Option.some.inj (hE.symm.trans h)
    subst hsame
    rfl

/-- A decided word at a copyless entry without typed empties agrees with the original model. -/
theorem modelWord_of_entry_no_copies {profile req w : String} {e : Entry} (factsBytes : ByteArray)
    (h : entryFor profile req = some e) (hc : e.copies = []) (hempty : e.empties = [])
    (hd : modelWord profile req factsBytes = some (some w)) (hw : w ≠ "neither") :
    factsWordAmong e.run e.members e.decls e.gaps e.cap e.answer req factsBytes e.decided = some w := by
  rw [modelWord_of_entry factsBytes h] at hd
  have agreed := (Entry.admittedWord_decided (Option.some.inj hd) hw).1
  rw [entryFor_counts_of_no_copies h hc, factsWordK_nil, hempty, factsWordE_nil, hc, factsWordC_nil] at agreed
  exact agreed

/-- THE TABLE'S FUNCTION GIVES NOTHING EXACTLY WHERE THE TABLE HOLDS NO TERM FOR THE ID UNDER THE PROFILE'S WORD:
it gives none for a profile's word, an id and a byte string where, and only where, the id is answered under that
word from no entry. -/
theorem modelWord_none (profile req : String) (factsBytes : ByteArray) :
    modelWord profile req factsBytes = none ↔ entryFor profile req = none := by
  unfold modelWord
  cases entryFor profile req with
  | none => exact ⟨fun _ => rfl, fun _ => rfl⟩
  | some e =>
    refine ⟨fun h => ?_, fun h => ?_⟩
    · have h' : some (e.admittedWord req factsBytes) = none := h
      cases h'
    · cases h

/-- THE ONE SOUNDNESS THEOREM OF THE TABLE: for every profile's word, every id and every byte string whose word by the
table's function is a text `w` other than `neither`, there is the answering entry (`entryFor`), listed in the table
under that word, whose own rules stamp the id, that passes the check (`EntryOk`), whose own rows are the rows of its
run that bear their rule ids, whose lookups meet `LookupLines`, whose empty declarations meet `EmptyLines` and whose
zero-key counts meet `CountLines`, such that, for EVERY readable written document (profiles/FactsFile.lean,
`WrittenReadable`) whose facts file the string is: the check with copies, empty relations and zero-key counts
(profiles/RuleSetCount.lean, `checkRunFilledK`) is true of that document at the entry's gap kinds for every cap and
every list of withheld kinds; `checkRunFilledE` is true of that document at every list of gap kinds, every cap and
every list of withheld kinds; `w` is a decided word of the entry; the model's own run (`modelRunAtE`) of that rule set
over that document at the entry's gap kinds and cap answers the id with `w`; and that run answers it with no other
decided word of the entry. -/
theorem modelWord_word_sound (profile req : String) (factsBytes : ByteArray) (w : String)
    (hword : modelWord profile req factsBytes = some (some w)) (hw : w ≠ "neither") :
    ∃ e : Entry, entryFor profile req = some e ∧ (profile, e) ∈ entries ∧ req ∈ idsOf e ∧ EntryOk e ∧
      e.run.filter (inOwn e) = e.own ∧ LookupLines e ∧ EmptyLines e ∧ CountLines e ∧
      ∀ written : List Fact, WrittenReadable written → factsBytes = factsFileBytes written →
        (∀ (cap' : Nat) (withheld' : List String),
            checkRunFilledK e.run e.members e.copies e.empties e.counts e.decls e.gaps cap' withheld' written
              (modelRunE e.run e.gaps e.members e.copies e.empties cap' withheld' written) = true) ∧
          (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
              checkRunFilledE e.run e.members e.copies e.empties e.decls gaps' cap' withheld' written
                (modelRunE e.run gaps' e.members e.copies e.empties cap' withheld' written) = true) ∧
          w ∈ e.decided ∧
            AnswersFor e.answer req (modelRunAtE e.run e.members e.copies e.empties e.gaps e.cap written) w ∧
            ∀ v ∈ e.decided, v ≠ w →
              ¬ AnswersFor e.answer req (modelRunAtE e.run e.members e.copies e.empties e.gaps e.cap written) v := by
  obtain ⟨e, he, hw'⟩ := modelWord_some hword
  obtain ⟨hmem, hid⟩ := entryFor_mem he
  exact ⟨e, he, hmem, hid, entries_ok _ hmem, entries_own _ hmem, entries_lookups _ hmem, entries_empties _ hmem,
    entries_counts _ hmem,
    fun written hreadable hfile =>
      factsWordK_word_sound e.run e.members e.copies e.empties e.counts e.decls e.gaps e.cap e.answer req e.decided
        factsBytes w (Entry.admittedWord_decided hw'.symm hw).1 hw written hreadable hfile⟩

/-- THE THEOREM WHERE THE WORD IS `holds`, the case of the one theorem `modelWord_word_sound` for the word `holds`,
for every entry of the table. -/
theorem modelWord_holds_sound (profile req : String) (factsBytes : ByteArray)
    (hword : modelWord profile req factsBytes = some (some "holds")) :
    ∃ e : Entry, entryFor profile req = some e ∧ (profile, e) ∈ entries ∧ req ∈ idsOf e ∧ EntryOk e ∧
      e.run.filter (inOwn e) = e.own ∧ LookupLines e ∧ EmptyLines e ∧ CountLines e ∧
      ∀ written : List Fact, WrittenReadable written → factsBytes = factsFileBytes written →
        (∀ (cap' : Nat) (withheld' : List String),
            checkRunFilledK e.run e.members e.copies e.empties e.counts e.decls e.gaps cap' withheld' written
              (modelRunE e.run e.gaps e.members e.copies e.empties cap' withheld' written) = true) ∧
          (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
              checkRunFilledE e.run e.members e.copies e.empties e.decls gaps' cap' withheld' written
                (modelRunE e.run gaps' e.members e.copies e.empties cap' withheld' written) = true) ∧
          AnswersFor e.answer req (modelRunAtE e.run e.members e.copies e.empties e.gaps e.cap written) "holds" ∧
            (∀ v ∈ e.decided, v ≠ "holds" →
              ¬ AnswersFor e.answer req
                (modelRunAtE e.run e.members e.copies e.empties e.gaps e.cap written) v) := by
  obtain ⟨e, he, hmem, hid, hok, hown, hlook, hemp, hcnt, hall⟩ :=
    modelWord_word_sound profile req factsBytes "holds" hword (by decide)
  refine ⟨e, he, hmem, hid, hok, hown, hlook, hemp, hcnt, fun written hreadable hfile => ?_⟩
  obtain ⟨hK, hE, _, ha, hother⟩ := hall written hreadable hfile
  exact ⟨hK, hE, ha, hother⟩

/-- THE THEOREM WHERE THE WORD IS `fails`, the case of the one theorem `modelWord_word_sound` for the word `fails`
alone (no other disproving word is its case), for every entry of the table (each entry's decided words hold `holds`,
`entries_decided_holds`). -/
theorem modelWord_fails_sound (profile req : String) (factsBytes : ByteArray)
    (hword : modelWord profile req factsBytes = some (some "fails")) :
    ∃ e : Entry, entryFor profile req = some e ∧ (profile, e) ∈ entries ∧ req ∈ idsOf e ∧ EntryOk e ∧
      e.run.filter (inOwn e) = e.own ∧ LookupLines e ∧ EmptyLines e ∧ CountLines e ∧
      ∀ written : List Fact, WrittenReadable written → factsBytes = factsFileBytes written →
        (∀ (cap' : Nat) (withheld' : List String),
            checkRunFilledK e.run e.members e.copies e.empties e.counts e.decls e.gaps cap' withheld' written
              (modelRunE e.run e.gaps e.members e.copies e.empties cap' withheld' written) = true) ∧
          (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
              checkRunFilledE e.run e.members e.copies e.empties e.decls gaps' cap' withheld' written
                (modelRunE e.run gaps' e.members e.copies e.empties cap' withheld' written) = true) ∧
          AnswersFor e.answer req (modelRunAtE e.run e.members e.copies e.empties e.gaps e.cap written) "fails" ∧
            ¬ AnswersFor e.answer req
              (modelRunAtE e.run e.members e.copies e.empties e.gaps e.cap written) "holds" := by
  obtain ⟨e, he, hmem, hid, hok, hown, hlook, hemp, hcnt, hall⟩ :=
    modelWord_word_sound profile req factsBytes "fails" hword (by decide)
  refine ⟨e, he, hmem, hid, hok, hown, hlook, hemp, hcnt, fun written hreadable hfile => ?_⟩
  obtain ⟨hK, hE, _, ha, hother⟩ := hall written hreadable hfile
  exact ⟨hK, hE, ha, hother "holds" (entries_decided_holds _ hmem) (by decide)⟩

/-! ## At an answering entry with no copy: the conclusions as they were -/

/-- At a copyless entry outside search path the admitted decision agrees with the original check and run. -/
theorem modelWord_word_sound_no_copies (profile req : String) (factsBytes : ByteArray) (w : String)
    (hc : ∀ e : Entry, entryFor profile req = some e → e.copies = [])
    (hout : OutsideSearchPath profile req)
    (hword : modelWord profile req factsBytes = some (some w)) (hw : w ≠ "neither") :
    ∃ e : Entry, entryFor profile req = some e ∧ (profile, e) ∈ entries ∧ req ∈ idsOf e ∧ EntryOk e ∧
      e.run.filter (inOwn e) = e.own ∧
      ∀ written : List Fact, WrittenReadable written → factsBytes = factsFileBytes written →
        (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
            checkRunFilled e.run e.members e.decls gaps' cap' withheld' written
              (modelRun e.run gaps' e.members cap' withheld' written) = true) ∧
          w ∈ e.decided ∧ AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) w ∧
            ∀ v ∈ e.decided, v ≠ w → ¬ AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) v := by
  obtain ⟨e, he, hmem, hid, hok, hown, _, _, _, hall⟩ := modelWord_word_sound profile req factsBytes w hword hw
  have hce : e.copies = [] := hc e he
  have hee : e.empties = [] := entryFor_empties_of_no_copies he hce hout
  refine ⟨e, he, hmem, hid, hok, hown, fun written hreadable hfile => ?_⟩
  obtain ⟨_, hcheck, hdec, ha, hother⟩ := hall written hreadable hfile
  rw [hee, hce] at hcheck ha hother
  simp only [checkRunFilledE_nil, checkRunFilledC_nil, modelRunE_nil, modelRunC_nil] at hcheck
  rw [modelRunAtE_nil, modelRunAtC_nil] at ha hother
  exact ⟨hcheck, hdec, ha, hother⟩

/-- THE THEOREM WHERE THE WORD IS `holds`, AT NO COPIES, ITS CONCLUSION AS BEFORE. -/
theorem modelWord_holds_sound_no_copies (profile req : String) (factsBytes : ByteArray)
    (hc : ∀ e : Entry, entryFor profile req = some e → e.copies = [])
    (hout : OutsideSearchPath profile req)
    (hword : modelWord profile req factsBytes = some (some "holds")) :
    ∃ e : Entry, (profile, e) ∈ entries ∧ req ∈ idsOf e ∧ EntryOk e ∧ e.run.filter (inOwn e) = e.own ∧
      ∀ written : List Fact, WrittenReadable written → factsBytes = factsFileBytes written →
        (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
            checkRunFilled e.run e.members e.decls gaps' cap' withheld' written
              (modelRun e.run gaps' e.members cap' withheld' written) = true) ∧
          AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) "holds" ∧
            (∀ v ∈ e.decided, v ≠ "holds" →
              ¬ AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) v) := by
  obtain ⟨e, he, hmem, hid, hok, hown, _, _, _, hall⟩ := modelWord_holds_sound profile req factsBytes hword
  have hce : e.copies = [] := hc e he
  have hee : e.empties = [] := entryFor_empties_of_no_copies he hce hout
  refine ⟨e, hmem, hid, hok, hown, fun written hreadable hfile => ?_⟩
  obtain ⟨_, hcheck, ha, hnot⟩ := hall written hreadable hfile
  rw [hee, hce] at hcheck ha hnot
  simp only [checkRunFilledE_nil, checkRunFilledC_nil, modelRunE_nil, modelRunC_nil] at hcheck
  rw [modelRunAtE_nil, modelRunAtC_nil] at ha hnot
  exact ⟨hcheck, ha, hnot⟩

/-- THE THEOREM WHERE THE WORD IS `fails`, AT NO COPIES, ITS CONCLUSION AS BEFORE. -/
theorem modelWord_fails_sound_no_copies (profile req : String) (factsBytes : ByteArray)
    (hc : ∀ e : Entry, entryFor profile req = some e → e.copies = [])
    (hout : OutsideSearchPath profile req)
    (hword : modelWord profile req factsBytes = some (some "fails")) :
    ∃ e : Entry, (profile, e) ∈ entries ∧ req ∈ idsOf e ∧ EntryOk e ∧ e.run.filter (inOwn e) = e.own ∧
      ∀ written : List Fact, WrittenReadable written → factsBytes = factsFileBytes written →
        (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
            checkRunFilled e.run e.members e.decls gaps' cap' withheld' written
              (modelRun e.run gaps' e.members cap' withheld' written) = true) ∧
          AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) "fails" ∧
            ¬ AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) "holds" := by
  obtain ⟨e, he, hmem, hid, hok, hown, _, _, _, hall⟩ := modelWord_fails_sound profile req factsBytes hword
  have hce : e.copies = [] := hc e he
  have hee : e.empties = [] := entryFor_empties_of_no_copies he hce hout
  refine ⟨e, hmem, hid, hok, hown, fun written hreadable hfile => ?_⟩
  obtain ⟨_, hcheck, ha, hnot⟩ := hall written hreadable hfile
  rw [hee, hce] at hcheck ha hnot
  simp only [checkRunFilledE_nil, checkRunFilledC_nil, modelRunE_nil, modelRunC_nil] at hcheck
  rw [modelRunAtE_nil, modelRunAtC_nil] at ha hnot
  exact ⟨hcheck, ha, hnot⟩

/-- THE ONE THEOREM OF THE TABLE FOR THE ENTRIES THAT CARRY NO COPY: for every profile's word other than
`pg-observed` and every id outside `pg-declared`'s TLS, row-security, and host-access groups (the thirteen entries that
carry no copy, no empty declaration and no count), `modelWord_word_sound`'s conclusion with the check and the run of
profiles/RuleSetCheck.lean and profiles/FactsWord.lean (`checkRunFilled`, `modelRunAt`), discharged by
`entryFor_copies_of_copyless`. -/
theorem modelWord_word_sound_of_copyless_entries (profile req : String) (factsBytes : ByteArray) (w : String)
    (hne : profile ≠ pgObservedWord) (hnt : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredTlsEntry))
    (hnr : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredRlsEntry))
    (hnh : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredHbaEntry))
    (hout : OutsideSearchPath profile req)
    (hword : modelWord profile req factsBytes = some (some w)) (hw : w ≠ "neither") :
    ∃ e : Entry, entryFor profile req = some e ∧ (profile, e) ∈ entries ∧ req ∈ idsOf e ∧ EntryOk e ∧
      e.run.filter (inOwn e) = e.own ∧
      ∀ written : List Fact, WrittenReadable written → factsBytes = factsFileBytes written →
        (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
            checkRunFilled e.run e.members e.decls gaps' cap' withheld' written
              (modelRun e.run gaps' e.members cap' withheld' written) = true) ∧
          w ∈ e.decided ∧ AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) w ∧
            ∀ v ∈ e.decided, v ≠ w → ¬ AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) v :=
  modelWord_word_sound_no_copies profile req factsBytes w
    (fun _ he => entryFor_copies_of_copyless he hne hnt hnr hnh) hout hword hw

/-- THE THEOREM WHERE THE WORD IS `holds`, FOR THE ENTRIES THAT CARRY NO COPY. -/
theorem modelWord_holds_sound_of_copyless_entries (profile req : String) (factsBytes : ByteArray)
    (hne : profile ≠ pgObservedWord) (hnt : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredTlsEntry))
    (hnr : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredRlsEntry))
    (hnh : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredHbaEntry))
    (hout : OutsideSearchPath profile req)
    (hword : modelWord profile req factsBytes = some (some "holds")) :
    ∃ e : Entry, (profile, e) ∈ entries ∧ req ∈ idsOf e ∧ EntryOk e ∧ e.run.filter (inOwn e) = e.own ∧
      ∀ written : List Fact, WrittenReadable written → factsBytes = factsFileBytes written →
        (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
            checkRunFilled e.run e.members e.decls gaps' cap' withheld' written
              (modelRun e.run gaps' e.members cap' withheld' written) = true) ∧
          AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) "holds" ∧
            (∀ v ∈ e.decided, v ≠ "holds" →
              ¬ AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) v) :=
  modelWord_holds_sound_no_copies profile req factsBytes
    (fun _ he => entryFor_copies_of_copyless he hne hnt hnr hnh) hout hword

/-- THE THEOREM WHERE THE WORD IS `fails`, FOR THE ENTRIES THAT CARRY NO COPY. -/
theorem modelWord_fails_sound_of_copyless_entries (profile req : String) (factsBytes : ByteArray)
    (hne : profile ≠ pgObservedWord) (hnt : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredTlsEntry))
    (hnr : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredRlsEntry))
    (hnh : ¬ (profile = pgDeclaredWord ∧ req ∈ idsOf pgDeclaredHbaEntry))
    (hout : OutsideSearchPath profile req)
    (hword : modelWord profile req factsBytes = some (some "fails")) :
    ∃ e : Entry, (profile, e) ∈ entries ∧ req ∈ idsOf e ∧ EntryOk e ∧ e.run.filter (inOwn e) = e.own ∧
      ∀ written : List Fact, WrittenReadable written → factsBytes = factsFileBytes written →
        (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
            checkRunFilled e.run e.members e.decls gaps' cap' withheld' written
              (modelRun e.run gaps' e.members cap' withheld' written) = true) ∧
          AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) "fails" ∧
            ¬ AnswersFor e.answer req (modelRunAt e.run e.members e.gaps e.cap written) "holds" :=
  modelWord_fails_sound_no_copies profile req factsBytes
    (fun _ he => entryFor_copies_of_copyless he hne hnt hnr hnh) hout hword

/-- Every decided SU-1 word still agrees with the specialized evaluator. -/
theorem modelWord_su1 (factsBytes : ByteArray) {w : String}
    (h : modelWord "pg-declared" "SU-1" factsBytes = some (some w)) (hw : w ≠ "neither") :
    PgDeclaredSu1.su1FactsWord factsBytes = some w := by
  have h1 := modelWord_of_entry_no_copies factsBytes entryFor_su1 su1Entry_copies rfl h hw
  have h2 : factsWordAmong su1Entry.run su1Entry.members su1Entry.decls su1Entry.gaps su1Entry.cap su1Entry.answer
      "SU-1" factsBytes su1Entry.decided = PgDeclaredSu1.su1FactsWord factsBytes :=
    (factsWordAmong_pair su1Entry.run su1Entry.members su1Entry.decls su1Entry.gaps su1Entry.cap su1Entry.answer
      "SU-1" factsBytes).trans (PgDeclaredSu1.su1FactsWord_eq_factsWord factsBytes).symm
  exact h2.symm.trans h1

/-- Each entry uses the complete list of the loader profile under which it is dispatched. -/
theorem entries_loader_files : ∀ pe ∈ entries, pe.2.files = GapAdmission.Declarations.forProfile pe.1 := by
  intro pe h
  simp only [entries, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rfl

theorem entries_have_files : ∀ pe ∈ entries, pe.2.files.isEmpty = false := by decide

/-- Admission and coverage statements for the production dispatch and its actual runs. -/
structure RefusalRoad : Prop where
  admission_iff (f : GapAdmission.Files) (d : List Fact) :
    GapAdmission.accept f d = true ↔ ∀ i, GapAdmission.active f d i →
      GapAdmission.Ends (GapAdmission.plain f d) (GapAdmission.link f d) i
  refused_word (p q : String) (b : ByteArray) (e : Entry) (d : List Fact) :
    entryFor p q = some e → WrittenReadable d → b = factsFileBytes d →
    GapAdmission.accept e.files d = false → modelWord p q b = some none
  exact_or_old (e : Entry) (d : List Fact) : GapAdmission.accept e.files d = true →
    e.chosen d = withheldOf e.gaps d ∨ e.composed d (e.chosen d) = e.reference d
  decided_word (p q w : String) (b : ByteArray) (e : Entry) (d : List Fact) :
    entryFor p q = some e → WrittenReadable d → b = factsFileBytes d →
    modelWord p q b = some (some w) → w ∈ e.decided →
    w = wordOfRun e.answer q (d ++ (e.reference d).flatMap Prod.snd) e.decided
  guard_sound (e : Entry) (d : List Fact) :
    GapAdmission.guardOK e.files (e.run.map EachRule.toCRow) = true →
    GapAdmission.accept e.files d = true →
    ∀ g ∈ GapAdmission.gaps e.files d, ¬ GapAdmission.MixedAt (e.run.map EachRule.toCRow) g

theorem refusalRoad : RefusalRoad where
  admission_iff := GapAdmission.admission_iff
  refused_word := by
    intro p q b e d he hr hb ha
    subst b
    rw [modelWord_of_entry _ he, Entry.admittedWord_refused hr ha]
  exact_or_old := by
    intro e d _
    exact Entry.chosen_exact_or_old e d
  decided_word := by
    intro p q w b e d he hr hb hword hmem
    have hne : w ≠ "neither" := fun h => (entries_decided_closed _ (entryFor_mem he).1).2 (h ▸ hmem)
    rw [modelWord_of_entry _ he] at hword
    exact (Entry.admittedWord_decided (Option.some.inj hword) hne).2 d hr hb
  guard_sound := fun e d => GapAdmission.guard_sound _ _ d

/-- With distinct stamped keys, membership and a stamped id suffice for dispatch. Each
earlier entry is skipped by key disjointness without reducing its rules. -/
private theorem firstFor_of_distinct_keys {profile req : String} {e : Entry} (hid : req ∈ idsOf e) :
    ∀ xs : List (String × Entry), (xs.flatMap keysOf).Nodup → (profile, e) ∈ xs →
      firstFor profile req xs = some e := by
  intro xs
  induction xs with
  | nil =>
    intro _ h
    exact absurd h List.not_mem_nil
  | cons p rest ih =>
    intro hd h
    rcases List.mem_cons.mp h with hhead | hrest
    · subst p
      exact firstFor_head ⟨rfl, hid⟩
    · rw [List.flatMap_cons, List.nodup_append] at hd
      have hk : (profile, req) ∈ rest.flatMap keysOf :=
        List.mem_flatMap.mpr ⟨(profile, e), hrest, List.mem_map.mpr ⟨req, hid, rfl⟩⟩
      have hskip : ¬ (p.1 = profile ∧ req ∈ idsOf p.2) := by
        intro hmatch
        have hkey : (p.1, req) ∈ keysOf p := List.mem_map.mpr ⟨req, hmatch.2, rfl⟩
        exact hd.2.2 _ hkey _ hk (congrArg (fun w => (w, req)) hmatch.1)
      exact (firstFor_tail hskip).trans (ih hd.2.1 hrest)

/-- The four search-path keys resolve to the entry whose own folds stamp them, in schedule order. -/
private theorem entryFor_sd_of {req : String} (h : req ∈ ["SD-1", "SD-3", "SD-2", "SD-4"]) :
    entryFor pgDeclaredWord req = some sdEntry := by
  have hid : req ∈ idsOf sdEntry := by
    rw [sdEntry_ids]
    exact h
  apply firstFor_of_distinct_keys hid entries ids_distinct
  unfold entries
  repeat (first | exact List.Mem.head _ | apply List.Mem.tail)

theorem entryFor_sd1 : entryFor pgDeclaredWord "SD-1" = some sdEntry := entryFor_sd_of (by decide)
theorem entryFor_sd3 : entryFor pgDeclaredWord "SD-3" = some sdEntry := entryFor_sd_of (by decide)
theorem entryFor_sd2 : entryFor pgDeclaredWord "SD-2" = some sdEntry := entryFor_sd_of (by decide)
theorem entryFor_sd4 : entryFor pgDeclaredWord "SD-4" = some sdEntry := entryFor_sd_of (by decide)

set_option maxRecDepth 8192 in
/-- The production table exposes 115 distinct profile and requirement pairs. -/
theorem entries_with_flask_key_count : (entries.flatMap keysOf).length = 115 := by
  simp only [entries, keysOf, List.flatMap_cons, List.flatMap_nil, List.append_nil,
    su1Entry_ids, su24Entry_ids, pgLogicalReplicationEntry_ids, pgPhysicalReplicationEntry_ids,
    pgPrivilegesEntry_ids, mysqlConnEntry_ids, httpNosniffEntry_ids, httpCacheStsEntry_ids,
    fastapiEntry_ids, djangoEntry_ids, stdlibHttpEntry_ids, pgObservedBaselineEntry_ids,
    httpFramingCookieEntry_ids, httpStsSyntaxEntry_ids, pgDeclaredTlsEntry_ids, pgDeclaredRlsEntry_ids,
    pgDeclaredHbaEntry_ids, flaskEntry_ids, sdEntry_ids, djangoTokensEntry_ids, expressEntry_ids,
    nextjsEntry_ids,
    djangoRoleGuardEntry_ids,
    djangoSignOutEntry_ids,
    djangoElevationEntry_ids,
    djangoPrincipalReadEntry_ids,
    djangoChainEntry_ids,
    djangoOptionalEntry_ids,
    djangoSecondFactorEntry_ids,
    flaskRoleGuardEntry_ids,
    flaskSecondFactorEntry_ids,
    flaskSignOutEntry_ids,
    flaskElevationEntry_ids,
    flaskBearerTokenEntry_ids,
    flaskPrincipalReadEntry_ids,
    flaskSigningKeyEntry_ids]
  decide

/-- The Flask identity group answers AUTH-1. -/
theorem entryFor_flask_auth1 : entryFor pythonFlaskWord "AUTH-1" = some flaskEntry := by
  have hid : "AUTH-1" ∈ idsOf flaskEntry := by rw [flaskEntry_ids]; decide
  apply firstFor_of_distinct_keys hid entries ids_distinct
  unfold entries
  repeat (first | exact List.Mem.head _ | apply List.Mem.tail)

/-- The two token rules and the Express guard dispatch to their scheduled entries. -/
theorem entryFor_django_token {req : String} (h : req ∈ ["IDENT-7", "IDENT-9"]) :
    entryFor pythonDjangoWord req = some djangoTokensEntry := by
  have hid : req ∈ idsOf djangoTokensEntry := by rw [djangoTokensEntry_ids]; exact h
  apply firstFor_of_distinct_keys hid entries ids_distinct
  unfold entries
  repeat (first | exact List.Mem.head _ | apply List.Mem.tail)

theorem entryFor_express_guard :
    entryFor expressWord "EXPRESS-AUTH-1" = some expressEntry := by
  have hid : "EXPRESS-AUTH-1" ∈ idsOf expressEntry := by rw [expressEntry_ids]; decide
  apply firstFor_of_distinct_keys hid entries ids_distinct
  unfold entries
  repeat (first | exact List.Mem.head _ | apply List.Mem.tail)

theorem entryFor_nextjs_guard :
    entryFor nextjsWord "NEXTJS-AUTH-1" = some nextjsEntry := by
  have hid : "NEXTJS-AUTH-1" ∈ idsOf nextjsEntry := by rw [nextjsEntry_ids]; decide
  apply firstFor_of_distinct_keys hid entries ids_distinct
  unfold entries
  repeat (first | exact List.Mem.head _ | apply List.Mem.tail)

set_option maxRecDepth 8192 in
set_option maxHeartbeats 2000000 in
theorem flaskEntry_guardOK :
    GapAdmission.guardOK flaskEntry.files (flaskEntry.run.map EachRule.toCRow) = true := by decide

theorem flaskEntry_guard_sound (d : List Fact) (h : GapAdmission.accept flaskEntry.files d = true) :
    ∀ g ∈ GapAdmission.gaps flaskEntry.files d, ¬ GapAdmission.MixedAt (flaskEntry.run.map EachRule.toCRow) g :=
  refusalRoad.guard_sound flaskEntry d flaskEntry_guardOK h

end Assure.ModelWord
