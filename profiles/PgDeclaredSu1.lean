import profiles.RuleSet

/-! The first profile's statement: declared PostgreSQL, the requirement SU-1, over a rule set of the fourteenth
operator as the operator model reads it (grammar/OpsEach.lean, `decideEach`) and as profiles/RuleSet.lean composes
its rows.

The requirement's sentence, in the words of the profile's model, whose own record is not in this tree: "Direct
rolsuper set equals declared administrator set and includes no application login." The direct rolsuper set is the
set of roles whose own row of the role catalog stores the superuser attribute as true, so the sentence is a
proposition of the catalog's own rows (`Su1Stored`); it reads an application login as any name the declaration lists
as an application. What a role holds in a session of its own is another proposition (`Su1`) and stands beside the
statement, not in it.

Here: what a system is (a server's roles with their superuser attribute, the snapshot's role list, and the
declaration's lists), the sentence as a proposition of it (`Su1Stored`), what a fact of the group's kinds says of the
snapshot and the declaration (`FactsTrue`), and the statement (`Statement`): where the run of the rule set over a
document of facts answers the obligation with the word `holds`, the sentence is true of every system of the hypotheses
below; and where it answers `fails`, the sentence's denial is. Beside it stands the in-session reading
(`SessionStatement`), each part under exactly the own-row hypotheses it uses, with the proof that the statement gives
it (`session_of_statement`).

The statement's hypotheses are named and closed:
- `RoleView`: a premise the claims table's line names for SU-1, by its ledger id, as a hypothesis about the server at
  its release. It says of this server, for every name, what the premise's sentence says of the clusters the premise's
  run made. How far the premise's footing reaches (its releases and its states) is the ledger's and the footing's to
  say, and is read where the claim is served;
- `Collected`: the collector's step: the snapshot's role list is what the server's roles view gave. No maker bears it
  and it is no premise of the ledger: it is the snapshot's condition, so that the statement speaks of the server as
  the snapshot shows it;
- `FactsTrue`: the facts are true of the snapshot and the declaration: the makers' sentences, and nothing of the
  server;
- `DocumentCondition` (profiles/RuleSet.lean): a condition on the document in two clauses, each decided from the
  document, the rule set and the kinds' lookups alone, and each a refusal of the evaluator's own read (a fact of a
  kind a row emits; an asker's identity twice). They are the read's, made before any operator runs, and are held
  where the read is held (the ledger's row P-E1-EVAL-CONFORMS, for the facts that the read admits), by that row's
  evidence and not by a proof; they are no assumptions about a customer's server;
- `FillWritten` (profiles/RuleSet.lean): each word of a member lookup on an asker's fact was written from this
  document's facts of the kind looked in. NOT PROVED: its work stands at the claim kernel/lookup-member;
- `RunIs` (profiles/RuleSet.lean): the evaluator's run of the rule set holds the document's facts as written and
  then what that file's composition of the rows appends to the document as the rows see it. NOT
  PROVED: its work is a definition of a rule set's run in the operator model, and its tie. The fourteenth operator's
  conformance to its model is no premise of the ledger (it is the listed work of the claim kernel/decide-each) and
  is carried here by this hypothesis.

THE MAJOR IN FORCE. The field `major` of the declaration record is the major the run takes, as one of the ten words the
makers write: the declared major where the declaration states one; where it states none, the major the server reported:
the release number the sidecar and the snapshot's collection block carry, where one of the two is held and the other is
not sent, or both are held and the same, over ten thousand, its fraction dropped; and the word `absent` where neither is
held, where the two differ, or where one is held and the other is sent but not held. The rule is the maker's
(kernel/src/pd/mod.rs, `major_word`) and stands under `FactsTrue` with the maker's other tests: NO THEOREM HERE STATES
IT, and nothing in Lean says where a record's `major` comes from. Where a major is declared and the server reported
another, the major in force is the declared one and the facts are made at it; the release rows hold the two apart (the
premise row `premrelease` answers `representation` where the major written is not the release's), and no line then
answers holds or fails, the fold reading that word before both: that is the rules', and no theorem here says it. The
maker's cases of the major, the rows of ci/spec/kernel_pd_major, pin each such run's outputs, its claims among them, by
their sums: they are tests of the code, and no theorem here says them.

The ledger's premise of alias P-PG-SU-OWN-ROW is no hypothesis of the statement, whether or not the claims table's
line names it. The in-session reading stands under two hypotheses of its own, `OwnRowOnly` and `OwnRowSuffices`; how
far that premise bears each is said where each is defined.

Nothing is taken beside the six: that the evaluator's run is the composition is `RunIs`, and that the makers read the
declaration and the snapshot truly is `FactsTrue`. The statement is a proposition of a rule set and of its member
lookups in the model's own types, so it stands before the served rule file is written as a term; nothing here is a
theorem of that file. -/

namespace Assure.PgDeclaredSu1

open Assure.Vocab Assure.Ops Assure.RuleSet

/-! ## The system -/

/-- A server, as far as this requirement and its in-session reading read it. `stored` is the role catalog's own row
of a role, by the role's name: its stored superuser attribute, and none where the catalog holds no role of that name.
`view` is the rows the roles view gives: a role's name and the attribute the view gives for it. `superuser` is the
attribute as the server gives it to a role: in a session of the role's own, opened since the role's stored attribute
last changed, before any change of role or of the session's user, and with no value of the setting `role` stored for
the role, the database, both or all, the role holds the superuser attribute. It says nothing of a session opened
earlier, which may still hold what the role's row no longer stores. The in-session reading alone reads it. -/
structure Server where
  stored : String → Option Bool
  view : List (String × Bool)
  superuser : String → Prop

/-- The snapshot, as far as this requirement reads it: the rows of its `roles` list that read a name and a superuser
attribute, each as that name and that attribute. A row that reads no attribute is no row of this list. -/
structure Snapshot where
  roles : List (String × Bool)

/-- The declaration, as far as this requirement reads it: the major in force as one of the ten words the makers
write (kernel/src/pd/mod.rs `major_word`: the declared major where the declaration states one, the server's reported
major where it states none; THE MAJOR IN FORCE above), and its two lists of names as written, the administrators and
the applications, where the declaration declares them (a fact speaks of a list only where the list's state word is
`declared`). -/
structure Declaration where
  major : String
  administrators : List String
  applications : List String

/-! ## The premises about the server, and the collector's step -/

/-- The ledger's premise `8cae8c96b0b0a5242cb8fadafbc576700a265650222b906d0eecfe9f9cda3fd5` (alias
P-PG-SU-ROLE-VIEW), as a hypothesis about the server at its release: the roles view and the role catalog hold, both
ways, the same names with the same stored superuser attribute. The proposition says of every name of this server
what the premise's run saw of the roles it made. Whether the server's release is one the premise's footing covers is
read where the claim is served, and is no part of this proposition. The premise's sentence names no mode of the
server; the mode a footing was made under is the footing's to say (its `under`, where the footing's record carries
one). -/
def RoleView (srv : Server) : Prop :=
  ∀ (n : String) (b : Bool), (n, b) ∈ srv.view ↔ srv.stored n = some b

/-- THE COLLECTOR'S STEP, a hypothesis of its own: the snapshot's role list is what the server's roles view gave,
both ways: every row of the list is a row the view gave, and every row the view gave is a row of the list. No maker
bears it (the makers read the snapshot, not the server). It is no premise of the ledger about the server (such a
premise says what a public release does): it is the snapshot's condition. Where the sender makes the snapshot it is
the sender's own statement of its input; where a collector of ours makes it, it is a requirement on that collector's
code. With it the statement speaks of the server as the snapshot shows it. Of a snapshot one of whose named rows
reads no attribute it is false of every server whose roles view gives that role, and the statement then says
nothing. -/
def Collected (srv : Server) (snap : Snapshot) : Prop :=
  ∀ (n : String) (b : Bool), (n, b) ∈ snap.roles ↔ (n, b) ∈ srv.view

/-- The ledger's premise `96549b782bf7f33be13a2c8e3c9afc07dd9af4b7eaa024fc831e3e2c662731da` (alias P-PG-SU-OWN-ROW),
THE HALF ITS RUN OBSERVED, as a hypothesis about the server at its release: a role holds the superuser attribute
only where its own row of the role catalog stores it as true; a membership does not reach it. The proposition says
of every name of this server what the premise's run saw of one role it made, a member of a role that holds the
attribute. The premise's sentence is of such a session (see `Server`) on a server run in its ordinary multi-user mode;
the mode a footing was made under is the footing's to say (its `under`, where the footing's record carries one). -/
def OwnRowOnly (srv : Server) : Prop :=
  ∀ n : String, srv.superuser n → srv.stored n = some true

/-- The ledger's premise `96549b782bf7f33be13a2c8e3c9afc07dd9af4b7eaa024fc831e3e2c662731da` (alias P-PG-SU-OWN-ROW),
THE HALF ITS FOOTING LISTS AS NOT ESTABLISHED, as a hypothesis about the server at its release: a role whose own row
of the role catalog stores the superuser attribute as true holds it in a session of its own. The premise's run read
the attribute through the roles view only and asked nothing in such a session. -/
def OwnRowSuffices (srv : Server) : Prop :=
  ∀ n : String, srv.stored n = some true → srv.superuser n

/-- The premise's closing sentence taken both ways: a role's superuser attribute is the one its own row of the role
catalog holds. It is the two halves together (`ownRow_iff`), of which the premise's run observed the first. -/
def OwnRow (srv : Server) : Prop :=
  ∀ n : String, srv.superuser n ↔ srv.stored n = some true

/-- `OwnRow` is its two halves. -/
theorem ownRow_iff (srv : Server) : OwnRow srv ↔ OwnRowOnly srv ∧ OwnRowSuffices srv :=
  ⟨fun h => ⟨fun n => (h n).mp, fun n => (h n).mpr⟩, fun h n => ⟨h.1 n, h.2 n⟩⟩

/-! ## The sentence -/

/-- THE SENTENCE (SU-1), of the role catalog's own rows: the names whose own row stores the superuser attribute as
true are exactly the names the declaration lists as administrators, and no name it lists as an application is
one. -/
def Su1Stored (srv : Server) (decl : Declaration) : Prop :=
  (∀ n : String, srv.stored n = some true ↔ n ∈ decl.administrators) ∧
    ∀ n ∈ decl.applications, srv.stored n ≠ some true

/-- The in-session reading of the sentence, which is not the requirement's: the roles that hold the superuser
attribute in a session of their own are exactly the names the declaration lists as administrators, and no name it
lists as an application holds it. -/
def Su1 (srv : Server) (decl : Declaration) : Prop :=
  (∀ n : String, srv.superuser n ↔ n ∈ decl.administrators) ∧ ∀ n ∈ decl.applications, ¬ srv.superuser n

/-- The part of the in-session reading that the observed half of the own-row premise reaches: no role holds the
superuser attribute but a declared administrator, and no declared application holds it. -/
def NoOtherSuperuser (srv : Server) (decl : Declaration) : Prop :=
  (∀ n : String, srv.superuser n → n ∈ decl.administrators) ∧ ∀ n ∈ decl.applications, ¬ srv.superuser n

/-- Under `OwnRow`, both halves, the sentence and its in-session reading are one. -/
theorem su1_iff_stored (srv : Server) (decl : Declaration) (hown : OwnRow srv) :
    Su1 srv decl ↔ Su1Stored srv decl := by
  unfold Su1 Su1Stored
  constructor
  · rintro ⟨h1, h2⟩
    exact ⟨fun n => (hown n).symm.trans (h1 n), fun n hn hs => h2 n hn ((hown n).mpr hs)⟩
  · rintro ⟨h1, h2⟩
    exact ⟨fun n => (hown n).trans (h1 n), fun n hn hs => h2 n hn ((hown n).mp hs)⟩

/-- Under the observed half alone, the sentence gives that no role but a declared administrator holds the
attribute, and no declared application does. -/
theorem noOther_of_stored (srv : Server) (decl : Declaration) (honly : OwnRowOnly srv)
    (h : Su1Stored srv decl) : NoOtherSuperuser srv decl :=
  ⟨fun n hs => (h.1 n).mp (honly n hs), fun n hn hs => h.2 n hn (honly n hs)⟩

/-! ## What a fact says

A fact is read as the rows read it: `Fact.getV`, the text under a name. A fact that is not known says nothing. The
kinds and their operands are those of kernel/profiles/pg-declared/superuser/KINDS.maker.json; each sentence below is
its maker's own (kernel/src/pd) and speaks of what the maker reads, the declaration and the snapshot. None speaks of
the server: that the snapshot's role list is the server's roles view is `Collected`. -/

/-- The declared administrators stand in the document: each name of the declaration's list stands as a fact of
`pd.decl_admin` and as an entry's fact of `pd.b67p_m7_dname`. The makers of both kinds write a fact from the list only
where every item of it becomes a fact (kernel/src/pd/mod.rs `declared_list`, the state word `declared`). -/
def AdminsStand (decl : Declaration) (doc : List Fact) : Prop :=
  ∀ n ∈ decl.administrators,
    (∃ g ∈ doc, g.kind = "pd.decl_admin" ∧ g.getV "name" = some n) ∧
    (∃ d ∈ doc, d.kind = "pd.b67p_m7_dname" ∧ d.getV "b67p_name" = some n)

/-- The declared applications stand in the document: each name of the declaration's list stands as a fact of
`pd.decl_app`. -/
def AppsStand (decl : Declaration) (doc : List Fact) : Prop :=
  ∀ n ∈ decl.applications, ∃ g ∈ doc, g.kind = "pd.decl_app" ∧ g.getV "name" = some n

/-- What a fact of `pd.role` says: where it reads a superuser attribute, the snapshot's role list holds a row of its
name with that attribute (a fact whose `superuser` is null says nothing of the list); its `su1_major` is the word
of the major in force (the record's `major`); and where `admins_declared` (or `apps_declared`) reads `declared`, the
declared administrators (or applications) stand in the document. The maker reads the snapshot's `roles` list and
writes a fact for a name on exactly one read row (kernel/src/pd/role.rs). -/
def RoleSays (snap : Snapshot) (decl : Declaration) (doc : List Fact) (f : Fact) : Prop :=
  (∀ n : String, f.getV "name" = some n →
    (f.getV "superuser" = some "true" → (n, true) ∈ snap.roles) ∧
    (f.getV "superuser" = some "false" → (n, false) ∈ snap.roles)) ∧
  (∀ w : String, f.getV "su1_major" = some w → decl.major = w) ∧
  (f.getV "admins_declared" = some "declared" → AdminsStand decl doc) ∧
  (f.getV "apps_declared" = some "declared" → AppsStand decl doc)

/-- What a fact of `pd.decl_admin` says: its name is one of the declaration's administrators, and the declared
administrators stand in the document (the maker writes a fact only where every item of the list becomes one). -/
def DeclAdminSays (decl : Declaration) (doc : List Fact) (f : Fact) : Prop :=
  ∀ n : String, f.getV "name" = some n → n ∈ decl.administrators ∧ AdminsStand decl doc

/-- What a fact of `pd.decl_app` says: its name is one of the declaration's applications. -/
def DeclAppSays (decl : Declaration) (f : Fact) : Prop :=
  ∀ n : String, f.getV "name" = some n → n ∈ decl.applications

/-- What a fact of `pd.server_release` says, as far as this requirement reads it: its `major` is the word of the
major in force (the record's `major`). -/
def ReleaseSays (decl : Declaration) (f : Fact) : Prop :=
  ∀ w : String, f.getV "major" = some w → decl.major = w

/-- What a fact of `pd.b67p_m7_decl` says: where its word for the role list reads `complete` and the document holds a
fact of `pd.role`, every row of the snapshot's role list stands as a fact of `pd.role` of its name. The word is the
snapshot's alone (kernel/src/pd/b67p_m7_decl.rs): the list is shown, every row has a name, no name stands twice and
the list holds a row. The facts of `pd.role` are written from the same list where the declaration is read too
(kernel/src/pd/role.rs), which the document's holding one shows. -/
def RoleListSays (snap : Snapshot) (doc : List Fact) (f : Fact) : Prop :=
  f.getV "b67p_roles_read" = some "complete" → (∃ g ∈ doc, g.kind = "pd.role") →
    ∀ (n : String) (b : Bool), (n, b) ∈ snap.roles → ∃ g ∈ doc, g.kind = "pd.role" ∧ g.getV "name" = some n

/-- THE FACTS ARE TRUE OF THE SNAPSHOT AND THE DECLARATION: every known fact of the document says what its kind
says. A fact that is not known says nothing, and a fact of `pd.b67p_m7_role`, `pd.b67p_m7_roster` or
`pd.b67p_m7_dname` says nothing this statement reads. -/
def FactsTrue (snap : Snapshot) (decl : Declaration) (doc : List Fact) : Prop :=
  ∀ f ∈ doc, f.status = .known →
    (f.kind = "pd.role" → RoleSays snap decl doc f) ∧
    (f.kind = "pd.decl_admin" → DeclAdminSays decl doc f) ∧
    (f.kind = "pd.decl_app" → DeclAppSays decl f) ∧
    (f.kind = "pd.server_release" → ReleaseSays decl f) ∧
    (f.kind = "pd.b67p_m7_decl" → RoleListSays snap doc f)

/-! ## The reading and the statement -/

/-- The run answers the obligation with a word: one of its facts is of the obligation's answer kind, known, stamped
`SU-1`, and carries the word (CLAIMS-TABLE.json: the answer kind `pda.obligation`, the obligation's id `SU-1`). -/
def Answers (run : List Fact) (w : String) : Prop :=
  ∃ o ∈ run, o.kind = "pda.obligation" ∧ o.status = .known ∧ o.getV "obligation" = some "SU-1" ∧
    o.getV "word" = some w

/-- THE STATEMENT, of a rule set and its member lookups: for every server, snapshot, declaration and document of
facts as the rows see it, under the roles view's premise, the collector's step, the facts true of the snapshot and
the declaration, the fill written from the document, the condition on the document, and the run's answers being
those of the composition of profiles/RuleSet.lean: where the run answers `holds` the sentence is true of the role
catalog's own rows, and where it answers `fails` the sentence is false of them. Of the six hypotheses, one is a
premise of the ledger about the server (`RoleView`); one is the collector's step, the snapshot's condition and no
premise of the ledger (`Collected`); one is that the facts are true of what the makers read (`FactsTrue`); one is a
condition on the document whose two clauses the evaluator's own read refuses a document for failing
(`DocumentCondition`), so that it says nothing of a customer's server; and two are taken as given and not proved
(`FillWritten`, `RunIs`). No part of the own-row premise is among them. -/
def Statement (rules : List EachRule) (members : List Member) : Prop :=
  ∀ (srv : Server) (snap : Snapshot) (decl : Declaration) (doc run : List Fact),
    RoleView srv → Collected srv snap → FactsTrue snap decl doc → FillWritten members doc →
    DocumentCondition rules members doc → RunIs rules doc run →
    (Answers run "holds" → Su1Stored srv decl) ∧ (Answers run "fails" → ¬ Su1Stored srv decl)

/-- THE IN-SESSION READING, beside the statement and under its six hypotheses, each part under exactly the half of
the own-row premise it uses. Under the half the premise's run observed (`OwnRowOnly`): where the run answers `holds`,
no role holds the superuser attribute but a declared administrator, and no declared application holds it. Under both
halves, the second of which the premise's footing lists as not established (`OwnRowSuffices`): where the run answers
`holds` the in-session reading of the sentence is true, and where it answers `fails` it is false. -/
def SessionStatement (rules : List EachRule) (members : List Member) : Prop :=
  ∀ (srv : Server) (snap : Snapshot) (decl : Declaration) (doc run : List Fact),
    RoleView srv → Collected srv snap → FactsTrue snap decl doc → FillWritten members doc →
    DocumentCondition rules members doc → RunIs rules doc run →
    (OwnRowOnly srv → Answers run "holds" → NoOtherSuperuser srv decl) ∧
    (OwnRowOnly srv → OwnRowSuffices srv →
      (Answers run "holds" → Su1 srv decl) ∧ (Answers run "fails" → ¬ Su1 srv decl))

/-- The statement gives the in-session reading, of any rule set: nothing of the rows is read again. -/
theorem session_of_statement {rules : List EachRule} {members : List Member} (h : Statement rules members) :
    SessionStatement rules members := by
  intro srv snap decl doc run hview hcol htrue hfill hdoc hrun
  have hs := h srv snap decl doc run hview hcol htrue hfill hdoc hrun
  refine ⟨fun honly ha => noOther_of_stored srv decl honly (hs.1 ha), fun honly hsuf => ?_⟩
  have hown : OwnRow srv := (ownRow_iff srv).mpr ⟨honly, hsuf⟩
  exact ⟨fun ha => (su1_iff_stored srv decl hown).mpr (hs.1 ha),
    fun ha hsu => hs.2 ha ((su1_iff_stored srv decl hown).mp hsu)⟩

end Assure.PgDeclaredSu1
