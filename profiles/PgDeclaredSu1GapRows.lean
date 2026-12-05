import profiles.RuleSetFill
import profiles.PgDeclaredSuperuserRules

/-! THREE MADE-UP DOCUMENTS NO MAKER WRITES, and what the model of a member lookup's fill reads of them: a row that
holds the model's test of a kind-wide gap (grammar/OpsLookup.lean, `withholds`) to documents with a gap at the
extent of one fact. They are no output of the first profile: no collector and no maker wrote the added facts, whose
producer is the word `made_up_case` and whose ids are sums of made-up texts.

EACH DOCUMENT begins with the 25 facts the tree's check writes for the hand-written sample
kernel/samples/pg-declared/administrators-only (nothing here holds them to that sample) and ends with two gaps: one
at the extent `input` over the kind pd.collector, which no row of the group's rule set reads and no member lookup
looks in; and one whose ground is that gap, at the extent `fact`, over the kind pd.decl_admin, which the member
lookup `pd.role.is_admin` looks in. No row of the rule set reads pd.decl_admin either, so in the model's composition
the second gap bears on a run only through that lookup's fill. The second gap's reference to the withheld fact is
what the three vary: an id no fact has; the id of the one known fact of pd.decl_admin, which holds no null; and, in
the third, the id of an uncertain fact of pd.decl_admin that the third document alone holds, between the 25 and the
two gaps.

WHAT IS STATED, each decided by Lean's kernel from the terms: for each document, the ids of the gaps the model
counts as withholding pd.decl_admin, and the word of `is_admin` on the two roles in the document as the rows see it
by the model's fill, at the gap kind below and the cap 64.

NO STATEMENT HERE IS OF THE EVALUATOR. That its fill reads these words on these documents is shown by no statement
of this file; a case of the evaluator over the same documents would show it for these three points, and three
points are no tie. The terms are the print of a program that is not in the tree, over three files that are not
in the tree: no gate holds a line of this file to anything but Lean. -/

namespace Assure.PgDeclaredSu1GapRows

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserRules

/-- The one gap kind of the kinds files the first profile hands in, kernel/vocab/SYN-KINDS.json's `syn.gap`, as the
model's fill takes a gap kind: its id, its withheld-kind operand, its extent operand, its references to the withheld
fact and its ground operand. Nothing here holds the entry to that file. -/
def gapKinds : List GapKind :=
  [⟨"syn.gap", "withholds_kind", "extent", ["withholds_fact"], some "met_by"⟩]

/-- The ids of the gaps of a document that the model counts as withholding the kind pd.decl_admin. -/
def withholdingAdmins (doc : List Fact) : List String :=
  (withholding gapKinds "pd.decl_admin" doc).map (fun g => g.id)

/-- The word of the member lookup `is_admin` on each role, by the role's name, in the document as the rows see it by
the model's fill at the gap kind above and the cap 64. -/
def adminWords (doc : List Fact) : List (Option String × Option Value) :=
  ((seenByModel gapKinds members 64 doc).filter (fun f => f.kind == "pd.role")).map
    (fun f => (f.getV "name", f.value? "is_admin"))

/-! ## The document `names-no-fact` -/

/-- A MADE-UP DOCUMENT NO MAKER WRITES: the second gap's reference to the withheld fact is
an id no fact of the document has. -/
def namesNoFact : List Fact :=
  [
    ⟨"pd.decl_admin:66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740",
      "pd.decl_admin", .known, none, none, [], "pd_decl_admin",
      [("name", .str "postgres")]⟩,
    ⟨"pd.decl_app:0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7",
      "pd.decl_app", .known, none, none, [], "pd_decl_app",
      [("name", .str "app")]⟩,
    ⟨"pd.server_release:37783d3d65169269fb96e2f429fbc58a88e21df4d44dc439f906c954d630471e",
      "pd.server_release", .known, none, none, [], "pd_server_release",
      [("doc", .str "server"), ("major", .str "16"), ("side_major", .int 16), ("release_int", .int 160015),
       ("snap_release_int", .int 160015), ("release_held", .bool true), ("side_major_held", .bool true),
       ("snap_release_held", .bool true), ("release_state", .str "held"), ("side_major_state", .str "held"),
       ("snap_release_state", .str "held"), ("release_pair", .str "same")]⟩,
    ⟨"pd.role:66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740",
      "pd.role", .known, none, none, [], "pd_role",
      [("name", .str "postgres"), ("superuser", .bool true), ("first_super", .bool true),
       ("first_super_held", .bool true), ("su1_major", .str "16"), ("admins_declared", .str "declared"),
       ("apps_declared", .str "declared"), ("roles_read", .str "complete")]⟩,
    ⟨"pd.role:0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7",
      "pd.role", .known, none, none, [], "pd_role",
      [("name", .str "app"), ("superuser", .bool false), ("first_super", .bool false),
       ("first_super_held", .bool true), ("su1_major", .str "16"), ("admins_declared", .str "declared"),
       ("apps_declared", .str "declared"), ("roles_read", .str "complete")]⟩,
    ⟨"pd.b67p_m7_roster:219c0f34fb5a1527ed232fc56d4bb70de991c50ae5489b025426c189aacd066a",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_checkpoint")]⟩,
    ⟨"pd.b67p_m7_roster:6c7b1c74d8ae77840ba1963383842d84f86584329bfbcbfc3937a74829597004",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_create_subscription")]⟩,
    ⟨"pd.b67p_m7_roster:639335d3ead421d62ce61ddaf1621b01df04afc2bfbdd16f2f114f5c9282d2a6",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_database_owner")]⟩,
    ⟨"pd.b67p_m7_roster:43b98ba34ad9f7fbe2694e4a5790c37ef5f8fc4b3f4f2870c1a0c9dfca7a861e",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_execute_server_program")]⟩,
    ⟨"pd.b67p_m7_roster:4ba8469057aef8171dd998ce5f2756edb1f375a9edd3a6f701ba869f612443b5",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_monitor")]⟩,
    ⟨"pd.b67p_m7_roster:e3cc23ff67f625cbf7a413b1353452ba3d17b3eaeda530f5f55e8917d1272926",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_all_data")]⟩,
    ⟨"pd.b67p_m7_roster:52532dd369cb4a9f59b0543c768ddf7d8a017a75dc98d34dfe280e07e8c0f9eb",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_all_settings")]⟩,
    ⟨"pd.b67p_m7_roster:1db74ab328e6a47ff2390ea2fb682503275e6f282d19dfc112172c451ce92f0e",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_all_stats")]⟩,
    ⟨"pd.b67p_m7_roster:5e4b204d7aae3f18360c524efe0188a16b9232f977d6fd875f30240bfe7f8b7c",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_server_files")]⟩,
    ⟨"pd.b67p_m7_roster:bd3376ba50617afee5f97325cfb2a38cc81677480e0a878681215b7ba2b08bd1",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_signal_backend")]⟩,
    ⟨"pd.b67p_m7_roster:9df0767e94cef99094cf6315ec67c0ef322af774e16e493e394a84382b523642",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_stat_scan_tables")]⟩,
    ⟨"pd.b67p_m7_roster:360a56fb795cac4e046a226513dcafd307b721f245f4ac488cedddea0f655229",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_use_reserved_connections")]⟩,
    ⟨"pd.b67p_m7_roster:8a71fc71e2274524b94d2041b22fa472a056f0bb32e994865b97126c21958c84",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_write_all_data")]⟩,
    ⟨"pd.b67p_m7_roster:9296cb7cf1ef8fcf02fd0259eaf1a74d57ccf7fd636588c4acdd24c7455fdd4f",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_write_server_files")]⟩,
    ⟨"pd.b67p_m7_role:66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740",
      "pd.b67p_m7_role", .known, none, none, [], "pd_b67p_m7_role",
      [("b67p_at", .str "postgres"), ("b67p_len", .int 8), ("b67p_pg", .bool false), ("b67p_major", .str "16")]⟩,
    ⟨"pd.b67p_m7_role:0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7",
      "pd.b67p_m7_role", .known, none, none, [], "pd_b67p_m7_role",
      [("b67p_at", .str "app"), ("b67p_len", .int 3), ("b67p_pg", .bool false), ("b67p_major", .str "16")]⟩,
    ⟨"pd.b67p_m7_dname:ebdf0963ae89f3d37a5ff34d61b1616aa06205d0c862809c644942278ddf7ea0",
      "pd.b67p_m7_dname", .known, none, none, [], "pd_b67p_m7_dname",
      [("b67p_at", .str "administrators[0]"), ("b67p_list", .str "administrators"), ("b67p_name", .str "postgres"),
       ("b67p_roles_read", .str "complete"), ("b67p_held", .bool true)]⟩,
    ⟨"pd.b67p_m7_dname:584117481ccba8fd00aaaca0bcda0c303a6e4210066705409a32b3d8d72eb765",
      "pd.b67p_m7_dname", .known, none, none, [], "pd_b67p_m7_dname",
      [("b67p_at", .str "applications[0]"), ("b67p_list", .str "applications"), ("b67p_name", .str "app"),
       ("b67p_roles_read", .str "complete"), ("b67p_held", .bool true)]⟩,
    ⟨"pd.b67p_m7_decl:0c6bede04a0ec9787322fa444f5859b5a68dcce96961954df062f3e49a0157ad",
      "pd.b67p_m7_decl", .known, none, none, [], "pd_b67p_m7_decl",
      [("b67p_at", .str "declaration"), ("b67p_roles_read", .str "complete")]⟩,
    ⟨"pd.collector:18cd6fb84e37dc87b820403c60ffd0d112d8756f6c8891c9d64357853e06c1bf",
      "pd.collector", .known, none, none, [], "pd_collector",
      [("doc", .str "collector"), ("tool", .null), ("tool_sum", .null), ("tool_state", .str "side_unread")]⟩,
    ⟨"syn.gap:a64dd30592b75bdb274b823f1b3969247f2aef6f2638f3a5321866d8dd7ff4d7",
      "syn.gap", .known, none, none, [], "made_up_case",
      [("path", .null), ("node", .null), ("line", .null), ("col", .null), ("end_line", .null), ("end_col", .null),
       ("construct", .str "trunk.maker_stopped"), ("withholds_kind", .str "pd.collector"), ("extent", .str "input"),
       ("withholds_path", .null), ("withholds_scope", .null), ("origin_scope", .null), ("withholds_name", .null),
       ("withholds_fact", .null), ("withholds_field", .null), ("cap", .null), ("met_by_kind", .null),
       ("met_by", .null), ("gap_reason", .str "unread"), ("index", .int 0), ("language", .str "no_language")]⟩,
    ⟨"syn.gap:179e8c789ff3077581f656a343ac52f15f1770a41d77d695ebee4218ab4b6837",
      "syn.gap", .known, none, none, [], "made_up_case",
      [("path", .null), ("node", .null), ("line", .null), ("col", .null), ("end_line", .null), ("end_col", .null),
       ("construct", .str "trunk.maker_stopped"), ("withholds_kind", .str "pd.decl_admin"), ("extent", .str "fact"),
       ("withholds_path", .null), ("withholds_scope", .null), ("origin_scope", .null), ("withholds_name", .null),
       ("withholds_fact", .str "pd.decl_admin:799d6b4a5e0a7339bff3f85a2d6944267c80b9adcbd2f27837789da6b3d40ecd"),
       ("withholds_field", .null), ("cap", .null), ("met_by_kind", .str "syn.gap"),
       ("met_by", .str "syn.gap:a64dd30592b75bdb274b823f1b3969247f2aef6f2638f3a5321866d8dd7ff4d7"),
       ("gap_reason", .str "unread"), ("index", .int 1), ("language", .str "no_language")]⟩]

/-- In the document `names-no-fact` the gap is kind-wide. -/
theorem namesNoFact_withholding :
    withholdingAdmins namesNoFact =
      ["syn.gap:179e8c789ff3077581f656a343ac52f15f1770a41d77d695ebee4218ab4b6837"] := by
  decide

/-- In the document `names-no-fact`
`pd.role.is_admin` reads null on the role `app`: a gap is met and no fact agrees;
on the role `postgres` it reads its some word. -/
theorem namesNoFact_words :
    adminWords namesNoFact =
      [(some "postgres", some (.str "listed")), (some "app", some (.null))] := by
  decide

/-! ## The document `names-known-whole` -/

/-- A MADE-UP DOCUMENT NO MAKER WRITES: the second gap's reference to the withheld fact is
the id of the document's one fact of pd.decl_admin, which is known and holds no null. -/
def namesKnownWhole : List Fact :=
  [
    ⟨"pd.decl_admin:66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740",
      "pd.decl_admin", .known, none, none, [], "pd_decl_admin",
      [("name", .str "postgres")]⟩,
    ⟨"pd.decl_app:0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7",
      "pd.decl_app", .known, none, none, [], "pd_decl_app",
      [("name", .str "app")]⟩,
    ⟨"pd.server_release:37783d3d65169269fb96e2f429fbc58a88e21df4d44dc439f906c954d630471e",
      "pd.server_release", .known, none, none, [], "pd_server_release",
      [("doc", .str "server"), ("major", .str "16"), ("side_major", .int 16), ("release_int", .int 160015),
       ("snap_release_int", .int 160015), ("release_held", .bool true), ("side_major_held", .bool true),
       ("snap_release_held", .bool true), ("release_state", .str "held"), ("side_major_state", .str "held"),
       ("snap_release_state", .str "held"), ("release_pair", .str "same")]⟩,
    ⟨"pd.role:66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740",
      "pd.role", .known, none, none, [], "pd_role",
      [("name", .str "postgres"), ("superuser", .bool true), ("first_super", .bool true),
       ("first_super_held", .bool true), ("su1_major", .str "16"), ("admins_declared", .str "declared"),
       ("apps_declared", .str "declared"), ("roles_read", .str "complete")]⟩,
    ⟨"pd.role:0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7",
      "pd.role", .known, none, none, [], "pd_role",
      [("name", .str "app"), ("superuser", .bool false), ("first_super", .bool false),
       ("first_super_held", .bool true), ("su1_major", .str "16"), ("admins_declared", .str "declared"),
       ("apps_declared", .str "declared"), ("roles_read", .str "complete")]⟩,
    ⟨"pd.b67p_m7_roster:219c0f34fb5a1527ed232fc56d4bb70de991c50ae5489b025426c189aacd066a",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_checkpoint")]⟩,
    ⟨"pd.b67p_m7_roster:6c7b1c74d8ae77840ba1963383842d84f86584329bfbcbfc3937a74829597004",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_create_subscription")]⟩,
    ⟨"pd.b67p_m7_roster:639335d3ead421d62ce61ddaf1621b01df04afc2bfbdd16f2f114f5c9282d2a6",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_database_owner")]⟩,
    ⟨"pd.b67p_m7_roster:43b98ba34ad9f7fbe2694e4a5790c37ef5f8fc4b3f4f2870c1a0c9dfca7a861e",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_execute_server_program")]⟩,
    ⟨"pd.b67p_m7_roster:4ba8469057aef8171dd998ce5f2756edb1f375a9edd3a6f701ba869f612443b5",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_monitor")]⟩,
    ⟨"pd.b67p_m7_roster:e3cc23ff67f625cbf7a413b1353452ba3d17b3eaeda530f5f55e8917d1272926",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_all_data")]⟩,
    ⟨"pd.b67p_m7_roster:52532dd369cb4a9f59b0543c768ddf7d8a017a75dc98d34dfe280e07e8c0f9eb",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_all_settings")]⟩,
    ⟨"pd.b67p_m7_roster:1db74ab328e6a47ff2390ea2fb682503275e6f282d19dfc112172c451ce92f0e",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_all_stats")]⟩,
    ⟨"pd.b67p_m7_roster:5e4b204d7aae3f18360c524efe0188a16b9232f977d6fd875f30240bfe7f8b7c",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_server_files")]⟩,
    ⟨"pd.b67p_m7_roster:bd3376ba50617afee5f97325cfb2a38cc81677480e0a878681215b7ba2b08bd1",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_signal_backend")]⟩,
    ⟨"pd.b67p_m7_roster:9df0767e94cef99094cf6315ec67c0ef322af774e16e493e394a84382b523642",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_stat_scan_tables")]⟩,
    ⟨"pd.b67p_m7_roster:360a56fb795cac4e046a226513dcafd307b721f245f4ac488cedddea0f655229",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_use_reserved_connections")]⟩,
    ⟨"pd.b67p_m7_roster:8a71fc71e2274524b94d2041b22fa472a056f0bb32e994865b97126c21958c84",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_write_all_data")]⟩,
    ⟨"pd.b67p_m7_roster:9296cb7cf1ef8fcf02fd0259eaf1a74d57ccf7fd636588c4acdd24c7455fdd4f",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_write_server_files")]⟩,
    ⟨"pd.b67p_m7_role:66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740",
      "pd.b67p_m7_role", .known, none, none, [], "pd_b67p_m7_role",
      [("b67p_at", .str "postgres"), ("b67p_len", .int 8), ("b67p_pg", .bool false), ("b67p_major", .str "16")]⟩,
    ⟨"pd.b67p_m7_role:0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7",
      "pd.b67p_m7_role", .known, none, none, [], "pd_b67p_m7_role",
      [("b67p_at", .str "app"), ("b67p_len", .int 3), ("b67p_pg", .bool false), ("b67p_major", .str "16")]⟩,
    ⟨"pd.b67p_m7_dname:ebdf0963ae89f3d37a5ff34d61b1616aa06205d0c862809c644942278ddf7ea0",
      "pd.b67p_m7_dname", .known, none, none, [], "pd_b67p_m7_dname",
      [("b67p_at", .str "administrators[0]"), ("b67p_list", .str "administrators"), ("b67p_name", .str "postgres"),
       ("b67p_roles_read", .str "complete"), ("b67p_held", .bool true)]⟩,
    ⟨"pd.b67p_m7_dname:584117481ccba8fd00aaaca0bcda0c303a6e4210066705409a32b3d8d72eb765",
      "pd.b67p_m7_dname", .known, none, none, [], "pd_b67p_m7_dname",
      [("b67p_at", .str "applications[0]"), ("b67p_list", .str "applications"), ("b67p_name", .str "app"),
       ("b67p_roles_read", .str "complete"), ("b67p_held", .bool true)]⟩,
    ⟨"pd.b67p_m7_decl:0c6bede04a0ec9787322fa444f5859b5a68dcce96961954df062f3e49a0157ad",
      "pd.b67p_m7_decl", .known, none, none, [], "pd_b67p_m7_decl",
      [("b67p_at", .str "declaration"), ("b67p_roles_read", .str "complete")]⟩,
    ⟨"pd.collector:18cd6fb84e37dc87b820403c60ffd0d112d8756f6c8891c9d64357853e06c1bf",
      "pd.collector", .known, none, none, [], "pd_collector",
      [("doc", .str "collector"), ("tool", .null), ("tool_sum", .null), ("tool_state", .str "side_unread")]⟩,
    ⟨"syn.gap:a64dd30592b75bdb274b823f1b3969247f2aef6f2638f3a5321866d8dd7ff4d7",
      "syn.gap", .known, none, none, [], "made_up_case",
      [("path", .null), ("node", .null), ("line", .null), ("col", .null), ("end_line", .null), ("end_col", .null),
       ("construct", .str "trunk.maker_stopped"), ("withholds_kind", .str "pd.collector"), ("extent", .str "input"),
       ("withholds_path", .null), ("withholds_scope", .null), ("origin_scope", .null), ("withholds_name", .null),
       ("withholds_fact", .null), ("withholds_field", .null), ("cap", .null), ("met_by_kind", .null),
       ("met_by", .null), ("gap_reason", .str "unread"), ("index", .int 0), ("language", .str "no_language")]⟩,
    ⟨"syn.gap:179e8c789ff3077581f656a343ac52f15f1770a41d77d695ebee4218ab4b6837",
      "syn.gap", .known, none, none, [], "made_up_case",
      [("path", .null), ("node", .null), ("line", .null), ("col", .null), ("end_line", .null), ("end_col", .null),
       ("construct", .str "trunk.maker_stopped"), ("withholds_kind", .str "pd.decl_admin"), ("extent", .str "fact"),
       ("withholds_path", .null), ("withholds_scope", .null), ("origin_scope", .null), ("withholds_name", .null),
       ("withholds_fact", .str "pd.decl_admin:66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740"),
       ("withholds_field", .null), ("cap", .null), ("met_by_kind", .str "syn.gap"),
       ("met_by", .str "syn.gap:a64dd30592b75bdb274b823f1b3969247f2aef6f2638f3a5321866d8dd7ff4d7"),
       ("gap_reason", .str "unread"), ("index", .int 1), ("language", .str "no_language")]⟩]

/-- In the document `names-known-whole` the gap is kind-wide. -/
theorem namesKnownWhole_withholding :
    withholdingAdmins namesKnownWhole =
      ["syn.gap:179e8c789ff3077581f656a343ac52f15f1770a41d77d695ebee4218ab4b6837"] := by
  decide

/-- In the document `names-known-whole`
`pd.role.is_admin` reads null on the role `app`: a gap is met and no fact agrees;
on the role `postgres` it reads its some word. -/
theorem namesKnownWhole_words :
    adminWords namesKnownWhole =
      [(some "postgres", some (.str "listed")), (some "app", some (.null))] := by
  decide

/-! ## The document `names-not-known` -/

/-- A MADE-UP DOCUMENT NO MAKER WRITES: the second gap's reference to the withheld fact is
the id of an uncertain fact of pd.decl_admin that this document also holds. -/
def namesNotKnown : List Fact :=
  [
    ⟨"pd.decl_admin:66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740",
      "pd.decl_admin", .known, none, none, [], "pd_decl_admin",
      [("name", .str "postgres")]⟩,
    ⟨"pd.decl_app:0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7",
      "pd.decl_app", .known, none, none, [], "pd_decl_app",
      [("name", .str "app")]⟩,
    ⟨"pd.server_release:37783d3d65169269fb96e2f429fbc58a88e21df4d44dc439f906c954d630471e",
      "pd.server_release", .known, none, none, [], "pd_server_release",
      [("doc", .str "server"), ("major", .str "16"), ("side_major", .int 16), ("release_int", .int 160015),
       ("snap_release_int", .int 160015), ("release_held", .bool true), ("side_major_held", .bool true),
       ("snap_release_held", .bool true), ("release_state", .str "held"), ("side_major_state", .str "held"),
       ("snap_release_state", .str "held"), ("release_pair", .str "same")]⟩,
    ⟨"pd.role:66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740",
      "pd.role", .known, none, none, [], "pd_role",
      [("name", .str "postgres"), ("superuser", .bool true), ("first_super", .bool true),
       ("first_super_held", .bool true), ("su1_major", .str "16"), ("admins_declared", .str "declared"),
       ("apps_declared", .str "declared"), ("roles_read", .str "complete")]⟩,
    ⟨"pd.role:0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7",
      "pd.role", .known, none, none, [], "pd_role",
      [("name", .str "app"), ("superuser", .bool false), ("first_super", .bool false),
       ("first_super_held", .bool true), ("su1_major", .str "16"), ("admins_declared", .str "declared"),
       ("apps_declared", .str "declared"), ("roles_read", .str "complete")]⟩,
    ⟨"pd.b67p_m7_roster:219c0f34fb5a1527ed232fc56d4bb70de991c50ae5489b025426c189aacd066a",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_checkpoint")]⟩,
    ⟨"pd.b67p_m7_roster:6c7b1c74d8ae77840ba1963383842d84f86584329bfbcbfc3937a74829597004",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_create_subscription")]⟩,
    ⟨"pd.b67p_m7_roster:639335d3ead421d62ce61ddaf1621b01df04afc2bfbdd16f2f114f5c9282d2a6",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_database_owner")]⟩,
    ⟨"pd.b67p_m7_roster:43b98ba34ad9f7fbe2694e4a5790c37ef5f8fc4b3f4f2870c1a0c9dfca7a861e",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_execute_server_program")]⟩,
    ⟨"pd.b67p_m7_roster:4ba8469057aef8171dd998ce5f2756edb1f375a9edd3a6f701ba869f612443b5",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_monitor")]⟩,
    ⟨"pd.b67p_m7_roster:e3cc23ff67f625cbf7a413b1353452ba3d17b3eaeda530f5f55e8917d1272926",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_all_data")]⟩,
    ⟨"pd.b67p_m7_roster:52532dd369cb4a9f59b0543c768ddf7d8a017a75dc98d34dfe280e07e8c0f9eb",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_all_settings")]⟩,
    ⟨"pd.b67p_m7_roster:1db74ab328e6a47ff2390ea2fb682503275e6f282d19dfc112172c451ce92f0e",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_all_stats")]⟩,
    ⟨"pd.b67p_m7_roster:5e4b204d7aae3f18360c524efe0188a16b9232f977d6fd875f30240bfe7f8b7c",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_read_server_files")]⟩,
    ⟨"pd.b67p_m7_roster:bd3376ba50617afee5f97325cfb2a38cc81677480e0a878681215b7ba2b08bd1",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_signal_backend")]⟩,
    ⟨"pd.b67p_m7_roster:9df0767e94cef99094cf6315ec67c0ef322af774e16e493e394a84382b523642",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_stat_scan_tables")]⟩,
    ⟨"pd.b67p_m7_roster:360a56fb795cac4e046a226513dcafd307b721f245f4ac488cedddea0f655229",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_use_reserved_connections")]⟩,
    ⟨"pd.b67p_m7_roster:8a71fc71e2274524b94d2041b22fa472a056f0bb32e994865b97126c21958c84",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_write_all_data")]⟩,
    ⟨"pd.b67p_m7_roster:9296cb7cf1ef8fcf02fd0259eaf1a74d57ccf7fd636588c4acdd24c7455fdd4f",
      "pd.b67p_m7_roster", .known, none, none, [], "pd_b67p_m7_roster",
      [("name", .str "pg_write_server_files")]⟩,
    ⟨"pd.b67p_m7_role:66911f262dea5e809920fc370148343afb060103e3684c324d7b1365d4496740",
      "pd.b67p_m7_role", .known, none, none, [], "pd_b67p_m7_role",
      [("b67p_at", .str "postgres"), ("b67p_len", .int 8), ("b67p_pg", .bool false), ("b67p_major", .str "16")]⟩,
    ⟨"pd.b67p_m7_role:0b8c9b5617ae3852726ffaa87e4b6b014097bc971a2eb83c11f372b7e62d34c7",
      "pd.b67p_m7_role", .known, none, none, [], "pd_b67p_m7_role",
      [("b67p_at", .str "app"), ("b67p_len", .int 3), ("b67p_pg", .bool false), ("b67p_major", .str "16")]⟩,
    ⟨"pd.b67p_m7_dname:ebdf0963ae89f3d37a5ff34d61b1616aa06205d0c862809c644942278ddf7ea0",
      "pd.b67p_m7_dname", .known, none, none, [], "pd_b67p_m7_dname",
      [("b67p_at", .str "administrators[0]"), ("b67p_list", .str "administrators"), ("b67p_name", .str "postgres"),
       ("b67p_roles_read", .str "complete"), ("b67p_held", .bool true)]⟩,
    ⟨"pd.b67p_m7_dname:584117481ccba8fd00aaaca0bcda0c303a6e4210066705409a32b3d8d72eb765",
      "pd.b67p_m7_dname", .known, none, none, [], "pd_b67p_m7_dname",
      [("b67p_at", .str "applications[0]"), ("b67p_list", .str "applications"), ("b67p_name", .str "app"),
       ("b67p_roles_read", .str "complete"), ("b67p_held", .bool true)]⟩,
    ⟨"pd.b67p_m7_decl:0c6bede04a0ec9787322fa444f5859b5a68dcce96961954df062f3e49a0157ad",
      "pd.b67p_m7_decl", .known, none, none, [], "pd_b67p_m7_decl",
      [("b67p_at", .str "declaration"), ("b67p_roles_read", .str "complete")]⟩,
    ⟨"pd.collector:18cd6fb84e37dc87b820403c60ffd0d112d8756f6c8891c9d64357853e06c1bf",
      "pd.collector", .known, none, none, [], "pd_collector",
      [("doc", .str "collector"), ("tool", .null), ("tool_sum", .null), ("tool_state", .str "side_unread")]⟩,
    ⟨"pd.decl_admin:e08bb4e81818169a7820d1883a98267bce96b640848d1e0136e9c22f7ea50760",
      "pd.decl_admin", .uncertain, some .unread, none, [], "made_up_case",
      [("name", .str "auditor")]⟩,
    ⟨"syn.gap:a64dd30592b75bdb274b823f1b3969247f2aef6f2638f3a5321866d8dd7ff4d7",
      "syn.gap", .known, none, none, [], "made_up_case",
      [("path", .null), ("node", .null), ("line", .null), ("col", .null), ("end_line", .null), ("end_col", .null),
       ("construct", .str "trunk.maker_stopped"), ("withholds_kind", .str "pd.collector"), ("extent", .str "input"),
       ("withholds_path", .null), ("withholds_scope", .null), ("origin_scope", .null), ("withholds_name", .null),
       ("withholds_fact", .null), ("withholds_field", .null), ("cap", .null), ("met_by_kind", .null),
       ("met_by", .null), ("gap_reason", .str "unread"), ("index", .int 0), ("language", .str "no_language")]⟩,
    ⟨"syn.gap:179e8c789ff3077581f656a343ac52f15f1770a41d77d695ebee4218ab4b6837",
      "syn.gap", .known, none, none, [], "made_up_case",
      [("path", .null), ("node", .null), ("line", .null), ("col", .null), ("end_line", .null), ("end_col", .null),
       ("construct", .str "trunk.maker_stopped"), ("withholds_kind", .str "pd.decl_admin"), ("extent", .str "fact"),
       ("withholds_path", .null), ("withholds_scope", .null), ("origin_scope", .null), ("withholds_name", .null),
       ("withholds_fact", .str "pd.decl_admin:e08bb4e81818169a7820d1883a98267bce96b640848d1e0136e9c22f7ea50760"),
       ("withholds_field", .null), ("cap", .null), ("met_by_kind", .str "syn.gap"),
       ("met_by", .str "syn.gap:a64dd30592b75bdb274b823f1b3969247f2aef6f2638f3a5321866d8dd7ff4d7"),
       ("gap_reason", .str "unread"), ("index", .int 1), ("language", .str "no_language")]⟩]

/-- In the document `names-not-known` the gap is not kind-wide, and no gap withholds the kind. -/
theorem namesNotKnown_withholding :
    withholdingAdmins namesNotKnown = [] := by
  decide

/-- In the document `names-not-known`
`pd.role.is_admin` reads its none word on the role `app`: nothing is met;
on the role `postgres` it reads its some word. -/
theorem namesNotKnown_words :
    adminWords namesNotKnown =
      [(some "postgres", some (.str "listed")), (some "app", some (.str "unlisted"))] := by
  decide

end Assure.PgDeclaredSu1GapRows
