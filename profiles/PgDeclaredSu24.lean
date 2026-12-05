import profiles.RuleSet

/-! The statements of three requirements of declared PostgreSQL, SU-2, SU-3 and SU-4, over a rule set of the
fourteenth operator as the operator model reads it (grammar/OpsEach.lean, `decideEach`) and as profiles/RuleSet.lean
composes its rows. They stand beside the first profile's statement (profiles/PgDeclaredSu1.lean) and are made in its
manner: what a system is, the sentence as a proposition of it, what a fact of the group's kind says, and the
statement. Each statement is a proposition of a rule set in the model's own types, so it stands before a served rule
file is written as a term; nothing here is a theorem of such a file.

THE THREE SENTENCES are of the membership catalog's rows. A role is a member of another, directly or through other
roles, where one or more rows lead from it to the other (`Reaches`). A row is read as it stands, whatever its
options, and no role is counted as a member of itself. Where the declaration gives no `permitted` list for a role,
nobody is permitted for it.

SU-2. HOLDS: every role that is a member, directly or through other roles, of `pg_read_server_files`,
`pg_write_server_files` or `pg_execute_server_program` is named in the declaration's `permitted` list for that role
(`TargetsStored serverFiles`). FAILS: some role is such a member of one of the three, and the declaration's
`permitted` list for that role exists and does not name it (`TargetsBroken serverFiles`: the role, the target and
the list).

SU-3. HOLDS: every role that is a member, directly or through other roles, of `pg_read_all_data` or
`pg_write_all_data` is named in the declaration's `permitted` list for that role (`TargetsStored allData`). FAILS:
some role is such a member of one of the two, and the declaration's `permitted` list for that role exists and does
not name it (`TargetsBroken allData`).

SU-4. HOLDS: two things are true (`Su4Stored`). First (`OtherStored`): every role that is a member, directly or
through other roles, of another built-in role of THE PINNED LIST AT THE MAJOR IN FORCE (the list less the five roles
above and less `pg_database_owner`) is named in the declaration's `permitted` list for that role. Two memberships
are not counted: (a) at each of the five majors, the row that makes `pg_monitor` a member of
`pg_read_all_settings`, `pg_read_all_stats` or `pg_stat_scan_tables` (`StockLimit`); (b) the row that makes the
account the snapshot's collection block names a member of one of `pg_read_all_settings`, `pg_read_all_stats`,
`pg_stat_scan_tables` and `pg_monitor` that the block lists (`CollectionLimit`). Second (`OwnerStored`): every role,
other than the owner of the current database, that is a member, directly or through other roles, of that owner is
named in the declaration's `permitted` list for `pg_database_owner`; the owner's own place is not counted. FAILS
(`Su4Broken`): some role is such a member of such a built-in role, that role's `permitted` list exists and does not
name it, and neither (a) nor (b) covers the membership; or some role other than the owner is a member of the owner,
and the `permitted` list for `pg_database_owner` exists and does not name it.

WHAT WOULD BE FALSE IN THE WORLD:
- were `Statement2` false of a rule set, a run of it would answer SU-2 `holds` while some role is a member of a
  server-file role that the declaration's list for that role does not name, or would answer `fails` with no role,
  target and list to show for it;
- were `Statement3` false, a run would answer SU-3 `holds` while some role is a member of `pg_read_all_data` or
  `pg_write_all_data` that the declaration's list does not name, or `fails` with no role, target and list to show;
- were `Statement4` false, a run would answer SU-4 `holds` while a membership outside the two limits, in another
  built-in role of the pinned list or in the database's owner, goes unnamed by the declaration's list, or `fails`
  with no such membership to show.

THE HYPOTHESES are named and closed:
- `CollectedMembers`, and for SU-4 `CollectedOwner`: the collector's step. The snapshot's membership rows are the
  server's, both ways, and the owner it shows for the current database is the server's. They are the snapshot's
  condition and no premise of the ledger. No hypothesis says that the snapshot's role list is the server's;
- `FactsTrue`: every known fact of `pd.su_case` says what its maker's sentence says of the snapshot and the
  declaration, in three parts: `CaseSays`, `EndsSays` and `ClosureSays`. None speaks of the server;
- `DocumentCondition` (profiles/RuleSet.lean): the condition on the document, a refusal of the evaluator's own read;
- `RunIs` (profiles/RuleSet.lean): the evaluator's run of the rule set is the composition of its rows over the
  document. NOT PROVED. It is of the rows in the order the run takes them, and the rows of these requirements read
  kinds that rows of the first profile's group emit, so it is of a list that holds those rows too.
The fill of a member lookup is no hypothesis here. Rows these requirements read do ask lookups (the first
group's kinds `pd.b67p_m7_role` and `pd.b67p_m7_dname` are askers of its member lookups), and `RunIs` takes the
run at whatever fills the lookups are given, so each statement holds at every fill.

THE MAJOR IN FORCE. The field `major` of the declaration record is the major the run takes, as one of the ten words the
makers write: the declared major where the declaration states one; where it states none, the major the server reported:
the release number the sidecar and the snapshot's collection block carry, where one of the two is held and the other is
not sent, or both are held and the same, over ten thousand, its fraction dropped; and the word `absent` where neither is
held, where the two differ, or where one is held and the other is sent but not held. The rule is the maker's
(kernel/src/pd/mod.rs, `major_word`) and stands under `FactsTrue` with the maker's other tests: NO THEOREM HERE STATES
IT, and nothing in Lean says where a record's `major` comes from. Where a major is declared and the server reported
another, the major in force is the declared one and the facts are made at it; the release rows hold the two apart (the
premise row `premrelease` answers `representation` where the major written is not the release's), and no line then
answers holds or fails, each requirement's fold reading that word before both: that is the rules', and no theorem here
says it. The maker's cases of the major, the rows of ci/spec/kernel_pd_major, pin each such run's outputs, its claims
among them, by their sums: they are tests of the code, and no theorem here says them.

WHICH HYPOTHESES CARRY PART OF A SENTENCE:
- `ClosureSays` carries "directly or through other roles": the statement takes the fact's word for the closure and
  does not show that the maker computes it;
- the last clause of `CaseSays` together with `EndsSays` carries "every role": the first gives a fact for every
  name of the snapshot's role list with every name of the pinned list, and the second that every end of a membership
  row is a name of that role list, so that a role that is a member, being the member of a row, has its facts;
- `CollectedMembers` carries "of the server" for the rows, and `CollectedOwner` for the owner; without them each
  statement is of the snapshot;
- `roster` carries SU-4's list of targets, and that is the sentence: the theorem is of the pinned list at the
  major in force. For SU-2 and SU-3 it carries nothing, their five roles being names of the list at each of the five
  majors (`serverFiles_on_roster`, `allData_on_roster`);
- `Snapshot.collection` puts the sender's word into SU-4's sentence: limit (b) is of the account the block names.

NOT ESTABLISHED HERE:
- that a rule set meets a statement: that is a proof over a term of the rule files, beside this file;
- `RunIs`, and that the read refuses a document that fails `DocumentCondition` (profiles/RuleSet.lean names the work
  of each);
- `FactsTrue`: that the maker writes what the three parts say. The work that would establish it is a model of the
  maker (kernel/src/pd/su_case.rs) with its tie; none is here;
- that a fact stands for every role of the snapshot's list (the last clause of `CaseSays`): the maker writes them
  all wherever it reads the membership list `complete`, and may write fewer where a list is over its bounds; of a
  document with fewer the statements say nothing. That such a document is answered neither holds nor fails rests on
  a theorem beside this file, on the maker writing one `edges_read` word on every case fact, and for the word
  `dbo_end` on a reading of the tables: the comment above `CaseSays` says which is which;
- `CollectedMembers` and `CollectedOwner`: they are of the collecting program and of a customer's run of it;
- that `serverFiles`, `allData`, `collectionRoles`, `dbo`, `stockPairs`, `majors` and the five lists `roster` chooses
  among are the maker's constants and the pinned list: a gate (ci/tools/vocab_agree.py, the row kind `constants`)
  holds the text of each to the text its owner keeps, and nothing is compiled on either side; `roster` is proved to
  give each major's word its list (`roster_14` to `roster_18`, `roster_other`). That the maker's code uses the
  constant read, at the tests the facts' sentences speak of, is not held by that gate: it stays under `FactsTrue`;
- that the pinned list names every built-in role of a server at a release, and that the major in force is the
  server's (the release the server reported to the collector, or the declared major where one is declared): the
  step from the pinned list at the major in force to the server's built-in roles is not this theorem's. It is
  carried by the premises a claim's line names and by the release rule;
- that a member can act with a role's rights: the options of a membership row are not read;
- anything of a word other than `holds` and `fails`. -/

namespace Assure.PgDeclaredSu24

open Assure.Vocab Assure.Ops Assure.RuleSet

/-! ## The system -/

/-- A server, as far as these requirements read it. `members` is the membership catalog's rows, each as the pair of
a member's name and the name of the role it is a member of; a pair that stands on two rows is one pair of the list.
`owner` is the name of the role that owns the database the snapshot was taken in; SU-4's second part alone reads
it. -/
structure Server where
  members : List (String × String)
  owner : Option String

/-- The snapshot, as far as these requirements read it. `roles` is the names of its `roles` list. `members` is the
rows of its `memberships` list that read a member and a role, each as that pair. `owner` is the `owner` of the one
row of its `databases` list that is marked current, where that row's owner is a text. `collection` is the collection
block's `role` with the texts of its `privileges`, where the maker reads the block `complete`, and none where the
snapshot holds no such block or the maker reads it `not_complete` (kernel/src/pd/su_case.rs, `collection`). -/
structure Snapshot where
  roles : List String
  members : List (String × String)
  owner : Option String
  collection : Option (String × List String)

/-- The declaration, as far as these requirements read it: the major in force as one of the ten words the makers
write (kernel/src/pd/mod.rs, `major_word`: the declared major where the declaration states one, the server's
reported major where it states none; THE MAJOR IN FORCE above); its `permitted` map, which gives for a role's name
the list of texts under that key where the map holds the key with a list of texts, and none otherwise; and its
`database_owner` where that is a text. -/
structure Declaration where
  major : String
  permitted : String → Option (List String)
  owner : Option String

/-! ## The maker's constants and the pinned list, copied by hand -/

/-- The three server-file and server-program roles (kernel/src/pd/su_case.rs, `SERVER_FILES`): the targets of
SU-2. -/
def serverFiles : List String :=
  ["pg_read_server_files", "pg_write_server_files", "pg_execute_server_program"]

/-- The two read-all and write-all roles (kernel/src/pd/su_case.rs, `ALL_DATA`): the targets of SU-3. -/
def allData : List String :=
  ["pg_read_all_data", "pg_write_all_data"]

/-- The four read-only collection roles (kernel/src/pd/su_case.rs, `COLLECTION_ROLES`). -/
def collectionRoles : List String :=
  ["pg_read_all_settings", "pg_read_all_stats", "pg_stat_scan_tables", "pg_monitor"]

/-- The role every database's owner is a member of with no row (kernel/src/pd/su_case.rs, `DBO`). -/
def dbo : String :=
  "pg_database_owner"

/-- The five words of the majors the makers read. -/
def majors : List String :=
  ["14", "15", "16", "17", "18"]

/-- The stock memberships among built-in roles pinned for a major, each as the major's word, the member and the
role (kernel/src/pd/su_case.rs, `STOCK`): the same three for each of the five majors. -/
def stockPairs : List (String × String × String) :=
  [("14", "pg_monitor", "pg_read_all_settings"), ("14", "pg_monitor", "pg_read_all_stats"),
   ("14", "pg_monitor", "pg_stat_scan_tables"), ("15", "pg_monitor", "pg_read_all_settings"),
   ("15", "pg_monitor", "pg_read_all_stats"), ("15", "pg_monitor", "pg_stat_scan_tables"),
   ("16", "pg_monitor", "pg_read_all_settings"), ("16", "pg_monitor", "pg_read_all_stats"),
   ("16", "pg_monitor", "pg_stat_scan_tables"), ("17", "pg_monitor", "pg_read_all_settings"),
   ("17", "pg_monitor", "pg_read_all_stats"), ("17", "pg_monitor", "pg_stat_scan_tables"),
   ("18", "pg_monitor", "pg_read_all_settings"), ("18", "pg_monitor", "pg_read_all_stats"),
   ("18", "pg_monitor", "pg_stat_scan_tables")]

/-- The pinned list of built-in role names at major 14 (kernel/profiles/pg-declared/ROSTER.json, `majors`). -/
def roster14 : List String :=
  ["pg_database_owner", "pg_execute_server_program", "pg_monitor", "pg_read_all_data", "pg_read_all_settings",
   "pg_read_all_stats", "pg_read_server_files", "pg_signal_backend", "pg_stat_scan_tables", "pg_write_all_data",
   "pg_write_server_files"]

/-- The pinned list of built-in role names at major 15. -/
def roster15 : List String :=
  ["pg_checkpoint", "pg_database_owner", "pg_execute_server_program", "pg_monitor", "pg_read_all_data",
   "pg_read_all_settings", "pg_read_all_stats", "pg_read_server_files", "pg_signal_backend", "pg_stat_scan_tables",
   "pg_write_all_data", "pg_write_server_files"]

/-- The pinned list of built-in role names at major 16. -/
def roster16 : List String :=
  ["pg_checkpoint", "pg_create_subscription", "pg_database_owner", "pg_execute_server_program", "pg_monitor",
   "pg_read_all_data", "pg_read_all_settings", "pg_read_all_stats", "pg_read_server_files", "pg_signal_backend",
   "pg_stat_scan_tables", "pg_use_reserved_connections", "pg_write_all_data", "pg_write_server_files"]

/-- The pinned list of built-in role names at major 17. -/
def roster17 : List String :=
  ["pg_checkpoint", "pg_create_subscription", "pg_database_owner", "pg_execute_server_program", "pg_maintain",
   "pg_monitor", "pg_read_all_data", "pg_read_all_settings", "pg_read_all_stats", "pg_read_server_files",
   "pg_signal_backend", "pg_stat_scan_tables", "pg_use_reserved_connections", "pg_write_all_data",
   "pg_write_server_files"]

/-- The pinned list of built-in role names at major 18. -/
def roster18 : List String :=
  ["pg_checkpoint", "pg_create_subscription", "pg_database_owner", "pg_execute_server_program", "pg_maintain",
   "pg_monitor", "pg_read_all_data", "pg_read_all_settings", "pg_read_all_stats", "pg_read_server_files",
   "pg_signal_autovacuum_worker", "pg_signal_backend", "pg_stat_scan_tables", "pg_use_reserved_connections",
   "pg_write_all_data", "pg_write_server_files"]

/-- THE PINNED LIST AT A MAJOR'S WORD: the list of built-in role names for each of the five majors, and the empty
list for any other word. It is the list SU-4's sentence is of. -/
def roster (m : String) : List String :=
  if m = "14" then roster14 else if m = "15" then roster15 else if m = "16" then roster16
  else if m = "17" then roster17 else if m = "18" then roster18 else []

/-- The pinned list at the word of major 14 is the list `roster14`. -/
theorem roster_14 : roster "14" = roster14 := by
  decide

/-- The pinned list at the word of major 15 is the list `roster15`. -/
theorem roster_15 : roster "15" = roster15 := by
  decide

/-- The pinned list at the word of major 16 is the list `roster16`. -/
theorem roster_16 : roster "16" = roster16 := by
  decide

/-- The pinned list at the word of major 17 is the list `roster17`. -/
theorem roster_17 : roster "17" = roster17 := by
  decide

/-- The pinned list at the word of major 18 is the list `roster18`. -/
theorem roster_18 : roster "18" = roster18 := by
  decide

/-- The pinned list at any word that is not one of the five majors' words is empty. -/
theorem roster_other (m : String) (h : m ∉ majors) : roster m = [] := by
  simp only [majors, List.mem_cons, List.not_mem_nil, not_or] at h
  obtain ⟨h14, h15, h16, h17, h18, -⟩ := h
  simp [roster, h14, h15, h16, h17, h18]

/-- The class word the maker writes for a target, by the maker's own order of tests (kernel/src/pd/su_case.rs,
`make`): a server-file role, a read-all or write-all role, the owner's role, and `other` for every other name. -/
def classOf (t : String) : String :=
  if t ∈ serverFiles then "server_files" else if t ∈ allData then "all_data"
  else if t = dbo then "database_owner" else "other"

/-! ## Membership, direct or through other roles -/

/-- `b` is reached from `a` by one or more rows of a list of pairs: `a` is a member of `b`, directly or through
other roles. A pair is read as a membership whatever its row's options, and a pair on two rows is one pair. -/
inductive Reaches (es : List (String × String)) : String → String → Prop where
  /-- One row leads from `a` to `b`. -/
  | row {a b : String} : (a, b) ∈ es → Reaches es a b
  /-- `b` is reached from `a`, and one more row leads from `b` to `c`. -/
  | step {a b c : String} : Reaches es a b → (b, c) ∈ es → Reaches es a c

/-- A reach by the rows of one list is a reach by the rows of any list that holds them. -/
theorem Reaches.mono {es es' : List (String × String)} (hsub : ∀ p : String × String, p ∈ es → p ∈ es')
    {a b : String} (h : Reaches es a b) : Reaches es' a b := by
  induction h with
  | row hab => exact Reaches.row (hsub _ hab)
  | step _ hbc ih => exact Reaches.step ih (hsub _ hbc)

/-- A role that reaches another is the member of a row: its first step is a row of the list. -/
theorem Reaches.head {es : List (String × String)} {a b : String} (h : Reaches es a b) :
    ∃ c : String, (a, c) ∈ es := by
  induction h with
  | row hab => exact ⟨_, hab⟩
  | step _ _ ih => exact ih

/-! ## The permitted list and the two limits -/

/-- The declaration permits a role for a target: its `permitted` list for the target exists and names the role.
Where the declaration gives no list for the target, it permits nobody for it. -/
def Permitted (d : Declaration) (t r : String) : Prop :=
  ∃ l : List String, d.permitted t = some l ∧ r ∈ l

/-- The first limit of SU-4, of a list of membership rows: the role and the target are a stock pair pinned for the
major in force, and the list holds that pair as a row. -/
def StockLimit (d : Declaration) (es : List (String × String)) (r t : String) : Prop :=
  (d.major, r, t) ∈ stockPairs ∧ (r, t) ∈ es

/-- The second limit of SU-4, of a list of membership rows: the list holds the pair of the role and the target as a
row, the role is the account the snapshot's collection block names, and the target is one of the four read-only
collection roles that the block lists. THE LIMIT NAMES THE ROW: it exempts only a membership the list itself
holds. -/
def CollectionLimit (es : List (String × String)) (snap : Snapshot) (r t : String) : Prop :=
  (r, t) ∈ es ∧ ∃ ps : List String, snap.collection = some (r, ps) ∧ t ∈ ps ∧ t ∈ collectionRoles

/-! ## The collector's step -/

/-- THE COLLECTOR'S STEP FOR THE MEMBERSHIP ROWS, a hypothesis of its own: the snapshot's membership rows are the
server's, both ways. No maker bears it and it is no premise of the ledger: it is the snapshot's condition. With it a
statement speaks of the server as the snapshot shows it. -/
def CollectedMembers (srv : Server) (snap : Snapshot) : Prop :=
  ∀ p : String × String, p ∈ snap.members ↔ p ∈ srv.members

/-- THE COLLECTOR'S STEP FOR THE OWNER, a hypothesis of its own: the owner the snapshot shows for the current
database is the server's. SU-4 alone takes it. -/
def CollectedOwner (srv : Server) (snap : Snapshot) : Prop :=
  snap.owner = srv.owner

/-! ## What a fact says

A fact is read as the rows read it: `Fact.getV`, the text under a name. A fact that is not known says nothing. The
kind and its operands are those of kernel/profiles/pg-declared/superuser-2-4/KINDS.maker.json; each sentence below
is the maker's own (kernel/src/pd/su_case.rs) and speaks of what the maker reads, the snapshot and the declaration.
None speaks of the server. -/

/-- Every end of a row of the snapshot's membership list is a name of the snapshot's role list. -/
def EndsListed (snap : Snapshot) : Prop :=
  ∀ p ∈ snap.members, p.1 ∈ snap.roles ∧ p.2 ∈ snap.roles

/-- What the membership list's word says of the rows' ends, and no more: where a fact's `edges_read` is a word other
than `unread`, `row_unreadable` and `end_no_role`, every end of a row of the snapshot's membership list is a name of
its role list. The list's test, which the maker calls (kernel/src/pd/role_reach.rs, `read`), writes those three
words first and in that order: the list is not shown, a row reads no pair, an end names no role of the list. It
writes each later word (`dbo_end`, `cycle`, `over_bound`, `complete`) only where every row read a pair and every end
named a listed role. Rank 6 of the rule tables reads those three words among its five, so a case decided at a later
rank reads a word this clause speaks of. The clause says nothing of a cycle, of a list over the reader's bound, or of
the list being the server's whole list; a pair on two rows is read as one pair and has no word of its own. -/
def EndsSays (snap : Snapshot) (f : Fact) : Prop :=
  ∀ x : String, f.getV "edges_read" = some x → x ∉ ["unread", "row_unreadable", "end_no_role"] →
    EndsListed snap

/-- What a fact of `pd.su_case` says of its role and its target, the closure and the rows' ends apart. The major in
force is one of the five and the target is a name of the pinned list at it; `target_class` is the target's class
word; `permitted` reads `listed` where the declaration's list for the target names the role, and `unlisted` where
that list exists and does not; `stock` reads true only under the first limit, and, where `reach` reads `member`,
anything else only outside it; `collected` reads true only under the second limit, and, where `reach` reads
`member`, anything else only outside it; `owner_reach` reads `is_owner` only where the role is the declared owner;
`owner_current` reads a word other than `differs`, `not_shown` and `not_known` only where the declared owner is the
owner the snapshot shows for the current database; and the facts stand for every name of the snapshot's role list
with every name of the pinned list. That last clause is true of a document wherever the maker read the membership
list `complete`: it then writes the facts of every role of the list. Where it did not, a maker that bounds its work
may write the facts of fewer roles (where the role list or the membership list is over the reader's bounds); the
clause is then false of the document, `FactsTrue` with it, and the statements ask nothing of such a document. Nor
is such a document answered holds or fails on these requirements. Three things give that, of three kinds. PROVED
beside this file, from the term: an answer of holds or fails comes with a known case fact whose `edges_read` is
none of `unread`, `row_unreadable`, `end_no_role`, `cycle`, `over_bound` (profiles/PgDeclaredSu23Cases.lean,
`holds_edges` and `fails_read`; profiles/PgDeclaredSu4Cases.lean, `case_exists` and `fails_read`). THE MAKER's, not
modelled here: it sets `edges_read` once and writes that one word on every case fact of a document. READ FROM THE
TABLES and proved nowhere: in each of the four case tables a case fact whose word is `dbo_end` is taken at rank 5 or
before, and no line of ranks 1 to 5 answers holds or fails; the folds of these three requirements read three more
parts (`pda.premr_part`, `pda.b67p_m7`, `pda.b67p_m7_k2`, of profiles/PgDeclaredSuperuserRules.lean) whose rows
carry no line that answers holds or fails; and a fold's line answers holds or fails only on that same word of a
part it reads. -/
def CaseSays (snap : Snapshot) (d : Declaration) (doc : List Fact) (f : Fact) : Prop :=
  ∀ r t : String, f.getV "role" = some r → f.getV "target" = some t →
    d.major ∈ majors ∧ t ∈ roster d.major ∧
    f.getV "target_class" = some (classOf t) ∧
    (f.getV "permitted" = some "listed" → Permitted d t r) ∧
    (f.getV "permitted" = some "unlisted" → ∃ l : List String, d.permitted t = some l ∧ r ∉ l) ∧
    (f.getV "stock" = some "true" → StockLimit d snap.members r t) ∧
    (f.getV "reach" = some "member" → ∀ x : String, f.getV "stock" = some x → x ≠ "true" →
      ¬ StockLimit d snap.members r t) ∧
    (f.getV "collected" = some "true" → CollectionLimit snap.members snap r t) ∧
    (f.getV "reach" = some "member" → ∀ x : String, f.getV "collected" = some x → x ≠ "true" →
      ¬ CollectionLimit snap.members snap r t) ∧
    (f.getV "owner_reach" = some "is_owner" → d.owner = some r) ∧
    (∀ x : String, f.getV "owner_current" = some x → x ≠ "differs" → x ∉ ["not_shown", "not_known"] →
      ∃ o : String, d.owner = some o ∧ snap.owner = some o) ∧
    (∀ r' ∈ snap.roles, ∀ t' ∈ roster d.major, ∃ g ∈ doc, g.kind = "pd.su_case" ∧
      g.getV "role" = some r' ∧ g.getV "target" = some t')

/-- THE CLOSURE, the one stated premise about it: what the maker's `reach` and `owner_reach` say of the snapshot's
membership rows. `reach` reads `member` only where the target is reached from the role and is not the role, and
`not_member` only where that is not so; `owner_reach` reads `reaches` only where the declared owner is another role
and is reached from the role, and `not_reaches` only where the declared owner is not reached from it. The maker
writes these four words only where it reads the membership list `complete` (kernel/src/pd/role_reach.rs, `read`
and `steps`; kernel/src/pd/su_case.rs, `make`). -/
def ClosureSays (snap : Snapshot) (d : Declaration) (f : Fact) : Prop :=
  ∀ r t : String, f.getV "role" = some r → f.getV "target" = some t →
    (f.getV "reach" = some "member" → Reaches snap.members r t ∧ r ≠ t) ∧
    (f.getV "reach" = some "not_member" → ¬ (Reaches snap.members r t ∧ r ≠ t)) ∧
    (f.getV "owner_reach" = some "reaches" →
      ∃ o : String, d.owner = some o ∧ r ≠ o ∧ Reaches snap.members r o) ∧
    (f.getV "owner_reach" = some "not_reaches" → ∀ o : String, d.owner = some o → ¬ Reaches snap.members r o)

/-- THE FACTS ARE TRUE OF THE SNAPSHOT AND THE DECLARATION: every known fact of `pd.su_case` of the document says
what its kind says, in three parts. A fact that is not known says nothing, and a fact of any other kind says nothing
these statements read. -/
def FactsTrue (snap : Snapshot) (d : Declaration) (doc : List Fact) : Prop :=
  ∀ f ∈ doc, f.status = .known → f.kind = "pd.su_case" →
    CaseSays snap d doc f ∧ EndsSays snap f ∧ ClosureSays snap d f

/-! ## The reading -/

/-- The run answers an obligation with a word: one of its facts is of the obligation's answer kind, known, stamped
with the obligation's id, and carries the word (profiles/PgDeclaredSu1.lean, `Answers`, the id a parameter). -/
def Answers (ob : String) (run : List Fact) (w : String) : Prop :=
  ∃ o ∈ run, o.kind = "pda.obligation" ∧ o.status = .known ∧ o.getV "obligation" = some ob ∧
    o.getV "word" = some w

/-! ## SU-2 and SU-3: one sentence, the list of targets a parameter -/

/-- THE SENTENCE of SU-2 and of SU-3, of the server's membership rows and a list of targets: every role that is a
member, directly or through other roles, of a target of the list, and is not that target, is named in the
declaration's `permitted` list for the target. -/
def TargetsStored (ts : List String) (srv : Server) (d : Declaration) : Prop :=
  ∀ r t : String, t ∈ ts → r ≠ t → Reaches srv.members r t → Permitted d t r

/-- THE WITNESS of a `fails` of SU-2 or of SU-3: a role, a target of the list and a list of texts, where the role
is a member, directly or through other roles, of the target and is not the target, and the list is the
declaration's `permitted` list for the target and does not name the role. -/
def TargetsBroken (ts : List String) (srv : Server) (d : Declaration) : Prop :=
  ∃ (r t : String) (l : List String), t ∈ ts ∧ r ≠ t ∧ Reaches srv.members r t ∧
    d.permitted t = some l ∧ r ∉ l

/-- A `permitted` list that exists and does not name a role does not permit it. -/
theorem not_permitted_of_omits {d : Declaration} {t r : String} {l : List String}
    (hl : d.permitted t = some l) (hnot : r ∉ l) : ¬ Permitted d t r := by
  intro hp
  obtain ⟨l', hl', hr⟩ := hp
  rw [hl] at hl'
  have hll : l = l' := Option.some.inj hl'
  rw [hll] at hnot
  exact hnot hr

/-- The witness denies the sentence: where a `fails` of SU-2 or of SU-3 has its witness, the sentence is false. -/
theorem targetsBroken_not_stored {ts : List String} {srv : Server} {d : Declaration}
    (h : TargetsBroken ts srv d) : ¬ TargetsStored ts srv d := by
  intro hs
  obtain ⟨r, t, l, ht, hne, hreach, hl, hnot⟩ := h
  exact not_permitted_of_omits hl hnot (hs r t ht hne hreach)

/-- THE STATEMENT of SU-2 and of SU-3, of an obligation's id, a list of targets, a rule set and its member lookups:
for every server, snapshot, declaration and document of facts as the rows see it, under the collector's step for
the membership rows, the facts true of the snapshot and the declaration, the condition on the document, and the
run's answers being those of the composition of profiles/RuleSet.lean: where the run answers `holds` the sentence
is true of the server's membership rows, and where it answers `fails` there are a role, a target and a list that
show it false. Of the four hypotheses, one is the collector's step (`CollectedMembers`), one is that the facts are
true of what the maker reads (`FactsTrue`), one is a condition on the document that the evaluator's own read
refuses a document for failing (`DocumentCondition`), and one is taken as given and not proved (`RunIs`). -/
def StatementOf (ob : String) (ts : List String) (rules : List EachRule) (members : List Member) : Prop :=
  ∀ (srv : Server) (snap : Snapshot) (d : Declaration) (doc run : List Fact),
    CollectedMembers srv snap → FactsTrue snap d doc → DocumentCondition rules members doc →
    RunIs rules doc run →
    (Answers ob run "holds" → TargetsStored ts srv d) ∧ (Answers ob run "fails" → TargetsBroken ts srv d)

/-- THE STATEMENT OF SU-2: `StatementOf` at the id `SU-2` and the three server-file and server-program roles. -/
def Statement2 (rules : List EachRule) (members : List Member) : Prop :=
  StatementOf "SU-2" serverFiles rules members

/-- THE STATEMENT OF SU-3: `StatementOf` at the id `SU-3` and the two read-all and write-all roles. -/
def Statement3 (rules : List EachRule) (members : List Member) : Prop :=
  StatementOf "SU-3" allData rules members

/-! ## SU-4: the other built-in roles of the pinned list, and the owner -/

/-- THE FIRST PART OF SU-4'S SENTENCE, of the server's membership rows: every role that is a member, directly or
through other roles, of a name of THE PINNED LIST AT THE MAJOR IN FORCE whose class is `other`, and is not that
name, is named in the declaration's `permitted` list for it, or the membership is under one of the two limits. The
list is the pinned list and no other: nothing is said here of a built-in role the list does not name. -/
def OtherStored (srv : Server) (snap : Snapshot) (d : Declaration) : Prop :=
  ∀ r t : String, t ∈ roster d.major → classOf t = "other" → r ≠ t → Reaches srv.members r t →
    Permitted d t r ∨ StockLimit d srv.members r t ∨ CollectionLimit srv.members snap r t

/-- THE SECOND PART OF SU-4'S SENTENCE, of the server's membership rows and the owner of the current database:
every role other than that owner that is a member of it, directly or through other roles, is named in the
declaration's `permitted` list for the owner's role. The owner's own place is not counted. The owner is the
server's. -/
def OwnerStored (srv : Server) (d : Declaration) : Prop :=
  ∀ o r : String, srv.owner = some o → r ≠ o → Reaches srv.members r o → Permitted d dbo r

/-- THE SENTENCE of SU-4: its two parts. -/
def Su4Stored (srv : Server) (snap : Snapshot) (d : Declaration) : Prop :=
  OtherStored srv snap d ∧ OwnerStored srv d

/-- THE WITNESS against SU-4's first part: a role, a name of the pinned list at the major in force whose class is
`other`, and a list of texts, where the role is a member, directly or through other roles, of the name and is not
the name, the list is the declaration's `permitted` list for the name and does not name the role, and neither limit
covers the membership. -/
def OtherBroken (srv : Server) (snap : Snapshot) (d : Declaration) : Prop :=
  ∃ (r t : String) (l : List String), t ∈ roster d.major ∧ classOf t = "other" ∧ r ≠ t ∧
    Reaches srv.members r t ∧ d.permitted t = some l ∧ r ∉ l ∧
    ¬ StockLimit d srv.members r t ∧ ¬ CollectionLimit srv.members snap r t

/-- THE WITNESS against SU-4's second part: the owner of the current database, a role other than it and a list of
texts, where the role is a member of the owner, directly or through other roles, and the list is the declaration's
`permitted` list for the owner's role and does not name the role. -/
def OwnerBroken (srv : Server) (d : Declaration) : Prop :=
  ∃ (o r : String) (l : List String), srv.owner = some o ∧ r ≠ o ∧ Reaches srv.members r o ∧
    d.permitted dbo = some l ∧ r ∉ l

/-- THE WITNESS of a `fails` of SU-4: a witness against its first part, or one against its second. -/
def Su4Broken (srv : Server) (snap : Snapshot) (d : Declaration) : Prop :=
  OtherBroken srv snap d ∨ OwnerBroken srv d

/-- A witness against SU-4's first part denies that part. -/
theorem otherBroken_not_stored {srv : Server} {snap : Snapshot} {d : Declaration}
    (h : OtherBroken srv snap d) : ¬ OtherStored srv snap d := by
  intro hs
  obtain ⟨r, t, l, ht, hc, hne, hreach, hl, hnot, hstock, hcoll⟩ := h
  rcases hs r t ht hc hne hreach with hp | hst | hco
  · exact not_permitted_of_omits hl hnot hp
  · exact hstock hst
  · exact hcoll hco

/-- A witness against SU-4's second part denies that part. -/
theorem ownerBroken_not_stored {srv : Server} {d : Declaration}
    (h : OwnerBroken srv d) : ¬ OwnerStored srv d := by
  intro hs
  obtain ⟨o, r, l, ho, hne, hreach, hl, hnot⟩ := h
  exact not_permitted_of_omits hl hnot (hs o r ho hne hreach)

/-- The witness denies the sentence: where a `fails` of SU-4 has its witness, the sentence is false. -/
theorem su4Broken_not_stored {srv : Server} {snap : Snapshot} {d : Declaration}
    (h : Su4Broken srv snap d) : ¬ Su4Stored srv snap d := by
  intro hs
  rcases h with h1 | h2
  · exact otherBroken_not_stored h1 hs.1
  · exact ownerBroken_not_stored h2 hs.2

/-- THE STATEMENT OF SU-4, of a rule set and its member lookups: for every server, snapshot, declaration and
document of facts as the rows see it, under the collector's step for the membership rows and for the owner, the
facts true of the snapshot and the declaration, the condition on the document, and the run's answers being those of
the composition of profiles/RuleSet.lean: where the run answers `holds` both parts of the sentence are true of the
server's membership rows and its owner, and where it answers `fails` there is a witness against one of the two.
ITS LIST OF TARGETS IS THE PINNED LIST AT THE MAJOR IN FORCE, and no hypothesis says that list names every built-in
role of the server. Of the five hypotheses, two are the collector's step (`CollectedMembers`, `CollectedOwner`),
one is that the facts are true of what the maker reads (`FactsTrue`), one is a condition on the document that the
evaluator's own read refuses a document for failing (`DocumentCondition`), and one is taken as given and not proved
(`RunIs`). -/
def Statement4 (rules : List EachRule) (members : List Member) : Prop :=
  ∀ (srv : Server) (snap : Snapshot) (d : Declaration) (doc run : List Fact),
    CollectedMembers srv snap → CollectedOwner srv snap → FactsTrue snap d doc →
    DocumentCondition rules members doc → RunIs rules doc run →
    (Answers "SU-4" run "holds" → Su4Stored srv snap d) ∧ (Answers "SU-4" run "fails" → Su4Broken srv snap d)

/-! ## Closed facts of the copied constants -/

/-- The three targets of SU-2 are names of the pinned list at each of the five majors. -/
theorem serverFiles_on_roster : ∀ m ∈ majors, ∀ t ∈ serverFiles, t ∈ roster m := by
  decide

/-- The two targets of SU-3 are names of the pinned list at each of the five majors. -/
theorem allData_on_roster : ∀ m ∈ majors, ∀ t ∈ allData, t ∈ roster m := by
  decide

/-- The owner's role is a name of the pinned list at each of the five majors. -/
theorem dbo_on_roster : ∀ m ∈ majors, dbo ∈ roster m := by
  decide

/-- The class word of each target of SU-2 is `server_files`. -/
theorem classOf_serverFiles : ∀ t ∈ serverFiles, classOf t = "server_files" := by
  decide

/-- The class word of each target of SU-3 is `all_data`. -/
theorem classOf_allData : ∀ t ∈ allData, classOf t = "all_data" := by
  decide

/-- The class word of the owner's role is `database_owner`. -/
theorem classOf_dbo : classOf dbo = "database_owner" := by
  decide

/-- The class word of each of the four collection roles is `other`. -/
theorem classOf_collectionRoles : ∀ t ∈ collectionRoles, classOf t = "other" := by
  decide

/-- The class word of the role of each stock pair is `other`. -/
theorem classOf_stockPairs : ∀ p ∈ stockPairs, classOf p.2.2 = "other" := by
  decide

/-- A membership under the first limit is in a role of class `other`, so the limit covers no target of SU-2 or of
SU-3. -/
theorem stockLimit_class {d : Declaration} {es : List (String × String)} {r t : String}
    (h : StockLimit d es r t) : classOf t = "other" :=
  classOf_stockPairs (d.major, r, t) h.1

/-- A membership under the second limit is in a role of class `other`, so the limit covers no target of SU-2 or of
SU-3. -/
theorem collectionLimit_class {es : List (String × String)} {snap : Snapshot} {r t : String}
    (h : CollectionLimit es snap r t) : classOf t = "other" := by
  obtain ⟨-, _, -, -, ht⟩ := h
  exact classOf_collectionRoles t ht

end Assure.PgDeclaredSu24
