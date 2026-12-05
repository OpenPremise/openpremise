import profiles.PgDeclaredSu1Proof
import profiles.PgDeclaredSuperuserCut

/-! A witness that the six hypotheses of the first profile's statement (`Statement`, profiles/PgDeclaredSu1.lean)
hold together with an answered run of the rule set and its member lookups (`rules` and `members`,
profiles/PgDeclaredSuperuserRules.lean), once with the word `holds` and once with `fails`: two made-up servers, the
snapshot of each, one declaration, and for each snapshot a document of facts, as written and as the rows see it,
with a run over it. It is no proof of the statement. It shows that the statement's hypotheses hold together of some
system and document with each of the two answers, so that neither part of the statement holds only for want of a
case.

The made-up application. The declaration is `{"major": 16, "administrators": ["postgres"], "applications": ["app"]}`.
The sidecar file is `{"server": {"major": 16, "server_version_num": 160004}}`. The first snapshot holds
`collection.server_version_num` 160004, an empty `collection.unreadable_views` and two rows of `roles`: `postgres`
(`rolsuper` true, `bootstrap` true) and `app` (both false). The second snapshot holds a third row, `rogue`
(`rolsuper` true, `bootstrap` false): a row that reads the superuser attribute as true for a name that is no
declared administrator. The roster is the profile's own at major 16
(kernel/profiles/pg-declared/ROSTER.json).

The snapshots and the servers, as the statement's terms. A snapshot (`snapA`, `snapB`) is the rows of its `roles`
list that read a name and an attribute, each as that name and the attribute its `rolsuper` reads; every row of
either list reads both. Each server (`srvA`, `srvB`) is made up to be one its snapshot was collected from: its roles
view gives the rows of the snapshot's list and no other, its role catalog stores for each of those names the
attribute the view gives and holds no other role, and a role holds the superuser attribute in a session of its own
where its own row stores the attribute as true, and nowhere else.

The documents and the runs. Each document is written by hand to be the one the makers (kernel/src/pd) would write
for the declaration, the sidecar file and its snapshot; no maker is run here. Each fact is written as the driver
writes a maker's (kernel/src/trunk/driver.rs): known, with no reason, certificate or evidence, its producer its
maker's module, its id its kind and the sha256 of its identity operands' values as one JSON list. The facts stand in
the order of making (kernel/src/pd/mod.rs, `STEPS`). Every kind of the group has a built maker
(kernel/src/trunk/BUILT-MAKERS.json), so neither document holds a gap and the run withholds no kind. As the rows see
it, each asker of a member lookup carries, after its own values, the fill the read writes
(kernel/src/eval/lookup.rs, `member`). Each run is the document as written, then the answers the composition
appends to the document as the rows see it: by its definition here it has the shape `RunIs` (profiles/RuleSet.lean)
says the evaluator's run has, and no run of the evaluator is read.

What is shown. `witness_holds` and `witness_fails`: of each server, its snapshot, the declaration and its document,
the statement's six hypotheses hold together with a run that answers the obligation. The six are the roles view's
premise (`RoleView`), the collector's step (`Collected`: the snapshot's role list is what the server's roles view
gave), the facts true of the snapshot and the declaration (`FactsTrue`), the fill written from the document
(`FillWritten`), the document's condition (`DocumentCondition`) and the run being the composition's (`RunIs`). No
part of the own-row premise is among them. `witness_halves`: the two halves of that premise (`OwnRowOnly`,
`OwnRowSuffices`) hold of both servers, so that the hypotheses of the in-session reading (`SessionStatement`: the
six, with one half for its first part and both for its second) hold together of each server too.
`witness_sentence` and `witness_in_session`: the proved statement of the served rule set
(profiles/PgDeclaredSu1Proof.lean, `statement_served` and `session_served`), taken at these witnesses, gives the
sentence true of the first server and false of the second, of the catalog's own rows and in session.

How each part is shown. The roles view's premise and the own-row premise's sentence, both ways, are proved by cases
on a role's name; the two halves are read off that sentence by `ownRow_iff`. The collector's step holds since the
snapshot's list and the list the view gives are one list. That the facts are true, that the fill is written, the
document's condition, and that the document the rows see is the written one with fills are decided by the kernel
from the documents (`decide +kernel`: the kernel itself reduces the proposition's `Decidable` instance). The run's
answer is decided in two steps, since the kernel does not reduce `String.toInt?`, which reads the bound of a `cmp`
line (grammar/Ops.lean, `Predicate.bound?`), so that `decide` cannot run a row that meets such a line. Three rows of
the rule set hold `cmp` lines: `rule1`, the release row (thirty such lines, on `release_int`, `side_major` and
`snap_release_int`), and `rule3` and `rule4`, the rows on an empty name and on a long name (one such line each, on
`b67p_len`). First, six lemmas, one for each of the three rows over each of the two documents (`releaseA`, `emptyA`,
`longA`, `releaseB`, `emptyB`, `longB`), are shown by `decide_cbv`: over the document the row answers as its table's
last line alone would. `decide_cbv` shows nothing else in this file. Second, the rule set's composition over each
document is the composition with those three rows cut to that line (`compose_cut` of
profiles/PgDeclaredSuperuserCut.lean, by rewriting, with `decide` for its side conditions, that a row emits another
kind than a cut row's relation), and the answer of that one is decided by the kernel.

What `decide_cbv` is (Lean 4.35.0, core: its doc string in Init/Tactics.lean, its source in
Lean/Meta/Tactic/Cbv/Main.lean). It is a finishing tactic for a goal `p` where `p` is a `Decidable` proposition: it
applies `of_decide_eq_true`, then reduces `decide p` by call-by-value normalisation, and closes the goal where the
result is `true`. Its evaluator is proof-producing: it unfolds definitions by their defining equations and applies
matcher equations, each step an equation it gives a proof of, and since the unfolding is propositional it also works
with functions defined by well-founded recursion. What it gives the kernel is a proof term of `decide p = true`, and
the kernel checks that term as it checks any proof. Its doc string says its proofs "do not require trust in the
correctness of the code generator". No native evaluation is used in this file: neither `decide_cbv` nor
`decide +kernel` has the kernel take a compiled evaluator's result on trust. -/

namespace Assure.PgDeclaredSu1.Witness

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserRules Assure.PgDeclaredSuperuserCut

/-! ## The two documents -/

/-- A fact as the driver writes a maker's: known, with no reason, certificate or evidence, its id its kind, a colon
and the sha256 of its identity operands' values as one JSON list. -/
def madeFact (kind sha producer : String) (values : List (String × Value)) : Fact :=
  ⟨kind ++ ":" ++ sha, kind, .known, none, none, [], producer, values⟩

/-- The sha256 of the JSON list `["postgres"]`, the identity of each fact keyed on that name. -/
def shaPostgres : String := "66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740"

/-- The sha256 of the JSON list `["app"]`, the identity of each fact keyed on that name. -/
def shaApp : String := "0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7"

/-- The sha256 of the JSON list `["rogue"]`, the identity of each fact keyed on that name. -/
def shaRogue : String := "493fd6251cd0569fcdfbd543a8f171d5e4986290e0a6cf2aaaa82bbc79ac47a4"

/-- The fact of `pd.decl_admin` for the one declared administrator, `postgres`. -/
def adminFact : Fact :=
  madeFact "pd.decl_admin" shaPostgres "pd_decl_admin" [("name", .str "postgres")]

/-- The fact of `pd.decl_app` for the one declared application, `app`. -/
def appFact : Fact :=
  madeFact "pd.decl_app" shaApp "pd_decl_app" [("name", .str "app")]

/-- The fact of `pd.server_release`: the declared major 16, and the sidecar's release number, the sidecar's major
and the snapshot's release number all held and of that major. -/
def releaseFact : Fact :=
  madeFact "pd.server_release" "37783d3d65169269fb96e2f429fbc58a88e21df4d44dc439f906c954d630471e" "pd_server_release"
    [("doc", .str "server"), ("major", .str "16"), ("side_major", .int 16), ("release_int", .int 160004),
     ("snap_release_int", .int 160004), ("release_held", .bool true), ("side_major_held", .bool true),
     ("snap_release_held", .bool true), ("release_state", .str "held"), ("side_major_state", .str "held"),
     ("snap_release_state", .str "held"), ("release_pair", .str "same")]

/-- A fact of `pd.role` as its maker writes it: the eight values for a row of a role list read whole beside the
declaration. -/
def roleFact (sha name : String) (superuser first : Bool) : Fact :=
  madeFact "pd.role" sha "pd_role"
    [("name", .str name), ("superuser", .bool superuser), ("first_super", .bool first),
     ("first_super_held", .bool true), ("su1_major", .str "16"), ("admins_declared", .str "declared"),
     ("apps_declared", .str "declared"), ("roles_read", .str "complete")]

/-- A fact of `pd.role` as the rows see it: the fact as written, then the read's fills of `is_admin` and
`is_app`. -/
def seenRole (f : Fact) (isAdmin isApp : String) : Fact :=
  { f with values := f.values ++ [("is_admin", .str isAdmin), ("is_app", .str isApp)] }

/-- A fact of `pd.b67p_m7_roster`: one name of the pinned roster. -/
def rosterFact (sha name : String) : Fact :=
  madeFact "pd.b67p_m7_roster" sha "pd_b67p_m7_roster" [("name", .str name)]

/-- The facts of `pd.b67p_m7_roster` at major 16: the fourteen names of the profile's roster file, in its order. -/
def rosterFacts : List Fact :=
  [rosterFact "219c0f34fb5a1527ed232fc56d4bb70de991c50ae5489b025426c189aacd066a" "pg_checkpoint",
   rosterFact "6c7b1c74d8ae77840ba1963383842d84f86584329bfbcbfc3937a74829597004" "pg_create_subscription",
   rosterFact "639335d3ead421d62ce61ddaf1621b01df04afc2bfbdd16f2f114f5c9282d2a6" "pg_database_owner",
   rosterFact "43b98ba34ad9f7fbe2694e4a5790c37ef5f8fc4b3f4f2870c1a0c9dfca7a861e" "pg_execute_server_program",
   rosterFact "4ba8469057aef8171dd998ce5f2756edb1f375a9edd3a6f701ba869f612443b5" "pg_monitor",
   rosterFact "e3cc23ff67f625cbf7a413b1353452ba3d17b3eaeda530f5f55e8917d1272926" "pg_read_all_data",
   rosterFact "52532dd369cb4a9f59b0543c768ddf7d8a017a75dc98d34dfe280e07e8c0f9eb" "pg_read_all_settings",
   rosterFact "1db74ab328e6a47ff2390ea2fb682503275e6f282d19dfc112172c451ce92f0e" "pg_read_all_stats",
   rosterFact "5e4b204d7aae3f18360c524efe0188a16b9232f977d6fd875f30240bfe7f8b7c" "pg_read_server_files",
   rosterFact "bd3376ba50617afee5f97325cfb2a38cc81677480e0a878681215b7ba2b08bd1" "pg_signal_backend",
   rosterFact "9df0767e94cef99094cf6315ec67c0ef322af774e16e493e394a84382b523642" "pg_stat_scan_tables",
   rosterFact "360a56fb795cac4e046a226513dcafd307b721f245f4ac488cedddea0f655229" "pg_use_reserved_connections",
   rosterFact "8a71fc71e2274524b94d2041b22fa472a056f0bb32e994865b97126c21958c84" "pg_write_all_data",
   rosterFact "9296cb7cf1ef8fcf02fd0259eaf1a74d57ccf7fd636588c4acdd24c7455fdd4f" "pg_write_server_files"]

/-- A fact of `pd.b67p_m7_role` as its maker writes it: the four values for a role's name that does not begin with
`pg_`. -/
def roleNameFact (sha name : String) (len : Int) : Fact :=
  madeFact "pd.b67p_m7_role" sha "pd_b67p_m7_role"
    [("b67p_at", .str name), ("b67p_len", .int len), ("b67p_pg", .bool false), ("b67p_major", .str "16")]

/-- A fact of `pd.b67p_m7_role` as the rows see it: the fact as written, then the read's fill of `b67p_pinned`, a
name the roster does not hold. -/
def seenRoleName (f : Fact) : Fact :=
  { f with values := f.values ++ [("b67p_pinned", .str "not_pinned")] }

/-- A fact of `pd.b67p_m7_dname` as its maker writes it: the five values for the first entry of a declared list. -/
def declNameFact (sha list name : String) : Fact :=
  madeFact "pd.b67p_m7_dname" sha "pd_b67p_m7_dname"
    [("b67p_at", .str (list ++ "[0]")), ("b67p_list", .str list), ("b67p_name", .str name),
     ("b67p_roles_read", .str "complete"), ("b67p_held", .bool true)]

/-- A fact of `pd.b67p_m7_dname` as the rows see it: the fact as written, then the read's fill of `b67p_dname_role`,
an entry that is a role. -/
def seenDeclName (f : Fact) : Fact :=
  { f with values := f.values ++ [("b67p_dname_role", .str "role")] }

/-- The fact of `pd.b67p_m7_decl`: the role list read whole. -/
def roleListFact : Fact :=
  madeFact "pd.b67p_m7_decl" "0c6bede04a0ec9787322fa444f5859b5a68dcce96961954df062f3e49a0157ad" "pd_b67p_m7_decl"
    [("b67p_at", .str "declaration"), ("b67p_roles_read", .str "complete")]

/-- The two facts of `pd.b67p_m7_dname` as written, one for the first entry of each declared list. -/
def declNameFacts : List Fact :=
  [declNameFact "ebdf0963ae89f3d37a5ff34d61b1616aa06205d0c862809c644942278ddf7ea0" "administrators" "postgres",
   declNameFact "584117481ccba8fd00aaaca0bcda0c303a6e4210066705409a32b3d8d72eb765" "applications" "app"]

/-- The made-up declaration: major 16, the one administrator `postgres` and the one application `app`. -/
def declA : Declaration := ⟨"16", ["postgres"], ["app"]⟩

/-- The first document as written: the facts as the makers would write them for the declaration, the sidecar file
and the first snapshot, in the order of making. -/
def writtenA : List Fact :=
  [adminFact, appFact, releaseFact, roleFact shaPostgres "postgres" true true,
   roleFact shaApp "app" false false] ++ rosterFacts ++
  [roleNameFact shaPostgres "postgres" 8, roleNameFact shaApp "app" 3] ++ declNameFacts ++ [roleListFact]

/-- The first document as the rows see it: the document as written, each asker of a member lookup with the read's
fills after its own values. -/
def docA : List Fact :=
  [adminFact, appFact, releaseFact, seenRole (roleFact shaPostgres "postgres" true true) "listed" "unlisted",
   seenRole (roleFact shaApp "app" false false) "unlisted" "listed"] ++ rosterFacts ++
  [seenRoleName (roleNameFact shaPostgres "postgres" 8), seenRoleName (roleNameFact shaApp "app" 3)] ++
  declNameFacts.map seenDeclName ++ [roleListFact]

/-- The second document as written: the first with the facts of the second snapshot's third row, `rogue`, which
reads the superuser attribute as true and whose name neither declared list holds. -/
def writtenB : List Fact :=
  [adminFact, appFact, releaseFact, roleFact shaPostgres "postgres" true true,
   roleFact shaApp "app" false false, roleFact shaRogue "rogue" true false] ++ rosterFacts ++
  [roleNameFact shaPostgres "postgres" 8, roleNameFact shaApp "app" 3, roleNameFact shaRogue "rogue" 5] ++
  declNameFacts ++ [roleListFact]

/-- The second document as the rows see it: the document as written, each asker of a member lookup with the read's
fills after its own values. -/
def docB : List Fact :=
  [adminFact, appFact, releaseFact, seenRole (roleFact shaPostgres "postgres" true true) "listed" "unlisted",
   seenRole (roleFact shaApp "app" false false) "unlisted" "listed",
   seenRole (roleFact shaRogue "rogue" true false) "unlisted" "unlisted"] ++ rosterFacts ++
  [seenRoleName (roleNameFact shaPostgres "postgres" 8), seenRoleName (roleNameFact shaApp "app" 3),
   seenRoleName (roleNameFact shaRogue "rogue" 5)] ++
  declNameFacts.map seenDeclName ++ [roleListFact]

/-- The run over the first document, in the shape `RunIs` says the evaluator's run has: the document as written,
then the answers the composition with no kind withheld appends to the document as the rows see it. -/
def runA : List Fact :=
  writtenA ++ (compose rules [] docA).drop docA.length

/-- The run over the second document, in the shape `RunIs` says the evaluator's run has: the document as written,
then the answers the composition with no kind withheld appends to the document as the rows see it. -/
def runB : List Fact :=
  writtenB ++ (compose rules [] docB).drop docB.length

/-! ## The two snapshots and the two servers: the roles view's premise, the collector's step, the own-row premise -/

/-- The first made-up snapshot, as far as the requirement reads it: the two rows of its `roles` list, `postgres`
with the attribute true and `app` with the attribute false. -/
def snapA : Snapshot := ⟨[("postgres", true), ("app", false)]⟩

/-- The second made-up snapshot, as far as the requirement reads it: the first one's two rows, then the row of
`rogue` with the attribute true. -/
def snapB : Snapshot := ⟨[("postgres", true), ("app", false), ("rogue", true)]⟩

/-- The first made-up server: the role catalog stores the attribute as true for `postgres`, as false for `app`, and
holds no other role; the roles view gives those two rows; and `postgres` alone holds the superuser attribute in a
session of its own. -/
def srvA : Server where
  stored := fun n => if n = "postgres" then some true else if n = "app" then some false else none
  view := [("postgres", true), ("app", false)]
  superuser := fun n => n = "postgres"

/-- The second made-up server: the first with a third role `rogue`. Its own row of the role catalog stores the
attribute as true, the roles view gives its row with that attribute, and it holds the superuser attribute in a
session of its own, as `postgres` does. -/
def srvB : Server where
  stored := fun n =>
    if n = "postgres" then some true else if n = "app" then some false else if n = "rogue" then some true else none
  view := [("postgres", true), ("app", false), ("rogue", true)]
  superuser := fun n => n = "postgres" ∨ n = "rogue"

/-- The roles view's premise holds of the first server. -/
theorem viewA : RoleView srvA := by
  intro n b
  have hrows : ∀ p ∈ srvA.view, srvA.stored p.1 = some p.2 := by decide
  refine ⟨fun h => hrows (n, b) h, fun h => ?_⟩
  have h' : (if n = "postgres" then some true else if n = "app" then some false else none) = some b := h
  by_cases h1 : n = "postgres"
  · rw [ite_eq_left h1] at h'
    cases h'
    subst h1
    decide
  · rw [ite_eq_right h1] at h'
    by_cases h2 : n = "app"
    · rw [ite_eq_left h2] at h'
      cases h'
      subst h2
      decide
    · rw [ite_eq_right h2] at h'
      cases h'

/-- The roles view's premise holds of the second server. -/
theorem viewB : RoleView srvB := by
  intro n b
  have hrows : ∀ p ∈ srvB.view, srvB.stored p.1 = some p.2 := by decide
  refine ⟨fun h => hrows (n, b) h, fun h => ?_⟩
  have h' : (if n = "postgres" then some true else if n = "app" then some false
      else if n = "rogue" then some true else none) = some b := h
  by_cases h1 : n = "postgres"
  · rw [ite_eq_left h1] at h'
    cases h'
    subst h1
    decide
  · rw [ite_eq_right h1] at h'
    by_cases h2 : n = "app"
    · rw [ite_eq_left h2] at h'
      cases h'
      subst h2
      decide
    · rw [ite_eq_right h2] at h'
      by_cases h3 : n = "rogue"
      · rw [ite_eq_left h3] at h'
        cases h'
        subst h3
        decide
      · rw [ite_eq_right h3] at h'
        cases h'

/-- The collector's step holds of the first server and the first snapshot: the snapshot's role list and the rows the
server's roles view gives are one list. -/
theorem collectedA : Collected srvA snapA :=
  fun _ _ => Iff.rfl

/-- The collector's step holds of the second server and the second snapshot: the snapshot's role list and the rows
the server's roles view gives are one list. -/
theorem collectedB : Collected srvB snapB :=
  fun _ _ => Iff.rfl

/-- The own-row premise's sentence, both ways, holds of the first server: a role holds the superuser attribute in a
session of its own where its own row of the role catalog stores the attribute as true, and nowhere else. -/
theorem ownA : OwnRow srvA := by
  intro n
  show n = "postgres" ↔
    (if n = "postgres" then some true else if n = "app" then some false else none) = some true
  by_cases h1 : n = "postgres"
  · rw [ite_eq_left h1]
    exact ⟨fun _ => rfl, fun _ => h1⟩
  · rw [ite_eq_right h1]
    by_cases h2 : n = "app"
    · rw [ite_eq_left h2]
      exact ⟨fun h => absurd h h1, fun h => by cases h⟩
    · rw [ite_eq_right h2]
      exact ⟨fun h => absurd h h1, fun h => by cases h⟩

/-- The own-row premise's sentence, both ways, holds of the second server: a role holds the superuser attribute in a
session of its own where its own row of the role catalog stores the attribute as true, and nowhere else. -/
theorem ownB : OwnRow srvB := by
  intro n
  show n = "postgres" ∨ n = "rogue" ↔
    (if n = "postgres" then some true else if n = "app" then some false
      else if n = "rogue" then some true else none) = some true
  by_cases h1 : n = "postgres"
  · rw [ite_eq_left h1]
    exact ⟨fun _ => rfl, fun _ => Or.inl h1⟩
  · rw [ite_eq_right h1]
    by_cases h2 : n = "app"
    · rw [ite_eq_left h2]
      refine ⟨fun h => ?_, fun h => by cases h⟩
      rcases h with h | h
      · exact absurd h h1
      · exact absurd (h2.symm.trans h) (by decide)
    · rw [ite_eq_right h2]
      by_cases h3 : n = "rogue"
      · rw [ite_eq_left h3]
        exact ⟨fun _ => rfl, fun _ => Or.inr h3⟩
      · rw [ite_eq_right h3]
        exact ⟨fun h => h.elim (fun h => absurd h h1) (fun h => absurd h h3), fun h => by cases h⟩

/-! ## The facts are true, the fill is written, the document's condition holds, the rows see the written document -/

/-- The facts are true of a snapshot and a declaration where seven checks hold, each of the document, the snapshot's
role list and the declaration alone: the declared administrators stand in the document, and the declared
applications; each fact of `pd.role` that reads a name and an attribute has that row in the snapshot's list; each
word a fact reads under `su1_major` or `major` is the declaration's major; each name a fact of `pd.decl_admin`
reads is a declared administrator, and each a fact of `pd.decl_app` reads a declared application; and every row of
the snapshot's list stands as a fact of `pd.role` of its name. -/
theorem facts_of_checks {snap : Snapshot} {decl : Declaration} {doc : List Fact}
    (hadmins : AdminsStand decl doc) (happs : AppsStand decl doc)
    (hrole : ∀ f ∈ doc, f.kind = "pd.role" → ∀ n : String, f.getV "name" = some n →
      (f.getV "superuser" = some "true" → (n, true) ∈ snap.roles) ∧
      (f.getV "superuser" = some "false" → (n, false) ∈ snap.roles))
    (hmajor : ∀ f ∈ doc, (∀ w : String, f.getV "su1_major" = some w → decl.major = w) ∧
      ∀ w : String, f.getV "major" = some w → decl.major = w)
    (hadmin : ∀ f ∈ doc, f.kind = "pd.decl_admin" → ∀ n : String, f.getV "name" = some n → n ∈ decl.administrators)
    (happ : ∀ f ∈ doc, f.kind = "pd.decl_app" → ∀ n : String, f.getV "name" = some n → n ∈ decl.applications)
    (hlist : ∀ p ∈ snap.roles, ∃ g ∈ doc, g.kind = "pd.role" ∧ g.getV "name" = some p.1) :
    FactsTrue snap decl doc :=
  fun f hf _ =>
    ⟨fun hk => ⟨hrole f hf hk, (hmajor f hf).1, fun _ => hadmins, fun _ => happs⟩,
      fun hk n hn => ⟨hadmin f hf hk n hn, hadmins⟩, happ f hf, fun _ => (hmajor f hf).2,
      fun _ _ _ n b hv => hlist (n, b) hv⟩

/-- The facts of the first document are true of the first snapshot and the declaration. -/
theorem factsA : FactsTrue snapA declA docA :=
  facts_of_checks (by unfold AdminsStand; decide +kernel) (by unfold AppsStand; decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- The facts of the second document are true of the second snapshot and the declaration. -/
theorem factsB : FactsTrue snapB declA docB :=
  facts_of_checks (by unfold AdminsStand; decide +kernel) (by unfold AppsStand; decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- Every word of a member lookup on the first document was written from the document. -/
theorem fillA : FillWritten members docA := by
  intro m hm
  simp only [members, List.mem_cons, List.mem_nil_iff, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl <;> rw [Member.written_single] <;> decide +kernel

/-- Every word of a member lookup on the second document was written from the document. -/
theorem fillB : FillWritten members docB := by
  intro m hm
  simp only [members, List.mem_cons, List.mem_nil_iff, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl <;> rw [Member.written_single] <;> decide +kernel

/-- The document's condition holds of the first document. -/
theorem conditionA : DocumentCondition rules members docA :=
  condition_of_checks (by decide +kernel) (by decide +kernel)

/-- The document's condition holds of the second document. -/
theorem conditionB : DocumentCondition rules members docB :=
  condition_of_checks (by decide +kernel) (by decide +kernel)

/-- The first document the rows see is the first document as written, with the fills. -/
theorem seenA : SeenDocument writtenA docA :=
  seen_of_check (by decide +kernel) (by decide +kernel)

/-- The second document the rows see is the second document as written, with the fills. -/
theorem seenB : SeenDocument writtenB docB :=
  seen_of_check (by decide +kernel) (by decide +kernel)

/-! ## The run -/

/-- Over the first document the release row answers as its last line alone would. -/
theorem releaseA : rule1.answers docA = (lastLine rule1).answers docA := by
  decide_cbv

/-- Over the first document the row on an empty name answers as its last line alone would. -/
theorem emptyA : rule3.answers docA = (lastLine rule3).answers docA := by
  decide_cbv

/-- Over the first document the row on a long name answers as its last line alone would. -/
theorem longA : rule4.answers docA = (lastLine rule4).answers docA := by
  decide_cbv

/-- Over the second document the release row answers as its last line alone would. -/
theorem releaseB : rule1.answers docB = (lastLine rule1).answers docB := by
  decide_cbv

/-- Over the second document the row on an empty name answers as its last line alone would. -/
theorem emptyB : rule3.answers docB = (lastLine rule3).answers docB := by
  decide_cbv

/-- Over the second document the row on a long name answers as its last line alone would. -/
theorem longB : rule4.answers docB = (lastLine rule4).answers docB := by
  decide_cbv

/-- The run over the first document answers the obligation `holds`. -/
theorem answersA : Answers runA "holds" := by
  unfold runA
  rw [compose_cut releaseA emptyA longA]
  unfold Answers
  decide +kernel

/-- The run over the second document answers the obligation `fails`. -/
theorem answersB : Answers runB "fails" := by
  unfold runB
  rw [compose_cut releaseB emptyB longB]
  unfold Answers
  decide +kernel

/-! ## The witness -/

/-- THE WITNESS OF `holds`: of the first server, the first snapshot, the declaration and the first document, the six
hypotheses of `Statement` hold together, and the run, the document as written then the rows' answers, answers
`holds`. -/
theorem witness_holds : RoleView srvA ∧ Collected srvA snapA ∧ FactsTrue snapA declA docA ∧ FillWritten members docA ∧
    DocumentCondition rules members docA ∧ RunIs rules docA runA ∧ Answers runA "holds" :=
  ⟨viewA, collectedA, factsA, fillA, conditionA, ⟨[], writtenA, seenA, rfl⟩, answersA⟩

/-- THE WITNESS OF `fails`: of the second server, the second snapshot, the same declaration and the second document,
the six hypotheses of `Statement` hold together, and the run, the document as written then the rows' answers,
answers `fails`. -/
theorem witness_fails : RoleView srvB ∧ Collected srvB snapB ∧ FactsTrue snapB declA docB ∧ FillWritten members docB ∧
    DocumentCondition rules members docB ∧ RunIs rules docB runB ∧ Answers runB "fails" :=
  ⟨viewB, collectedB, factsB, fillB, conditionB, ⟨[], writtenB, seenB, rfl⟩, answersB⟩

/-- THE TWO HALVES OF THE OWN-ROW PREMISE hold of both servers: a role of either holds the superuser attribute only
where its own row stores it as true, and holds it wherever its own row stores it as true. They are no hypotheses of
`Statement`. With `witness_holds` and `witness_fails` they show that the hypotheses of the in-session reading
(`SessionStatement`) hold together of each server, with the same answered run. -/
theorem witness_halves : OwnRowOnly srvA ∧ OwnRowSuffices srvA ∧ OwnRowOnly srvB ∧ OwnRowSuffices srvB :=
  ⟨((ownRow_iff srvA).mp ownA).1, ((ownRow_iff srvA).mp ownA).2, ((ownRow_iff srvB).mp ownB).1,
    ((ownRow_iff srvB).mp ownB).2⟩

/-- THE PROVED STATEMENT, TAKEN AT THE TWO WITNESSES: the sentence is true of the first server's own rows and false of
the second's, by `statement_served` (profiles/PgDeclaredSu1Proof.lean) and nothing read from the servers but the six
hypotheses. -/
theorem witness_sentence : Su1Stored srvA declA ∧ ¬ Su1Stored srvB declA :=
  ⟨(statement_served srvA snapA declA docA runA viewA collectedA factsA fillA conditionA
      ⟨[], writtenA, seenA, rfl⟩).1 answersA,
    (statement_served srvB snapB declA docB runB viewB collectedB factsB fillB conditionB
      ⟨[], writtenB, seenB, rfl⟩).2 answersB⟩

/-- The in-session reading, taken at the two witnesses under both halves of the own-row premise: the in-session
sentence is true of the first server and false of the second, by `session_served`. -/
theorem witness_in_session : Su1 srvA declA ∧ ¬ Su1 srvB declA :=
  ⟨((session_served srvA snapA declA docA runA viewA collectedA factsA fillA conditionA
      ⟨[], writtenA, seenA, rfl⟩).2 witness_halves.1 witness_halves.2.1).1 answersA,
    ((session_served srvB snapB declA docB runB viewB collectedB factsB fillB conditionB
      ⟨[], writtenB, seenB, rfl⟩).2 witness_halves.2.2.1 witness_halves.2.2.2).2 answersB⟩

end Assure.PgDeclaredSu1.Witness
