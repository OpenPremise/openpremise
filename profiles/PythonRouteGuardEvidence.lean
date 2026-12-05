import profiles.RuleSetRunKeys
import profiles.PythonFlaskIdentityRules
import profiles.PythonDjangoIdentityRules

/-! A positive route word must come from an actual known fact of the selected relation.
The published rule tables determine which source evidence the fact must carry. These
results cover both unconditional and premise-bearing positive words. They concern the
reader's fact document. Connecting that document to a deployed application still
requires the declared framework, inventory and code premises of the public claim. -/

namespace Assure.PythonRouteGuardEvidence

open Assure.Vocab Assure.Ops Assure.RuleSet

private def literal (nv : String × String) : Predicate :=
  ⟨.literal, ⟨nv.1⟩, nv.2, [], none⟩

def positiveWords : List String :=
  ["holds", "holds_on_stated_machinery", "holds_on_assumed_machinery",
   "holds_on_stated_factory_calls", "holds_on_stated_machinery_and_factory_calls"]

private def Required (r : EachRule) (needs : List (String × String)) (guards : List (List Predicate)) : Prop :=
  ∀ row ∈ r.table.rows, row.reason_ref.getD "" ∈ positiveWords →
    (∀ nv ∈ needs, literal nv ∈ row.«when») ∧
    ∃ guard ∈ guards, ∀ p ∈ guard, p ∈ row.«when»

private theorem selectedEvidence {r : EachRule} {facts : List Fact} {a : Fact} {w : String}
    {needs : List (String × String)} {guards : List (List Predicate)}
    (required : Required r needs guards)
    (hex : r.expects = []) (hd : AnswerNamesDistinct r.keys r.stamp r.expects)
    (hs : "word" ∉ (stampValues r.stamp).map (·.1))
    (ha : a ∈ r.answers facts) (hw : a.getV "word" = some w) (positive : w ∈ positiveWords) :
    ∃ m ∈ facts, m.kind = r.relation ∧ m.status = .known ∧
      (∀ nv ∈ needs, m.getV nv.1 = some nv.2) ∧
      ∃ guard ∈ guards, ∀ p ∈ guard, p.holds m = .yes := by
  obtain ⟨_, group⟩ := base_answer_read_keys hex hd hs ha hw
  obtain ⟨_, row, m, hi, reason, hm, known, met, _⟩ := group.line
  obtain ⟨member, relation⟩ := group.members m hm
  have hr : row ∈ r.table.rows := List.mem_of_getElem? hi
  obtain ⟨inventory, guard, inGuards, evidence⟩ := required row hr (by simpa [reason] using positive)
  refine ⟨m, member, relation, known, ?_, guard, inGuards, ?_⟩
  · intro nv hn
    exact literal_yes (allHold_yes met (literal nv) (inventory nv hn))
  · intro nv hn
    exact allHold_yes met nv (evidence nv hn)

def flaskNeeds : List (String × String) :=
  [("listed", "closed"), ("app_objects_declared", "all")]

def djangoNeeds : List (String × String) :=
  [("l_routes_read", "complete"), ("s_settings_read", "complete"), ("mw_read", "complete")]

private def cmp (name value : String) (op : CmpOp) : Predicate :=
  ⟨.cmp, ⟨name⟩, value, [], some op⟩

def flaskGuards : List (List Predicate) :=
  [[literal ("operative_gate", "true"), literal ("footing_reach", "closes"), literal ("same_reduced", "one")],
   [literal ("decorator_guard", "true"), literal ("decorator_ends", "true")]]

def djangoGuards : List (List Predicate) :=
  [[literal ("verified_outer_denial", "true"), cmp "l_unviewed" "0" .le, cmp "mw_not_stock" "0" .le],
   [cmp "signin_decorators" "1" .ge, cmp "signin_decorators" "1" .le, cmp "decorators_uncredited" "0" .le],
   [literal ("ib_read", "complete"), literal ("ib_request", "true"), literal ("ib_answer", "true"),
    cmp "ib_unlisted" "0" .le]]

theorem flask_positive_has_inventory {facts : List Fact} {a : Fact} {w : String}
    (ha : a ∈ PythonFlaskIdentityRules.rule0.answers facts) (hw : a.getV "word" = some w)
    (positive : w ∈ positiveWords) :
    ∃ m ∈ facts, m.kind = "flask.route" ∧ m.status = .known ∧
      (∀ nv ∈ flaskNeeds, m.getV nv.1 = some nv.2) ∧
      ∃ guard ∈ flaskGuards, ∀ p ∈ guard, p.holds m = .yes := by
  apply selectedEvidence (r := PythonFlaskIdentityRules.rule0) (w := w) (a := a)
    (needs := flaskNeeds) (guards := flaskGuards) _ rfl _ _ ha hw positive
  · unfold Required
    decide
  · unfold AnswerNamesDistinct
    decide
  · decide

theorem django_positive_has_inventory {facts : List Fact} {a : Fact} {w : String}
    (ha : a ∈ PythonDjangoIdentityRules.rule0.answers facts) (hw : a.getV "word" = some w)
    (positive : w ∈ positiveWords) :
    ∃ m ∈ facts, m.kind = "django.entry_guard" ∧ m.status = .known ∧
      (∀ nv ∈ djangoNeeds, m.getV nv.1 = some nv.2) ∧
      ∃ guard ∈ djangoGuards, ∀ p ∈ guard, p.holds m = .yes := by
  apply selectedEvidence (r := PythonDjangoIdentityRules.rule0) (w := w) (a := a)
    (needs := djangoNeeds) (guards := djangoGuards) _ rfl _ _ ha hw positive
  · unfold Required
    decide
  · unfold AnswerNamesDistinct
    decide
  · decide


private def orderOf (r : EachRule) : List String :=
  r.table.rows.map fun row => row.reason_ref.getD ""

private theorem noPositiveFoldOfFail {r : EachRule} {facts : List Fact} {a x : Fact} {w : String} {i : Nat}
    (keyless : r.keys = []) (tab : r.table.rows = Fold.rowsFrom i (orderOf r)) (nd : (orderOf r).Nodup)
    (hd : AnswerNamesDistinct r.keys r.stamp r.expects) (hs : "word" ∉ (stampValues r.stamp).map (·.1))
    (early : ∀ word ∈ positiveWords, "fails" ∈ (orderOf r).takeWhile (fun y => y != word))
    (ha : a ∈ r.answers facts) (hw : a.getV "word" = some w)
    (hx : x ∈ facts) (hk : x.kind = r.relation) (hf : x.getV "word" = some "fails") :
    w ∉ positiveWords := by
  intro positive
  have result := fold_read keyless tab nd hd hs ha hw
  exact result.2.1 x hx hk "fails" (early w positive) hf

/-- A read failure blocks both unconditional and conditional positive words in the
production Flask route fold, even if other routes carry positive words. -/
theorem flask_fold_preserves_contradiction {facts : List Fact} {a x : Fact} {w : String}
    (ha : a ∈ PythonFlaskIdentityRules.rule1.answers facts) (hw : a.getV "word" = some w)
    (hx : x ∈ facts) (hk : x.kind = PythonFlaskIdentityRules.rule1.relation)
    (hf : x.getV "word" = some "fails") : w ∉ positiveWords := by
  apply noPositiveFoldOfFail (i := 0) rfl _ _ _ _ _ ha hw hx hk hf
  · decide
  · decide
  · unfold AnswerNamesDistinct
    decide
  · decide
  · decide

/-- The generated Django endpoint fold also refuses a positive word if any entry
already carries the read contradiction. No deployment assumption can erase that word. -/
theorem django_fold_preserves_contradiction {facts : List Fact} {a x : Fact} {w : String}
    (ha : a ∈ PythonDjangoIdentityRules.rule2.answers facts) (hw : a.getV "word" = some w)
    (hx : x ∈ facts) (hk : x.kind = PythonDjangoIdentityRules.rule2.relation)
    (hf : x.getV "word" = some "fails") : w ∉ positiveWords := by
  apply noPositiveFoldOfFail (i := 1) rfl _ _ _ _ _ ha hw hx hk hf
  · decide
  · decide
  · unfold AnswerNamesDistinct
    decide
  · decide
  · decide

end Assure.PythonRouteGuardEvidence
