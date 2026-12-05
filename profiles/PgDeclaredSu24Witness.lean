import profiles.PgDeclaredSu24WitnessSeenA
import profiles.PgDeclaredSu24WitnessSeenB
import profiles.PgDeclaredSu24WitnessAnswers


/-! A witness that the hypotheses of the three statements of profiles/PgDeclaredSu24.lean, `Statement2`,
`Statement3` and `Statement4`, hold together with an answered run of the joined rows and lookups of the declared
PostgreSQL profile (`joinedRun` and `joinedMembers`, profiles/PgDeclaredSuperuserJoined.lean, the thirty-three rows
in the run's order), once with the word `holds` and once with `fails` for each: two made-up servers, the snapshot of
each, one declaration, and for each snapshot a document of facts, as written and as the rows see it, with a run over
it. It is the counterpart of profiles/PgDeclaredSu1Witness.lean for SU-2, SU-3 and SU-4. It is no proof of the
statements, which are proved (`statement2_joined`, `statement3_joined`, profiles/PgDeclaredSu23Proof.lean;
`statement4_joined`, profiles/PgDeclaredSu4Proof.lean). It shows that their hypotheses hold together of some system
and document with each of the two answers, so that no part of the three holds only for want of a case.

IN ONE SENTENCE: were the six witness theorems false, the hypotheses of SU-2's, SU-3's or SU-4's statement could not
hold together with a run that answers `holds`, or with one that answers `fails`, and that half of the statement
would be true of no system at all.

The made-up system. The declaration is `{"major": 16, "administrators": ["postgres"], "applications": ["app"],
"database_owner": "dbown", "permitted": {"pg_read_server_files": ["app"], "pg_read_all_data": ["app"],
"pg_signal_backend": ["app"], "pg_database_owner": ["app"]}}`, with the declaration's schema word and an id (two
members no maker reads and no term here carries; the input stage reads the schema word); the
sidecar file is `{"server": {"major": 16, "server_version_num": N}}`, where N is the release number of release 16.4
(the major times ten thousand, plus four). Each snapshot holds a collection block of four members: the same release
number N as `collection.server_version_num`, an empty `collection.unreadable_views`, the collecting account
`collection.role` = `collector` and `collection.privileges` = `["pg_read_all_stats"]`. It holds one row of
`databases`, `appdb`, marked current with the owner `dbown`, and nineteen rows of `roles`: `postgres` (`rolsuper` true,
`bootstrap` true), `app`, `dbown`, `bob` and `collector` (both false), and the fourteen names of the pinned list at
major 16 (kernel/profiles/pg-declared/ROSTER.json; both false). The maker reads the collection block `complete`
(kernel/src/pd/su_case.rs, `collection`), by each of its tests: the snapshot holds `collection` as an object; its
`role` is a text of the identifier form, not `PUBLIC`, not beginning with `pg_`, and a name of the role list; and its
`privileges` is a list of texts, none twice, each a name of the pinned list at major 16. That word asks nothing of
the membership rows; the maker's `collected` does: it is true of a role and a target only where the role is that
account, the target is one of the block's privileges and of the four read-only collection roles, and the pair is a
row of the membership list. The first snapshot's
`memberships` (the view `pg_auth_members`) holds eight rows: `app` is a member of `pg_read_server_files` (a
server-file role, SU-2), of `pg_read_all_data` (an all-data role, SU-3), of `pg_signal_backend` (another pinned
role, SU-4's first part) and of `dbown` (the database's owner, SU-4's second part), each named in the declaration's
`permitted` list for that role; the three stock rows of major 16 make `pg_monitor` a member of
`pg_read_all_settings`, `pg_read_all_stats` and `pg_stat_scan_tables` (SU-4's limit (a)); and `collector` is a member
of `pg_read_all_stats`, a membership no `permitted` list names (the declaration has no key for that role) and that
SU-4's limit (b) exempts: the row is the account's, and the block lists the role, one of the four read-only
collection roles. `bob` and `postgres` are members of nothing. The second snapshot holds four more rows, which make
`bob` a member of the same four roles as `app`; each of the four `permitted` lists exists and does not name `bob`.
Each server (`srvA`, `srvB`) is made up to be one its snapshot was collected from: its membership catalog holds the
snapshot's rows and no other, and its current database's owner is `dbown`.

The documents and the runs. Each document is written by hand to be the one the makers (kernel/src/pd) would write
for the declaration, the sidecar file and its snapshot; NO MAKER IS RUN HERE. Each fact is written as the driver
writes a maker's (kernel/src/trunk/driver.rs): known, with no reason, certificate or evidence, its producer its
maker's module, its id its kind and the sha256 of its identity operands' values as one JSON list
(kernel/src/json.rs, `ordered`). The facts stand in the order of making (kernel/src/pd/mod.rs, `STEPS`). The
document holds the facts of every maker the driver calls for these inputs under the table the profile is laid with
(tools/profile_folder.py, `lay`: the lines of kernel/src/trunk/BUILT-MAKERS.json whose kind is declared by a kind
file that the profile's HEAD.json marks `cut`). The driver calls a step only where a line of that table names the
step's module as a maker
(kernel/src/trunk/driver.rs); other makers
of kernel/src/pd, among them those of `pd.sd_role` and `pd.sd_membership`, would write for such a snapshot under a
table that names them, and no fact of theirs is here. The facts here are the first group's facts in the manner of
the first witness (the declared names, the release, a fact of `pd.role` and of `pd.b67p_m7_role` for each of the
nineteen names, the fourteen names of the roster, the declared names' entries and the role list's word), the one
fact of `pd.collector`, which no joined row reads, and the facts of `pd.su_case` (kernel/src/pd/su_case.rs), one for
each name of the role list with each name of the pinned list at major 16, 266 facts, each with the seventeen
operands the maker writes. The words of a fact of `pd.su_case` are written by small functions of this file
(`reachWord`, `permWord`, `stockOf`, `collectedOf`, `ownerReach`) that read, for these snapshots and this
declaration, the maker's own tests: the membership list reads `complete` (every end a listed role, none
`pg_database_owner`, no cycle, within the reader's bound; a pair on two rows would be read as one pair, and neither
list holds one), the collection block `complete`, so that `collected` is true of the
one fact whose role is `collector` and whose target is `pg_read_all_stats` and false of every other, the declared
owner a listed role and the current database's owner the same. The maker's `reach` reads the roles reached by one or
more rows; no row of either list continues another (no row's role is the member of a row: the account's row
continues none and is continued by none), so those roles are the roles of the member's own rows, which is what
`reachWord` reads (`reaches_row`). As the rows see it, each asker of a member lookup carries, after its own values,
the fill the read writes (kernel/src/eval/lookup.rs, `member`); no fact of `pd.su_case` asks one. Each run is the
document as written, then the answers the composition of the joined rows, with an empty list of withheld kinds,
appends to the document as the rows see it: by its definition here it has the shape `RunIs` (profiles/RuleSet.lean)
says the evaluator's run has, and no run of the evaluator is read.

What is shown. For each server, its snapshot, the declaration and its document: the collector's steps
(`CollectedMembers`, and `CollectedOwner` for SU-4), the facts true of the snapshot and the declaration
(`FactsTrue`, all three parts, the cover clause included), the document's condition under the joined rows and
lookups (`DocumentCondition`), and the run being the composition's (`RunIs`); and the run answers SU-2, SU-3 and
SU-4 each `holds` over the first document and each `fails` over the second. `witness2_holds` to `witness4_fails`
are each statement's hypotheses with its answer. Of the first system the witness exercises a permitted member of a
server-file role, of an all-data role, of another pinned role and of the database's owner, SU-4's stock limit (a),
its collection limit (b), and roles that are members of nothing. Limit (b) is met, not passed over: the clause of
`CaseSays` on a `collected` of true is met by the fact of `collector` and `pg_read_all_stats`, whose word is true,
and that fact's `reach` is `member` while its `permitted` is `no_key`. `witness_sentences`: the proved statements,
taken at the six, give the three sentences true of the first server and the three witnesses of a `fails` of the
second (SU-4's as its statement gives it: one of its two parts is broken, and the theorem does not say which);
`witness_denied`, the three sentences false of the second.

How each part is shown. The collector's steps hold since the lists are one list and the owners one name. `FactsTrue`
is shown of any list of rows no row of which continues another, every end of which is a listed role, and which holds
the account's row for each privilege of the block (`facts_true`), each word read off the fact as it stands; the three
conditions on a list are decided. The document's condition is decided by the kernel (`decide +kernel`). That the
document the rows see is the written one with fills is decided by the kernel over the first group's facts alone
(`seen_first`); the facts of `pd.su_case` are the same in the written document and in the one the rows see, a list of
facts is seen as itself, and two seen documents joined are a seen document (`seen_self`, `seen_append`). The run's
answers are shown in four steps, so that each of the kernel's decisions stays small: one decision over a whole run,
with the operator's grouping of the 266 facts of `pd.su_case` in it, is more than the tree's Lean gate allows a file.
First, the kernel does not reduce `String.toInt?`, which reads the bound of a `cmp` line (grammar/Ops.lean,
`Predicate.bound?`). Three joined rows hold `cmp` lines, the first group's release row and its rows on an empty and
on a long name. Over the first group's facts alone, each of the three answers as the last line of its table alone
would (`release_first`, `empty_first`, `long_first`, by `decide_cbv`, the tactic profiles/PgDeclaredSu1Witness.lean
describes, whose proof the kernel checks as any proof; it shows nothing else here), and over a document of this form
each answers as over those facts, since the facts of `pd.su_case` are of no kind they read (`answers_first`); so the
joined composition is the composition with those three rows cut to that line (`compose_joined_cut`,
`compose_cut_of`). Second, for each requirement the answers its obligation row reads are written out, each row over
the facts it reads (`su2Form`, `su3Form`, `su4Form`), and each fact of such a form is proved a fact of the run
(`su2_in_run`, `su3_in_run`, `su4_in_run`), through a general theorem on the facts of one kind in a composition,
found without building the run (`kindRun_reverse`; `kindRun_eq` says it with the rows in the run's order).
Third, no two facts of `pd.su_case` of a document of this form read
the same role and target, so each of the four case rows answers one answer a fact (`answers_alone`, `case_alone`):
the operator's grouping is proved to be one group a fact and is not run. Fourth, each answer is decided by the kernel
over its written-out form with the case rows' answers so taken (`decide +kernel`: `form2A` to `form4B`, six
decisions), and an answer found in a form is the run's (`answers_of_form`). No native evaluation is used in these
files.

THE PARTS: the witness stands in eight files. This one imports profiles/PgDeclaredSu24WitnessSeenA.lean,
profiles/PgDeclaredSu24WitnessSeenB.lean and profiles/PgDeclaredSu24WitnessAnswers.lean. Each of the two seen files
imports profiles/PgDeclaredSu24WitnessFacts.lean and profiles/PgDeclaredSu24WitnessSeen.lean; the answers file
imports profiles/PgDeclaredSu24WitnessAlone.lean and profiles/PgDeclaredSu24WitnessRun.lean; and each of those three,
the seen-lemmas file, the alone file and the run file, imports profiles/PgDeclaredSu24WitnessFacts.lean alone of the
witness's files. The facts file holds the systems, the documents, the runs, the facts being true, the collector's
steps, the documents' conditions and the cut composition; the seen-lemmas file, what both documents' seen proofs
share; the two seen files, of the first and of the second document, the document the rows see and `RunIs`; the alone
file, that a row's answers over facts of distinct keys are one answer a fact, and that the four case rows answer so
over the facts of `pd.su_case`; the run file, each requirement's written-out form and that its facts are the run's;
the answers file, the three decisions over the first document's forms and the answers over the first document; and
this file, the three decisions over the second document's forms, the answers over the second document, the six
witnesses and the proved statements taken at them.

NOT ESTABLISHED HERE:
- which kinds the table handed with the profile names, and so which makers the driver calls: no line here reads that
  table; a run of the kernel over the JSON inputs, made outside this file, is what shows a document whole;
- that the makers write these documents for these inputs: the documents are written by hand, and the words of a fact
  of `pd.su_case` by functions written here for these snapshots (`reachWord` reads one row deep, which is the
  maker's reach only where no row continues another, as here);
- the maker's reading of a snapshot: the snapshots are given here as records of the statement file (`Snapshot`) and
  in prose, never as the JSON the maker reads, so no reading of that JSON is applied in this file; the JSON inputs
  are returned beside this file, for a run of the kernel that this file does not make;
- the ids of the facts: each sha256 was computed outside this file, and no line here computes one;
- a run with a withheld kind: each run takes an empty list of withheld kinds, and the documents hold no gap;
- a membership through another role: in neither list does any row continue another, so the witness shows nothing of
  a role that is a member of a target through a third role;
- that a real server holds these rows, or that a collecting program's snapshot of one is this snapshot;
- `RunIs` of the evaluator: the run here is the composition by definition;
- anything of a word other than `holds` and `fails`, or of a major other than 16. -/

namespace Assure.PgDeclaredSu24.Witness

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSu24 Assure.PgDeclaredSuperuserJoined
  Assure.PgDeclaredSuperuserCut

/-- SU-2's written-out form over the second system's membership rows holds the answer `fails`. -/
theorem form2B : Answers "SU-2" (su2Form rowsB) "fails" := by
  unfold su2Form Answers
  rw [(case_alone rowsB).1]
  decide +kernel

/-- SU-3's written-out form over the second system's membership rows holds the answer `fails`. -/
theorem form3B : Answers "SU-3" (su3Form rowsB) "fails" := by
  unfold su3Form Answers
  rw [(case_alone rowsB).2.1]
  decide +kernel

/-- SU-4's written-out form over the second system's membership rows holds the answer `fails`. -/
theorem form4B : Answers "SU-4" (su4Form rowsB) "fails" := by
  unfold su4Form Answers
  rw [(case_alone rowsB).2.2.1, (case_alone rowsB).2.2.2]
  decide +kernel

/-- The run over the second document answers SU-2, SU-3 and SU-4 each `fails`. -/
theorem answersB : Answers "SU-2" runB "fails" ∧ Answers "SU-3" runB "fails" ∧ Answers "SU-4" runB "fails" := by
  unfold runB docB
  exact ⟨answers_of_form (su2_in_run rowsB writtenB) form2B, answers_of_form (su3_in_run rowsB writtenB) form3B,
    answers_of_form (su4_in_run rowsB writtenB) form4B⟩

/-! ## The six witnesses -/

/-- THE WITNESS OF `holds` FOR SU-2: of the first server, the first snapshot, the declaration and the first
document, the four hypotheses of `Statement2` hold together under the joined rows and lookups, and the run answers
SU-2 `holds`. -/
theorem witness2_holds : CollectedMembers srvA snapA ∧ FactsTrue snapA decl docA ∧
    DocumentCondition joinedRun joinedMembers docA ∧ RunIs joinedRun docA runA ∧ Answers "SU-2" runA "holds" :=
  ⟨membersA, factsA, conditionA, runIsA, answersA.1⟩

/-- THE WITNESS OF `fails` FOR SU-2: of the second server, the second snapshot, the declaration and the second
document, the four hypotheses of `Statement2` hold together, and the run answers SU-2 `fails`. -/
theorem witness2_fails : CollectedMembers srvB snapB ∧ FactsTrue snapB decl docB ∧
    DocumentCondition joinedRun joinedMembers docB ∧ RunIs joinedRun docB runB ∧ Answers "SU-2" runB "fails" :=
  ⟨membersB, factsB, conditionB, runIsB, answersB.1⟩

/-- THE WITNESS OF `holds` FOR SU-3: of the first server, the first snapshot, the declaration and the first
document, the four hypotheses of `Statement3` hold together, and the run answers SU-3 `holds`. -/
theorem witness3_holds : CollectedMembers srvA snapA ∧ FactsTrue snapA decl docA ∧
    DocumentCondition joinedRun joinedMembers docA ∧ RunIs joinedRun docA runA ∧ Answers "SU-3" runA "holds" :=
  ⟨membersA, factsA, conditionA, runIsA, answersA.2.1⟩

/-- THE WITNESS OF `fails` FOR SU-3: of the second server, the second snapshot, the declaration and the second
document, the four hypotheses of `Statement3` hold together, and the run answers SU-3 `fails`. -/
theorem witness3_fails : CollectedMembers srvB snapB ∧ FactsTrue snapB decl docB ∧
    DocumentCondition joinedRun joinedMembers docB ∧ RunIs joinedRun docB runB ∧ Answers "SU-3" runB "fails" :=
  ⟨membersB, factsB, conditionB, runIsB, answersB.2.1⟩

/-- THE WITNESS OF `holds` FOR SU-4: of the first server, the first snapshot, the declaration and the first
document, the five hypotheses of `Statement4` hold together, and the run answers SU-4 `holds`. -/
theorem witness4_holds : CollectedMembers srvA snapA ∧ CollectedOwner srvA snapA ∧ FactsTrue snapA decl docA ∧
    DocumentCondition joinedRun joinedMembers docA ∧ RunIs joinedRun docA runA ∧ Answers "SU-4" runA "holds" :=
  ⟨membersA, ownerA, factsA, conditionA, runIsA, answersA.2.2⟩

/-- THE WITNESS OF `fails` FOR SU-4: of the second server, the second snapshot, the declaration and the second
document, the five hypotheses of `Statement4` hold together, and the run answers SU-4 `fails`. -/
theorem witness4_fails : CollectedMembers srvB snapB ∧ CollectedOwner srvB snapB ∧ FactsTrue snapB decl docB ∧
    DocumentCondition joinedRun joinedMembers docB ∧ RunIs joinedRun docB runB ∧ Answers "SU-4" runB "fails" :=
  ⟨membersB, ownerB, factsB, conditionB, runIsB, answersB.2.2⟩

/-! ## The proved statements, taken at the witnesses -/

/-- THE PROVED STATEMENTS, TAKEN AT THE SIX WITNESSES: by `statement2_joined`, `statement3_joined` and
`statement4_joined`, the three sentences are true of the first server, and the three witnesses of a `fails` stand of
the second, with nothing read from the servers but the statements' hypotheses. -/
theorem witness_sentences : TargetsStored serverFiles srvA decl ∧ TargetsStored allData srvA decl ∧
    Su4Stored srvA snapA decl ∧ TargetsBroken serverFiles srvB decl ∧ TargetsBroken allData srvB decl ∧
    Su4Broken srvB snapB decl :=
  ⟨(Assure.PgDeclaredSu23Proof.statement2_joined srvA snapA decl docA runA membersA factsA conditionA runIsA).1
      witness2_holds.2.2.2.2,
    (Assure.PgDeclaredSu23Proof.statement3_joined srvA snapA decl docA runA membersA factsA conditionA runIsA).1
      witness3_holds.2.2.2.2,
    (Assure.PgDeclaredSu4Proof.statement4_joined srvA snapA decl docA runA membersA ownerA factsA conditionA
      runIsA).1 witness4_holds.2.2.2.2.2,
    (Assure.PgDeclaredSu23Proof.statement2_joined srvB snapB decl docB runB membersB factsB conditionB runIsB).2
      witness2_fails.2.2.2.2,
    (Assure.PgDeclaredSu23Proof.statement3_joined srvB snapB decl docB runB membersB factsB conditionB runIsB).2
      witness3_fails.2.2.2.2,
    (Assure.PgDeclaredSu4Proof.statement4_joined srvB snapB decl docB runB membersB ownerB factsB conditionB
      runIsB).2 witness4_fails.2.2.2.2.2⟩

/-- The three sentences are false of the second server: each witness of a `fails` denies its sentence. -/
theorem witness_denied : ¬ TargetsStored serverFiles srvB decl ∧ ¬ TargetsStored allData srvB decl ∧
    ¬ Su4Stored srvB snapB decl :=
  ⟨targetsBroken_not_stored witness_sentences.2.2.2.1, targetsBroken_not_stored witness_sentences.2.2.2.2.1,
    su4Broken_not_stored witness_sentences.2.2.2.2.2⟩

end Assure.PgDeclaredSu24.Witness
