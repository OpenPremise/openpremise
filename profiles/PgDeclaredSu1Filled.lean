import profiles.PgDeclaredSu1Proof
import profiles.RuleSetFill

/-! The first profile's theorem with one hypothesis about the evaluator: declared PostgreSQL, the requirement SU-1.
The theorem of profiles/PgDeclaredSu1Proof.lean (`su1_reading_true`) stands unchanged, with its two hypotheses
about the evaluator, `FillWritten` and `RunIs`. Beside it, here, stands the corollary `su1_reading_true_filled`,
whose one hypothesis about the evaluator is that the run is the written document followed by what the composition
appends to the model's fill of it (profiles/RuleSetFill.lean, `RunIsFilled`). The corollary is the theorem applied:
`fillWritten_of_model` gives the theorem's fill hypothesis at the model's fill and `runIs_of_filled` gives its run
hypothesis there, so the shorter list hides nothing. What is unproved about the evaluator is the same in substance
as before and is now said in one place: its run is the model's run, fill included.

Here: what the lemma and the two steps to the written document take of the printed term
(profiles/PgDeclaredSuperuserRules.lean), each decided by the kernel (`members_declared_once`, `identity_unfilled`,
`reads_unfilled`); the facts' truth carried from the written document to the one the rows see (`factsTrue_seen`);
the theorem applied at the model's fill, its other hypotheses as the theorem takes them (`su1_reading_true_at_fill`);
the corollary, every hypothesis of the document said of the WRITTEN document (`su1_reading_true_filled`); and the
in-session reading under the corollary's hypotheses (`session_reading_filled`).

The corollary's hypotheses are six. Four are the theorem's: `RoleView`, `Collected`, `FactsTrue` and
`DocumentCondition`, the last two said of the written document. One is new, `WrittenValid`: the second condition on
the written document, which like `DocumentCondition` is decided from the document and the group's files alone and is
taken to be a refusal of the evaluator's own read (not established here). And `RunIsFilled` stands in the place of
`FillWritten` and `RunIs`, for some list of gap kinds and some cap. The corollary holds whatever those two are, so
it fixes no figure of the cap.

NOT ESTABLISHED HERE: `RunIsFilled` of any run of the evaluator; that the evaluator's read refuses a document that
fails one of the two conditions; and that the printed term is what the evaluator loads from the group's files. The
work that would establish them is named where each is defined (profiles/RuleSetFill.lean, profiles/RuleSet.lean,
profiles/PgDeclaredSuperuserLoad.lean). -/

namespace Assure.PgDeclaredSu1

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserRules

/-! ## What is decided of the printed term -/

/-- THE TERM MEETS THE LEMMA'S CONDITION: the printed member lookups are declared in the kinds of the group's two
kinds files, the makers' and then the answers' (profiles/RuleSetFill.lean, `MembersDeclared`). Each asking kind and
each kind looked in is declared once; the key's two operands are operands of those kinds that hold strings; no
lookup's name is an operand of its asking kind or the name of another lookup of that kind; none of a lookup's name
and its key's two operands is one of the six fixed names; and each lookup's two words differ. -/
theorem members_declared_once : MembersDeclared (makerKinds ++ answerKinds) members := by
  unfold MembersDeclared Member.DeclaredIn
  decide

/-- No identity operand of a printed member lookup is the name of a printed member lookup that the same kind
asks. -/
theorem identity_unfilled : identityUnfilled members = true := by decide

/-- What `FactsTrue` reads of a fact's values: each kind of fact it reads, with a name it reads on a fact of that
kind (profiles/PgDeclaredSu1.lean: `RoleSays`, `AdminsStand`, `AppsStand`, `DeclAdminSays`, `DeclAppSays`,
`ReleaseSays`, `RoleListSays`). -/
def factReads : List (String × String) :=
  [("pd.role", "name"), ("pd.role", "superuser"), ("pd.role", "su1_major"), ("pd.role", "admins_declared"),
   ("pd.role", "apps_declared"), ("pd.decl_admin", "name"), ("pd.decl_app", "name"),
   ("pd.b67p_m7_dname", "b67p_name"), ("pd.server_release", "major"), ("pd.b67p_m7_decl", "b67p_roles_read")]

/-- For each kind and name of `factReads`, no printed member lookup that the kind asks bears the name. -/
theorem reads_unfilled : ∀ p ∈ factReads, noFillNamed members p.1 p.2 = true := by decide

/-! ## The facts' truth, from the written document to the one the rows see -/

/-- By the model's fill the rows read a name `FactsTrue` reads, on a fact of the kind it reads it on, as the written
fact reads it. -/
theorem read_as_written (gaps : List GapKind) (cap : Nat) (written : List Fact) {w : Fact}
    {k n : String} (hk : w.kind = k) (hp : (k, n) ∈ factReads) :
    (filledFact gaps (lookupsOf members) cap written w).getV n = w.getV n :=
  seen_getV gaps members cap written w n (Or.inr (by rw [hk]; exact reads_unfilled (k, n) hp))

/-- THE FACTS' TRUTH, FROM THE WRITTEN DOCUMENT TO THE ONE THE ROWS SEE: where the facts of the written document are
true of the snapshot and the declaration, so are the facts of the document as the rows see it by the model's fill,
whatever the gap kinds and the cap. `FactsTrue` reads a fact's kind and status and the names of `factReads`, and the
rows read each of those as the written fact carries it. -/
theorem factsTrue_seen (snap : Snapshot) (decl : Declaration) (gaps : List GapKind)
    (cap : Nat) (written : List Fact) (h : FactsTrue snap decl written) :
    FactsTrue snap decl (seenByModel gaps members cap written) := by
  have hin : ∀ g ∈ written, filledFact gaps (lookupsOf members) cap written g ∈
      seenByModel gaps members cap written :=
    fun g hg => (mem_seenByModel gaps members cap written _).mpr ⟨g, hg, rfl⟩
  have hadm : AdminsStand decl written → AdminsStand decl (seenByModel gaps members cap written) := by
    intro hs n hn
    obtain ⟨⟨g, hg, hgk, hgn⟩, ⟨d, hd, hdk, hdn⟩⟩ := hs n hn
    exact ⟨⟨_, hin g hg, hgk, (read_as_written gaps cap written hgk (by decide)).trans hgn⟩,
      ⟨_, hin d hd, hdk, (read_as_written gaps cap written hdk (by decide)).trans hdn⟩⟩
  have happ : AppsStand decl written → AppsStand decl (seenByModel gaps members cap written) := by
    intro hs n hn
    obtain ⟨g, hg, hgk, hgn⟩ := hs n hn
    exact ⟨_, hin g hg, hgk, (read_as_written gaps cap written hgk (by decide)).trans hgn⟩
  intro f hf hfs
  obtain ⟨w, hw, rfl⟩ := (mem_seenByModel gaps members cap written f).mp hf
  obtain ⟨h1, h2, h3, h4, h5⟩ := h w hw hfs
  refine ⟨fun hk => ?_, fun hk => ?_, fun hk => ?_, fun hk => ?_, fun hk => ?_⟩
  · have hk' : w.kind = "pd.role" := hk
    obtain ⟨r1, r2, r3, r4⟩ := h1 hk'
    refine ⟨fun n hn => ?_, fun x hx => ?_, fun hx => ?_, fun hx => ?_⟩
    · rw [read_as_written gaps cap written hk' (by decide)] at hn
      rw [read_as_written gaps cap written hk' (by decide)]
      exact r1 n hn
    · rw [read_as_written gaps cap written hk' (by decide)] at hx
      exact r2 x hx
    · rw [read_as_written gaps cap written hk' (by decide)] at hx
      exact hadm (r3 hx)
    · rw [read_as_written gaps cap written hk' (by decide)] at hx
      exact happ (r4 hx)
  · have hk' : w.kind = "pd.decl_admin" := hk
    intro n hn
    rw [read_as_written gaps cap written hk' (by decide)] at hn
    exact ⟨(h2 hk' n hn).1, hadm (h2 hk' n hn).2⟩
  · have hk' : w.kind = "pd.decl_app" := hk
    intro n hn
    rw [read_as_written gaps cap written hk' (by decide)] at hn
    exact h3 hk' n hn
  · have hk' : w.kind = "pd.server_release" := hk
    intro x hx
    rw [read_as_written gaps cap written hk' (by decide)] at hx
    exact h4 hk' x hx
  · have hk' : w.kind = "pd.b67p_m7_decl" := hk
    intro hx hex n b hnb
    rw [read_as_written gaps cap written hk' (by decide)] at hx
    obtain ⟨g', hg', hg'k⟩ := hex
    obtain ⟨g, hg, rfl⟩ := (mem_seenByModel gaps members cap written g').mp hg'
    obtain ⟨r, hr, hrk, hrn⟩ := h5 hk' hx ⟨g, hg, hg'k⟩ n b hnb
    exact ⟨_, hin r hr, hrk, (read_as_written gaps cap written hrk (by decide)).trans hrn⟩

/-! ## The theorem with one hypothesis about the evaluator -/

/-- THE THEOREM APPLIED AT THE MODEL'S FILL, and nothing more: `su1_reading_true` at the document as the rows see
it by the model's fill of the written document, its fill hypothesis given by `fillWritten_of_model` (the term's
condition decided, the written document valid) and its run hypothesis by `runIs_of_filled`. The facts' truth and
the document's condition stand as the theorem takes them, of the document the rows see. -/
theorem su1_reading_true_at_fill (srv : Server) (snap : Snapshot) (decl : Declaration) (written run : List Fact)
    (gaps : List GapKind) (cap : Nat) (hview : RoleView srv) (hcol : Collected srv snap)
    (htrue : FactsTrue snap decl (seenByModel gaps members cap written))
    (hvalid : WrittenValid (makerKinds ++ answerKinds) written)
    (hdoc : DocumentCondition rules members (seenByModel gaps members cap written))
    (hrun : RunIsFilled rules gaps members cap written run) :
    (Answers run "holds" → Su1Stored srv decl) ∧ (Answers run "fails" → ¬ Su1Stored srv decl) :=
  su1_reading_true srv snap decl (seenByModel gaps members cap written) run hview hcol htrue
    (fillWritten_of_model (makerKinds ++ answerKinds) members gaps cap written members_declared_once hvalid)
    hdoc (runIs_of_filled hrun)

/-- THE COROLLARY (declared PostgreSQL, SU-1), of the served rule set, with one hypothesis about the evaluator: for
every server, snapshot, declaration, written document of facts and run, and every list of gap kinds and cap: under
the roles view's premise, the collector's step, the facts of the written document true of the snapshot and the
declaration, the written document valid for the kinds of the group's two kinds files, the condition on the written
document, and the run being the written document followed by what the composition of profiles/RuleSet.lean appends
to the model's fill of it: where the run answers the obligation `holds`, the names whose own row of the role catalog
stores the superuser attribute as true are exactly the declared administrators and no declared application is one;
and where it answers `fails`, that sentence is false of the catalog's own rows. It is `su1_reading_true_at_fill`
with the facts' truth and the document's condition carried from the written document (`factsTrue_seen`,
`documentCondition_seen`). ONE ITEM IS NOT PROVED: the evaluator's read holds the document to these conditions, and
its run is the model's run, fill included. What is unproved about the evaluator is the same in substance as before,
where it stood as `FillWritten` and `RunIs`, and is now said in one place. -/
theorem su1_reading_true_filled (srv : Server) (snap : Snapshot) (decl : Declaration) (written run : List Fact)
    (gaps : List GapKind) (cap : Nat) (hview : RoleView srv) (hcol : Collected srv snap)
    (htrue : FactsTrue snap decl written) (hvalid : WrittenValid (makerKinds ++ answerKinds) written)
    (hdoc : DocumentCondition rules members written)
    (hrun : RunIsFilled rules gaps members cap written run) :
    (Answers run "holds" → Su1Stored srv decl) ∧ (Answers run "fails" → ¬ Su1Stored srv decl) :=
  su1_reading_true_at_fill srv snap decl written run gaps cap hview hcol
    (factsTrue_seen snap decl gaps cap written htrue) hvalid
    (documentCondition_seen rules members gaps cap written identity_unfilled hdoc) hrun

/-- THE IN-SESSION READING UNDER THE COROLLARY'S HYPOTHESES: `session_served` applied at the model's fill of the
written document, each part under the half of the own-row premise that `SessionStatement` names for it. Under
`OwnRowOnly`: where the run answers `holds`, no role holds the superuser attribute but a declared administrator,
and no declared application holds it. Under `OwnRowOnly` and `OwnRowSuffices`: where the run answers `holds` the
in-session reading of the sentence is true, and where it answers `fails` it is false. -/
theorem session_reading_filled (srv : Server) (snap : Snapshot) (decl : Declaration) (written run : List Fact)
    (gaps : List GapKind) (cap : Nat) (hview : RoleView srv) (hcol : Collected srv snap)
    (htrue : FactsTrue snap decl written) (hvalid : WrittenValid (makerKinds ++ answerKinds) written)
    (hdoc : DocumentCondition rules members written)
    (hrun : RunIsFilled rules gaps members cap written run) :
    (OwnRowOnly srv → Answers run "holds" → NoOtherSuperuser srv decl) ∧
    (OwnRowOnly srv → OwnRowSuffices srv →
      (Answers run "holds" → Su1 srv decl) ∧ (Answers run "fails" → ¬ Su1 srv decl)) :=
  session_served srv snap decl (seenByModel gaps members cap written) run hview hcol
    (factsTrue_seen snap decl gaps cap written htrue)
    (fillWritten_of_model (makerKinds ++ answerKinds) members gaps cap written members_declared_once hvalid)
    (documentCondition_seen rules members gaps cap written identity_unfilled hdoc) (runIs_of_filled hrun)

end Assure.PgDeclaredSu1
