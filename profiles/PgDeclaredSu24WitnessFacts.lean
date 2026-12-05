import profiles.PgDeclaredSu23Proof
import profiles.PgDeclaredSu4Proof
import profiles.PgDeclaredSuperuserCut
import profiles.RuleSetCheck

/-! A part of the witness for SU-2, SU-3 and SU-4 (profiles/PgDeclaredSu24Witness.lean, whose opening text
says what the witness is and what it does not establish). This part holds the made-up systems (the
declaration, the two snapshots and the two servers), the facts of the first group's makers and of
`pd.su_case`, the two documents and the two runs; the proof that the facts of each document are true of its
snapshot and the declaration (`factsA`, `factsB`); the collector's steps and each document's condition under
the joined rows and lookups (`conditionA`, `conditionB`); and the joined composition with the three rows that
hold `cmp` lines cut to their last line, which over a document of this form is the joined one
(`compose_cut_of`). -/

namespace Assure.PgDeclaredSu24.Witness

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSu24 Assure.PgDeclaredSuperuserJoined
  Assure.PgDeclaredSuperuserCut

/-! ## The made-up systems: the declaration, the two snapshots and the two servers -/

/-- The names of both snapshots' `roles` list, in its order: `postgres`, `app`, `dbown`, `bob` and the collecting
account `collector`, then the fourteen names of the pinned list at major 16. -/
def roleNames : List String :=
  ["postgres", "app", "dbown", "bob", "collector"] ++ roster16

/-- The collecting account the collection block of both snapshots names: a name of the role list, of the identifier
form, not `PUBLIC` and not beginning with `pg_`. -/
def collAcct : String :=
  "collector"

/-- The privileges the collection block of both snapshots lists: one read-only collection role, a name of the pinned
list at major 16, of which the account is the member of a row of both lists. -/
def collPrivs : List String :=
  ["pg_read_all_stats"]

/-- The rows of the first snapshot's `memberships` list, each as its member and its role: `app` is a member of
`pg_read_server_files`, of `pg_read_all_data`, of `pg_signal_backend` and of `dbown`, the current database's owner;
the three stock rows of major 16 make `pg_monitor` a member of `pg_read_all_settings`, `pg_read_all_stats` and
`pg_stat_scan_tables`; and the collecting account `collector` is a member of `pg_read_all_stats`, the row the
collection block's privilege names. -/
def rowsA : List (String × String) :=
  [("app", "pg_read_server_files"), ("app", "pg_read_all_data"), ("app", "pg_signal_backend"), ("app", "dbown"),
   ("pg_monitor", "pg_read_all_settings"), ("pg_monitor", "pg_read_all_stats"), ("pg_monitor", "pg_stat_scan_tables"),
   ("collector", "pg_read_all_stats")]

/-- The rows of the second snapshot's `memberships` list: the first snapshot's rows, then four rows that make `bob`
a member of the same four roles as `app`. -/
def rowsB : List (String × String) :=
  rowsA ++ [("bob", "pg_read_server_files"), ("bob", "pg_read_all_data"), ("bob", "pg_signal_backend"),
    ("bob", "dbown")]

/-- The declaration's `permitted` map: the list `["app"]` under each of `pg_read_server_files`, `pg_read_all_data`,
`pg_signal_backend` and `pg_database_owner`, and no key for any other name. -/
def permittedOf (t : String) : Option (List String) :=
  if t = "pg_read_server_files" then some ["app"] else if t = "pg_read_all_data" then some ["app"]
  else if t = "pg_signal_backend" then some ["app"] else if t = "pg_database_owner" then some ["app"] else none

/-- The made-up declaration, as these requirements read it: major 16, the `permitted` map above and the database
owner `dbown`. -/
def decl : Declaration := ⟨"16", permittedOf, some "dbown"⟩

/-- The first made-up snapshot, as these requirements read it: the nineteen names, the first list of membership
rows, `dbown` the owner of the one database marked current, and the collection block the maker reads `complete`:
the account `collector` with the privileges `["pg_read_all_stats"]`. -/
def snapA : Snapshot := ⟨roleNames, rowsA, some "dbown", some (collAcct, collPrivs)⟩

/-- A snapshot of the made-up system over a list of membership rows: the nineteen names, the rows, `dbown` the
owner of the database marked current, and the collection block of the account and its privileges. Both snapshots
are of this form. -/
def snapOf (es : List (String × String)) : Snapshot := ⟨roleNames, es, some "dbown", some (collAcct, collPrivs)⟩

/-- The second made-up snapshot: the first with the second list of membership rows. -/
def snapB : Snapshot := ⟨roleNames, rowsB, some "dbown", some (collAcct, collPrivs)⟩

/-- The first made-up server: its membership catalog holds the first list's rows and no other, and `dbown` owns the
database the snapshot was taken in. -/
def srvA : Server := ⟨rowsA, some "dbown"⟩

/-- The second made-up server: its membership catalog holds the second list's rows and no other, and `dbown` owns
the database the snapshot was taken in. -/
def srvB : Server := ⟨rowsB, some "dbown"⟩

/-! ## The facts of the first group's makers -/

/-- A fact as the driver writes a maker's: known, with no reason, certificate or evidence, its id its kind, a colon
and the sha256 of its identity operands' values as one JSON list. -/
def madeFact (kind sha producer : String) (values : List (String × Value)) : Fact :=
  ⟨kind ++ ":" ++ sha, kind, .known, none, none, [], producer, values⟩

/-- The fact of `pd.decl_admin` for the one declared administrator, `postgres`. -/
def adminFact : Fact :=
  madeFact "pd.decl_admin" "66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740" "pd_decl_admin"
    [("name", .str "postgres")]

/-- The fact of `pd.decl_app` for the one declared application, `app`. -/
def appFact : Fact :=
  madeFact "pd.decl_app" "0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7" "pd_decl_app"
    [("name", .str "app")]

/-- The fact of `pd.server_release`: the declared major 16, and the sidecar's release number, the sidecar's major
and the snapshot's release number all held and of that major. -/
def releaseFact : Fact :=
  madeFact "pd.server_release" "37783d3d65169269fb96e2f429fbc58a88e21df4d44dc439f906c954d630471e" "pd_server_release"
    [("doc", .str "server"), ("major", .str "16"), ("side_major", .int 16), ("release_int", .int 160004),
     ("snap_release_int", .int 160004), ("release_held", .bool true), ("side_major_held", .bool true),
     ("snap_release_held", .bool true), ("release_state", .str "held"), ("side_major_state", .str "held"),
     ("snap_release_state", .str "held"), ("release_pair", .str "same")]

/-- Each name of the role list, in its order, with the sha256 of the JSON list of the name alone, its length in
code points and whether it begins with `pg_`. -/
def roleRows : List (String × String × Int × Bool) :=
  [
   ("postgres", "66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740", 8, false),
   ("app", "0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7", 3, false),
   ("dbown", "7da4c77e0461c15812052b9a8ee88a3bc8b8db40a7bc157e23e1c5893b2e1ca4", 5, false),
   ("bob", "f66a356712d109b9fbcae888a8abdc05fe334192de851838ea966e3bca0dadb1", 3, false),
   ("collector", "18cd6fb84e37dc87b820403c60ffd0d112d8756f6c8891c9d64357853e06c1bf", 9, false),
   ("pg_checkpoint", "219c0f34fb5a1527ed232fc56d4bb70de991c50ae5489b025426c189aacd066a", 13, true),
   ("pg_create_subscription", "6c7b1c74d8ae77840ba1963383842d84f86584329bfbcbfc3937a74829597004", 22, true),
   ("pg_database_owner", "639335d3ead421d62ce61ddaf1621b01df04afc2bfbdd16f2f114f5c9282d2a6", 17, true),
   ("pg_execute_server_program", "43b98ba34ad9f7fbe2694e4a5790c37ef5f8fc4b3f4f2870c1a0c9dfca7a861e", 25, true),
   ("pg_monitor", "4ba8469057aef8171dd998ce5f2756edb1f375a9edd3a6f701ba869f612443b5", 10, true),
   ("pg_read_all_data", "e3cc23ff67f625cbf7a413b1353452ba3d17b3eaeda530f5f55e8917d1272926", 16, true),
   ("pg_read_all_settings", "52532dd369cb4a9f59b0543c768ddf7d8a017a75dc98d34dfe280e07e8c0f9eb", 20, true),
   ("pg_read_all_stats", "1db74ab328e6a47ff2390ea2fb682503275e6f282d19dfc112172c451ce92f0e", 17, true),
   ("pg_read_server_files", "5e4b204d7aae3f18360c524efe0188a16b9232f977d6fd875f30240bfe7f8b7c", 20, true),
   ("pg_signal_backend", "bd3376ba50617afee5f97325cfb2a38cc81677480e0a878681215b7ba2b08bd1", 17, true),
   ("pg_stat_scan_tables", "9df0767e94cef99094cf6315ec67c0ef322af774e16e493e394a84382b523642", 19, true),
   ("pg_use_reserved_connections", "360a56fb795cac4e046a226513dcafd307b721f245f4ac488cedddea0f655229", 27, true),
   ("pg_write_all_data", "8a71fc71e2274524b94d2041b22fa472a056f0bb32e994865b97126c21958c84", 17, true),
   ("pg_write_server_files", "9296cb7cf1ef8fcf02fd0259eaf1a74d57ccf7fd636588c4acdd24c7455fdd4f", 21, true)]

/-- A fact of `pd.role` as its maker writes it: the eight values for a row of a role list read whole beside the
declaration. Only `postgres` reads `superuser` and `first_super` as true. -/
def roleFact (p : String × String × Int × Bool) : Fact :=
  madeFact "pd.role" p.2.1 "pd_role"
    [("name", .str p.1), ("superuser", .bool (p.1 == "postgres")), ("first_super", .bool (p.1 == "postgres")),
     ("first_super_held", .bool true), ("su1_major", .str "16"), ("admins_declared", .str "declared"),
     ("apps_declared", .str "declared"), ("roles_read", .str "complete")]

/-- A fact of `pd.role` as the rows see it: the fact as written, then the read's fills of `is_admin` and `is_app`. -/
def seenRole (p : String × String × Int × Bool) : Fact :=
  let f := roleFact p
  { f with values := f.values ++ [("is_admin", .str (if p.1 = "postgres" then "listed" else "unlisted")),
    ("is_app", .str (if p.1 = "app" then "listed" else "unlisted"))] }

/-- The facts of `pd.b67p_m7_roster` at major 16: the fourteen names of the profile's roster file, in its order,
each with the sha256 of the JSON list of the name alone. -/
def rosterFacts : List Fact :=
  (roleRows.drop 5).map (fun p => madeFact "pd.b67p_m7_roster" p.2.1 "pd_b67p_m7_roster" [("name", .str p.1)])

/-- A fact of `pd.b67p_m7_role` as its maker writes it: the four values for a name of the role list. -/
def roleNameFact (p : String × String × Int × Bool) : Fact :=
  madeFact "pd.b67p_m7_role" p.2.1 "pd_b67p_m7_role"
    [("b67p_at", .str p.1), ("b67p_len", .int p.2.2.1), ("b67p_pg", .bool p.2.2.2), ("b67p_major", .str "16")]

/-- A fact of `pd.b67p_m7_role` as the rows see it: the fact as written, then the read's fill of `b67p_pinned`:
`pinned` for a name of the roster, `not_pinned` for another. -/
def seenRoleName (p : String × String × Int × Bool) : Fact :=
  let f := roleNameFact p
  { f with values := f.values ++ [("b67p_pinned", .str (if p.2.2.2 then "pinned" else "not_pinned"))] }

/-- A fact of `pd.b67p_m7_dname` as its maker writes it: the five values for the first entry of a declared list. -/
def declNameFact (sha list name : String) : Fact :=
  madeFact "pd.b67p_m7_dname" sha "pd_b67p_m7_dname"
    [("b67p_at", .str (list ++ "[0]")), ("b67p_list", .str list), ("b67p_name", .str name),
     ("b67p_roles_read", .str "complete"), ("b67p_held", .bool true)]

/-- A fact of `pd.b67p_m7_dname` as the rows see it: the fact as written, then the read's fill of `b67p_dname_role`,
an entry that is a role. -/
def seenDeclName (f : Fact) : Fact :=
  { f with values := f.values ++ [("b67p_dname_role", .str "role")] }

/-- The two facts of `pd.b67p_m7_dname` as written, one for the first entry of each declared list. -/
def declNameFacts : List Fact :=
  [declNameFact "ebdf0963ae89f3d37a5ff34d61b1616aa06205d0c862809c644942278ddf7ea0" "administrators" "postgres",
   declNameFact "584117481ccba8fd00aaaca0bcda0c303a6e4210066705409a32b3d8d72eb765" "applications" "app"]

/-- The fact of `pd.b67p_m7_decl`: the role list read whole. -/
def roleListFact : Fact :=
  madeFact "pd.b67p_m7_decl" "0c6bede04a0ec9787322fa444f5859b5a68dcce96961954df062f3e49a0157ad" "pd_b67p_m7_decl"
    [("b67p_at", .str "declaration"), ("b67p_roles_read", .str "complete")]

/-- The fact of `pd.collector`, the one its maker writes for every document: the sidecar file holds no member
`collector`, so the state is `side_unread` and the tool and its sum are null. No joined row reads it. -/
def collectorFact : Fact :=
  madeFact "pd.collector" "18cd6fb84e37dc87b820403c60ffd0d112d8756f6c8891c9d64357853e06c1bf" "pd_collector"
    [("doc", .str "collector"), ("tool", .null), ("tool_sum", .null), ("tool_state", .str "side_unread")]

/-! ## The facts of `pd.su_case` -/

/-- The maker's `reach` for a role and a target over a list of membership rows that no row continues (no row's role
is another row's member, `rows_short`), so that the roles reached from a role are the roles of its own rows:
`member` where the list holds the pair and the target is not the role, `not_member` otherwise. -/
def reachWord (es : List (String × String)) (r t : String) : String :=
  if (r, t) ∈ es ∧ r ≠ t then "member" else "not_member"

/-- The maker's `permitted` for a target and a role: `no_key` where the map holds no key for the target, `listed`
where the target's list names the role, `unlisted` where it does not. -/
def permWord (t r : String) : String :=
  match permittedOf t with
  | none => "no_key"
  | some l => if r ∈ l then "listed" else "unlisted"

/-- The maker's `stock` for a role and a target: the role is a name of the roster, the pair is a stock pair of
major 16, and the list holds the pair as a row. -/
def stockOf (es : List (String × String)) (r t : String) : Bool :=
  decide (r ∈ roster16 ∧ ("16", r, t) ∈ stockPairs ∧ (r, t) ∈ es)

/-- The maker's `owner_reach` for a role, the declared owner being `dbown` and no row continuing another:
`is_owner` for `dbown`, `reaches` where the list holds the pair of the role and `dbown`, `not_reaches` otherwise. -/
def ownerReach (es : List (String × String)) (r : String) : String :=
  if r = "dbown" then "is_owner" else if (r, "dbown") ∈ es then "reaches" else "not_reaches"

/-- The maker's `collected` for a role and a target, the collection block being read `complete`: the role is the
block's account, the target a privilege the block lists and one of the four read-only collection roles. -/
def collectedOf (r t : String) : Bool :=
  decide (r = collAcct ∧ t ∈ collPrivs ∧ t ∈ collectionRoles)

/-- A fact of `pd.su_case` as its maker writes it for one role and one target, over a list of membership rows: the
seventeen operands in the kind's order, for the made-up declaration, a list read `complete`, the collection block
read `complete`, the owner `dbown` both declared and shown for the current database, and every target a name of the
role list. -/
def caseFact (es : List (String × String)) (sha r t : String) : Fact :=
  madeFact "pd.su_case" sha "pd_su_case"
    [("role", .str r), ("target", .str t), ("target_class", .str (classOf t)), ("major", .str "16"),
     ("edges_read", .str "complete"), ("reach", .str (reachWord es r t)), ("permitted", .str (permWord t r)),
     ("stock", .bool (stockOf es r t)), ("collection_read", .str "complete"),
     ("collected", .bool (collectedOf r t)),
     ("owner_state", .str "role"), ("owner_reach", .str (ownerReach es r)), ("roles_read", .str "complete"),
     ("target_listed", .bool true), ("stock_pinned", .bool true), ("role_on_roster", .bool (decide (r ∈ roster16))),
     ("owner_current", .str "same")]

/-- For each name of the role list, in its order, the sha256 of the JSON list of the name and a target, for each
target of the pinned list at major 16 in its order. -/
def caseShas : List (List String) :=
  [
   ["70e199eaef489c1137f6561f223743c30231da56761d025b58b86eeb77f80765",
    "8b27da32adb592eadf9f2edf7b14d03a33b3a806febfc6f06bb6ce0682342169",
    "299227cd48b8cae39d6c698754c965a2d677ebf7a9587a4ef0cc49771dc22a2a",
    "1325b9c3056f0b33a06b4cdc0fc40c47538399a033dfa3d4d4329fefa4fc9e95",
    "23573b2febac6e934542165aef76091bd1e1db11730eb89a43e61a0ddf909ab9",
    "d891725e65839fea037ef5cdf42a90eae1c1d090c368709988294f373a6554b1",
    "804580131d27c72f3f0a86bf651939d29b7284f4a37a66258d25cecafb1ad0fc",
    "a319ebfb02a01000a15532143fec7dbbf1ff3dcb96b4c5b4f13facda03112fab",
    "06926a6f80903e72546556ce0f43830eccbde4580d773a835c50ffd60644c367",
    "5e12567ed1ce852337172a3bc56759163b90e6f672d9219e8acaa8a4d92d6e73",
    "05adcdd765553f2dbb8ace6b65f377ac4eb16fbd130306c2cf0f50801c047c8a",
    "484c9ccf1128376686dae96612f16e37534efc7e5ff711ae9cde9952eed0b25a",
    "ffed4522f910e36a11f5539669800ef5a115036eff721b49f8968f47233e6b3b",
    "68c358a0072473d651fd33988b4586ba759ba7b4532598332a7489aca41b848b"],
   ["f2b09d8a78e876396052caedec14a2ecc4b20442386e339c6da34f298364e47d",
    "07be60203e28610a991f44d17fbafd8d78254753b4e4f2ded4bfe6a5674ee6f1",
    "9170d62dd92415c3a004364ff3c9b82a112bcfbbebba3f620237c3bf2b5c11dd",
    "de9fcabeb6300336116200d1ae7a7fa7e285695230ec0063475e15cd97715560",
    "87df83cb47f9ae77f138795d203ec4b3449327dabcb90aadf9a1f9a1200117ca",
    "dd39505f0470d25de6b7b7454d5d2599869dbea6740a0fae1258557c7e6ca5b1",
    "c8007e364ceba44ea4e665d6db43d7e7bac759fe909d7f42089b04be790ba70b",
    "5f2286ef4e978f955ac024ae1a259d3bb46c5e68ebf406ae82c39a2596ce8787",
    "a6ecfa4fd7eebf211c82b39aa329cf9fd686a9d8ac3aa814574a0ebad0d3df31",
    "017aa9964506c2840508207a323175aa1eb8ff6162515928879279cfc7989d66",
    "efe343aa49d2aca029b40e51a2a5a8535af6fd64310995fabb640b9ff61f5d6c",
    "e6b00c32cbe4aef651396d124b390d0d36624c35b994c5dd137805699f7ec37b",
    "b16c359ce272982cd7c067286a3f8c8f02fe63c6d754e0253a01cf3c1c6906ee",
    "c76c39cc85721c99d9c7973c9a89c0351135e21bb1f35c471e3e2901fa8e5568"],
   ["5e00df446bc7a649325ceb87de69d07acfc75c42d5cee0119eb9acea9b924f88",
    "43658fa915ec129697a7b0abe47564df7de7e310a209098ab9e00548005e6f0f",
    "a09991a5d4d84a1ad17163f5f8dcd3899558c33ab64917025cb2cfb14eb6b038",
    "007f39e0493ddcbc30f155f6ae7fde9132e24c17c710a40339ebfadae1e48835",
    "c005a122315e88049da64cc6876f1c3c24c4fb0786e1d1fac68b11e93d81a0ab",
    "3e4158dac6fa42c82adcf849af6e00422f83208723003bad054b8423de837ae4",
    "a88aee9c3c90dfb2ecc600ccbcd3ef1b773513d1f447e97b649dd5fb8af91bd9",
    "98a87fa57d8f2cf907690292d3728871b0865b0245d56b84414f466620234d05",
    "3576b069ba00eb66f7f150ccc8c7174e6ed92c8c2900f6b2c566630c30ec0c3d",
    "686b0250a9fa35a99b16acaacb1767a142ac586bb9ea5c25b8dbe1be2fe14402",
    "01e20078dace0763aa421f91fc81088fd9f0ca9e347c95aa14697d74c34ebf80",
    "565d7276694f31b94b925f2fd3f3a76bd1253fc43fa429f6afa23df5f11291f5",
    "4bd4e2c9987f0ab8177d615b7491139932813c7573bb81e0feb17b3044d7eb15",
    "cb3e32573dafaa79d8c56bdcb59527073e0b55c528de3dfedd2b91ae54c433e5"],
   ["9fb8f4af8a296561aaaa906dc929fff002167450366f9205382aa43a6af978a3",
    "451b555c386c74f9327c1c5c9f1d478f21269bc52c09019751676d5d39785583",
    "bc367c47490754320936168d13ac5395ab0386df7b6b15d84f95b41b719aaf7c",
    "dcf5d8c4ffa1621ce8da9dd340f8d301e450d1fcac952770c6690b96b5b952f3",
    "fed75037829541524983e7ee9949a7d7cd7754416214773a4af8c6f2612de0d8",
    "8bb9fae419b30d70afd37111a68be1016e7e85ebdee789b2c2bfe8c24977ef9f",
    "4db99faf7f67479b73671b69bbd1b5f4261f9f325d2bc53db27e302ea771994f",
    "590e8ae2fd28204f58d3239d20784734cf25aae73450c8a384b4fff91111badc",
    "dc17d547eaf0424bad31488cf9d0965db0d3e02a52ac853622afb2aab4bbee02",
    "69bac8f94c916fc1a05d78666e6545a237277e1501dbf25f52e08bc35380f08b",
    "0bee69300bb994b690583e4d7e54fe70d2ed711e65bb1eff950a710e75f57bbe",
    "fbac47773ae3fc2004784252f3e30a555a47a6db5f90859170fbafc15f13cbc6",
    "077409c3a1562ebcb8db31e9045ec641a55b7111529cf6f86477589133c449d9",
    "5d8291516fb2ee5e1fd577303e3b16e41ba1b37c4b6c12f06c801a154347754d"],
   ["e1e8778660f6db522839eecdcc2a18684ee3e09ce4411bb922dc9d4685c81c7d",
    "86bfc910b81fc45f44be65be0b67559b98f7c586922f10547a53206feade65fa",
    "365f3a214986614b371323768c4ea22bf8cae5d8a6488458651100dfa8860f46",
    "f6fc2fef2f29bd1104935d3ec3895cc836c5fc6123d599b97a90f54bc66318d5",
    "1a67aa63db3c1898e1bed9fde802d27b0388ee3fa6132768572ba3754fb3ec25",
    "a8496cd188688a7a412dea5789bfb498dbb0ef13897336587ffd62ade0549e4a",
    "5672ff1c5eeef6adeec0067d1c410a3d627438e1d5281ac4570bc2524d7e7688",
    "cc005e8c8e4adb745350475e4cd690c937ac249484a23a2b2534e0a69d224df9",
    "afd53abbe8efe8292d8870993524a5e1c58121de0997c75d6c8c946c936c31a0",
    "77ec08de36e011e85b56af353627396c8ff6eb45ff36b4ff6f4d4e48265f02d4",
    "94da58f6a91fe80ef97f1b7a8b1b27a4906e89690edc7eaea1aef766ec55e0b4",
    "d71e51f158a6e6b36ff24381abe99a826424da914ce6f506661b21ca25639125",
    "b71dfe63173ec9b21c1377cb9e6d942c5ef96bf23d589b578048e74fffcee198",
    "614aa6d9d45692194a5393e8dc2a8681800a0ab992f9989713945587a4df5d16"],
   ["6cd063f5c6fbae5f459e8dac49f2223e460037cbceb6c736e9a284c37a028984",
    "fe07bde3f2105b650647ec51be8b7e8e99fa8c26d8f2c877a8b3d06114c677a5",
    "836f0c2140c800b73cce6a5fbfa21236c2fb3867e77428a6312ad47ec97d3f3e",
    "10c5b0189fe510e2ea3235ea384b6626732ad067edf8bd6dceb19e91e0a9e877",
    "4e1bebe7a9432ce7dad1ba3d27e47965d715147ba8a2e1ee4385785d794f88f5",
    "a6ff99050b408f076155a1620e0586a65a3cb13c9a6bb081c74467cc3be504df",
    "95b3e2a71fa6ad42eff46d3afa736d527a0cf91a1124ddb7b6f159cb0bb21e6b",
    "c84ccc1b1d1fe68b66acda45410b9d7c92e157a0e287f0344a1e6ef6398fe759",
    "cf73858f78655890c59ac8a491d01e0d49717ed079b88e896e98dcdd0dcb64e9",
    "227550325709baf7fdd14366c3a935b6e7674cdc28ee0eb0a0a3954ec2ab7828",
    "1c9aca43b91960605c957c0b20ef5b28e72bc11212ae80266f523c29dee13f7f",
    "abb296ebfe0ae459367904674ae76a87a73141b44230fc1d59fcbe85c3477939",
    "12280263c20deb0c7530a5586235c3c40990eaca149f631db61d03306a3d9c4f",
    "a907193c18d130849a9fbc5ac1f54c58be704e864003a4599597dda9bdc38120"],
   ["a7adc84a17038e66ccae27c2e8a7bc07c77548a7ca9d7cd3d3599236d748ac51",
    "cfa3bbe81949c02953060edf72b5a76c711165e8cd5b362c1f87b38182fafed3",
    "7e10e7cc2f5ececf487e37abb8f504fdd7123fc4d26fce101953a79a99002fb5",
    "fcc22fae31f633f224c6f9f65b029cbeebe0096547359b0945b2ebc35f10ae2c",
    "74a2a6f55a482fb229f33d2f6c1fd0e7375b9ce4e0806fa39f3d4308c6870eb9",
    "1eb29fc2964fc999a84be9e3abe35e46f8077c70d83744a570798dd7344e448c",
    "bd3d287050e5e6fce9ad595ed09c4e112adfe9252886bb5fbc90c439cf48a0f1",
    "9e2c54df684bdebcaaeee53e68bf29d1fdc94477220a56c8d76d5600b63e0806",
    "53d15446203f975653284618b01f76231c49c8eb6b8784e1b0ff316de3491f7f",
    "7ea178f8c6ac5b1f54fb688cc256410f47a3df223fa4e64684a3387abeee0724",
    "6ac01eb07dd75125f6c511371488642381ba33de33b3205f378b936e0c45d25e",
    "e762866b6a5d47092624ca2b6c9c53fe39e55cab292c7fd999349b3d6284fa4f",
    "28f3f057ce31aa32a57ce4cafdbe0a76562887b76559e57f0257e55aa2666e2a",
    "2241bfb9cd99dc3a487f0de428fc49e366309e9467d91c89a5a5df1f9442633f"],
   ["312a05000373e895257cb037faa09459eae781eb6c5343f43e2f6862b3766096",
    "3647193fea7e58e92b8376599e8789ad1ab71f9d7b5702c4d4f9c0e83975fc5e",
    "0035473bd174150cc665e8daca61a77a576386b5767eddacfac47bc0b59b6788",
    "ea18593b8d78854cbd77abad8ee8e0a735d071fe6c8f71874891885c8c3527b6",
    "ec296dcb28343914cc807f8411d84cdb4932feac4a19ad3b27842390df5d73a5",
    "a2aa0b785f23a32b37218daaea8b3b5c74cf653e823a7e690f19eb516124d319",
    "2d91e6424bfe140f4392ad86d5db34c6f492fc869cf8099dc7a037b3ce6b09ea",
    "0072ed3697868ef062c4f66181003074aaa90a06e240ba4758f3c9857f4ef546",
    "c7d0cd374a10aa542a6fc9f03e305858d5e04722f74f2e70b66a3e1fc3a6cead",
    "5c7345efafa4dbf2a01191fc0ae91da96296fb5903ab6fcdc26401608697c6d7",
    "863c8ff0151736ed425fdf0bb667bdd5deafadc264c179d8ca3feb9c552c9def",
    "ef34b6e5cdacd1bee0c0be1726dbc629f4adea5e37fbe13237dd9cfbf8c01f86",
    "b857c58235fb9820dc30f4b282f5127ddc62b73838f010b6315d83ec3a51b5b2",
    "73d4ae520a33bc6302d34bf2e490e7f6455b687610252c7226980ccbe090d736"],
   ["1896d4f044dc04bbe3ed97eb1f1710fecdfebac6f5c969fbad8d13b06214a8fa",
    "3285e1d18b03a1179c2b69e131b16acc684350b8b8632171c7a2246fdcc3b5dd",
    "973ee5ba6f24c0bbdbd72dae6a181d88e24ddd8a73f45fbc67a38ccf8696d502",
    "ad288377335457547562b46c3eed76923e751395b1aa3e0b50fecbdb62d6e5f5",
    "f0f8b05d6605bcd67f667fa65df2c0b30c36a9955f3e71993bab7ca2580afd73",
    "c65a926ffadd37bf1d4526942af79823facbb2dcd86d563c3e14269f54ce2184",
    "8c96d11c00a8b4b5c671062560afea6a4b601992c92e510c412c928179d7db48",
    "25c5fdf6bbfec3109d205a1065391c6cd39ffb35a3325fe2acbb5b7c644e7e96",
    "de590e16cefb7f01f086e588f19f004a266149fef98a8ec4ceb3718e69433b33",
    "d4a069fcc955f4468cbca98b5a104dec62c5ee6cb9eeca0f95e2d3313ded86e2",
    "5ea6f9117bd8a5f99a9ff0b11a66a124a9bd186c963340ade5cee90254f824dd",
    "8133e134f11017ab1a6f93876f9e9d3457fbc83db39e157feac109075e5b863b",
    "2db43a95af5ac3405d50d53e0cd2d118ed83870efe00aed028849eb705424696",
    "7a33d072342ab7e1e7cd125f3a6790711dcadae513c4bf709e6e9429c07bbd9b"],
   ["bc99646777a7a167c69ec55670b9c45de72544df4d2e0ce0b8e7fa4cae28231b",
    "8c0eb543e2033bb58fe8ba98adbd6c2904aa9c1c9fbe244360c5ae76a5b4cda6",
    "d4c578bdcc88e511765b4138e5a38237dadc432a593efb24920c5cb433020bd4",
    "c8afefa091da95cad1761691800e488416968657849ae11299c6ad1473d2dc45",
    "08152f2fedbdc59e5cdc4b9eb4b5fde8745485a7758433ff02faf3a2fed3ce9a",
    "e6007759caab6992d202a564a5472b04c7e57e9b8b7fa76ed3752394655558ee",
    "5087cf2f544bab3359a019659923c85da4391a98cc9a60bb4b67c6227b7dcaca",
    "a6ee320719e44124d677052f346f394ce5d3a7725bd5649a9371a859f5dd56f3",
    "9892687b45310826d08c29721ddd94d0da2587741268d2df9928f46f07de293a",
    "dc7270a80f3a1a28cd73223938996af40caad414bdfeaf537b049e845bc2be8a",
    "44d243aa0c5302b97d8f0036ecf7b78ba3016d35c7f6d7219370c47830321686",
    "ca6f872e0a14456b96bfc618f4f96dc653f4d0ddc963d693f071d42bb9c5dc3c",
    "3a1ecb0dddc114dba72252fc687515bbc004e4cceeb5e43c280f83263a2d0806",
    "a0edb5f027355f9704ac9a66003b7bce59b1a246f570654742855aa46cde1f27"],
   ["2c7f5d319c5ab0e367dfcbdc074fa514006c1906f04af99e48d7fc4dbb8f2054",
    "ee4877211aebcd641a2dcf5aa3353d690447af7a1b93da488d90b638eb98e1dd",
    "75f2e0ce806993a35c696906bb0c4d77bb8a5b4e6253b810effffd97bc5b3f2e",
    "b4cfb40cab745a5b5b99f42c888b6e7ede9da9941ef73f8d84057f5ca907c958",
    "f9d8ebdb45a3a4b6d3352625c1b06ec00a781d4f5899aaa3511c8fa068027524",
    "34d262055548692f5aa830e74d6eab2146dff7c103946272a0bb8f4c92399450",
    "9a3d6bac267b28ba8f1fbe1a96f9081978596decc27a7e69f9ea09e5b3135ed6",
    "5274c0aba540f6b9844f3f49d0ee99f73d948966f74fbd07e6468761622ca40b",
    "ef74f4deb0176754a327ac99f17843b1fa1012f1d9f4d38e27b2ba9880d1b016",
    "0a8cfadf5ee8ef957b1575edf835460de2002589446b8b51626299b92d3481c4",
    "1b6e0362857f7a22065de579004ff7a38e77b49152b270cc7ce28893bfbb05dd",
    "0365e8a4579c8023ccbd58d8d06d41714d8ef6c67e48c239a367efe044df02ad",
    "374cc2e94cd1c4dc4716962920cad32f91b4896d31ff1273ebf6ef8c29dc869f",
    "f3b6c9b614841acb1062ea072a1f690caa8be756f0ac92e5fbf7bbb50062773c"],
   ["2893eadb5710f6b5cf3be00ed949492ad39aa52a5bcecf6aab3502c77bd86dee",
    "39c727590dd9c5ecf47fc23cd0b5366f1d315518b68f8d59f821b50cfbf9b594",
    "52f2699c97928460c7ea5b5d9845a6c679c27c2ead8dc15de9f766dc4ebb7437",
    "dc7796f67068f68d3c71764f7b8b5b79ed2b0e64d737f633845cfc973072e34f",
    "5b895c55a639ab19ee42342c18016c6ff14c5f2eea12c74377bed604aaaf3ae6",
    "ca9282f97cea2c94ec3020de5300aed74e8f53c40ef30a6c44aaf30b2eb162ed",
    "1de4a6e4004403f8460be4a09e71164aa653872c909b1901054275eb016947cd",
    "bc6110f0f06bf3d9de69dae604f900e1d87aa03620ed458c7fbcafe06257c2d2",
    "b04da4d2dc363e53b9e733d9ec30d567bf307bf4ad80cb051818dc86c64c54fa",
    "276b4d69b93c0f26796ab2ee948b6b5ddcd406d61ce19a76c04201315806a1f1",
    "204e5b3dddeb1998cf7b7a07b1713d754e46c72bfa113e19eda0cbc050139f84",
    "6726540262b9b860ca3052fc177ac0b39802f85928529b4615abbe50e97fdd94",
    "cd87dbc9acdb3f201d0bc982d7da7db04926b9a54aad603da8f0e74dd2e8e2e8",
    "d83fd54dc1ede5bc25944b3aa34d74c1e0f38f1c08b3bc2d2dbba7197f688e7a"],
   ["b99b1d4ee94cf511b07e81aca833c9715daa7870b82a190d598abc4d5098f570",
    "4dc92bb5305a4f43c008912954077245ea966a74149b3115038ae0934f05e875",
    "31d31a4b4933d81cac6e43abe277cc273d510ed0b00602f90fb1502daa148d9e",
    "9f88ce97673af1591942d0fc6228460346c1705e8f46390e053854763d0a3cad",
    "f60dcb43fe99e2c8200899112996838633515eafa0a892a1739fdd0c88dd894a",
    "b8e5d92f2ecb370b0d6be03cc7699c207e2cd70d232192f0b41f75734ff8c2c2",
    "e17835697ff4c84c98ed07ac8b2578abe0871e74ae129e269f4434f7e91d2503",
    "be6db25d9a0ab257b3622726cd5901bb67755fb87bba6941cc50c87bb0bf5965",
    "b32b63016c23914a9a7640b129f64e358096ec1a7e5151823676eb9c785cc296",
    "8c95ee06465d44bc252b7f8acf70acfaa52295967bf39619eb087b44d60d11a5",
    "c1afa86b3985faa404d76dd2704e969546825d9b1c07006573075a77f6f4e28d",
    "bc5241270fe8ee64a5315f3861b50aacc41fa06ffc44ec5208c72ef1827987de",
    "90288d9211d85cd2fd6b08c278c3f89a6e6c7a7c3e74f3143f3bb270bff956bf",
    "cd08b9187ae67942e005f849bede9616846f06988a0bff1cd9bb83e5fcb0e9f1"],
   ["ae2197db59487fc4e7952d7f75407e100f1ba8eaba87aa41260b3a64f5de6407",
    "7f62c325ff53de6ecf3a40cfb1e175e19a526b1130648bf9f091c72196055fcb",
    "c66c89c9eb5dde17cb064810cf9125a42ba49ad60b6c9b46ee7d78c412432bb6",
    "08d51dee8ced8548e52ce346045cfd5a58c86d2d12b9cfec1ffcdf99cbcb6ee3",
    "6cfd5352c8ff38b88181478d4c18a319c83161cf71b734d7f1d541c5abd3ea8f",
    "447a17aeb60f69ebf86afde36d4eaf359ad599d70e9caabc687aa82540d867fc",
    "315d40e439e1e89503d8a0eebc7ee29a2284c41e019f364cee86eaa46032005d",
    "df2609a8ee0dd2c530df6c23dd1f852a523387ba9c837ac3b5091745f739bb75",
    "b99f5af0870bc146ff8dd7e7eec6aeaa57fd3af27a423156b5b2ad9610b617b1",
    "7968bf4fc5bbfdc2eb080799edd0f219ec9e834ff94daf76364587435a6b921e",
    "cb8beb4b6db1eccc81b3568bfd89c0d34cbe1a61f7f462c26499b1bdf326c84d",
    "ed3107806ececf7bdff51ae93d7c02127041804c00931a899c953b39d81486f6",
    "a88981fa876eee2995e5fde767e63b5e81e8bfa7a3c7e68d1c15caf3fd4916e1",
    "ce29e46f87e60e51e1e53d52b3048dbd1ffe22990c2692550a39c49b9afa0e4e"],
   ["d298544f8bec894e0765920385103153a3ef25cd6956d7fcda49ccd38f48fab1",
    "11b645c4bac1a7ddf36359c026096f7673208cad0622f446ed88e55e3a7093e2",
    "9428ce964863f04111fa6df0cd5d3bd488bd1174fc19a9632121638b689ff2ad",
    "6c52f044621d8be11bd79f8a6051a2490bd698addab76c8893f1330f32bd87cb",
    "c380da0f38ffc7863c40d6d0dfbf7d077bf85cab11824fb9a50025ba5ab75840",
    "c0305fbe9d0f0640e5f44a9b51fb81d8c23709f0ecb86b3d612a58d012f2a625",
    "fa4a44a4496915102270d4f1880dc1861d4006f5fb8713fd9c3cf020660bf2fb",
    "00c1db3d0eecba35b346c713a78974f961331a6a861aa1c912ab853231279e71",
    "e20be33e203565b639866dc215e1d23fd833cbf9a67cf6576ecc734575937de6",
    "0d680b86d7e49c313be77fd973cd5863009acd0a30cc22d40cb830f3aedc0ad8",
    "11b78d8aa4e220ae77b4aa1e42c5da5ecde7d43b7a31025fa26ebd4e0079a924",
    "d5e35e9890681feb60fc3ad3fe6809042879e34c2831ef71d838f88a04484944",
    "6de267465bb30e271c458ddfe1375bbb60c481e10b9c493c67ea8759a5759f9a",
    "b177e115961ca189e919384a922d4a84ff6a0f3ae242a1254f90cb34e99e1839"],
   ["012323fd65647903a253a890e57b1fffdee3f7c8cce4d8b79545a531fce76d44",
    "5f8cafdf9b42bb00867da46081bac8a60aa4cc26dd68c59485dba6146099feae",
    "797b4be503eb27bcbc40868e5ac957c5f608a487722c882f813957a45583f860",
    "db18f253d369998ebea1e0d0580f1d5ceb66163ab37514e68845ec5943f0ab7c",
    "c85168b86fe74f059bc33b4776d175bf3f18945949490922e69fc042ae7d284c",
    "bfd28bd4258350e0feb25792be75da5b0e6762edad48df395a57db4f409e13e3",
    "d52af9254a78c236b3d07d5cd00eb646e02b8d2eaf54206f082953eb3a867d89",
    "2d28b0d70fead011de9800d5d07f492af76a34b2e712d2f9e7132c0bc129565b",
    "cc918b157f51222f8d0f38db6cde005861e7b4fdf6145edbcc246245c2ee6940",
    "b078abb001bc2f8500a8f3c38e7dc0480a5dd925885f5046c252d2ed2418d18e",
    "21a494c79baa097615ace9c75176c9a0984686eddc2b4c03975c99cced00c855",
    "4c8436b08eeea4db51910d42ba3d74f995d4e3e5911eda3139685697b5f8ac9c",
    "bc9d7de7e03649f75372954fd54e869d83c539b4348c43f8b34ad10d7cc26d38",
    "0c44348eed5d5ac557b7e0603ff08293ca535fd4026525743c3a49268b7e659b"],
   ["1d32124153dcbdd6637dbd6ea95defdb0d0ec6f87ba97999df44966eae329ef0",
    "7920220fd1818a7272fbb9df868dbeea7bc8c7cb8f7d0caf55c90831076aaad2",
    "a80e2594d3df078323efa5142ee56584b29cc43b069f0e153858b5cab0aefdf8",
    "c4abed160d4616964cfefa2fef343b978730383af8c8b4c0317fe4877ba20187",
    "f1078ec65f6c9ec883668c1b516a9bb4d111acf1e3c471ec4b45a5f25110a42c",
    "7cacc08e9463501e7dca2ecbd93485c0cf706865bf53cd4a7727d27fe44ce605",
    "5e5649140e7d13471da4eeb36eb283917e3dee595db098e091c7f4071646f216",
    "ef3264e4a032f250dfd3470d006492d2e3154e79af122d63534112e34b4c4b12",
    "63d470948bf0ff1bcb3f2633d24f2546e194dc05499eda64f8a93cef0676f0b2",
    "b4008a5f4c61b43bcaf272f95453e76c5b032c1102c2714b2b2dfedb72bbcda4",
    "bb1916e5ea1882f441a222624cabf2341c6b1a29f5b043a6c456faf891e48e74",
    "0eafdb42ea593726697883eb7f4249cb92db672ea9eb0f575c3e5e4e61f69770",
    "ac4f795ab3d199a3ded4bdd0f00d3817d57b003044febe0d18ac5f77e1837518",
    "c33792572bb3c5c9f784ceba898e1082195f480b9902e23f0a7566b458477a47"],
   ["2c6abb3dc28e28f2aaa9da8b6054a5a08c47c0d5079a12e83c9a7f389d9950f8",
    "7b381d1d68153f56a30a3f6bc731e76986f67fa7a961a1d6c2290a9cf6da6fe6",
    "4744f431f87ad7dd1bcc8ced9929c7756a7617a78d92b30bc81a46d827f4a889",
    "78f119750c51d286fb0dc534153cf4bbdc76f9fc827bc3426418ccd2bbb80c72",
    "bdfe3ed0596fbc89c8c75674da86b861978d7ac81f4912b88d6629acff0fc115",
    "3b72795ed9bb1daa3ba570aef28c514939fcb6b79ecd70cc66a36d1796969c2d",
    "6e728a52f6220eac2bab5dbcc31129fad47a355b65668b1ed87ea84db3235bde",
    "7080b3f859ea89dbc87ddfba68bb7c226e325684c421a5e181b5f58250cdb0ac",
    "c69ecc280f30ec14cfbe02b67e021b9b468536002771489b174aace7f1be497b",
    "1e43a22614e46e30f3b60f4d4bba13da71f29ab897df22b1520e88e215979c04",
    "23806d7d437a682cdef5c8c2453ee54dad995bd8d6aec6b3d0c53630cd00fa14",
    "7e72884c3d9b255425969a60d2c01bf7f8d759f78cddf6af24c064e9db9a5ae8",
    "ce05985498a4b9f3b9c13647981794e0819b8b9213193600cb8b14e20ff2851f",
    "840560b7f684602df88108855206f5333f6d3966c554159822470e1198d81073"],
   ["1fe538b8f9433446435a7f7671b93a25cf2381dbcd7d0e71880becff4203f0cb",
    "4cbe122f1be931b4c2be2236389ae2513eb52c357cd1a4a2808df9976b2e570e",
    "cf47e770cc58aaa23a08ba52f37f1f4fe670d19552cb45e46fb3254e8d7a7220",
    "3cda2dd0b0cb13ce4cf410214cb8ccb2dc53688d520a8e757d237be6c7733cd0",
    "6cc29a0c9892e39e955813922aa84e889dff535ff5a2d9afb14c678df03980d1",
    "85e3fbaa254d58fa269702c47e0e2330242ab88070112355541b4162bba5aead",
    "23c38acc47a6e89951fa154fe69413885ce86a09fcb193cc921f6e0ec6c56e3b",
    "d2f1c874390a17e7d362753d6ac57016c716ebf4b849648082a622701a257b10",
    "cd299edd5240e88d2de727287c42bf64d8c78fdbc8d2f2ce2eacc7e16f49b1b7",
    "10cceac383fd505f9065cc1aa976fb55293a0df0f19c2a2d768e1cc598a107b7",
    "a331c906f05aa14d9c7ff573cfd8cbce0a14cb77ea9955ac19b91cd4a42b5ad9",
    "29b801f37e38ae1db0f94b310f5fd65a1aa667028ca418664ea2d02fd1f1758f",
    "53641d9fa2311b5b56a20f94880971bfb030073bc69587628f9d7df650cb413f",
    "1eb9c69f4cf022d714bfcdd58a3bee6774ab86b299f27ea322b23383d78cb5c8"]]

/-- The facts of `pd.su_case` over a list of membership rows: for each name of the role list and each name of the
pinned list at major 16, in the maker's order, the fact the maker writes for the pair. -/
def caseFacts (es : List (String × String)) : List Fact :=
  (roleNames.zip caseShas).flatMap (fun p => (roster16.zip p.2).map (fun q => caseFact es q.2 p.1 q.1))

/-! ## The two documents and the two runs -/

/-- The facts of the first group's makers as written, the same for both snapshots, in the order of making. -/
def firstWritten : List Fact :=
  [adminFact, appFact, releaseFact] ++ roleRows.map roleFact ++ rosterFacts ++ roleRows.map roleNameFact ++
    declNameFacts ++ [roleListFact, collectorFact]

/-- The facts of the first group's makers as the rows see them: each asker of a member lookup with the read's fills
after its own values. -/
def firstSeen : List Fact :=
  [adminFact, appFact, releaseFact] ++ roleRows.map seenRole ++ rosterFacts ++ roleRows.map seenRoleName ++
    declNameFacts.map seenDeclName ++ [roleListFact, collectorFact]

/-- The first document as written. -/
def writtenA : List Fact := firstWritten ++ caseFacts rowsA

/-- The first document as the rows see it. -/
def docA : List Fact := firstSeen ++ caseFacts rowsA

/-- The second document as written. -/
def writtenB : List Fact := firstWritten ++ caseFacts rowsB

/-- The second document as the rows see it. -/
def docB : List Fact := firstSeen ++ caseFacts rowsB

/-- The run over the first document: the document as written, then the answers the joined composition with no kind
withheld appends to the document as the rows see it. -/
def runA : List Fact :=
  writtenA ++ (compose joinedRun [] docA).drop docA.length

/-- The run over the second document: the document as written, then the answers the joined composition with no kind
withheld appends to the document as the rows see it. -/
def runB : List Fact :=
  writtenB ++ (compose joinedRun [] docB).drop docB.length


/-! ## The facts are true of the snapshots and the declaration -/

/-- A list's member has a partner in its zip with a list of the same length. -/
theorem mem_zip_of_mem {α β : Type} : ∀ {l1 : List α} {l2 : List β}, l1.length = l2.length → ∀ {a : α},
    a ∈ l1 → ∃ b : β, (a, b) ∈ l1.zip l2
  | [], _, _, _, h => absurd h List.not_mem_nil
  | _ :: _, [], hl, _, _ => absurd hl (by simp)
  | x :: xs, y :: ys, hl, a, h => by
    rcases List.mem_cons.1 h with rfl | h'
    · exact ⟨y, List.mem_cons_self⟩
    · obtain ⟨b, hb⟩ := mem_zip_of_mem (Nat.succ.inj hl) h'
      exact ⟨b, List.mem_cons_of_mem _ hb⟩

/-- There is one list of sha256 for each name of the role list. -/
theorem caseShas_length : roleNames.length = caseShas.length := by
  decide

/-- Each list of sha256 holds one for each name of the pinned list at major 16. -/
theorem caseShas_each : ∀ l ∈ caseShas, roster16.length = l.length := by
  decide

/-- The pinned list at the declared major is the list at major 16. -/
theorem roster_decl : roster decl.major = roster16 := by
  decide

/-- The member of each stock pair is a name of the pinned list at major 16. -/
theorem stock_roster : ∀ p ∈ stockPairs, p.2.1 ∈ roster16 := by
  decide

/-- No fact of the first group's makers is of the kind `pd.su_case`. -/
theorem first_kind : ∀ f ∈ firstSeen, f.kind ≠ "pd.su_case" := by
  decide

/-- Where no row of a list continues another (no row's role is another row's member), a role reached from another
by the list's rows is reached by one row: the pair is a row of the list. -/
theorem reaches_row {es : List (String × String)} (hshort : ∀ p ∈ es, ∀ q ∈ es, p.2 ≠ q.1) {a b : String}
    (h : Reaches es a b) : (a, b) ∈ es := by
  induction h with
  | row hab => exact hab
  | step _ hbc ih => exact absurd rfl (hshort _ ih _ hbc)

/-- What a fact of `pd.su_case` reads under its role, its target and each word the three parts read: the value the
fact carries, read off as it stands. -/
theorem case_reads (es : List (String × String)) (sha r t : String) :
    (caseFact es sha r t).getV "role" = some r ∧ (caseFact es sha r t).getV "target" = some t ∧
    (caseFact es sha r t).getV "target_class" = some (classOf t) ∧
    (caseFact es sha r t).getV "edges_read" = some "complete" ∧
    (caseFact es sha r t).getV "reach" = some (reachWord es r t) ∧
    (caseFact es sha r t).getV "permitted" = some (permWord t r) ∧
    (caseFact es sha r t).getV "stock" = some (if stockOf es r t then "true" else "false") ∧
    (caseFact es sha r t).getV "collected" = some (if collectedOf r t then "true" else "false") ∧
    (caseFact es sha r t).getV "owner_reach" = some (ownerReach es r) ∧
    (caseFact es sha r t).getV "owner_current" = some "same" :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- The three parts hold of each fact of `pd.su_case` of a document of this form, over a list of membership rows
no row of which continues another and every end of which is a name of the role list. -/
theorem case_true (es : List (String × String)) (hshort : ∀ p ∈ es, ∀ q ∈ es, p.2 ≠ q.1)
    (hends : ∀ p ∈ es, p.1 ∈ roleNames ∧ p.2 ∈ roleNames) (hrows : ∀ p ∈ collPrivs, (collAcct, p) ∈ es)
    {sha r t : String} (ht : t ∈ roster16) :
    CaseSays (snapOf es) decl (firstSeen ++ caseFacts es) (caseFact es sha r t) ∧
      EndsSays (snapOf es) (caseFact es sha r t) ∧ ClosureSays (snapOf es) decl (caseFact es sha r t) := by
  obtain ⟨hrole, htarget, hclass, -, hreach, hperm, hstock, hcoll, howner, hcur⟩ := case_reads es sha r t
  refine ⟨fun r' t' hr' ht' => ?_, fun _ _ _ => hends, fun r' t' hr' ht' => ?_⟩
  · rw [hrole] at hr'
    rw [htarget] at ht'
    cases hr'
    cases ht'
    refine ⟨by decide, roster_decl ▸ ht, hclass, fun h => ?_, fun h => ?_, fun h => ?_, fun _ x hx hne hsl => ?_,
      fun h => ?_, fun _ x hx hne hcl => ?_, fun h => ?_, fun _ _ _ _ => ⟨"dbown", rfl, rfl⟩, ?_⟩
    · rw [hperm] at h
      have hw := Option.some.inj h
      unfold permWord at hw
      show ∃ l, permittedOf t = some l ∧ r ∈ l
      cases hp : permittedOf t with
      | none => rw [hp] at hw; dsimp only at hw; exact absurd hw (by decide)
      | some l =>
        rw [hp] at hw
        dsimp only at hw
        by_cases hrl : r ∈ l
        · exact ⟨l, rfl, hrl⟩
        · simp only [hrl, ↓reduceIte] at hw; exact absurd hw (by decide)
    · rw [hperm] at h
      have hw := Option.some.inj h
      unfold permWord at hw
      show ∃ l, permittedOf t = some l ∧ r ∉ l
      cases hp : permittedOf t with
      | none => rw [hp] at hw; dsimp only at hw; exact absurd hw (by decide)
      | some l =>
        rw [hp] at hw
        dsimp only at hw
        by_cases hrl : r ∈ l
        · simp only [hrl, ↓reduceIte] at hw; exact absurd hw (by decide)
        · exact ⟨l, rfl, hrl⟩
    · rw [hstock] at h
      cases hb : stockOf es r t with
      | false => rw [hb] at h; exact absurd (Option.some.inj h) (by decide)
      | true =>
        have hd := of_decide_eq_true hb
        exact ⟨hd.2.1, hd.2.2⟩
    · rw [hstock] at hx
      cases hb : stockOf es r t with
      | true => rw [hb] at hx; exact hne (Option.some.inj hx).symm
      | false =>
        have hd := of_decide_eq_false hb
        exact hd ⟨stock_roster _ hsl.1, hsl.1, hsl.2⟩
    · rw [hcoll] at h
      cases hb : collectedOf r t with
      | false => rw [hb] at h; exact absurd (Option.some.inj h) (by decide)
      | true =>
        obtain ⟨h1, h2, h3⟩ := of_decide_eq_true hb
        subst h1
        exact ⟨hrows _ h2, collPrivs, rfl, h2, h3⟩
    · obtain ⟨-, ps, hps, htp, htc⟩ := hcl
      have hps' : some (collAcct, collPrivs) = some (r, ps) := hps
      obtain ⟨h1, h2⟩ := Prod.mk.inj (Option.some.inj hps')
      subst h1
      subst h2
      have hb : collectedOf collAcct t = true := decide_eq_true ⟨rfl, htp, htc⟩
      rw [hcoll, hb] at hx
      exact hne (Option.some.inj hx).symm
    · rw [howner] at h
      have hw := Option.some.inj h
      unfold ownerReach at hw
      by_cases h1 : r = "dbown"
      · rw [h1]; rfl
      · simp only [h1, ↓reduceIte] at hw
        by_cases h2 : (r, "dbown") ∈ es
        · simp only [h2, ↓reduceIte] at hw; exact absurd hw (by decide)
        · simp only [h2, ↓reduceIte] at hw; exact absurd hw (by decide)
    · intro r'' hr'' t'' ht''
      rw [roster_decl] at ht''
      obtain ⟨shas, hz⟩ := mem_zip_of_mem caseShas_length hr''
      obtain ⟨sha', hz'⟩ := mem_zip_of_mem (caseShas_each shas (List.of_mem_zip hz).2) ht''
      exact ⟨caseFact es sha' r'' t'',
        List.mem_append_right _ (List.mem_flatMap.2 ⟨_, hz, List.mem_map.2 ⟨_, hz', rfl⟩⟩), rfl,
        (case_reads es sha' r'' t'').1, (case_reads es sha' r'' t'').2.1⟩
  · rw [hrole] at hr'
    rw [htarget] at ht'
    cases hr'
    cases ht'
    refine ⟨fun h => ?_, fun h hre => ?_, fun h => ?_, fun h o ho hre => ?_⟩
    · rw [hreach] at h
      have hw := Option.some.inj h
      unfold reachWord at hw
      by_cases hc : (r, t) ∈ es ∧ r ≠ t
      · exact ⟨Reaches.row hc.1, hc.2⟩
      · simp only [hc, ↓reduceIte] at hw; exact absurd hw (by decide)
    · rw [hreach] at h
      have hw := Option.some.inj h
      unfold reachWord at hw
      simp only [reaches_row hshort hre.1, ne_eq, hre.2, not_false_eq_true, and_self, ↓reduceIte] at hw
      exact absurd hw (by decide)
    · rw [howner] at h
      have hw := Option.some.inj h
      unfold ownerReach at hw
      by_cases h1 : r = "dbown"
      · simp only [h1, ↓reduceIte] at hw; exact absurd hw (by decide)
      · simp only [h1, ↓reduceIte] at hw
        by_cases h2 : (r, "dbown") ∈ es
        · exact ⟨"dbown", rfl, h1, Reaches.row h2⟩
        · simp only [h2, ↓reduceIte] at hw; exact absurd hw (by decide)
    · rw [howner] at h
      have hw := Option.some.inj h
      have hod : o = "dbown" := (Option.some.inj ho).symm
      subst hod
      have h2 := reaches_row hshort hre
      unfold ownerReach at hw
      by_cases h1 : r = "dbown"
      · simp only [h1, ↓reduceIte] at hw; exact absurd hw (by decide)
      · simp only [h1, h2, ↓reduceIte] at hw; exact absurd hw (by decide)

/-- The facts of a document of this form are true of its snapshot and the declaration, over a list of membership
rows no row of which continues another and every end of which is a name of the role list. -/
theorem facts_true (es : List (String × String)) (hshort : ∀ p ∈ es, ∀ q ∈ es, p.2 ≠ q.1)
    (hends : ∀ p ∈ es, p.1 ∈ roleNames ∧ p.2 ∈ roleNames) (hrows : ∀ p ∈ collPrivs, (collAcct, p) ∈ es) :
    FactsTrue (snapOf es) decl (firstSeen ++ caseFacts es) := by
  intro f hf _ hk
  rcases List.mem_append.1 hf with h1 | h2
  · exact absurd hk (first_kind f h1)
  · obtain ⟨p, -, hq⟩ := List.mem_flatMap.1 h2
    obtain ⟨q, hz, rfl⟩ := List.mem_map.1 hq
    exact case_true es hshort hends hrows (List.of_mem_zip hz).1

/-- The facts of the first document are true of the first snapshot and the declaration. -/
theorem factsA : FactsTrue snapA decl docA :=
  facts_true rowsA (by decide) (by decide) (by decide)

/-- The facts of the second document are true of the second snapshot and the declaration. -/
theorem factsB : FactsTrue snapB decl docB :=
  facts_true rowsB (by decide) (by decide) (by decide)

/-! ## The collector's step and the document's condition -/

/-- The collector's step for the membership rows holds of the first server and the first snapshot: the two lists
are one list. -/
theorem membersA : CollectedMembers srvA snapA :=
  fun _ => Iff.rfl

/-- The collector's step for the membership rows holds of the second server and the second snapshot. -/
theorem membersB : CollectedMembers srvB snapB :=
  fun _ => Iff.rfl

/-- The collector's step for the owner holds of the first server and the first snapshot: both name `dbown`. -/
theorem ownerA : CollectedOwner srvA snapA :=
  rfl

/-- The collector's step for the owner holds of the second server and the second snapshot: both name `dbown`. -/
theorem ownerB : CollectedOwner srvB snapB :=
  rfl

/-- The document's condition holds of the first document under the joined rows and lookups. -/
theorem conditionA : DocumentCondition joinedRun joinedMembers docA := by
  decide +kernel

/-- The document's condition holds of the second document under the joined rows and lookups. -/
theorem conditionB : DocumentCondition joinedRun joinedMembers docB := by
  decide +kernel

/-! ## The joined composition with three rows cut -/

/-- With no kind withheld, a fold of rows withholds no kind: the fold is its facts with the empty list. -/
theorem foldl_none (pre : List EachRule) (fs : List Fact) :
    List.foldl step ⟨fs, []⟩ pre = ⟨(List.foldl step ⟨fs, []⟩ pre).facts, []⟩ := by
  induction pre generalizing fs with
  | nil => rfl
  | cons a pre ih => rw [List.foldl_cons, step_none]; exact ih _

/-- A row answers over the facts after rows none of which emits its relation's kind as it answers over the facts
before them. -/
theorem answers_after (r : EachRule) (pre : List EachRule) (fs : List Fact)
    (h : ∀ q ∈ pre, q.row.emit ≠ r.relation) :
    r.answers (List.foldl step ⟨fs, []⟩ pre).facts = r.answers fs := by
  induction pre generalizing fs with
  | nil => rfl
  | cons a pre ih =>
    rw [List.foldl_cons, step_none, ih _ (fun q hq => h q (List.mem_cons_of_mem a hq))]
    exact answers_append r a fs fs (h a List.mem_cons_self)

/-- Two rows that answer alike over a document, and whose relations no row before them emits, may stand for one
another in a composition with no kind withheld. -/
theorem compose_swap {pre post : List EachRule} {r r' : EachRule} {doc : List Fact}
    (hr : ∀ q ∈ pre, q.row.emit ≠ r.relation) (hr' : ∀ q ∈ pre, q.row.emit ≠ r'.relation)
    (h : r.answers doc = r'.answers doc) :
    compose (pre ++ r :: post) [] doc = compose (pre ++ r' :: post) [] doc := by
  unfold compose
  rw [List.foldl_append, List.foldl_append, foldl_none pre doc, List.foldl_cons, List.foldl_cons, step_none,
    step_none, answers_after r pre doc hr, answers_after r' pre doc hr', h]

open Assure.PgDeclaredSuperuserRules in
/-- The joined rows in the run's order with the three rows that hold `cmp` lines, the release row and the two rows
on a name's length, each cut to its last line. -/
def joinedCut : List EachRule :=
  [rule0, PgDeclaredSuperuser24Rules.rule0, lastLine rule1, PgDeclaredSuperuser24Rules.rule1, rule2,
    PgDeclaredSuperuser24Rules.rule2, lastLine rule3, PgDeclaredSuperuser24Rules.rule3, lastLine rule4] ++
    joinedRun.drop 9

open Assure.PgDeclaredSuperuserRules in
/-- Over a document where each of the three cut rows answers as its last line alone would, the joined composition
with no kind withheld is the cut rows'. -/
theorem compose_joined_cut {doc : List Fact} (h1 : rule1.answers doc = (lastLine rule1).answers doc)
    (h3 : rule3.answers doc = (lastLine rule3).answers doc) (h4 : rule4.answers doc = (lastLine rule4).answers doc) :
    compose joinedRun [] doc = compose joinedCut [] doc := by
  have e1 := compose_swap (pre := [rule0, PgDeclaredSuperuser24Rules.rule0])
    (post := [PgDeclaredSuperuser24Rules.rule1, rule2, PgDeclaredSuperuser24Rules.rule2, rule3,
      PgDeclaredSuperuser24Rules.rule3, rule4] ++ joinedRun.drop 9) (by decide) (by decide) h1
  have e3 := compose_swap (pre := [rule0, PgDeclaredSuperuser24Rules.rule0, lastLine rule1,
      PgDeclaredSuperuser24Rules.rule1, rule2, PgDeclaredSuperuser24Rules.rule2])
    (post := [PgDeclaredSuperuser24Rules.rule3, rule4] ++ joinedRun.drop 9) (by decide) (by decide) h3
  have e4 := compose_swap (pre := [rule0, PgDeclaredSuperuser24Rules.rule0, lastLine rule1,
      PgDeclaredSuperuser24Rules.rule1, rule2, PgDeclaredSuperuser24Rules.rule2, lastLine rule3,
      PgDeclaredSuperuser24Rules.rule3]) (post := joinedRun.drop 9) (by decide) (by decide) h4
  exact e1.trans (e3.trans e4)

/-- Each fact of `pd.su_case` of a document of this form is of that kind. -/
theorem caseFacts_kind (es : List (String × String)) : ∀ f ∈ caseFacts es, f.kind = "pd.su_case" := by
  intro f hf
  obtain ⟨p, -, hq⟩ := List.mem_flatMap.1 hf
  obtain ⟨q, -, rfl⟩ := List.mem_map.1 hq
  rfl

/-- A row whose relation is another kind than `pd.su_case` answers over a document of this form as it answers over
the first group's facts alone. -/
theorem answers_first (r : EachRule) (es : List (String × String)) (hk : r.relation ≠ "pd.su_case") :
    r.answers (firstSeen ++ caseFacts es) = r.answers firstSeen := by
  have hnil : (caseFacts es).filter (fun f => f.kind == r.relation) = [] :=
    List.filter_eq_nil_iff.2 (fun f hf h => hk ((beq_iff_eq.1 h).symm.trans (caseFacts_kind es f hf)))
  exact answers_same (by rw [List.filter_append, hnil, List.append_nil])

open Assure.PgDeclaredSuperuserRules in
/-- Over the first group's facts the release row answers as its last line alone would. -/
theorem release_first : rule1.answers firstSeen = (lastLine rule1).answers firstSeen := by
  decide_cbv

open Assure.PgDeclaredSuperuserRules in
/-- Over the first group's facts the row on an empty name answers as its last line alone would. -/
theorem empty_first : rule3.answers firstSeen = (lastLine rule3).answers firstSeen := by
  decide_cbv

open Assure.PgDeclaredSuperuserRules in
/-- Over the first group's facts the row on a long name answers as its last line alone would. -/
theorem long_first : rule4.answers firstSeen = (lastLine rule4).answers firstSeen := by
  decide_cbv

open Assure.PgDeclaredSuperuserRules in
/-- Over a document of this form the joined composition with no kind withheld is the cut rows'. -/
theorem compose_cut_of (es : List (String × String)) :
    compose joinedRun [] (firstSeen ++ caseFacts es) = compose joinedCut [] (firstSeen ++ caseFacts es) :=
  compose_joined_cut
    ((answers_first rule1 es (by decide)).trans
      (release_first.trans (answers_first (lastLine rule1) es (by decide)).symm))
    ((answers_first rule3 es (by decide)).trans
      (empty_first.trans (answers_first (lastLine rule3) es (by decide)).symm))
    ((answers_first rule4 es (by decide)).trans
      (long_first.trans (answers_first (lastLine rule4) es (by decide)).symm))

end Assure.PgDeclaredSu24.Witness
