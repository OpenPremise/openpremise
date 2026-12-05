#!/usr/bin/env python3
"""REQ-TREE-001: the requirements tree's gate (format paper r3; the GRAPH-PROTOCOL shape).

    python3 -I -B ci/tools/tree_check.py --repo TREE --lean-report REPORT.json --axioms ALLOWED.json --out OUT.json
                                         [--base BASE]

A node is a directory holding requirements.md (the prose humans write; its bytes are hashed at every node, for
stale-manifest, and its lines are read only at the tree's root, by prose-mismatch) and requirements.json (its
manifest, schema assure-core.req.manifest/v1). Every requirements.json under TREE is a node, except under .git/,
ci/spec/ (fixture trees as text) and the roots this gate's own pinned ci/boundary/BOUNDARY.json lists as
oracle_public_roots and lean_fixture_roots. A manifest:
  {"schema", "source_sha256": sha256 of the requirements.md beside it,
   "claims": [{"id", "text", exactly one of "certificate" or "premises" [premise ids],
               "children": [claim ids, in any node], "root"?: bool}],
               or, in place of both certificate and premises, "work": a non-empty string (not established, below)
   "requirements"?: [{"id", "text", "children", "certificate"?, "premises"?}]}
Requirements are documentary entries: the same ID, owner, text, children and optional basis shapes are checked,
but root is forbidden. A requirement's bases and children are checked to exist and are not counted: each id in its
premises is an id of PREMISES.json (unknown-premise), a certificate it carries is judged by the claims' certificate
rules (the refusal names the requirement), and each child names an id the tree holds, a claim's or a requirement's
(dangling-child). A requirement with neither basis, or with both, is not refused for it. Only claims enter
reachability, status and debt. IDs are unique across both arrays.
The citation sidecar gate requires a nonempty citation for every requirement. Prose freshness covers both arrays.
An id matches ^[a-z0-9][a-z0-9-]*(/[a-z0-9][a-z0-9-]*)*$, starts with its node's path, and is unique across the tree.
A certificate is self-describing: {"file", "theorem", "statement_sha256", "signer", "toolchain": {"lean",
"lean_check", "lake_manifest_sha256"}, "pin": the sha256 of the file's bytes when it was checked}.
premises/PREMISES.json (schema assure-core.premise/v1) lists {"id", "alias"?, "artefact": {"kind" git-tree | file |
commit | external, "path", "sha"}, "statement", "scope", "source", "status" premised | proved, "proof" null | a
certificate}. A premise's id is its content key: sha256 over the canonical JSON (sorted keys, separators ',' ':',
UTF-8) of {"pin": artefact.sha, "statement": statement}, 64 lowercase hex; the alias is for people, never cited.
LEDGER-LIMIT-ITEMS-1, what a premise does not establish. A premise entry may also carry "limit_items": a non-empty
list of {"not_established", "work"}, exactly those two keys, each with its text (an item's two parts): a plain "not
established" and the work that would establish it. An item is written in printable ASCII: each of its two texts is
made of the characters U+0020 to U+007E alone and holds at least one that is not a space, so a tab, a line end and a
zero-width character are outside it. No two items of one entry are equal in both texts (compared character for
character as the JSON reads them: no case or space is folded). Only a premise entry carries the key, and only one
that is premised, has an alias and has no refined_by: never a model, a claim or the ledger's top level. The key is
checked here and read by nothing else: no content key, debt, status, node_status, refinement, base record or report
key moves with it, nor any line a run that reaches its verdict prints. For a tree that does not carry the key, one
setup line changes its words: the closed-key message of a premise entry lists limit_items among the keys an entry
may carry.
SHARED-LIMIT-TEXT-1, a limit item written once for many rows. An item of limit_items is of one of two forms: the
two-part item above, or THE POINTER, an object of exactly one key, "shared", whose value is the id (64 lowercase hex)
of an item of premises/SHARED-LIMITS.json. That file, beside the ledger (schema assure-core.premise-shared-limits/v1),
is an object of exactly "schema" and "items": a list, not empty, of at most 64 SHARED ITEMS, each an object of exactly
"id", "not_established" and "work", its two texts held as a two-part item's are, its id the item's content key
(sha256 over the canonical JSON, as a premise id's, of {"not_established", "work"}), the list sorted by id with no
id twice (so no two items are equal in both texts). Every pointer names an item of the file, and every item is named
by some pointer (no orphan). The rule that no two items of one entry are equal holds across the forms: two pointers to
one id are equal, and a pointer is equal to a two-part item whose two texts are its shared item's. The file is read
where it exists or an entry carries a pointer, by the one reader every reader of the ledger reaches
(read_shared_limits, from read_ledger); where neither, nothing of it is read and every message is as before. No id,
content key, debt, status or report key moves with it. A row's pointer to a shared item says nothing of the row's
statement: that the statement holds the item's conditions is not this tool's (a named debt).
SHARED-LIMIT-BINDING-1, that debt made a rule where the item carries the means. A shared item may carry, in the
ledger's file alone, "found" (a text of the item-part rule: the span every row naming the item holds in its
statement exactly once), "edits" (a list, not empty, of objects of exactly "old", a text of that rule, and "new",
printable ASCII possibly empty, which applied to found in order, each old found exactly once in the text as it
stands, give the item's not_established byte for byte; found and edits stand together or not at all) and "retired"
(a list, not empty, of 64 lowercase hex, none twice: the sha256 of each not_established text the item replaced; a row
naming the item carries no two-part item whose not_established sums to one of them). The id stays the content key of
the two texts alone, and an item without these members is held as before. A fault of any of them is setup.

A certificate resolves when REPORT (this run's lean_check report, from the base's tools) has a `pass` result for its
file, its theorem is a key of that result's `axioms`, and those axioms are within ALLOWED; it is complete when its
signer is non-empty, its toolchain well formed and its pin the sha256 of its file's bytes in TREE (the signer is
shape-checked, never verified: a later joint); it is pinned when its statement_sha256 equals the report's
`statements[theorem]` for that file: the sha256 lean_check takes of the theorem's elaborated statement, as Lean printed
the constant's type. The statement is never read from the source text, so no spelling, string or #exit in the file can
stand in for it. An in-repo artefact
(git-tree: `git rev-parse HEAD:<path>`; file: the sha256 of its bytes) is recomputed at the head; commit and external
artefacts resolve by their pin. Lean is never run here. Resolution and the pins are mechanical; whether a certificate
states its claim's behaviour (no decide or rfl over a closed constant as the basis) is the reader's, not this tool's.
A PROVED PREMISE's proof is held to its statement twice more. First, where its file's result in REPORT carries
`statement_constants` (lean_check lists, for each theorem, the constants its elaborated statement uses that the tree
declares), the proof's theorem must have an entry there and it must not be empty: a statement that mentions nothing
of the tree, `True` or `1 = 1`, proves no premise (statement-vacuous). A result without `statement_constants`, from a
gate older than that list, is not judged by it. Second, a premise entry may carry "lean_statement" {"name",
"statement_sha256"} (exactly those keys: a non-empty Lean constant name and 64 lowercase hex), the Lean statement the
row pins for its proof; a proved premise that carries it must have a proof of that theorem with that statement_sha256
(statement-unbound), so a proof of another statement cannot stand in for it. The key is a premise entry's alone and
moves no content key. Each rule keeps its premise uncertified, as an unresolved proof does: the premise reads
refused, a claim on it premised, and no debt rule moves. A proved premise
that nothing refuses reads `proved` in node_status where its lean_statement binds its proof, and `proved (statement
binding unchecked)` where it carries none; the report's `statement_binding` maps each such premise to `checked` or
`unchecked`, and where there is one, one line says how many: `tree_check: proved premises N, statement binding
unchecked M`. Not established: that a lean_statement was pinned when its row entered the ledger, rather than beside
its proof; work that would establish it: hold the key to the base's row of the same id under --base. Not established:
that a statement mentioning a constant of the tree states the premise's sentence; the binding to lean_statement is
what carries that, and the reader judges the pinned statement.
Every git command this tool runs carries git's own --no-replace-objects flag directly after the word git, so a
replace ref of the judged repository never stands in for an object it reads.

Refusals, each a [rule, claim] pair. The second element is a claim's id, except as named here: duplicate-id and
stale-manifest name a claim's or a requirement's id; unknown-premise and dangling-child name a requirement's id when
the entry is a requirement; the three certificate rules (unknown-certificate, certificate-incomplete,
certificate-changed) name a requirement's id for a requirement's certificate and a premise's id for a proved premise's
proof (as statement-vacuous and statement-unbound do), and unknown-certificate and certificate-changed name a claims
table's line as <table path>:lines[<i>] (below);
premise-id-mismatch and premise-artefact-changed name a premise's id; prose-mismatch names requirements.md and a
line number (requirements.md:<line>), or the id a root line's label gives, or a root claim's id; basis-dropped and
root-claim-dropped name the id of a claim of the base, which the head may no longer hold; root-id-returns names a head
root claim's id, or a path premises/roots/<path> of the base; retired-id-returns names the id of a head entry, claim
or documentary, or a path premises/retired/<path> of the base (each byte of a name that is not UTF-8 written as a
backslash, x and two hex digits):
  duplicate-id         an id appears twice
  stale-manifest       source_sha256 is not the sha256 of the requirements.md beside it (every claim of it named)
  no-basis             a claim with neither or both of certificate and premises
  unknown-premise           a premise id not in PREMISES.json
  premise-id-mismatch       a premise whose id is not the content key of its artefact's sha and its statement
  premise-artefact-changed  an in-repo artefact whose sha at the head is not the premise's artefact.sha
  unknown-certificate       a certificate (or a proved premise's proof, or a table's theorem) that does not resolve
  certificate-incomplete    a resolving certificate with no well-formed signer or toolchain, or whose pin is not its
                            file's sha256 (the certificate file changed since it was checked)
  certificate-changed       a resolving certificate whose elaborated statement (the report's statements entry) is not
                            its statement_sha256, or is absent from the report
  statement-vacuous         a proved premise whose resolving proof, by its file's statement_constants in the report,
                            states nothing of the tree (an empty list, or no entry for its theorem)
  statement-unbound         a proved premise whose resolving proof is not the theorem and statement_sha256 its
                            lean_statement pins
  dangling-child       a child id that names no claim
  cycle                a claim on a cycle of children, across manifests
  orphan               a claim not reachable from a `root: true` claim and not one itself
  no-basis (work)      a claim that carries `work` beside a certificate or premises, with its own reason
  prose-mismatch       the root's manifest and requirements.md differ: a line `- LABEL: text` with no claim of id the
                       label in lower case and that text byte for byte, or a claim of that manifest with no such line;
                       or a non-empty line of the root's requirements.md that is neither such a line nor a heading;
                       or a line of that file holding a byte other than the line feed and the printable ASCII
                       bytes 20 to 7E (on bytes)
  basis-dropped        with --base: a claim that carries a certificate or premises at the base and neither at the
                       head, or that is not among the head's claims at all (removed, renamed, or moved out of claims,
                       a move into a documentary `requirements` list included), unless, for a claim the head no longer
                       holds, a retirement record at the base binds its leaving from its own manifest (below)
  root-claim-dropped   with --base: a claim of the base's root manifest that is not a claim of the head's root manifest
                       with the same text (dropped, or its text changed), unless a roots record at the base binds that
                       retirement or that change of text (RL-2, below)
  root-id-returns      with --base: a head root claim whose id is no claim of the base's root manifest and which a roots
                       record of the form at the base retires; or a path under premises/roots/ at the base, at any
                       depth, that the head lacks or holds with another mode or object
  retired-id-returns   with --base: a head entry, claim or documentary, in any manifest, whose id is no claim of any
                       manifest of the base and which a retirement record of the form at the base retires; or a path
                       under premises/retired/ at the base, at any depth, that the head lacks or holds with another
                       mode or object
RL-1, the refinement node model (REFINE-LEDGER-001). PREMISES.json may be
assure-core.premise/v2: v1 plus a top-level `models` list of {"id" M-…, "statement", "status"}, reached only through
refined_by, never cited by a claim. A premise or model may also carry "refined_by" [ordered distinct ids] with "edge"
split | implies (together or not at all; a refined node is premised), "level" behaviour | module | kernel, "height",
"bottom" {"kind" certified_lean_model | external_pinned_artefact | declared_given, "given" {"sub_kind"
toolchain-release | by-ruling, "record_id"?} for declared_given only}, "statement_binding" {premise_id, theorem,
statement_sha256, reviewer_decision_id, "record_id"?}, "implication" {"record_id"} | {"certificate"} (on an
implies or a split edge), "gate" {tool, tool_sha256_at_base, row_id, plant_ids, control} and "refinement_target" (a
model id; a checked node names both). The status set is premised | checked | proved: proved
only through the certificate path above, never through a gate; checked only through the CI run's own gate report,
which RL-3 adds, so in this unit every checked node is refused checked-unbacked. A split's atoms partition when the
node's and its children's statements are `obligations-v1:` + compact JSON of sorted distinct ASCII atoms, each child's a
subset of the parent's and their union the parent's; a split holds when its atoms partition and its authority holds
(RL-2 below). A ledger without these keys reads exactly as before RL-1.
RL-2, records read from the base (REFINE-LEDGER-001). With --base BASE (an exact 40-hex
commit, a strict ancestor of TREE's HEAD; anything else, a shallow checkout lacking it included, is setup, never a
fallback), an authority record is read only as a blob of BASE (mode 100644 or 100755), never from the working tree or
the head, so a record added or changed after BASE is not read: premises/<kind>/<id>.json, id [A-Za-z0-9][A-Za-z0-9_.-]*,
with exactly these keys and non-empty text, its reviewed_head a commit at or under BASE:
  rulings       {id, premise_ids, ruling, director_word, deciding_lane, decision_record_id, reviewed_head}
  implications  {id, parent, children, edge, argument, reviewer_lane, decision_record_id, reviewed_head}
  bindings      {id, premise_id, theorem, statement_sha256, argument, reviewer_lane, decision_record_id, reviewed_head}
  roots         {id, claim_id, old_text_sha256, new_text_sha256, director_word, deciding_lane, decision_record_id,
                 reviewed_head}
A roots record is not named by any manifest or ledger entry: every entry directly under premises/roots/ at BASE is
listed (git ls-tree -z, no -r), and a record is read only from a blob of mode 100644 or 100755 named <id>.json. It is
of the form when it is one JSON object with no repeated key and exactly those keys, every value a string, its id the
file name less .json, old_text_sha256 64 lower-case hex, new_text_sha256 64 lower-case hex or exactly `retired`,
reviewed_head 40 lower-case hex, and claim_id, director_word, deciding_lane and decision_record_id each holding a
character that is not a blank. A claim has a base's text only when BASE's root manifest holds exactly one claim of its
id and its text is a string; the hashes are sha256 over a text encoded as UTF-8 (a text that will not encode matches
no record). A record binds a change of a root claim's text when it is of the form, its reviewed_head is a commit at or
under BASE, its claim_id is the claim's id, its old_text_sha256 the base's text's and its new_text_sha256 the head's
text's, and no other record of the form (whatever its reviewed_head) has that claim_id and old_text_sha256; it binds a
retirement the same way with new_text_sha256 `retired` and a head root manifest that lacks the claim. Where the head
has no root manifest at all, no record binds. The report lists each bound change in root_changes ({claim, record,
old_text_sha256, new_text_sha256}, sorted by claim and record) and each other file directly under premises/roots/ in
root_records_unbound ({file, reason}, sorted by file), with the first of these reasons that applies: not of the form
(any entry that is not a record of the form, a link or a sub-folder included, its bytes never read); the reviewed head
is not at or under the base; admits nothing: the workflow changed in the judged range; its change has landed (its
new_text_sha256 is the base's text's, or it is `retired` and BASE's root manifest has no claim of its claim_id); the
claim's text at the base is not the record's (a claim_id that names no claim with a base's text included); two records
for one claim and text; the claim is unchanged at the head; the head's text is not the record's. Without --base both
lists are empty. When either holds an entry other than `its change has landed`, a third line is printed after the two:
tree_check: root changes <n>, root records unbound <m>, m counting the unbound entries of any other reason.
A retirement record, the fifth kind, retires one claim of a manifest other than the root's. It is read as a roots
record is: every entry directly under premises/retired/ at BASE is listed (git ls-tree -z, no -r), and a record is read
only from a blob of mode 100644 or 100755 named <id>.json. It is of the form when it is one JSON object with no
repeated key and exactly the keys id, claim_id, manifest, old_text_sha256, premises, word and reviewed_head, every value
a string but premises, its id the file name less .json (matching the id pattern above), manifest the path of a manifest
the base's walk lists (as basis-dropped lists them) other than the root's requirements.json, old_text_sha256 64
lower-case hex, premises a list of distinct premise ids of 64 lower-case hex (an empty list where the claim carried
none), word holding a character that is not a blank, and reviewed_head 40 lower-case hex; claim_id is any string. A
record names no manifest entry and is named by none. A record binds a claim's leaving when it is of the form, its
reviewed_head is a commit at or under BASE, BASE's manifest at its manifest holds exactly one claim of its claim_id,
whose text is a string of that sha256 over its UTF-8 bytes and whose premises at BASE (none read as an empty list) are
the record's, in the same order, the head holds no entry of that id, claim or documentary, in any manifest, and no other
record of the form has that claim_id. What it lifts is the pair, the manifest and the id: basis-dropped is not raised
for that manifest's claim's absence from the head's claims, and stands for any other base claim of that id and for a
head claim of that id that carries neither basis, whatever the records. The report lists each bound retirement in
retirements ({claim, manifest, record, old_text_sha256, premises_leaving}, sorted by claim, manifest and record),
premises_leaving the record's premises that no claim of the head reaches through its children (the closure debt
takes), sorted; and each other file directly under premises/retired/ in retired_records_unbound ({file, reason},
sorted by file), with the first of these reasons that applies: not of the form (any entry that is not a record of the
form, a link or a sub-folder included, its bytes never read); the reviewed head is not at or under the base; admits
nothing: the workflow changed in the judged range; its change has landed (the base's manifest holds no claim of that
id); the claim's text or its premises at the base are not the record's (two claims of the id in that manifest, or a
text that is not a string, included); two records for one claim; an entry of that id, claim or documentary, is still
in a manifest of the head. Without --base both lists are empty. When either holds an entry other than `its change has
landed`, one line is printed after the gate's lines (after the third line above when both print):
tree_check: retirements <n>, retired records unbound <m>, m counting the unbound entries of any other reason.
A record binds by the ids it names and its own fields (a premise id is its content key; a model id is not, so every
model an implication names, parent or child, must carry its statement both at BASE and in PREMISES.json at the
record's reviewed_head, what its reviewer read; reviewed_head is provenance for a premise id, content evidence for a
model id): an implication when its parent is the
node, its edge the node's edge and its children the node's refined_by in order, each existing now; a binding when its
premise_id, theorem and statement_sha256 equal the node's statement_binding and proof and its decision_record_id the
binding's reviewer_decision_id (a proved premise: a model is never proved, so never bound); a ruling when its
premise_ids hold the node. A declared_given is a premise only: on a model it is refused whatever its sub-kind, before
any record is read. A toolchain-release given needs no record: the node is a premise pinned by kind file at one
of lean-toolchain, rust-toolchain.toml, ci/lean/TOOLCHAIN.json, its sha that file's sha256 at BASE, and its statement
exactly TOOLCHAIN_STATEMENT for that path. When .github/workflows/lean.yml (whose own line chooses the base) at HEAD is
not BASE's, by mode and object or by presence, no base evidence admits anything: every record
and toolchain case reads unresolved, and a roots record admits nothing (each of the form
whose reviewed_head is at or under BASE listed with that reason, and a retirement record the same); the entries under
premises/roots/ and premises/retired/ at BASE are still listed and read for root-id-returns and retired-id-returns,
which only refuse, and for nothing else. An implies edge resolves only through an
implication record: one that names a Lean certificate instead is refused (fail-closed) until a later unit binds the
certificate's theorem to the nodes through a base record, since a passing theorem is not by itself that implication.
A split edge lowers premise debt only when it is mechanical or a base record carries it. It is mechanical when the node
and every child are premises (an unknown child, or a model on either side, never is) whose artefact objects are equal,
and it names no implication: it reads nothing from the base, so it resolves without --base and with the workflow moved.
Any other split (a child on another artefact, a model on either side) names implication {record_id}, an implications
record that binds as for an implies edge: its parent the node, its children the node's refined_by in order, every model
it names unmoved as above, and its edge the node's edge, so an implies record never authorises a split nor a split
record an implies edge; with the workflow moved it reads unresolved. A named record_id that does not resolve
refuses even on a mechanical split (a named authority is never ignored), and implication {certificate} on a split
refuses as on an implies edge. The partition check runs on top of either authority: failing atoms are
split-not-partition, missing authority is split-unauthorised, and a split that fails both reports both.
Without --base no record or toolchain case resolves and each below is refused, as in RL-1.
Three ways of lowering premise debt still read nothing from the base: a claim moved from `premises` to its own
`certificate`, which then needs only that certificate to resolve, be complete and stay pinned; a manifest edit that
drops a premise id from a claim that keeps a basis, against which only the shape refusals stand (no-basis,
dangling-child, orphan), while with --base a dropped claim that carried a certificate or premises is refused
basis-dropped unless a retirement record at the base binds its leaving, and a dropped root claim root-claim-dropped
unless a roots record at the base binds its retirement; and a
premise set `proved` with no `bottom`, or with an `external_pinned_artefact` bottom (only certified_lean_model asks
for a bindings record, and the pinned-artefact check reads the artefact's kind alone), which any resolving complete
certificate discharges until a later rule asks it for its base bindings record. This gate does not close the first
two: whether such a change keeps what the claims say is for a reading of the change, never for this tool.
One form of the second way keeps the claim's id in the file: a claim moved out of a manifest's `claims` into its
`requirements` array is no longer a claim. Without --base nothing is read from the base for it and its premises
leave the debt unless another claim still reaches them; with --base the move is refused basis-dropped for a claim
that carried a certificate or premises, whatever the records: a retirement record binds only where the head holds no
entry of the id.
Further refusals, each [rule, premise or model id]:
  split-not-partition       a split whose atoms do not partition the parent's (or a statement not in that form)
  split-unauthorised        a split that is not mechanical and names no resolving base implications record of edge
                            split, or that names a record_id that does not resolve, or names a certificate
  implies-unauthorised      an implies edge whose implication names no resolving base record, or names a certificate
                            (refused whatever the certificate, until its binding unit)
  unknown-refinement-child  refined_by names no premise or model
  refinement-cycle          the node lies on a cycle of refined_by
  checked-unbacked          a checked node (no gate report is consumed before RL-3)
  binding-unreviewed        a proved certified_lean_model whose statement_binding names no resolving bindings record
  given-unresolved          a declared_given with no resolving ruling record (by-ruling) or not the base-pinned
                            toolchain file with the canonical statement (toolchain-release), or on a model: it stays
                            premise debt
  bottom-mismatch           a bottom with refined_by, or an external_pinned_artefact not pinned by file or git-tree
                            (bytes in the tree whose sha this tool re-checks)
  old-core-not-premised     a premise pinned to the old core's commits 343cd51a or 668d7a3e that is not plain premised
                            debt (status premised, no refined_by, bottom, gate, statement_binding or refinement_target)
  height-mismatch           a declared height that is not the computed one (a leaf 0; a parent 1 + its highest child)
Premise debt (distinct `premised` premises reachable through children, per node and in total) is reported, never
refused. With refinement, a premise counts as its undischarged leaves: an unrefined premised (or checked) node is its
own leaf; a refined node whose edge holds counts its children's leaves instead; a refined node that is refused, or
whose edge does not hold, counts itself. `assumption_debt` is the column a resolved given counts in instead (RL-2):
the distinct resolved givens reachable the same way; an unresolved given stays premise debt. `node_status`, `heights` and `levels` are reported for every premise and model. Each claim's status is reported too: `refused` when a refusal names the claim or a claim reachable through
its children; else `premised` when a premise reachable through it is `premised`, or is refused (its proof, id or
artefact); else `proved` (a claim on a certificate alone reads proved). Consumers count only `proved`, and only from a
run that exits 0.
Not established, the fourth status. A claim may carry `work` (a non-empty string, else setup), only with neither certificate nor
premises; requirements entries do not take the key (setup). A claim with neither and no `work` is refused no-basis, as
before. A fourth status, `not established`: a claim reads it when it carries `work` or a claim its children reach
does. The order is refused, not established, premised, proved, and a claim reads the worst of its own and everything
beneath it: a claim with a basis over a not-established child reads not established, and a claim with no basis never
reads premised or proved. A claim that carries `work` has no premise of its own, and debt and assumption debt are
computed as above: a node's figure is what its claims reach through their children. `status_counts` gives the number of claims in each
status; `not_established` lists each not-established claim with its own `work` (null for a claim that reads it from
beneath) and `from`, the claims carrying `work` that it reaches; no figure that says premised or proved counts a
not-established claim. A not-established claim does not turn the exit; reachability, cycles, dangling children,
duplicate ids and stale-manifest judge it as any claim. With --base, basis-dropped judges each claim whose id carries
a certificate or premises in a manifest of BASE (read as blobs of BASE, as the records are): it is refused when the
head's claim of that id carries neither, and when the head's claims hold no claim of that id (a removal, a rename, or
a move into a documentary `requirements` list), the refusal naming the base's id, unless a retirement record at BASE
binds the leaving of that manifest's claim (the pair, not the id alone). With --base, root-claim-dropped
judges each claim of the manifest at BASE's root (requirements.json, read as a blob of BASE): it is refused when the
head's root manifest holds no claim of its id, or when the head has no root manifest at all, with or without its
requirements.md, and, with its own reason, when the head's root claim of its id has another `text`, the two compared
as parsed strings; `work`, `children` and `root` stay free. A roots record at BASE that binds the head's change of that
text, or the claim's retirement (RL-2), lifts that one refusal; a head with no root manifest is refused whatever the
records. With --base, root-id-returns judges the head's root claims and the paths under BASE's premises/roots/, and
retired-id-returns every entry of the head's manifests and the paths under BASE's premises/retired/, both also when
the workflow moved. Without --base none of these is judged. The root's tie
(prose-mismatch) reads only the manifest at the tree's root (requirements.json beside requirements.md). Before any line
of that requirements.md is read, one test runs over the file's raw bytes: every byte of the file is the line feed
(0A) or a printable ASCII byte (20 to 7E), anywhere, a claim line and a heading included; each line that holds any
other byte is refused prose-mismatch, named requirements.md:<line>, the line counted by line feeds. The approved text
is written in printable ASCII, and this set of bytes grows only by a reviewed change. A file that is not valid UTF-8
is setup (exit 2, the decode named, no report), not a refusal. The lines are then read as follows, the
file split at line feeds only: a line `- LABEL: text` has a label of one capital letter and
digits, ending at the first colon followed by a space, and its text is the rest of the line to its end, compared with
the claim's text over the decoded UTF-8, byte for byte; a heading is one to six number signs, then a space, then the
rest of the line; every other non-empty line of that file is refused. Other manifests are not read this way.
Not established: that a parent's children together state the parent. Work that would establish it: a rule that judges
it; until then a parent that wants to read premised says so with a premise of its own.
Not established: that `work` text names real work. Work that would establish it: a reader's reading of each text; the
gate does not read it.
A claim with a basis of a manifest other than the root's leaves the tree under this gate only by a retirement record
read from the base: with --base, basis-dropped refuses its removal unless such a record at the base binds it, and a
record added in the judged range is not at the base, so the record and the removal take two landings. A claim keeps a
basis or leaves whole. What goes with the claim is judged by the standing rules on the head as it stands: a child left
with no parent is orphan, a parent that names a child the head lacks is dangling-child, a claim that names a ledger
row the head lacks is unknown-premise, and a premise no claim reaches leaves the debt; so a retirement lowers what is
owed only by the premises its record names, and the report lists which. A retired id stays retired: with --base,
retired-id-returns refuses a head entry, claim or documentary, in any manifest, whose id is no claim of the base and
which a retirement record of the form at the base retires, and refuses a head that lacks a path under premises/retired/
that the base holds, or holds it with another mode or object, so a retirement record is added and never changed or
removed.
Not established: that a claim retired by a record was right to retire. The gate reads that a record of the form binds.
Work that would establish it: the reading of the record's own change, and the line that change lands on.
Not established: that the sentence in a retirement record's word is anyone's word; it is text the gate holds to be
non-blank and nothing more. Work that would establish it: the reading of the change that adds the record.
Not established: that a claim with a basis can be renamed under this gate; it cannot: a rename is a retirement and a new
claim, and the new claim's basis is judged as any claim's. Work that would establish it: a unit that must rename one
brings the ruled change to this rule with it.
A root claim's text is changed, or the claim removed, under this gate only by a record read from the base: with
--base, root-claim-dropped refuses a head whose root claim has another text than the base's, or whose root manifest
lacks a claim of the base's, unless a roots record at the base binds that change or that retirement, and refuses a head
with no root manifest whatever the records; without a binding record both refusals keep their reasons. A record added in
the judged range is not at the base, so the record and the change take two landings.
A retired id stays retired: with --base, root-id-returns refuses a head root claim whose id is no claim of the base's
root manifest and which a roots record of the form at the base retires, and refuses a head that lacks a path under
premises/roots/ that the base holds, or holds it with another mode or object, so a roots record is added and never
changed or removed. A record that retires a claim the base and the head both still hold refuses nothing: it permits
and does not oblige.
Not established: that the words in a roots record's director_word are the owner's; they are typed text in a record.
Work that would establish it: the two reads of the change that adds the record, and the owner's own line at the head
of the change that uses it.
Not established: that a root claim's new text is the text the owner approved, beyond its hash. Work that would
establish it: the two reads of the change that adds the record, and the owner's own line at the head of the change that
uses it.
Not established: that a change to the text of a claim of a manifest other than the root's is held at all; the roots
records are the root manifest's alone, and a retirement record retires such a claim whole and never admits a change of
its text. Work that would establish it: a rule that judges a change to the text of such a claim.
Not established: when .github/workflows/lean.yml, the workflow whose own line chooses the base, changes in the judged
range, that the base basis-dropped, root-claim-dropped, root-id-returns and retired-id-returns read is the true one; a
record above then admits nothing (a roots record and a retirement record included, so every change of a root claim's
text and every retirement is refused as without one), but these four rules still read the base they are given. Work that would establish it: the read of that
workflow change.
Not established: that a heading of the root's requirements.md says nothing that should be a claim. A heading's text is
free beyond the byte test: a sentence written as a heading has no claim, and the tie compares its text with nothing.
Work that would establish it: a reader's reading of each heading.
Not established: that the order of the root file's lines and its headings are the approved ones; under --base a
claim's label and text change only by a roots record at the base, its place freely. Work that would establish it: a
reader's read of the file's diff.
Not established: that no node leaves the tree by exclusion. A node can leave over two changes: one change adds its
directory to an excluded root of the boundary manifest (ci/boundary/BOUNDARY.json, oracle_public_roots or
lean_fixture_roots); from the next change on, this gate reads that manifest from the base's gate copy, so the head and
the base are both walked without the node and neither basis-dropped nor root-claim-dropped sees it go. The boundary
gate refuses the first change (its manifest differs from the pinned gate's), and that refusal is the one place the
departure is seen; a person admits it. Work that would establish it: that person's read of every change to the
excluded roots.

Claims tables. A claims table is an entry whose name begins CLAIMS-TABLE and ends .json,
at any depth of TREE, found by the walk that finds the manifests and under its exclusions (.git/, ci/spec/ and the
boundary manifest's two roots); a table under any other name is not read. Every line of a table whose `theorem` is not
null names a file, a theorem and a statement digest that this run's REPORT holds as passed, with axioms within ALLOWED;
otherwise the gate refuses. The theorem is held to REPORT alone: it is the three keys {"file", "name",
"statement_sha256"}, read as a certificate's file, theorem and statement_sha256, and no signer, toolchain or pin is
asked of it (certificate_verdict with bare set; certificate-incomplete never names a table line). It is held whatever
the line's `unproved` or `answer_kind` hold. Refusals, each [rule, <table path>:lines[<i>]], i counted from 0, with the
certificate's own words: unknown-certificate where REPORT has no `pass` entry for the file (the first entry for a file
is the one read) or the name is no key of its `axioms`, or the axioms are outside ALLOWED; certificate-changed where
the entry carries no statement for the name, or one that is not the line's statement_sha256. The place holds a colon,
so it is the id of no claim or premise, and no status or debt moves with it. Setup (exit 2), the first fault met,
the tables read after the ledger: an entry that is a link or no regular file; bytes that are not UTF-8 JSON or that
repeat a key; a document that is no object with a `lines` list; an item of `lines` that is no object or has no
`theorem` member; a theorem that is neither null nor an object of exactly the three keys; or one off the certificate's
form by the shape check certificates take (check_certificate_shape: a relative file that ends in .lean with no `..`
part, a non-empty name, a digest of 64 lowercase hex), which is stricter than the kernel's form in asking for .lean.
The report carries table_theorems {tables, lines, named}; where a table stands, one line is printed after the other
counts: tree_check: claims tables <n>, lines <m>, theorems named <k>.
After it, for each refused table line in the report's order, one line: tree_check: table line refused <rule> <place>.
Not established: that the theorem's statement says what the line's requirement says; the digest binds a name to an
elaborated type and to no sentence of the table. Work that would establish it: a reader's reading of each line.
Not established: that the theorem's hypotheses hold of the run the claim is served for. Work that would establish it:
a check of those hypotheses, or the line's unproved naming each one.
Not established: the tie from the Lean model to the Rust that served the answer, or that a printed rule-set term is the
rule file the answer was read by. Work that would establish it: a refinement from the model to that code.
Not established: that the table the product serves is the tree's table; the kernel reads whatever table it is given,
and a customer's own table is outside every gate of this tree. Work that would establish it: a tie from a served
answer to the table's bytes.
Not established: a table under another name, under an excluded root, or added after the judged head. Work that would
establish it: a walk by content, not name, and the next run.
Not established: that the theorem file's bytes are the bytes someone read; a table theorem carries no pin and no
signer. Work that would establish it: a certificate beside the line, held as the claims' are.
Not established: that the Lean report is right; its cache, word rules and axiom list are lean_check's, with its own
limits. Work that would establish it: lean_check's own rows.
Not established: that `unproved` is complete where a theorem is named, or that a basis of theorem is earned by an empty
`unproved`; that stays the kernel's rule and the readers' read. Work that would establish it: a rule over the pair.
Not established: anything on a run whose base tool is older than this rule; such a run judges by the older tool.
Work that would establish it: nothing here; from the first run whose base holds this rule, it holds.
Known gap, two copies of four tests, held equal by nothing: supersession_holds in ci/tools/spec_run.py repeats the
four tests of certificate_verdict (resolves, axioms, statement present, statement equal) for SUPERSEDED entries, and
no gate holds the two equal. Work that would close it: one function both call, or a gate that holds them equal.

Exit 0: no refusal. 1: a refusal. 2: setup (nothing judged, no report): malformed JSON, a schema other than the two
above, an unknown or missing key, an id or premise id off its pattern, a symlinked manifest or requirements.md, a
manifest without its requirements.md, a missing or malformed REPORT or ALLOWED, a JSON object with a repeated key in
any of them, PREMISES.json malformed or absent while any claim names a premise, a symlink on a path the tool reads, or
any other fault in reading its inputs (never exit 1, which is a refusal). On a premise entry, limit_items off the form
given above (its shape, the text of a part, two equal items), or on an entry that may not carry it, is setup too; so
is the key on a claim of TREE's manifests, and on a model or at the top level of TREE's PREMISES.json. Where the file
reads as JSON and the tool reaches such a breach before another fault, it says so in words of the key's own, none of
which prints a part raw (the first character outside U+0020 to U+007E is named by its code point). A fault read earlier
speaks first: the tool reads the manifests before the ledger, a file's own JSON before anything in it (so a character
U+0000 to U+001F written raw inside a text, bytes that are not UTF-8 and a key written twice, the repeated key above,
are that reading's lines) and, on a premise entry, every older shape rule before the key. On a claim, on a model and at
the ledger's top level the key speaks before that place's closed key set. Anywhere else the key has no words of its own
and is whatever an unknown key is there: at the top level of a manifest of TREE and on a requirement of one it is
setup, by their closed key sets. LEDGER-LIMIT-ITEMS-1 adds no refusal.
SHARED-LIMIT-TEXT-1 adds none either: on a premise entry a pointer off its form (its value not 64 lowercase hex) or
equal to another item of the entry, premises/SHARED-LIMITS.json off the form above (a link on its path, not a regular
file, not JSON, a key written twice, a schema, key, list, id, text, content key or order off form, more than 64
items), a pointer that names no item of the file or names one while the file is absent, and an item no pointer names,
are setup, each in words of its own that print no part raw. The file is read after the whole ledger (every older
rule on every entry and model speaks first), and an item whose key set is not exactly {"shared"} is held as a two-part
item is, with today's messages in today's order."""
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

GATE = Path(__file__).resolve().parents[2]
MANIFEST_SCHEMA = "assure-core.req.manifest/v1"
PREMISE_SCHEMA = "assure-core.premise/v1"
PREMISE_SCHEMA_V2 = "assure-core.premise/v2"   # v1 plus a top-level `models` list (RL-1)
REPORT_SCHEMA = "assure-core.tree-check/v1"
CLAIM_ID = re.compile(r"[a-z0-9][a-z0-9-]*(/[a-z0-9][a-z0-9-]*)*")
ALIAS = re.compile(r"P-[A-Z0-9]+(-[A-Z0-9]+)*")
HEX64 = re.compile(r"[0-9a-f]{64}")
HEX40 = re.compile(r"[0-9a-f]{40}")
ARTEFACT_KINDS = ("git-tree", "file", "commit", "external")
SKIP = (".git/", "ci/spec/")
RULES = ("duplicate-id", "stale-manifest", "no-basis", "unknown-premise", "premise-id-mismatch", "premise-artefact-changed",
         "unknown-certificate", "certificate-incomplete", "certificate-changed", "statement-vacuous",
         "statement-unbound", "dangling-child", "cycle", "orphan",
         "split-not-partition", "split-unauthorised", "implies-unauthorised", "unknown-refinement-child",
         "refinement-cycle", "checked-unbacked", "binding-unreviewed", "given-unresolved", "bottom-mismatch",
         "old-core-not-premised", "height-mismatch")
RULES += ("prose-mismatch", "basis-dropped", "root-claim-dropped", "root-id-returns", "retired-id-returns")
PROSE_LINE = re.compile(r"- ([A-Z][0-9]+): (.*)")   # a line of the root's requirements.md that is a claim's
HEADING = re.compile(r"#{1,6} .*")   # the root's requirements.md: the one other kind of non-empty line it may hold
# the root's requirements.md, on its raw bytes: any byte but the line feed (0A) and the printable ASCII bytes 20 to 7E
NOT_PRINTABLE = re.compile(rb"[^\x0a\x20-\x7e]")
NOT_ESTABLISHED = "not established"
MODEL_ID = re.compile(r"M-[A-Z0-9]+(-[A-Z0-9]+)*")
STATUSES = ("premised", "checked", "proved")
EDGES = ("split", "implies")
LEVELS = ("behaviour", "module", "kernel")
BOTTOMS = ("certified_lean_model", "external_pinned_artefact", "declared_given")
GIVEN_KINDS = ("toolchain-release", "by-ruling")
OBLIGATIONS = "obligations-v1:"
# historical reference commit pins:
# admitted only as premised debt
OLD_CORE_COMMITS = frozenset({"343cd51a700ea3a00f4b4943435cfcebc5bb1001", "668d7a3e3b6b06436abfd831dba606ce0061f5c2"})
REFINE_KEYS = {"refined_by", "edge", "level", "height", "bottom", "statement_binding", "gate", "refinement_target",
               "implication"}
# LEDGER-LIMIT-ITEMS-1: what a premise does not establish, held in its own entry: each item a plain "not established"
# and the work that would establish it. A premise entry's key alone (never in REFINE_KEYS, which a model shares)
LIMIT_KEY = "limit_items"
# a premise entry's key alone: the Lean statement its proof must prove, {name, statement_sha256}
LEAN_STATEMENT_KEY = "lean_statement"
UNCHECKED_BINDING = "proved (statement binding unchecked)"
LIMIT_PARTS = ("not_established", "work")
# SHARED-LIMIT-TEXT-1: a limit item's second form, the pointer (exactly the one key SHARED_KEY, whose value is a shared
# item's id), and the ledger's shared limit file: its path, its schema text, its keys, an item's keys and the most
# items it may list (the claims word holds a print to the same figure, PRINT_SHARED_MAX)
SHARED_KEY = "shared"
SHARED_LIMITS = "premises/SHARED-LIMITS.json"
SHARED_SCHEMA = "assure-core.premise-shared-limits/v1"
SHARED_FILE_KEYS = ("schema", "items")
SHARED_ITEM_KEYS = ("id",) + LIMIT_PARTS
# SHARED-LIMIT-BINDING-1: an item's optional binding members, in the ledger's file alone: the span every naming row's
# statement holds once, the edits that turn it into the item's not_established, and the texts the item retired
SHARED_FOUND, SHARED_EDITS, SHARED_RETIRED = "found", "edits", "retired"
SHARED_BINDING_KEYS = (SHARED_FOUND, SHARED_EDITS, SHARED_RETIRED)
EDIT_KEYS = ("old", "new")
SHARED_MAX = 64
# RL-2: the repository's own toolchain files a toolchain-release given may pin, and
# the one statement such a given may make: the release behaves as its own documentation states, nothing more
TOOLCHAIN_PATHS = ("lean-toolchain", "rust-toolchain.toml", "ci/lean/TOOLCHAIN.json")
WORKFLOW = ".github/workflows/lean.yml"   # the workflow whose own line chooses --base
TOOLCHAIN_STATEMENT = "The toolchain release that {path} pins at this sha behaves as that release's own documentation states."
RECORD_ID = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.-]*")
RECORD_KEYS = {
    "rulings": {"id", "premise_ids", "ruling", "director_word", "deciding_lane", "decision_record_id", "reviewed_head"},
    "implications": {"id", "parent", "children", "edge", "argument", "reviewer_lane", "decision_record_id",
                     "reviewed_head"},
    "bindings": {"id", "premise_id", "theorem", "statement_sha256", "argument", "reviewer_lane", "decision_record_id",
                 "reviewed_head"},
    "roots": {"id", "claim_id", "old_text_sha256", "new_text_sha256", "director_word", "deciding_lane",
              "decision_record_id", "reviewed_head"},
}
# the fourth kind: a record that admits one change of a root claim's text, or its retirement, read from the base's
# premises/roots/ alone (listed directly there, never at depth); RETIRED stands for a new text in a retirement
ROOTS = "premises/roots"
RETIRED = "retired"
# why a file directly under the base's premises/roots/ bound nothing, in this order: a file reads the first that applies
ROOT_UNBOUND = ("not of the form", "the reviewed head is not at or under the base",
                "admits nothing: the workflow changed in the judged range", "its change has landed",
                "the claim's text at the base is not the record's", "two records for one claim and text",
                "the claim is unchanged at the head", "the head's text is not the record's")
LANDED = ROOT_UNBOUND[3]   # not counted in the printed line
# the fifth kind: a record that retires one claim of a manifest other than the root's, read from the base's
# premises/retired/ alone (listed directly there, never at depth), with exactly these keys
RETIREMENTS = "premises/retired"
RETIREMENT_KEYS = {"id", "claim_id", "manifest", "old_text_sha256", "premises", "word", "reviewed_head"}
# why a file directly under the base's premises/retired/ bound nothing, in this order: a file reads the first that applies
RETIRED_UNBOUND = ("not of the form", "the reviewed head is not at or under the base",
                   "admits nothing: the workflow changed in the judged range", "its change has landed",
                   "the claim's text or its premises at the base are not the record's", "two records for one claim",
                   "an entry of that id, claim or documentary, is still in a manifest of the head")
RETIRED_LANDED = RETIRED_UNBOUND[3]   # not counted in the printed line


def content_key(pin: str, statement: str) -> str:
    """A premise's id: sha256 over the canonical JSON of {pin, statement} (two string fields in an object: injective)."""
    doc = {"pin": pin, "statement": statement}
    return hashlib.sha256(json.dumps(doc, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
                          ).hexdigest()


class SetupError(Exception):
    pass


def real_path_under(root: Path, rel: str) -> Path:
    """root/rel, refusing an absolute path, a .. segment, or a symlink at any segment."""
    if rel.startswith("/") or ".." in rel.split("/"):
        raise SetupError(f"{rel}: not a path inside the tree")
    cur = root
    for part in rel.split("/"):
        cur = cur / part
        if os.path.islink(cur):
            raise SetupError(f"{rel}: a symlink on the path is refused")
    return cur


def no_repeats(pairs):
    """A JSON object's members, refusing a repeated key (json's default keeps the last one silently)."""
    out = {}
    for k, v in pairs:
        if k in out:
            raise SetupError(f"a repeated key {k!r}")
        out[k] = v
    return out


def load(p: Path, what: str):
    try:
        return json.loads(p.read_text(encoding="utf-8"), object_pairs_hook=no_repeats)
    except SetupError as e:
        raise SetupError(f"{what}: {e}")
    except (OSError, ValueError, RecursionError) as e:
        raise SetupError(f"{what}: {e}")


def exact_keys(obj, required: set, optional: set, what: str):
    if not isinstance(obj, dict):
        raise SetupError(f"{what}: not an object")
    keys = set(obj)
    if not required <= keys or keys - required - optional:
        raise SetupError(f"{what}: keys {sorted(keys)}; required {sorted(required)}, optional {sorted(optional)}")


def no_limit_items(obj, where: str, what: str):
    """LEDGER-LIMIT-ITEMS-1: only a premise entry carries limit_items. On a model, on a claim and at the ledger's top
    level (the three places this is called from) it says so in words of its own, before the closed key set's message
    would (setup, exit 2, either way)."""
    if isinstance(obj, dict) and LIMIT_KEY in obj:
        raise SetupError(f"{what}: a limit item stands on a premise entry, never {where}")


def limit_part_fault(part):
    """LEDGER-LIMIT-ITEMS-1: None when a part of a limit item is admitted, else the words for its breach. Admitted is
    text whose every character is printable ASCII (U+0020 to U+007E), at least one of them not a space; nothing else
    is. The first character outside that range is named by its code point; no character of a part is printed (the
    reason is in the comment at ascii() in check_limit_items)."""
    if not isinstance(part, str):
        return "is not text"
    if all(" " <= c <= "~" for c in part) and any(c != " " for c in part):
        return None
    outside = [c for c in part if not " " <= c <= "~"]
    if outside:
        return f"holds U+{ord(outside[0]):04X}; a part is written in printable ASCII (U+0020 to U+007E)"
    return "is empty or all spaces"


def check_certificate_shape(c, what: str):
    """The keys that locate and bind a certificate; signer, toolchain and pin may be absent or malformed here (that is
    the certificate-incomplete refusal), but no other key may be present."""
    exact_keys(c, {"file", "theorem", "statement_sha256"}, {"signer", "toolchain", "pin"}, what)
    if not (isinstance(c["file"], str) and c["file"].endswith(".lean") and not c["file"].startswith("/")
            and ".." not in c["file"].split("/")):
        raise SetupError(f"{what}: file {c['file']!r}")
    if not (isinstance(c["theorem"], str) and c["theorem"]):
        raise SetupError(f"{what}: theorem {c['theorem']!r}")
    if not (isinstance(c["statement_sha256"], str) and HEX64.fullmatch(c["statement_sha256"])):
        raise SetupError(f"{what}: statement_sha256 is not 64 lowercase hex")


def excluded_roots():
    m = load(GATE / "ci" / "boundary" / "BOUNDARY.json", "the gate's BOUNDARY.json")
    roots = list(SKIP)
    for key in ("oracle_public_roots", "lean_fixture_roots"):
        roots += [r if r.endswith("/") else r + "/" for r in (m.get(key) or [])]
    return tuple(roots)


def find_manifests(tree: Path):
    """Sorted repo-relative paths of every requirements.json that is a node (symlinked directories are not walked)."""
    skip = excluded_roots()
    out = []
    for d, dirs, files in os.walk(tree, followlinks=False):
        rel = Path(d).relative_to(tree).as_posix()
        rel = "" if rel == "." else rel + "/"
        dirs[:] = sorted(x for x in dirs if not (rel + x + "/").startswith(skip))
        if "requirements.json" in files:
            out.append(rel + "requirements.json")
    return sorted(out)


def find_tables(tree: Path):
    """Sorted repo-relative paths of every claims table: an entry named CLAIMS-TABLE*.json, walked as find_manifests
    walks (the same exclusions; symlinked directories not walked; an entry that is a directory or a link is listed, so
    read_tables refuses it as setup)."""
    skip = excluded_roots()
    out = []
    for d, dirs, files in os.walk(tree, followlinks=False):
        rel = Path(d).relative_to(tree).as_posix()
        rel = "" if rel == "." else rel + "/"
        dirs[:] = sorted(x for x in dirs if not (rel + x + "/").startswith(skip))
        out += [rel + x for x in files + dirs if x.startswith("CLAIMS-TABLE") and x.endswith(".json")]
    return sorted(out)


def read_tables(tree: Path):
    """[(table path, line index, theorem dict)] for every line of a claims table whose theorem is not null, the theorem
    in a certificate's keys; and the counts. A fault of a table or of a line's theorem is setup."""
    named, paths, lines = [], find_tables(tree), 0
    for rel in paths:
        p = tree / rel
        if p.is_symlink() or not p.is_file():
            raise SetupError(f"{rel}: a symlinked claims table, or no regular file")
        doc = load(p, rel)
        if not isinstance(doc, dict) or not isinstance(doc.get("lines"), list):
            raise SetupError(f"{rel}: lines is not a list")
        alternatives = doc.get("alternative_lines", [])
        if not isinstance(alternatives, list):
            raise SetupError(f"{rel}: alternative_lines is not a list")
        placed = ((f"{group}[{i}]", line) for group in ("lines", "alternative_lines")
                  for i, line in enumerate(doc.get(group, [])))
        for place, line in placed:
            what = f"{rel} {place}"
            if not isinstance(line, dict):
                raise SetupError(f"{what}: not an object")
            if "theorem" not in line:
                raise SetupError(f"{what}: no theorem member")
            lines += 1
            t = line["theorem"]
            if t is None:
                continue
            exact_keys(t, {"file", "name", "statement_sha256"}, set(), what + " theorem")
            cert = {"file": t["file"], "theorem": t["name"], "statement_sha256": t["statement_sha256"]}
            check_certificate_shape(cert, what + " theorem")
            named.append((rel, place, cert))
    return named, {"tables": paths, "lines": lines, "named": len(named)}


def read_tree(tree: Path):
    """(manifests {path: doc}, claims {id: (node, claim)}, duplicates, stale ids)."""
    manifests, claims, dups, stale = {}, {}, set(), set()
    seen = set()
    for mp in find_manifests(tree):
        jf, md = tree / mp, tree / mp.replace("requirements.json", "requirements.md")
        if jf.is_symlink() or md.is_symlink():
            raise SetupError(f"{mp}: a symlinked manifest or requirements.md")
        if not md.is_file():
            raise SetupError(f"{mp}: no requirements.md beside it")
        doc = load(jf, mp)
        exact_keys(doc, {"schema", "source_sha256", "claims"}, {"requirements"}, mp)
        if doc["schema"] != MANIFEST_SCHEMA:
            raise SetupError(f"{mp}: schema {doc['schema']!r}")
        if not (isinstance(doc["source_sha256"], str) and HEX64.fullmatch(doc["source_sha256"])):
            raise SetupError(f"{mp}: source_sha256 is not 64 lowercase hex")
        if not isinstance(doc["claims"], list):
            raise SetupError(f"{mp}: claims is not a list")
        if not isinstance(doc.get("requirements", []), list):
            raise SetupError(f"{mp}: requirements is not a list")
        node = mp[: -len("requirements.json")].rstrip("/")
        fresh = hashlib.sha256(md.read_bytes()).hexdigest() == doc["source_sha256"]
        entries = ((kind, i, c) for kind in ("claims", "requirements")
                   for i, c in enumerate(doc.get(kind, [])))
        for kind, i, c in entries:
            what = f"{mp} {kind}[{i}]"
            if kind == "claims":
                no_limit_items(c, "on a claim", what)
            optional = {"certificate", "premises"} | ({"root", "work"} if kind == "claims" else set())
            exact_keys(c, {"id", "text", "children"}, optional, what)
            cid = c["id"]
            if not (isinstance(cid, str) and CLAIM_ID.fullmatch(cid)) or (node and not cid.startswith(node + "/")):
                raise SetupError(f"{what}: id {cid!r} (pattern, and it starts with its node {node!r})")
            if not (isinstance(c["text"], str) and c["text"].strip()):
                raise SetupError(f"{what}: text is empty")
            ch = c["children"]
            if not (isinstance(ch, list) and all(isinstance(x, str) for x in ch) and len(set(ch)) == len(ch)):
                raise SetupError(f"{what}: children is not a list of distinct ids")
            if "root" in c and not isinstance(c["root"], bool):
                raise SetupError(f"{what}: root is not a boolean")
            if "work" in c and not (isinstance(c["work"], str) and c["work"].strip()):
                raise SetupError(f"{what}: work is not a non-empty string")
            if "certificate" in c:
                check_certificate_shape(c["certificate"], what + " certificate")
            if "premises" in c:
                ps = c["premises"]
                if not (isinstance(ps, list) and ps and all(isinstance(x, str) and HEX64.fullmatch(x) for x in ps)
                        and len(set(ps)) == len(ps)):
                    raise SetupError(f"{what}: premises is not a non-empty list of distinct premise ids")
            if cid in seen:
                dups.add(cid)
            seen.add(cid)
            if kind == "claims" and cid not in claims:
                claims[cid] = (node, c)
            if not fresh:
                stale.add(cid)
        manifests[mp] = doc
    return manifests, claims, dups, stale


def read_requirements(manifests: dict):
    """[(id, node, entry)] for every entry of every manifest's requirements list, in manifest order (shapes already
    checked by read_tree); a repeated id appears once per entry."""
    return [(c["id"], mp[: -len("requirements.json")].rstrip("/"), c)
            for mp, doc in manifests.items() for c in doc.get("requirements", [])]


def check_refine_shape(e, what: str, model: bool):
    """RL-1: the optional refinement keys of a premise or model. Malformed is setup (exit 2), never a refusal."""
    if ("refined_by" in e) != ("edge" in e):
        raise SetupError(f"{what}: refined_by and edge come together")
    if "refined_by" in e:
        rb = e["refined_by"]
        if not (isinstance(rb, list) and rb and all(isinstance(x, str) and x for x in rb) and len(set(rb)) == len(rb)):
            raise SetupError(f"{what}: refined_by is not a non-empty list of distinct ids")
        if e["edge"] not in EDGES:
            raise SetupError(f"{what}: edge {e['edge']!r}")
        if e["status"] != "premised":
            raise SetupError(f"{what}: a refined node is premised (its children carry the evidence)")
    if "level" in e and e["level"] not in LEVELS:
        raise SetupError(f"{what}: level {e['level']!r}")
    if "height" in e and (type(e["height"]) is not int or e["height"] < 0):
        raise SetupError(f"{what}: height is not a non-negative integer")
    if "bottom" in e:
        b = e["bottom"]
        exact_keys(b, {"kind"}, {"given"}, what + " bottom")
        if b["kind"] not in BOTTOMS or ("given" in b) != (b["kind"] == "declared_given"):
            raise SetupError(f"{what}: bottom kind {b['kind']!r} (given only, and always, for declared_given)")
        if "given" in b:
            exact_keys(b["given"], {"sub_kind"}, {"record_id"}, what + " bottom given")
            if b["given"]["sub_kind"] not in GIVEN_KINDS:
                raise SetupError(f"{what}: given sub_kind {b['given']['sub_kind']!r}")
            if "record_id" in b["given"] and not (isinstance(b["given"]["record_id"], str)
                                                  and RECORD_ID.fullmatch(b["given"]["record_id"])):
                raise SetupError(f"{what}: given record_id {b['given']['record_id']!r}")
    if "statement_binding" in e:
        s = e["statement_binding"]
        exact_keys(s, {"premise_id", "theorem", "statement_sha256", "reviewer_decision_id"}, {"record_id"},
                   what + " statement_binding")
        if not all(isinstance(s[k], str) and s[k] for k in s) or not HEX64.fullmatch(s["statement_sha256"]):
            raise SetupError(f"{what}: statement_binding fields")
    if "implication" in e:   # RL-2: what a refined edge names as its authority (implies, or a split that is not
        # mechanical): a base record, or a Lean certificate, which either edge refuses until its binding unit
        if e.get("edge") not in EDGES:
            raise SetupError(f"{what}: an implication belongs to an implies or a split edge")
        imp = e["implication"]
        if not (isinstance(imp, dict) and len(imp) == 1 and set(imp) <= {"record_id", "certificate"}):
            raise SetupError(f"{what}: implication is {{record_id}} or {{certificate}}")
        if "record_id" in imp and not (isinstance(imp["record_id"], str) and RECORD_ID.fullmatch(imp["record_id"])):
            raise SetupError(f"{what}: implication record_id {imp['record_id']!r}")
        if "certificate" in imp:
            check_certificate_shape(imp["certificate"], what + " implication certificate")
    if "gate" in e:
        g = e["gate"]
        exact_keys(g, {"tool", "tool_sha256_at_base", "row_id", "plant_ids", "control"}, set(), what + " gate")
        if not (isinstance(g["tool"], str) and g["tool"] and isinstance(g["tool_sha256_at_base"], str)
                and HEX64.fullmatch(g["tool_sha256_at_base"]) and isinstance(g["row_id"], str)
                and isinstance(g["control"], str) and g["control"].strip() and isinstance(g["plant_ids"], list)
                and g["plant_ids"] and all(isinstance(x, str) and x.strip() for x in g["plant_ids"])
                and len(set(g["plant_ids"])) == len(g["plant_ids"])):
            raise SetupError(f"{what}: gate fields")
    if "refinement_target" in e and not (isinstance(e["refinement_target"], str)
                                         and MODEL_ID.fullmatch(e["refinement_target"])):
        raise SetupError(f"{what}: refinement_target is not a model id")
    if e["status"] == "checked" and ("gate" not in e or "refinement_target" not in e):
        raise SetupError(f"{what}: a checked node names its gate and refinement_target")
    if model and e["status"] == "proved":
        raise SetupError(f"{what}: a model carries no proof, so it is not proved")


def check_limit_items(e, what: str):
    """LEDGER-LIMIT-ITEMS-1: the optional limit_items of a premise entry. Malformed, repeated or misplaced is setup
    (exit 2), never a refusal: no rule is added to RULES, and a limit item moves no debt, status or id. Each part is
    text that limit_part_fault admits, and no two items of the entry are equal in both texts (compared character for
    character, with no folding). Only this check reads the key's value (no_limit_items looks only at whether the key
    is there), and none of its messages prints a part raw, or a key an item carries beyond its two parts otherwise
    than through ascii()."""
    if LIMIT_KEY not in e:
        return
    if e["status"] != "premised":
        raise SetupError(f"{what}: a limit item stands on a premised entry, and this one is {e['status']}")
    if "alias" not in e:
        raise SetupError(f"{what}: a limit item stands on an entry with an alias, and this one has none")
    if "refined_by" in e:
        raise SetupError(f"{what}: a limit item stands on an entry with no refined_by")
    items = e[LIMIT_KEY]
    if not isinstance(items, list):
        raise SetupError(f"{what}: {LIMIT_KEY} is not a list of limit items")
    if not items:
        raise SetupError(f"{what}: {LIMIT_KEY} lists no limit item")
    first = {}   # (not_established, work) -> the index of the first item with those two texts
    pointed = {}   # SHARED-LIMIT-TEXT-1: a pointer's id -> the index of the first pointer naming it
    for j, item in enumerate(items):
        w = f"{what} {LIMIT_KEY}[{j}]"
        if not isinstance(item, dict):
            raise SetupError(f"{w}: the limit item is not an object")
        if set(item) == {SHARED_KEY}:   # the pointer; read_shared_limits holds that it names an item of the file
            sid = item[SHARED_KEY]
            if not (isinstance(sid, str) and HEX64.fullmatch(sid)):
                raise SetupError(f"{w}: the pointer's {SHARED_KEY} is not a shared item's id (64 lowercase hex)")
            if sid in pointed:
                raise SetupError(f"{w}: the pointer names the shared item {LIMIT_KEY}[{pointed[sid]}] names; no two "
                                 "items of one entry are equal")
            pointed[sid] = j
            continue
        for k in LIMIT_PARTS:
            if k not in item:
                raise SetupError(f"{w}: the limit item has no {k}")
        extra = sorted(set(item) - set(LIMIT_PARTS))
        if extra:   # ascii(): a key stdout cannot carry would stop the handler's print and end the run exit 1, not 2
            raise SetupError(f"{w}: the limit item has a key beyond its two parts: {ascii(extra)}")
        for k in LIMIT_PARTS:
            fault = limit_part_fault(item[k])
            if fault:
                raise SetupError(f"{w}: the limit item's {k} {fault}")
        texts = tuple(item[k] for k in LIMIT_PARTS)
        if texts in first:
            raise SetupError(f"{w}: the limit item's two texts are those of {LIMIT_KEY}[{first[texts]}]; no two items "
                             "of one entry are equal")
        first[texts] = j


def read_premises(tree: Path, needed: bool):
    """{premise id: entry}, as before RL-1 (premise_closure reads the ledger through this)."""
    return read_ledger(tree, needed)[0]


def read_ledger(tree: Path, needed: bool):
    """({premise id: entry}, {model id: entry}). v1 is today's ledger; v2 adds `models` (RL-1)."""
    p = real_path_under(tree, "premises/PREMISES.json")   # no symlink at any segment, the directory included
    if not p.is_file():
        if needed:
            raise SetupError("premises/PREMISES.json is absent while a claim names a premise")
        read_shared_limits(tree, {})   # with no ledger, a shared limit file names nothing: each item an orphan
        return {}, {}
    doc = load(p, "premises/PREMISES.json")
    if not isinstance(doc, dict) or doc.get("schema") not in (PREMISE_SCHEMA, PREMISE_SCHEMA_V2):
        raise SetupError("premises/PREMISES.json: schema")
    v2 = doc["schema"] == PREMISE_SCHEMA_V2
    no_limit_items(doc, "at the ledger's top level", "premises/PREMISES.json")
    exact_keys(doc, {"schema", "premises"} | ({"models"} if v2 else set()), set(), "premises/PREMISES.json")
    if not isinstance(doc["premises"], list) or (v2 and not isinstance(doc["models"], list)):
        raise SetupError("premises/PREMISES.json: premises (and models) lists")
    out, aliases = {}, set()
    for i, e in enumerate(doc["premises"]):
        what = f"premises/PREMISES.json premises[{i}]"
        exact_keys(e, {"id", "artefact", "statement", "scope", "source", "status", "proof"},
                   {"alias", LIMIT_KEY, LEAN_STATEMENT_KEY} | REFINE_KEYS, what)
        if not (isinstance(e["id"], str) and HEX64.fullmatch(e["id"])) or e["id"] in out:
            raise SetupError(f"{what}: id {e['id']!r} (64 lowercase hex, unique)")
        if "alias" in e:
            if not (isinstance(e["alias"], str) and ALIAS.fullmatch(e["alias"])) or e["alias"] in aliases:
                raise SetupError(f"{what}: alias {e['alias']!r} (pattern, unique)")
            aliases.add(e["alias"])
        a = e["artefact"]
        exact_keys(a, {"kind", "path", "sha"}, set(), what + " artefact")
        if a["kind"] not in ARTEFACT_KINDS:
            raise SetupError(f"{what}: artefact kind {a['kind']!r}")
        in_repo = a["kind"] in ("git-tree", "file")
        if in_repo != (isinstance(a["path"], str) and bool(a["path"])) or (not in_repo and a["path"] is not None):
            raise SetupError(f"{what}: artefact path (a repo path for git-tree and file, null otherwise)")
        if in_repo and (a["path"].startswith("/") or ".." in a["path"].split("/")):
            raise SetupError(f"{what}: artefact path {a['path']!r}")
        shape = {"git-tree": HEX40, "commit": HEX40, "file": HEX64}.get(a["kind"])
        if not isinstance(a["sha"], str) or not (shape.fullmatch(a["sha"]) if shape else
                                                 (HEX40.fullmatch(a["sha"]) or HEX64.fullmatch(a["sha"]))):
            raise SetupError(f"{what}: artefact sha {a['sha']!r} for kind {a['kind']}")
        if e["status"] not in STATUSES:
            raise SetupError(f"{what}: status {e['status']!r}")
        if e["status"] != "proved" and e["proof"] is not None:
            raise SetupError(f"{what}: only a proved premise has a proof")
        if e["status"] == "proved":
            check_certificate_shape(e["proof"], what + " proof")
        if LEAN_STATEMENT_KEY in e:
            ls = e[LEAN_STATEMENT_KEY]
            exact_keys(ls, {"name", "statement_sha256"}, set(), what + " lean_statement")
            if not (isinstance(ls["name"], str) and ls["name"].strip() and isinstance(ls["statement_sha256"], str)
                    and HEX64.fullmatch(ls["statement_sha256"])):
                raise SetupError(f"{what}: lean_statement is not a constant name and 64 lowercase hex")
        for k in ("statement", "scope", "source"):
            if not (isinstance(e[k], str) and e[k].strip()):
                raise SetupError(f"{what}: {k} is empty")
        check_refine_shape(e, what, model=False)
        check_limit_items(e, what)
        out[e["id"]] = e
    models = {}
    for i, e in enumerate(doc.get("models") or []):
        what = f"premises/PREMISES.json models[{i}]"
        no_limit_items(e, "on a model", what)
        exact_keys(e, {"id", "statement", "status"}, REFINE_KEYS, what)
        if not (isinstance(e["id"], str) and MODEL_ID.fullmatch(e["id"])) or e["id"] in models:
            raise SetupError(f"{what}: id {e['id']!r} (M-…, unique)")
        if e["status"] not in STATUSES:
            raise SetupError(f"{what}: status {e['status']!r}")
        if not (isinstance(e["statement"], str) and e["statement"].strip()):
            raise SetupError(f"{what}: statement is empty")
        check_refine_shape(e, what, model=True)
        models[e["id"]] = e
    read_shared_limits(tree, out)
    return out, models


def shared_key(not_established: str, work: str) -> str:
    """SHARED-LIMIT-TEXT-1: a shared item's id, its content key: sha256 over the canonical JSON of its two texts (sorted
    keys, separators ',' ':', UTF-8), by the rule a premise id is taken by (content_key)."""
    doc = {"not_established": not_established, "work": work}
    return hashlib.sha256(json.dumps(doc, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
                          ).hexdigest()


def binding_fault(item, w):
    """SHARED-LIMIT-BINDING-1: an item's binding members, where it carries them, held to their form: found a text of
    the item-part rule and edits a list, not empty, of objects of exactly old (a text of that rule) and new (printable
    ASCII, possibly empty), the two together or neither; the edits, applied to found in order, each old found exactly
    once in the text as it stands, give the item's not_established byte for byte; retired a list, not empty, of 64
    lowercase hex, none twice. Setup on any fault; no part printed raw."""
    if (SHARED_FOUND in item) != (SHARED_EDITS in item):
        raise SetupError(f"{w}: the shared item carries one of found and edits without the other")
    if SHARED_FOUND in item:
        fault = limit_part_fault(item[SHARED_FOUND])
        if fault:
            raise SetupError(f"{w}: the shared item's found {fault}")
        edits = item[SHARED_EDITS]
        if not (isinstance(edits, list) and edits):
            raise SetupError(f"{w}: the shared item's edits is not a list of edits, not empty")
        text = item[SHARED_FOUND]
        for k, e in enumerate(edits):
            if not (isinstance(e, dict) and set(e) == set(EDIT_KEYS)):
                raise SetupError(f"{w}: the shared item's edits[{k}] is not an object of exactly old and new")
            fault = limit_part_fault(e["old"])
            if fault:
                raise SetupError(f"{w}: the shared item's edits[{k}] old {fault}")
            if not (isinstance(e["new"], str) and all(" " <= ch <= "~" for ch in e["new"])):
                raise SetupError(f"{w}: the shared item's edits[{k}] new is not printable ASCII")
            c = text.count(e["old"])
            if c != 1:
                raise SetupError(f"{w}: the shared item's edits[{k}] old is found {c} times where it is applied; "
                                 "each is found exactly once")
            text = text.replace(e["old"], e["new"])
        if text != item["not_established"]:
            raise SetupError(f"{w}: the shared item's edits, applied to its found, do not give its not_established")
    if SHARED_RETIRED in item:
        r = item[SHARED_RETIRED]
        if not (isinstance(r, list) and r and all(isinstance(x, str) and HEX64.fullmatch(x) for x in r)
                and len(set(r)) == len(r)):
            raise SetupError(f"{w}: the shared item's retired is not a list, not empty, of 64 lowercase hex, none twice")


def read_shared_limits(tree: Path, premises: dict):
    """SHARED-LIMIT-TEXT-1: {id: item} of premises/SHARED-LIMITS.json, the file held whole, and every pointer among the
    ledger's limit items (premises, as read_ledger read and held them) held to it: each names an item of the file,
    none is equal to a two-part item of its own entry, and every item is named by some pointer. Read where the file
    exists or a pointer stands; {} where neither, and then nothing is read. Every fault is setup; no message prints a
    part raw."""
    pointers = []   # (the entry's place in the ledger, the item's index, the id it names), in the ledger's order
    for i, e in enumerate(premises.values()):
        for j, item in enumerate(e.get(LIMIT_KEY) or []):
            if set(item) == {SHARED_KEY}:
                pointers.append((i, j, item[SHARED_KEY]))
    p = real_path_under(tree, SHARED_LIMITS)   # no symlink at any segment
    if not os.path.lexists(p):
        if pointers:
            i, j, _ = pointers[0]
            raise SetupError(f"premises/PREMISES.json premises[{i}] {LIMIT_KEY}[{j}]: the pointer names a shared item "
                             f"and {SHARED_LIMITS} is absent")
        return {}
    if not p.is_file():
        raise SetupError(f"{SHARED_LIMITS}: not a regular file")
    doc = load(p, SHARED_LIMITS)
    if not isinstance(doc, dict) or doc.get("schema") != SHARED_SCHEMA:
        raise SetupError(f"{SHARED_LIMITS}: schema")
    if set(doc) != set(SHARED_FILE_KEYS):
        raise SetupError(f"{SHARED_LIMITS}: keys {ascii(sorted(doc))}; exactly {list(SHARED_FILE_KEYS)}")
    items = doc["items"]
    if not isinstance(items, list) or not items:
        raise SetupError(f"{SHARED_LIMITS}: items is not a list of shared items, not empty")
    if len(items) > SHARED_MAX:
        raise SetupError(f"{SHARED_LIMITS}: items lists {len(items)} shared items; at most {SHARED_MAX}")
    out = {}
    for j, item in enumerate(items):
        w = f"{SHARED_LIMITS} items[{j}]"
        if not isinstance(item, dict):
            raise SetupError(f"{w}: the shared item is not an object")
        for k in SHARED_ITEM_KEYS:
            if k not in item:
                raise SetupError(f"{w}: the shared item has no {k}")
        extra = sorted(set(item) - set(SHARED_ITEM_KEYS) - set(SHARED_BINDING_KEYS))
        if extra:   # ascii(), as check_limit_items gives an extra key
            raise SetupError(f"{w}: the shared item has a key beyond its id and two parts: {ascii(extra)}")
        if not (isinstance(item["id"], str) and HEX64.fullmatch(item["id"])):
            raise SetupError(f"{w}: the shared item's id is not 64 lowercase hex")
        for k in LIMIT_PARTS:
            fault = limit_part_fault(item[k])
            if fault:
                raise SetupError(f"{w}: the shared item's {k} {fault}")
        if item["id"] != shared_key(item["not_established"], item["work"]):
            raise SetupError(f"{w}: the shared item's id is not the content key of its two texts")
        if out and item["id"] <= list(out)[-1]:
            raise SetupError(f"{w}: the shared items are not sorted by id with no id twice")
        binding_fault(item, w)
        out[item["id"]] = item
    named = set()
    entries = list(premises.values())
    for i, j, sid in pointers:
        w = f"premises/PREMISES.json premises[{i}] {LIMIT_KEY}[{j}]"
        if sid not in out:
            raise SetupError(f"{w}: the pointer names {sid}, no item of {SHARED_LIMITS}")
        texts = tuple(out[sid][k] for k in LIMIT_PARTS)
        for k, other in enumerate(entries[i][LIMIT_KEY]):
            if set(other) != {SHARED_KEY} and tuple(other[x] for x in LIMIT_PARTS) == texts:
                raise SetupError(f"{w}: the pointer's shared item has the two texts of {LIMIT_KEY}[{k}]; no two items "
                                 "of one entry are equal")
        it = out[sid]
        if SHARED_FOUND in it:   # SHARED-LIMIT-BINDING-1: the row's statement holds the item's found exactly once
            c = entries[i]["statement"].count(it[SHARED_FOUND])
            if c != 1:
                raise SetupError(f"{w}: the row's statement holds the shared item's found {c} times; a row naming the "
                                 "item holds it exactly once")
        for k, other in enumerate(entries[i][LIMIT_KEY]):   # and carries no text the item retired
            if set(other) != {SHARED_KEY} and hashlib.sha256(other["not_established"].encode("utf-8")).hexdigest() in (
                    it.get(SHARED_RETIRED) or ()):
                raise SetupError(f"{w}: the row also carries {LIMIT_KEY}[{k}], whose not_established the pointer's "
                                 "shared item retired")
        named.add(sid)
    for j, sid in enumerate(out):
        if sid not in named:
            raise SetupError(f"{SHARED_LIMITS} items[{j}]: no limit item of the ledger names the shared item")
    return out


def obligation_atoms(statement: str):
    """The atoms of an `obligations-v1:` statement (compact JSON of sorted, distinct ASCII strings), or None."""
    if not statement.startswith(OBLIGATIONS):
        return None
    body = statement[len(OBLIGATIONS):]
    try:
        atoms = json.loads(body)
    except ValueError:
        return None
    if not (isinstance(atoms, list) and atoms and all(isinstance(x, str) and x and x.isascii() for x in atoms)):
        return None
    if atoms != sorted(set(atoms)) or json.dumps(atoms, separators=(",", ":"), ensure_ascii=True) != body:
        return None
    return frozenset(atoms)


def git_bytes(tree: Path, *args):
    """(returncode, stdout bytes) of `git --no-replace-objects -C tree args`, with no user or system git config read."""
    with tempfile.TemporaryDirectory(prefix="tree-check-home-") as home:
        env = {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "HOME": home, "GIT_CONFIG_NOSYSTEM": "1",
               "GIT_CONFIG_GLOBAL": os.devnull}
        p = subprocess.run(["git", "--no-replace-objects", "-C", str(tree)] + list(args), capture_output=True, timeout=120, env=env)
    return p.returncode, p.stdout


class BaseRecords:
    """RL-2: authority records read only as blobs of the base
    commit, an exact strict ancestor of the judged HEAD, never from the working tree or the head. A record added or
    changed after the base is invisible, so a range cannot authorise itself. A record binds by the ids it names and its
    own fields (premise ids are content keys); its reviewed_head is at or below the base: provenance for a premise id,
    content evidence for a model id (see unmoved). The three kinds rulings, implications and bindings are read here
    (record); the fourth, roots, is listed and read from the same base by root_records, through git_bytes."""

    def __init__(self, tree: Path, base: str):
        if not (isinstance(base, str) and HEX40.fullmatch(base)):
            raise SetupError(f"--base {base!r} is not a 40-hex commit")
        rc, out = git_bytes(tree, "rev-parse", "--verify", "-q", base + "^{commit}")
        if rc != 0 or out.decode().strip() != base:
            raise SetupError(f"--base {base} is not a commit in this checkout (shallow, or absent): no fallback")
        rc, out = git_bytes(tree, "rev-parse", "--verify", "-q", "HEAD^{commit}")
        head = out.decode().strip() if rc == 0 else ""
        if not head or head == base:
            raise SetupError(f"--base {base} is the judged HEAD itself: the base must strictly precede it")
        if git_bytes(tree, "merge-base", "--is-ancestor", base, head)[0] != 0:
            raise SetupError(f"--base {base} is not an ancestor of the judged HEAD {head}")
        self.tree, self.base = tree, base
        # on a pull request the head's own workflow computes the base, so when lean.yml (the
        # workflow that chooses it) is not the base's, byte for byte and mode, no base evidence is read: fail-closed
        self.blind = None
        if self.entry(base, WORKFLOW) != self.entry(head, WORKFLOW):
            self.blind = f"{WORKFLOW} changed in the judged range: records not read"
        self._models = {}
        self.base_models = self.models_at(base)

    def models_at(self, rev: str) -> dict:
        """{model id: statement} in premises/PREMISES.json as a blob of rev ({} when absent or unreadable); a model id
        the blob lists more than once reads as absent, never as its last entry."""
        if rev not in self._models:
            led = self.json_blob("premises/PREMISES.json", rev)
            models = led.get("models") if isinstance(led, dict) else None
            ids = [m["id"] for m in models or [] if isinstance(m, dict) and isinstance(m.get("id"), str)]
            self._models[rev] = {m["id"]: m.get("statement") for m in models or []
                                 if isinstance(m, dict) and isinstance(m.get("id"), str) and ids.count(m["id"]) == 1}
        return self._models[rev]

    def base_lean_statements(self) -> dict:
        """{premise id: lean_statement} in premises/PREMISES.json at base ({} when blind, absent or duplicate id)."""
        if self.blind is not None:
            return {}
        led = self.json_blob("premises/PREMISES.json", self.base)
        rows = led.get("premises") if isinstance(led, dict) else None
        ids = [r["id"] for r in rows or [] if isinstance(r, dict) and isinstance(r.get("id"), str)]
        return {r["id"]: r[LEAN_STATEMENT_KEY] for r in rows or []
                if isinstance(r, dict) and isinstance(r.get("id"), str) and ids.count(r["id"]) == 1
                and isinstance(r.get(LEAN_STATEMENT_KEY), dict)}

    def entry(self, rev: str, path: str):
        """The (mode, type, object) of path at rev, as ls-tree lists it, or None when absent."""
        rc, row = git_bytes(self.tree, "ls-tree", "--full-tree", rev, "--", path)
        if rc != 0:
            raise SetupError(f"git ls-tree {rev} {path} failed")
        row = row.decode("utf-8", "replace").rstrip("\n")
        return row.split("\t", 1)[0] if row else None

    def blob(self, path: str, rev: str = None):
        """The bytes at path in rev (the base by default; a regular file, mode 100644 or 100755), or None."""
        rc, row = git_bytes(self.tree, "ls-tree", rev or self.base, "--", path)
        row = row.decode("utf-8", "replace").rstrip("\n") if rc == 0 else ""
        if not row or "\n" in row:
            return None
        meta, name = row.split("\t", 1)
        mode, kind, oid = meta.split()
        if name != path or mode not in ("100644", "100755") or kind != "blob":
            return None
        rc, data = git_bytes(self.tree, "cat-file", "blob", oid)
        return data if rc == 0 else None

    def json_blob(self, path: str, rev: str = None):
        data = self.blob(path, rev)
        if data is None:
            return None
        try:
            return json.loads(data.decode("utf-8"), object_pairs_hook=no_repeats)
        except (SetupError, ValueError, UnicodeDecodeError, RecursionError):
            return None

    def record(self, kind: str, rid):
        """The base's record premises/<kind>/<rid>.json with its exact keys and non-empty text, or None."""
        if self.blind or not (isinstance(rid, str) and RECORD_ID.fullmatch(rid)):
            return None
        r = self.json_blob(f"premises/{kind}/{rid}.json")
        if not isinstance(r, dict) or set(r) != RECORD_KEYS[kind] or r["id"] != rid:
            return None
        text = [k for k in RECORD_KEYS[kind] if k not in ("id", "premise_ids", "children", "reviewed_head")]
        if not all(isinstance(r[k], str) and r[k].strip() for k in text):
            return None
        h = r["reviewed_head"]
        if not (isinstance(h, str) and HEX40.fullmatch(h)) or git_bytes(self.tree, "merge-base", "--is-ancestor", h,
                                                                         self.base)[0] != 0:
            return None
        return r

    def unmoved(self, i: str, nodes: dict, reviewed: str) -> bool:
        """A record names a premise by its content key, which binds its statement; a model id does not, so a model an
        implication names (its parent or a child) must carry now the statement it had both at the record's
        reviewed_head (what the reviewer read) and at the base (nothing moved it in the judged range); absent at either,
        it never resolves. For a model id reviewed_head is content evidence; for a premise id, provenance only. A ruling
        and a binding name premises only (a model is never a given, nor proved)."""
        if i not in nodes:
            return False
        s = nodes[i]["statement"]
        return not MODEL_ID.fullmatch(i) or self.base_models.get(i) == s == self.models_at(reviewed).get(i)

    def implication(self, n: str, e: dict, nodes: dict) -> bool:
        """The node's implications record, for an implies or a split edge: its edge the node's, so neither kind of
        record authorises the other edge."""
        r = self.record("implications", (e.get("implication") or {}).get("record_id"))
        if r is None or r["parent"] != n or r["edge"] != e.get("edge") or r["children"] != e.get("refined_by"):
            return False
        return all(self.unmoved(i, nodes, r["reviewed_head"]) for i in [n] + r["children"])

    def binding(self, n: str, e: dict) -> bool:
        s = e.get("statement_binding") or {}
        r = self.record("bindings", s.get("record_id"))
        proof = e.get("proof") or {}
        return bool(r and r["premise_id"] == n == s.get("premise_id")
                    and r["theorem"] == s.get("theorem") == proof.get("theorem")
                    and r["statement_sha256"] == s.get("statement_sha256") == proof.get("statement_sha256")
                    and r["decision_record_id"] == s.get("reviewer_decision_id"))

    def ruling(self, n: str, e: dict) -> bool:
        """Only a premise is ruled on, by its id, its content key: a model id (never 64 hex) reads false here, whatever
        its record says and whatever the caller checked first."""
        if not HEX64.fullmatch(n):
            return False
        r = self.record("rulings", e["bottom"]["given"].get("record_id"))
        return bool(r and isinstance(r["premise_ids"], list) and n in r["premise_ids"])

    def toolchain(self, n: str, e: dict, premises: dict) -> bool:
        if self.blind or n not in premises or e["artefact"]["kind"] != "file" \
                or e["artefact"]["path"] not in TOOLCHAIN_PATHS:
            return False
        path = e["artefact"]["path"]
        data = self.blob(path)
        return bool(data is not None and hashlib.sha256(data).hexdigest() == e["artefact"]["sha"]
                    and e["statement"] == TOOLCHAIN_STATEMENT.format(path=path))


def refinement(premises: dict, models: dict, refused: set, certified: set, resolver=None):
    """RL-1: judge the refinement graph over premises and models. Adds refusals to `refused`; returns (leaves,
    assumptions, heights, node_status). leaves[n] / assumptions[n]: the undischarged premise-debt / assumption-debt
    leaves reached from n through refined_by (an unrefined premised node is its own leaf, as before RL-1).
    `certified`: the premises whose proof resolved (no certificate refusal)."""
    nodes = {**premises, **models}
    rule = {}
    blind = getattr(resolver, "blind", None)
    def refuse(r, n, why, named=True):
        # the blind note says records were not read, so it belongs on a refusal only when the node names a record, or is
        # a toolchain given pinned on a toolchain file, that the moved workflow kept from being read. named is false on:
        # a split's implication certificate arm and its arm that names no implication; a declared given on a model; an
        # implies edge's implication certificate arm; an implies edge that names no implication; a given by ruling that
        # writes no record id; a toolchain given whose pin is not a toolchain file; a certified model's binding that
        # writes no record id
        if blind and named and r in ("given-unresolved", "binding-unreviewed", "implies-unauthorised",
                                     "split-unauthorised"):
            why += f" ({blind})"
        refused.add((r, n, why))
        rule.setdefault(n, r)
    for n, e in nodes.items():
        for ch in e.get("refined_by") or []:
            if ch not in nodes:
                refuse("unknown-refinement-child", n, f"refined_by names {ch}, which is no premise or model")
        if n in premises and e["artefact"]["kind"] == "commit" and e["artefact"]["sha"] in OLD_CORE_COMMITS:
            if e["status"] != "premised" or {"refined_by", "bottom", "gate", "statement_binding",
                                             "refinement_target"} & set(e):
                refuse("old-core-not-premised", n, "an old-core pin is admitted only as premised debt, unrefined")
        b = (e.get("bottom") or {}).get("kind")
        if b and "refined_by" in e:
            refuse("bottom-mismatch", n, "a bottom is a leaf: it has no refined_by")
        # a pinned artefact is a hash predicate over committed bytes, so it is
        # a premise pinned by file or git-tree, whose sha this tool re-checks (premise-artefact-changed)
        if b == "external_pinned_artefact" and not (n in premises and e["artefact"]["kind"] in ("file", "git-tree")):
            refuse("bottom-mismatch", n, "a pinned artefact is a premise pinned by file or git-tree, re-checked here")
        # a given is a bottom only through evidence read from the base (RL-2):
        # by-ruling, its ruling record; toolchain-release, a premise pinning one of the repository's toolchain files at
        # that file's base sha with the canonical statement. Without --base, or
        # without that evidence, it is refused and stays premise debt
        if b == "declared_given" and n not in premises:
            # a given is a stipulation about a pinned thing, so only a premise is one; a model ends certified or refined
            refuse("given-unresolved", n, "a declared given is a pinned premise: a model is never a given", named=False)
        elif b == "declared_given":
            sub = e["bottom"]["given"]["sub_kind"]
            ok = resolver is not None and (resolver.ruling(n, e) if sub == "by-ruling"
                                           else resolver.toolchain(n, e, premises))
            if not ok:
                refuse("given-unresolved", n, "a declared given needs its evidence read from the base: a ruling record, "
                                              "or the base-pinned toolchain file with the canonical statement",
                       named=("record_id" in e["bottom"]["given"]) if sub == "by-ruling"
                             else (e["artefact"]["kind"] == "file" and e["artefact"]["path"] in TOOLCHAIN_PATHS))
        if e["status"] == "checked":
            refuse("checked-unbacked", n, "checked needs the CI run's own gate report at this head (RL-3)")
        if b == "certified_lean_model" and e["status"] == "proved" and n in certified:
            if not (resolver is not None and resolver.binding(n, e)):
                refuse("binding-unreviewed", n, "a certified model's statement_binding needs its bindings record read "
                                                "from the base",
                       named="record_id" in (e.get("statement_binding") or {}))
        if "refined_by" in e and e["edge"] == "implies":
            imp = e.get("implication") or {}
            if "certificate" in imp:
                # a passing theorem is not, by itself, the implication from these children to this node: until a later
                # unit binds the certificate to the nodes through a base record, this arm refuses (fail-closed)
                refuse("implies-unauthorised", n, "a certificate-backed implies edge is refused until its binding to "
                                                  "the nodes is read from the base", named=False)
            elif not (resolver is not None and resolver.implication(n, e, nodes)):
                refuse("implies-unauthorised", n, "an implies edge needs an implication record read from the base",
                       named="record_id" in imp)
        if "refined_by" in e and e["edge"] == "split":
            mine = obligation_atoms(e["statement"])
            kids = [obligation_atoms(nodes[c]["statement"]) for c in e["refined_by"] if c in nodes]
            if mine is None or any(k is None or not k <= mine for k in kids) or frozenset().union(*kids) != mine:
                refuse("split-not-partition", n, "the children's obligations-v1 atoms are not subsets whose union is "
                                                  "the parent's")
            # the atoms read statements only, never the pin: a split lowers debt only when it is mechanical (the node
            # and every child premises on one artefact object) or a base record carries it, as for an implies edge
            imp = e.get("implication") or {}
            mechanical = n in premises and all(c in premises and premises[c]["artefact"] == e["artefact"]
                                               for c in e["refined_by"])
            if "certificate" in imp:
                refuse("split-unauthorised", n, "a certificate-backed split is refused until its binding to the nodes "
                                                "is read from the base", named=False)
            elif "record_id" in imp:
                # a named authority is never ignored, even on a split that would be mechanical without it
                if not (resolver is not None and resolver.implication(n, e, nodes)):
                    refuse("split-unauthorised", n, "the split names an implication record that does not resolve "
                                                    "from the base")
            elif not mechanical:
                refuse("split-unauthorised", n, "a split onto another artefact or a model needs an implication record "
                                                "read from the base", named=False)
    # cycles (iterative colouring), then heights bottom-up
    edges = {n: [c for c in (e.get("refined_by") or []) if c in nodes] for n, e in nodes.items()}
    colour, cyclic = {}, set()
    for start in sorted(nodes):
        if start in colour:
            continue
        stack, path = [(start, iter(edges[start]))], [start]
        colour[start] = 1
        while stack:
            n, it = stack[-1]
            nxt = next(it, None)
            if nxt is None:
                colour[n] = 2
                stack.pop()
                path.pop()
            elif colour.get(nxt) == 1:
                cyclic |= set(path[path.index(nxt):])
            elif nxt not in colour:
                colour[nxt] = 1
                stack.append((nxt, iter(edges[nxt])))
                path.append(nxt)
    for n in sorted(cyclic):
        refuse("refinement-cycle", n, "the node lies on a cycle of refined_by")
    heights, todo = {}, sorted(n for n in nodes if n not in cyclic)
    while todo:
        later = []
        for n in todo:
            if any(c in cyclic for c in edges[n]):
                continue
            if all(c in heights for c in edges[n]):
                heights[n] = 1 + max(heights[c] for c in edges[n]) if edges[n] else 0
            else:
                later.append(n)
        if len(later) == len(todo):
            break
        todo = later
    for n, e in nodes.items():
        if "height" in e and heights.get(n) != e["height"]:
            refuse("height-mismatch", n, f"declared height {e['height']} is not the computed {heights.get(n)}")
    # discharge, debt and assumption leaves (memoised; a node on a cycle counts itself)
    # bad: n is refused, or a proved premise whose proof does not resolve; blocked[n]: a bad node in n's closure
    bad = set(rule) | {n for n in premises if premises[n]["status"] == "proved" and n not in certified}
    leaves, assumptions, blocked = {}, {}, {}
    def walk(n):
        if n in leaves:
            return
        e = nodes[n]
        leaves[n], assumptions[n], blocked[n] = {n}, set(), True   # provisional, so a cycle terminates
        if "refined_by" in e and n not in bad and all(c in nodes for c in e["refined_by"]):
            lv, asm, blk = set(), set(), False
            for c in e["refined_by"]:
                walk(c)
                lv |= leaves[c]
                asm |= assumptions[c]
                blk = blk or blocked[c]
            leaves[n], assumptions[n], blocked[n] = lv, asm, blk
            return
        blocked[n] = n in bad
        if "refined_by" in e:
            leaves[n] = {n}   # its own edge does not hold: the node itself is the debt
        elif (e.get("bottom") or {}).get("kind") == "declared_given" and n not in bad:
            leaves[n], assumptions[n] = set(), {n}
        elif e["status"] == "proved":
            leaves[n] = set()   # premise debt counts the premised (and unbacked checked) alone, as before RL-1
    for n in sorted(nodes):
        walk(n)
    node_status = {}
    for n, e in sorted(nodes.items()):
        if n in bad:
            node_status[n] = "refused"
        elif "refined_by" in e:
            node_status[n] = "discharged" if not (leaves[n] or assumptions[n] or blocked[n]) else "premised"
        else:
            node_status[n] = e["status"]
    return leaves, assumptions, blocked, heights, node_status


def incomplete(tree: Path, cert: dict):
    """Why a resolving certificate is not self-describing or not bound to its file's bytes, or None."""
    if not (isinstance(cert.get("signer"), str) and cert["signer"].strip()):
        return "no signer"
    t = cert.get("toolchain")
    if not (isinstance(t, dict) and set(t) == {"lean", "lean_check", "lake_manifest_sha256"}
            and isinstance(t["lean"], str) and t["lean"].strip()
            and all(isinstance(t[k], str) and HEX64.fullmatch(t[k]) for k in ("lean_check", "lake_manifest_sha256"))):
        return "no well-formed toolchain {lean, lean_check, lake_manifest_sha256}"
    if not (isinstance(cert.get("pin"), str) and HEX64.fullmatch(cert["pin"])):
        return "no pin"
    try:
        data = real_path_under(tree, cert["file"]).read_bytes()
    except OSError as e:
        raise SetupError(f"{cert['file']}: {e}")
    if hashlib.sha256(data).hexdigest() != cert["pin"]:
        return "the certificate file changed since it was checked"
    return None


def artefact_sha(tree: Path, a: dict):
    """The in-repo artefact's sha at the head; None for commit and external (resolved by their pin)."""
    if a["kind"] == "file":
        try:
            return hashlib.sha256(real_path_under(tree, a["path"]).read_bytes()).hexdigest()
        except (SetupError, OSError):
            return "<absent>"
    if a["kind"] == "git-tree":
        with tempfile.TemporaryDirectory(prefix="tree-check-home-") as home:   # no user or system git config read; no replace ref followed
            env = {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "HOME": home, "GIT_CONFIG_NOSYSTEM": "1",
                   "GIT_CONFIG_GLOBAL": os.devnull}
            p = subprocess.run(["git", "--no-replace-objects", "-C", str(tree)] + ["rev-parse", "--verify", "-q", "HEAD:" + a["path"].rstrip("/")],
                               capture_output=True, text=True, timeout=120, env=env)
            oid = p.stdout.strip() if p.returncode == 0 else ""
            kind = subprocess.run(["git", "--no-replace-objects", "-C", str(tree)] + ["cat-file", "-t", oid], capture_output=True, text=True, timeout=120,
                                  env=env).stdout.strip() if oid else ""
        return oid if kind == "tree" else "<absent>"   # a path that is not a directory at the head is absent
    return None


def certificate_verdict(tree: Path, cert: dict, by_file: dict, allowed: set, bare: bool = False):
    """None when the certificate resolves, is complete (not asked when bare) and its statement is pinned; else (rule, why).
    bare is a claims table's theorem alone (file, theorem, statement_sha256): it has no signer, toolchain or pin."""
    res = by_file.get(cert["file"])
    axioms = (res or {}).get("axioms") or {}
    if not res or res.get("result") != "pass" or cert["theorem"] not in axioms:
        return "unknown-certificate", f"{cert['theorem']} is not a passing theorem of {cert['file']} in the lean_check report"
    extra = set(axioms[cert["theorem"]] or []) - allowed
    if extra:
        return "unknown-certificate", f"{cert['theorem']} uses axioms outside the allow-list: {sorted(extra)}"
    why = None if bare else incomplete(tree, cert)
    if why:
        return "certificate-incomplete", why
    elaborated = (res.get("statements") or {}).get(cert["theorem"])
    if elaborated is None:
        return "certificate-changed", f"the lean_check report carries no elaborated statement for {cert['theorem']}"
    if elaborated != cert["statement_sha256"]:
        return "certificate-changed", f"the elaborated statement of {cert['theorem']} is not the pinned one"
    return None


def statement_verdicts(e: dict, by_file: dict):
    """A proved premise's resolving proof held to its statement: [(rule, why)], empty where both hold. lean_statement,
    where the row carries it, must be the proof's theorem and statement_sha256; the proof's file result, where it
    carries statement_constants, must list for the theorem at least one constant of the tree."""
    out, proof, pinned = [], e["proof"], e.get(LEAN_STATEMENT_KEY)
    if pinned is not None and (proof["theorem"] != pinned["name"]
                               or proof["statement_sha256"] != pinned["statement_sha256"]):
        out.append(("statement-unbound", f"{proof['theorem']} with statement {proof['statement_sha256'][:12]} is not "
                                         f"the pinned lean_statement {pinned['name']} {pinned['statement_sha256'][:12]}"))
    res = by_file.get(proof["file"]) or {}
    if "statement_constants" in res:
        named = res["statement_constants"].get(proof["theorem"]) if isinstance(res["statement_constants"], dict) else None
        if not (isinstance(named, list) and named):
            out.append(("statement-vacuous", f"the statement of {proof['theorem']} mentions no constant declared outside the proof's own module"
                        if isinstance(named, list) else
                        f"the lean_check report lists no statement constants for {proof['theorem']}"))
    return out


def on_cycles(claims: dict) -> set:
    """Claims on a cycle of children (iterative Tarjan: a strongly connected component of two or more, or a self-loop)."""
    index, low, on, stack, found, counter = {}, {}, set(), [], set(), [0]
    edges = {k: [x for x in c["children"] if x in claims] for k, (_, c) in claims.items()}
    for start in sorted(claims):
        if start in index:
            continue
        work = [(start, 0)]
        while work:
            v, i = work.pop()
            if i == 0:
                index[v] = low[v] = counter[0]
                counter[0] += 1
                stack.append(v)
                on.add(v)
            if i < len(edges[v]):
                work.append((v, i + 1))
                w = edges[v][i]
                if w not in index:
                    work.append((w, 0))
                elif w in on:
                    low[v] = min(low[v], index[w])
                continue
            if low[v] == index[v]:
                comp = []
                while True:
                    w = stack.pop()
                    on.discard(w)
                    comp.append(w)
                    if w == v:
                        break
                if len(comp) > 1 or v in edges[v]:
                    found |= set(comp)
            if work:
                parent = work[-1][0]
                low[parent] = min(low[parent], low[v])
    return found


def base_bases(resolver) -> set:
    """basis-dropped: the (manifest path, id) of each claim that carries a certificate or premises in a manifest of the
    base (blobs of the base): a pair, so a retirement record lifts the refusal for its own manifest's claim alone."""
    pairs = set()
    for path in base_manifests(resolver):
        doc = resolver.json_blob(path)
        for c in (doc.get("claims") if isinstance(doc, dict) else None) or []:
            if isinstance(c, dict) and isinstance(c.get("id"), str) and ("certificate" in c or "premises" in c):
                pairs.add((path, c["id"]))
    return pairs


def base_root_claims(resolver) -> list:
    """root-claim-dropped: the (id, text) of each claim of the manifest at the base's root (a blob of the base, parsed),
    or none."""
    doc = resolver.json_blob("requirements.json")
    return [(c["id"], c.get("text")) for c in (doc.get("claims") if isinstance(doc, dict) else None) or []
            if isinstance(c, dict) and isinstance(c.get("id"), str)]


def prose_tie(tree: Path, doc: dict, refused: set):
    """prose-mismatch: each line `- LABEL: text` of the root's requirements.md has exactly one claim of the root's
    manifest whose id is the label in lower case and whose text is that text, byte for byte; each claim of it has its
    line; every other non-empty line is a heading. First, one test on the file's raw bytes, before any line is read:
    each line holding a byte other than the line feed and the printable ASCII bytes 20 to 7E is refused, counted by
    line feeds."""
    data = (tree / "requirements.md").read_bytes()
    for n in sorted({data.count(b"\n", 0, m.start()) + 1 for m in NOT_PRINTABLE.finditer(data)}):
        refused.add(("prose-mismatch", f"requirements.md:{n}", "the line holds a byte other than the line feed and "
                                                                "the printable ASCII bytes 20 to 7E"))
    lines = {}
    for n, line in enumerate(data.decode("utf-8").split("\n"), 1):
        m = PROSE_LINE.fullmatch(line)
        if m:
            lines.setdefault(m.group(1).lower(), []).append(m.group(2))
        elif line and not HEADING.fullmatch(line):
            refused.add(("prose-mismatch", f"requirements.md:{n}", "the line is neither `- LABEL: text` nor a heading"))
    for lid, texts in sorted(lines.items()):
        same = [c for c in doc["claims"] if c["id"] == lid]
        if len(texts) != 1 or len(same) != 1 or same[0]["text"] != texts[0]:
            refused.add(("prose-mismatch", lid, "the line of requirements.md has no one claim of its id and its text"))
    for c in doc["claims"]:
        if c["id"] not in lines:
            refused.add(("prose-mismatch", c["id"], "the claim has no line `- LABEL: text` in requirements.md"))


def shown_name(raw: bytes) -> str:
    """A name from a git listing as text: each byte that does not decode as UTF-8 written as a backslash, x and two hex
    digits, so the report's write never fails on it."""
    return raw.decode("utf-8", "backslashreplace")


def text_sha(text):
    """The sha256 of a claim's text encoded as UTF-8, or None when the text is not a string or will not encode."""
    if not isinstance(text, str):
        return None
    try:
        return hashlib.sha256(text.encode("utf-8")).hexdigest()
    except UnicodeEncodeError:
        return None


def roots_listing(resolver, rev: str, deep: bool) -> list:
    """[(path bytes, mode, type, object)] of the entries under premises/roots/ at rev, by git ls-tree -z: those directly
    there, or (deep) every entry at any depth, ls-tree -r."""
    deep = ["-r"] if deep else []
    rc, out = git_bytes(resolver.tree, "ls-tree", "-z", "--full-tree", *deep, rev, "--", ROOTS + "/")
    if rc != 0:
        raise SetupError(f"git ls-tree {rev} {ROOTS}/ failed")
    rows = []
    for row in out.split(b"\0"):
        if row:
            meta, path = row.split(b"\t", 1)
            mode, kind, oid = meta.decode("ascii").split()
            rows.append((path, mode, kind, oid))
    return rows


def roots_record(resolver, name: bytes, mode: str, kind: str, oid: str):
    """The base's file premises/roots/<name> as a record of the fourth kind, or None when it is not exactly of the form:
    a regular blob (mode 100644 or 100755) named an id and .json, one JSON object with no repeated key and exactly
    RECORD_KEYS["roots"], its id the name less .json, old_text_sha256 64 lower-case hex, new_text_sha256 64 lower-case
    hex or exactly `retired`, reviewed_head 40 lower-case hex, every other value a string holding a non-blank character.
    The bytes of any other entry are never read."""
    try:
        stem = name.decode("utf-8")
    except UnicodeDecodeError:
        return None
    if mode not in ("100644", "100755") or kind != "blob" or not stem.endswith(".json") \
            or not RECORD_ID.fullmatch(stem[:-len(".json")]):
        return None
    rc, data = git_bytes(resolver.tree, "cat-file", "blob", oid)
    if rc != 0:
        return None
    try:
        r = json.loads(data.decode("utf-8"), object_pairs_hook=no_repeats)
    except (SetupError, ValueError, UnicodeDecodeError, RecursionError):
        return None
    if not isinstance(r, dict) or set(r) != RECORD_KEYS["roots"] or not all(isinstance(v, str) for v in r.values()):
        return None
    if r["id"] != stem[:-len(".json")] or not HEX64.fullmatch(r["old_text_sha256"]) \
            or not (r["new_text_sha256"] == RETIRED or HEX64.fullmatch(r["new_text_sha256"])) \
            or not HEX40.fullmatch(r["reviewed_head"]):
        return None
    if not all(r[k].strip() for k in ("claim_id", "director_word", "deciding_lane", "decision_record_id")):
        return None
    return r


def root_records(resolver, root, held: dict, base_claims: list):
    """The base's records of the fourth kind against this head: (root_changes, root_records_unbound, bound, formed).
    bound maps a claim id to the one record that binds its change (a new text, or `retired`); formed is every record
    of the form, whatever its reviewed head. A claim has a base's text only when the base's root manifest holds exactly
    one claim of its id and its text is a string; where the head has no root manifest (root None) nothing binds."""
    ids = [cid for cid, _ in base_claims]
    base_text = {cid: t for cid, t in base_claims if ids.count(cid) == 1 and isinstance(t, str)}
    files = [(ROOTS + "/" + shown_name(path[len(ROOTS) + 1:]), roots_record(resolver, path[len(ROOTS) + 1:], mode, kind,
                                                                           oid))
             for path, mode, kind, oid in roots_listing(resolver, resolver.base, False)]
    formed = [r for _, r in files if r is not None]
    changes, unbound, bound = [], [], {}
    for f, r in files:
        if r is None:
            why = 0
        elif git_bytes(resolver.tree, "merge-base", "--is-ancestor", r["reviewed_head"], resolver.base)[0] != 0:
            why = 1
        elif resolver.blind:
            why = 2
        else:
            cid, old, new = r["claim_id"], r["old_text_sha256"], r["new_text_sha256"]
            now = text_sha(base_text[cid]) if cid in base_text else None
            if (new == RETIRED and cid not in ids) or (now is not None and new == now):
                why = 3
            elif now is None or old != now:
                why = 4
            elif sum(1 for o in formed if o["claim_id"] == cid and o["old_text_sha256"] == old) > 1:
                why = 5
            elif cid in held and held[cid] == base_text[cid]:
                why = 6
            elif root is None or (new == RETIRED) != (cid not in held) \
                    or (new != RETIRED and text_sha(held[cid]) != new):
                why = 7
            else:
                why = None
                bound[cid] = r
                changes.append({"claim": cid, "record": r["id"], "old_text_sha256": old, "new_text_sha256": new})
        if why is not None:
            unbound.append({"file": f, "reason": ROOT_UNBOUND[why]})
    return (sorted(changes, key=lambda e: (e["claim"], e["record"])), sorted(unbound, key=lambda e: e["file"]), bound,
            formed)


def root_id_returns(resolver, held: dict, base_ids: set, formed: list, refused: set):
    """root-id-returns: a head root claim whose id is no claim of the base's root manifest and which a record of the
    form at the base retires; and each path under the base's premises/roots/, at any depth and of any kind, that the
    head lacks or holds with another mode or object (ls-tree of HEAD, the one read of the head there)."""
    retired = {r["claim_id"] for r in formed if r["new_text_sha256"] == RETIRED}
    for cid in sorted(held):
        if cid not in base_ids and cid in retired:
            refused.add(("root-id-returns", cid, "a root claim's id that a roots record at the base retires"))
    head = {path: (mode, oid) for path, mode, _, oid in roots_listing(resolver, "HEAD", True)}
    for path, mode, _, oid in roots_listing(resolver, resolver.base, True):
        if head.get(path) != (mode, oid):
            refused.add(("root-id-returns", shown_name(path), "a file under premises/roots/ at the base is absent at "
                                                              "the head or has another mode or object there"))


def base_manifests(resolver) -> list:
    """The sorted paths of the base's manifests, as this gate's walk lists them (every requirements.json of the base's
    tree, by git ls-tree -r, not under .git/, ci/spec/ or an excluded root)."""
    rc, out = git_bytes(resolver.tree, "ls-tree", "-r", "-z", "--name-only", "--full-tree", resolver.base)
    if rc != 0:
        raise SetupError(f"git ls-tree {resolver.base} failed")
    skip = excluded_roots()
    return sorted(path for path in out.decode("utf-8", "surrogateescape").split("\0")
                  if (path == "requirements.json" or path.endswith("/requirements.json")) and not path.startswith(skip))


def retired_listing(resolver, rev: str, deep: bool) -> list:
    """[(path bytes, mode, type, object)] of the entries under premises/retired/ at rev, by git ls-tree -z: those
    directly there, or (deep) every entry at any depth, ls-tree -r."""
    deep = ["-r"] if deep else []
    rc, out = git_bytes(resolver.tree, "ls-tree", "-z", "--full-tree", *deep, rev, "--", RETIREMENTS + "/")
    if rc != 0:
        raise SetupError(f"git ls-tree {rev} {RETIREMENTS}/ failed")
    rows = []
    for row in out.split(b"\0"):
        if row:
            meta, path = row.split(b"\t", 1)
            mode, kind, oid = meta.decode("ascii").split()
            rows.append((path, mode, kind, oid))
    return rows


def retired_record(resolver, name: bytes, mode: str, kind: str, oid: str, manifests: list):
    """The base's file premises/retired/<name> as a record of the fifth kind, or None when it is not exactly of the
    form: a regular blob (mode 100644 or 100755) named an id and .json, one JSON object with no repeated key and exactly
    RETIREMENT_KEYS, its id the name less .json, claim_id a string, manifest the path of a manifest of the base that is
    not the root's (requirements.json), old_text_sha256 64 lower-case hex, premises a list of distinct premise ids of
    64 lower-case hex (empty where the claim carried none), word a string holding a non-blank character, reviewed_head
    40 lower-case hex. The bytes of any other entry are never read."""
    try:
        stem = name.decode("utf-8")
    except UnicodeDecodeError:
        return None
    if mode not in ("100644", "100755") or kind != "blob" or not stem.endswith(".json") \
            or not RECORD_ID.fullmatch(stem[:-len(".json")]):
        return None
    rc, data = git_bytes(resolver.tree, "cat-file", "blob", oid)
    if rc != 0:
        return None
    try:
        r = json.loads(data.decode("utf-8"), object_pairs_hook=no_repeats)
    except (SetupError, ValueError, UnicodeDecodeError, RecursionError):
        return None
    if not isinstance(r, dict) or set(r) != RETIREMENT_KEYS \
            or not all(isinstance(v, str) for k, v in r.items() if k != "premises"):
        return None
    ps = r["premises"]
    if not (isinstance(ps, list) and all(isinstance(x, str) and HEX64.fullmatch(x) for x in ps)
            and len(set(ps)) == len(ps)):
        return None
    if r["id"] != stem[:-len(".json")] or not HEX64.fullmatch(r["old_text_sha256"]) \
            or not HEX40.fullmatch(r["reviewed_head"]) or not r["word"].strip():
        return None
    if r["manifest"] == "requirements.json" or r["manifest"] not in manifests:
        return None
    return r


def retired_records(resolver, entries: set):
    """The base's records of the fifth kind against this head: (bound, retired_records_unbound, formed, base_ids).
    bound is every record that binds, each with its file; formed is every record of the form, whatever its reviewed
    head; base_ids the ids of every claim of every manifest of the base. entries holds the id of every entry of every
    manifest of the head, claim or documentary. A record binds when it is of the form, its reviewed_head is at or under
    the base, the workflow is unmoved, the base's manifest at its manifest holds exactly one claim of its claim_id whose
    text is a string of its old_text_sha256 and whose premises (none read as []) are its premises in order, no other
    record of the form has its claim_id, and no entry of the head has that id."""
    manifests = base_manifests(resolver)
    docs = {m: resolver.json_blob(m) for m in manifests}
    held = {m: [c for c in (d.get("claims") if isinstance(d, dict) else None) or [] if isinstance(c, dict)]
            for m, d in docs.items()}
    base_ids = {c["id"] for cs in held.values() for c in cs if isinstance(c.get("id"), str)}
    files = [(RETIREMENTS + "/" + shown_name(path[len(RETIREMENTS) + 1:]),
              retired_record(resolver, path[len(RETIREMENTS) + 1:], mode, kind, oid, manifests))
             for path, mode, kind, oid in retired_listing(resolver, resolver.base, False)]
    formed = [r for _, r in files if r is not None]
    bound, unbound = [], []
    for f, r in files:
        if r is None:
            why = 0
        elif git_bytes(resolver.tree, "merge-base", "--is-ancestor", r["reviewed_head"], resolver.base)[0] != 0:
            why = 1
        elif resolver.blind:
            why = 2
        else:
            cid = r["claim_id"]
            mine = [c for c in held[r["manifest"]] if c.get("id") == cid]
            if not mine:
                why = 3
            elif len(mine) > 1 or text_sha(mine[0].get("text")) != r["old_text_sha256"] \
                    or mine[0].get("premises", []) != r["premises"]:
                why = 4
            elif sum(1 for o in formed if o["claim_id"] == cid) > 1:
                why = 5
            elif cid in entries:
                why = 6
            else:
                why = None
                bound.append((f, r))
        if why is not None:
            unbound.append({"file": f, "reason": RETIRED_UNBOUND[why]})
    return bound, sorted(unbound, key=lambda e: e["file"]), formed, base_ids


def retired_id_returns(resolver, entries: set, base_ids: set, formed: list, refused: set):
    """retired-id-returns: a head entry, claim or documentary, in any manifest, whose id is no claim of the base and
    which a record of the form at the base retires; and each path under the base's premises/retired/, at any depth and
    of any kind, that the head lacks or holds with another mode or object (ls-tree of HEAD, the one read of the head
    there)."""
    retired = {r["claim_id"] for r in formed}
    for cid in sorted(entries):
        if cid not in base_ids and cid in retired:
            refused.add(("retired-id-returns", cid, "an entry's id that a retirement record at the base retires"))
    head = {path: (mode, oid) for path, mode, _, oid in retired_listing(resolver, "HEAD", True)}
    for path, mode, _, oid in retired_listing(resolver, resolver.base, True):
        if head.get(path) != (mode, oid):
            refused.add(("retired-id-returns", shown_name(path), "a file under premises/retired/ at the base is absent "
                                                                 "at the head or has another mode or object there"))


def check(tree: Path, report: dict, allowed: set, base=None):
    manifests, claims, dups, stale = read_tree(tree)
    requirements = read_requirements(manifests)
    named = any("premises" in c for _, c in claims.values())
    premises, models = read_ledger(tree, named)
    table_theorems, table_counts = read_tables(tree)
    by_file = {}
    for r in report.get("results") or []:
        if isinstance(r, dict) and isinstance(r.get("file"), str):
            by_file.setdefault(r["file"], r)
    refused = set()
    for cid in dups:
        refused.add(("duplicate-id", cid, "the id appears more than once in the tree"))
    for cid in stale:
        refused.add(("stale-manifest", cid, "its manifest's source_sha256 is not its requirements.md's sha256"))
    for cid, (_, c) in claims.items():
        if "work" in c and ("certificate" in c or "premises" in c):
            refused.add(("no-basis", cid, "a claim that carries work carries neither certificate nor premises"))
        elif "work" not in c and ("certificate" in c) == ("premises" in c):
            refused.add(("no-basis", cid, "a claim needs exactly one of certificate or premises"))
        for p in c.get("premises") or []:
            if p not in premises:
                refused.add(("unknown-premise", cid, f"{p} is not in premises/PREMISES.json"))
        if "certificate" in c:
            v = certificate_verdict(tree, c["certificate"], by_file, allowed)
            if v:
                refused.add((v[0], cid, v[1]))
        for ch in c["children"]:
            if ch not in claims:
                refused.add(("dangling-child", cid, f"child {ch} names no claim"))
    # requirements: each basis and child is checked to exist; nothing below (reachability, status, debt) reads them
    held = set(claims) | {rid for rid, _, _ in requirements}
    for rid, _, r in requirements:
        for p in r.get("premises") or []:
            if p not in premises:
                refused.add(("unknown-premise", rid, f"requirement premise {p} is not in premises/PREMISES.json"))
        if "certificate" in r:
            v = certificate_verdict(tree, r["certificate"], by_file, allowed)
            if v:
                refused.add((v[0], rid, v[1]))
        for ch in r["children"]:
            if ch not in held:
                refused.add(("dangling-child", rid, f"requirement child {ch} names no claim or requirement"))
    for pid, e in premises.items():
        if content_key(e["artefact"]["sha"], e["statement"]) != pid:
            refused.add(("premise-id-mismatch", pid, "the id is not the content key of its artefact's sha and statement"))
        now = artefact_sha(tree, e["artefact"])
        if now is not None and now != e["artefact"]["sha"]:
            refused.add(("premise-artefact-changed", pid, f"{e['artefact']['path']} is now {now[:12]}, not the pinned "
                         f"{e['artefact']['sha'][:12]}: re-key it as a new premise"))
        if e["status"] == "proved":
            v = certificate_verdict(tree, e["proof"], by_file, allowed)
            if v:
                refused.add((v[0], pid, v[1]))
            else:
                for r, w in statement_verdicts(e, by_file):
                    refused.add((r, pid, w))
    # a claims table's theorem: held to this run's report alone, whatever the line's unproved lists (bare: no signer,
    # toolchain or pin is asked of it, so certificate-incomplete never names a table line)
    for rel, place, cert in table_theorems:
        v = certificate_verdict(tree, cert, by_file, allowed, bare=True)
        if v:
            refused.add((v[0], f"{rel}:{place}", v[1]))
    # RL-1: proved only through the certificate path (a gate never makes a node proved), and the refinement graph
    certified = {p for p, e in premises.items() if e["status"] == "proved"
                 and not any(c == p and r in ("unknown-certificate", "certificate-incomplete", "certificate-changed",
                                              "statement-vacuous", "statement-unbound", "premise-id-mismatch",
                                              "premise-artefact-changed") for r, c, _ in refused)}
    # RL-2: with --base, authority records are read from that commit only; without it, nothing resolves (RL-1 exactly)
    resolver = BaseRecords(tree, base) if base is not None else None
    leaves, assumptions, blocked, heights, node_status = refinement(premises, models, refused, certified, resolver)
    # a proved premise nothing refuses: statement_binding reads checked only when --base already carries an equal
    # lean_statement pin on the same premise id (a self-added pin beside a proof stays labelled unchecked)
    base_pins = resolver.base_lean_statements() if resolver is not None else {}
    binding = {p: "checked" if (LEAN_STATEMENT_KEY in premises[p] and base_pins.get(p) == premises[p][LEAN_STATEMENT_KEY])
               else "unchecked"
               for p, st in node_status.items() if p in premises and st == "proved"}
    for p, b in binding.items():
        if b == "unchecked":
            node_status[p] = UNCHECKED_BINDING
    if resolver is not None:   # basis-dropped and root-claim-dropped read the base's manifests
        entries = {c["id"] for doc in manifests.values() for kind in ("claims", "requirements")
                   for c in doc.get(kind, [])}
        retired_bound, retired_unbound, retired_formed, base_ids = retired_records(resolver, entries)
        lifted = {(r["manifest"], r["claim_id"]) for _, r in retired_bound}
        for mp, cid in sorted(base_bases(resolver)):
            if cid not in claims:
                if (mp, cid) in lifted:   # a retirement record at the base binds this pair's leaving
                    continue
                refused.add(("basis-dropped", cid, "a claim with a certificate or premises at the base is not among "
                                                   "the head's claims"))
            elif "certificate" not in claims[cid][1] and "premises" not in claims[cid][1]:
                refused.add(("basis-dropped", cid, "a certificate or premises at the base, neither at the head"))
        root = manifests.get("requirements.json")
        held = {c["id"]: c["text"] for c in root["claims"]} if root is not None else {}
        base_claims = base_root_claims(resolver)
        root_changes, root_unbound, bound, formed = root_records(resolver, root, held, base_claims)
        for cid, text in base_claims:
            if cid not in held:
                if not (cid in bound and bound[cid]["new_text_sha256"] == RETIRED):
                    refused.add(("root-claim-dropped", cid, "a claim of the base's root manifest is not a claim of the "
                                                            "head's root manifest"))
            elif held[cid] != text:
                if not (cid in bound and bound[cid]["new_text_sha256"] != RETIRED):
                    refused.add(("root-claim-dropped", cid, "the head's root claim of this id has another text than "
                                                            "the base's"))
        root_id_returns(resolver, held, {cid for cid, _ in base_claims}, formed, refused)
        retired_id_returns(resolver, entries, base_ids, retired_formed, refused)
    else:
        root_changes, root_unbound = [], []
        retired_bound, retired_unbound = [], []
    if "requirements.json" in manifests:   # the root's tie
        prose_tie(tree, manifests["requirements.json"], refused)
    for cid in on_cycles(claims):
        refused.add(("cycle", cid, "the claim lies on a cycle of children"))
    reach, todo = set(), [k for k, (_, c) in claims.items() if c.get("root") is True]
    while todo:
        k = todo.pop()
        if k in reach:
            continue
        reach.add(k)
        todo += [x for x in claims[k][1]["children"] if x in claims]
    for cid in claims:
        if cid not in reach:
            refused.add(("orphan", cid, "not reachable from a root claim"))
    eff = {k: set(c.get("premises") or []) for k, (_, c) in claims.items()}
    changed = True
    while changed:   # the transitive union through children (a fixed point; cycles are refused above but terminate)
        changed = False
        for k, (_, c) in claims.items():
            for ch in c["children"]:
                if ch in eff and not eff[ch] <= eff[k]:
                    eff[k] |= eff[ch]
                    changed = True
    # debt: the distinct undischarged leaves the claims' premises reach through refined_by (RL-1). An unrefined premised
    # premise is its own leaf, so a ledger without refinement counts exactly as before; assumption debt (givens resolved
    # through their base evidence, RL-2) is its own column
    def reached(ps, table):
        return set().union(*(table[p] for p in ps if p in table)) if ps else set()
    debt, assumed = {}, {}
    for node in sorted({n for n, _ in claims.values()}):
        ps = set().union(*(eff[k] for k, (n, _) in claims.items() if n == node))
        debt[node or "."] = len(reached(ps, leaves))
        assumed[node or "."] = len(reached(ps, assumptions))
    every = set().union(*eff.values()) if eff else set()
    # what a bound retirement takes out of the debt: the premises its record names that no claim of the head reaches
    retirements = sorted(({"claim": r["claim_id"], "manifest": r["manifest"], "record": r["id"],
                           "old_text_sha256": r["old_text_sha256"],
                           "premises_leaving": sorted(p for p in r["premises"] if p not in every)}
                          for _, r in retired_bound), key=lambda e: (e["claim"], e["manifest"], e["record"]))
    debt["total"], assumed["total"] = len(reached(every, leaves)), len(reached(every, assumptions))
    # a premise counts as proved for a claim's status only when nothing refuses it (its proof resolves, its id and
    # artefact hold) and its refinement leaves nothing undischarged
    unproved = {p for p in premises if leaves[p] or assumptions[p] or blocked[p]} | {c for _, c, _ in refused
                                                                                     if c in premises}
    # a claim a refusal names (its certificate, a cycle, an orphan, a dangling child, a stale manifest) reads refused,
    # and so does every claim whose children reach one: the same closure eff takes
    bad = {c for _, c, _ in refused if c in claims}
    changed = True
    while changed:
        changed = False
        for k, (_, c) in claims.items():
            if k not in bad and any(ch in bad for ch in c["children"]):
                bad.add(k)
                changed = True
    status = {k: "refused" if k in bad else "premised" if v & unproved else "proved" for k, v in sorted(eff.items())}
    # not established through the same closure; refused stays the worst
    worked = {k: {k} if "work" in c else set() for k, (_, c) in claims.items()}
    changed = True
    while changed:
        changed = False
        for k, (_, c) in claims.items():
            for ch in c["children"]:
                if ch in worked and not worked[ch] <= worked[k]:
                    worked[k] |= worked[ch]
                    changed = True
    for k in status:
        if worked[k] and status[k] != "refused":
            status[k] = NOT_ESTABLISHED
    why = {}
    for r, c, w in sorted(refused):   # one why per pair, the same on every run
        why.setdefault((r, c), w)
    rows = sorted(why.items(), key=lambda kv: (RULES.index(kv[0][0]), kv[0][1]))
    return {"schema": REPORT_SCHEMA,
            "refused": [{"rule": r, "claim": c, "why": w} for (r, c), w in rows],
            "claims": len(claims), "manifests": sorted(manifests), "premises": len(premises), "debt": debt,
            "claim_status": status,
            "effective_premises": {k: sorted(v) for k, v in sorted(eff.items())},
            "models": len(models), "assumption_debt": assumed, "heights": dict(sorted(heights.items())),
            "levels": {n: e["level"] for n, e in sorted({**premises, **models}.items()) if "level" in e},
            "node_status": node_status, "statement_binding": dict(sorted(binding.items())),
            "status_counts": {s: sum(1 for v in status.values() if v == s)
                              for s in ("refused", NOT_ESTABLISHED, "premised", "proved")},
            "not_established": [{"claim": k, "work": claims[k][1].get("work"), "from": sorted(worked[k])}
                                for k, v in status.items() if v == NOT_ESTABLISHED],
            "root_changes": root_changes, "root_records_unbound": root_unbound,
            "retirements": retirements, "retired_records_unbound": retired_unbound, "table_theorems": table_counts}


def main(argv=None):
    ap = argparse.ArgumentParser(allow_abbrev=False, description="REQ-TREE-001: the requirements tree's gate")
    ap.add_argument("--repo", required=True)
    ap.add_argument("--lean-report", required=True)
    ap.add_argument("--axioms", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--base", default=None, help="RL-2: the base commit (exact 40-hex, a strict ancestor of HEAD) whose "
                                                  "authority records (rulings, implications, bindings, roots, retired) are "
                                                  "read; the workflow passes its own $BASE")
    a = ap.parse_args(argv)
    try:
        report = load(Path(a.lean_report), "the lean_check report")
        allowed = load(Path(a.axioms), "the axiom allow-list")
        if not isinstance(report, dict) or not isinstance(allowed, list) or not all(isinstance(x, str) for x in allowed):
            raise SetupError("the lean_check report is not an object, or the allow-list is not a list of names")
        out = check(Path(a.repo).resolve(), report, set(allowed), a.base)
        Path(a.out).write_text(json.dumps(out, indent=1, sort_keys=True, ensure_ascii=False) + "\n", encoding="utf-8")
    except SetupError as e:
        print(f"tree_check: setup error: {e}")
        return 2
    except Exception as e:   # any other fault reading the inputs is setup, never a refusal (exit 1)
        print(f"tree_check: setup error: {type(e).__name__}: {e}")
        return 2
    print("tree_check: %d claims in %d manifests, %d refused; premise debt %d" % (
        out["claims"], len(out["manifests"]), len(out["refused"]), out["debt"]["total"]))
    n = out["status_counts"]
    print("tree_check: refused %d, not established %d, premised %d, proved %d" % (
        n["refused"], n[NOT_ESTABLISHED], n["premised"], n["proved"]))
    if out["statement_binding"]:
        print("tree_check: proved premises %d, statement binding unchecked %d" % (
            len(out["statement_binding"]), sum(1 for v in out["statement_binding"].values() if v == "unchecked")))
    m = sum(1 for e in out["root_records_unbound"] if e["reason"] != LANDED)
    if out["root_changes"] or m:
        print("tree_check: root changes %d, root records unbound %d" % (len(out["root_changes"]), m))
    m = sum(1 for e in out["retired_records_unbound"] if e["reason"] != RETIRED_LANDED)
    if out["retirements"] or m:
        print("tree_check: retirements %d, retired records unbound %d" % (len(out["retirements"]), m))
    t = out["table_theorems"]
    if t["tables"]:
        print("tree_check: claims tables %d, lines %d, theorems named %d" % (len(t["tables"]), t["lines"], t["named"]))
        for e in out["refused"]:   # a table line's place is <table path>:lines[<i>], a table of this run's walk
            if e["claim"].endswith("]") and any(e["claim"].startswith((x + ":lines[", x + ":alternative_lines["))
                                               for x in t["tables"]):
                print("tree_check: table line refused %s %s" % (e["rule"], e["claim"]))
    return 1 if out["refused"] else 0


if __name__ == "__main__":
    sys.exit(main())
