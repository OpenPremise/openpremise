/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_c/linux-nftables-chain.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
e6373d38edbfeb92426d39eaf2a0a5d89e8c3ca3c73586d2fdd1eb8451d9bd09.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhLinuxNftablesChainModel

namespace Nftables

inductive CtState where
  | new
  | established
  | invalid
  deriving Repr, DecidableEq, BEq

inductive Hook where
  | prerouting
  | input
  | forward
  | output
  | postrouting
  deriving Repr, DecidableEq, BEq

inductive Action where
  | accept
  | drop
  | jump (target : Nat)
  | ret
  | cont
  deriving Repr, DecidableEq, BEq

inductive Policy where
  | accept
  | drop
  deriving Repr, DecidableEq, BEq

inductive Outcome where
  | accept
  | drop
  | fallthrough
  deriving Repr, DecidableEq, BEq

inductive Decision where
  | accept
  | drop
  deriving Repr, DecidableEq, BEq

structure Packet where
  ct : CtState
  mark : Nat
  ingress : Nat
  len : Nat
  deriving Repr, DecidableEq, BEq

structure Rule where
  state : Option CtState
  mark : Option Nat
  ingress : Option Nat
  action : Action
  deriving Repr, DecidableEq, BEq

structure Chain where
  name : Nat
  rules : List Rule
  deriving Repr

structure BaseChain where
  hook : Hook
  priority : Int
  policy : Policy
  rules : List Rule
  deriving Repr

structure Program where
  chains : List Chain
  bases : List BaseChain
  deriving Repr

def stateMatches : Option CtState → CtState → Bool
  | none, _ => true
  | some wanted, actual => wanted == actual

def markMatches : Option Nat → Nat → Bool
  | none, _ => true
  | some wanted, actual => wanted == actual

def ingressMatches : Option Nat → Nat → Bool
  | none, _ => true
  | some wanted, actual => wanted == actual

def Rule.hits (r : Rule) (p : Packet) : Bool :=
  stateMatches r.state p.ct &&
    markMatches r.mark p.mark &&
    ingressMatches r.ingress p.ingress

def lookupChain : List Chain → Nat → Option Chain
  | [], _ => none
  | c :: cs, target =>
      if c.name = target then some c else lookupChain cs target

-- Fuel exhaustion is fail-closed.  The stack contains caller rule suffixes
-- saved by JUMP.  Reaching the end of a jumped-to chain, or RETURN, resumes
-- the caller.  ACCEPT and DROP propagate immediately.
def evalAux (chains : List Chain) (p : Packet) :
    Nat → List (List Rule) → List Rule → Outcome
  | 0, _, _ => Outcome.drop
  | fuel + 1, stack, [] =>
      match stack with
      | [] => Outcome.fallthrough
      | next :: rest => evalAux chains p fuel rest next
  | fuel + 1, stack, r :: rs =>
      if r.hits p = true then
        match r.action with
        | Action.accept => Outcome.accept
        | Action.drop => Outcome.drop
        | Action.cont => evalAux chains p fuel stack rs
        | Action.ret =>
            match stack with
            | [] => Outcome.fallthrough
            | next :: rest => evalAux chains p fuel rest next
        | Action.jump target =>
            match lookupChain chains target with
            | none => Outcome.drop
            | some ch => evalAux chains p fuel (rs :: stack) ch.rules
      else
        evalAux chains p fuel stack rs

def evalRules (chains : List Chain) (p : Packet)
    (fuel : Nat) (rules : List Rule) : Outcome :=
  evalAux chains p fuel [] rules

def decideWith (chains : List Chain) (p : Packet) (fuel : Nat)
    (policy : Policy) (rules : List Rule) : Decision :=
  match evalRules chains p fuel rules with
  | Outcome.accept => Decision.accept
  | Outcome.drop => Decision.drop
  | Outcome.fallthrough =>
      match policy with
      | Policy.accept => Decision.accept
      | Policy.drop => Decision.drop

def decideBase (chains : List Chain) (p : Packet)
    (fuel : Nat) (b : BaseChain) : Decision :=
  decideWith chains p fuel b.policy b.rules

-- A base-chain ACCEPT permits traversal to continue.  A DROP terminates the
-- complete traversal, so later hooks cannot resurrect the packet.
def evalBases (chains : List Chain) (p : Packet) (fuel : Nat) :
    List BaseChain → Decision
  | [] => Decision.accept
  | b :: bs =>
      match decideBase chains p fuel b with
      | Decision.drop => Decision.drop
      | Decision.accept => evalBases chains p fuel bs

def Hook.rank : Hook → Nat
  | Hook.prerouting => 0
  | Hook.input => 1
  | Hook.forward => 2
  | Hook.output => 3
  | Hook.postrouting => 4

def BaseLE (a b : BaseChain) : Prop :=
  a.hook.rank < b.hook.rank ∨
    (a.hook.rank = b.hook.rank ∧ a.priority <= b.priority)

def baseBefore (a b : BaseChain) : Bool :=
  if a.hook.rank < b.hook.rank then
    true
  else if a.hook.rank = b.hook.rank ∧ a.priority <= b.priority then
    true
  else
    false

def OrderedBases : List BaseChain → Prop
  | [] => True
  | [_] => True
  | a :: b :: rest => BaseLE a b ∧ OrderedBases (b :: rest)

def insertBase (x : BaseChain) : List BaseChain → List BaseChain
  | [] => [x]
  | y :: ys =>
      if baseBefore x y = true then
        x :: y :: ys
      else
        y :: insertBase x ys

def orderBases : List BaseChain → List BaseChain
  | [] => []
  | b :: bs => insertBase b (orderBases bs)

def mkProgram (chains : List Chain) (bases : List BaseChain) : Program :=
  { chains := chains, bases := orderBases bases }

def runProgram (prog : Program) (p : Packet) (fuel : Nat) : Decision :=
  evalBases prog.chains p fuel prog.bases

def Accepts (prog : Program) (p : Packet) (fuel : Nat) : Prop :=
  runProgram prog p fuel = Decision.accept

def actionJumpFree : Action → Bool
  | Action.jump _ => false
  | _ => true

def jumpFreeRules : List Rule → Bool
  | [] => true
  | r :: rs => actionJumpFree r.action && jumpFreeRules rs

def dropInvalid : Rule :=
  { state := some CtState.invalid
    mark := none
    ingress := none
    action := Action.drop }

def dropAll : Rule :=
  { state := none
    mark := none
    ingress := none
    action := Action.drop }

def invalidGuardBase (laterRules : List Rule) : BaseChain :=
  { hook := Hook.prerouting
    priority := -400
    policy := Policy.drop
    rules := dropInvalid :: laterRules }

def tightenBase (b : BaseChain) : BaseChain :=
  { b with rules := b.rules ++ [dropAll] }

end Nftables

namespace Result1

private theorem evalAux_accept_witness
    (chains : List Nftables.Chain) (p : Nftables.Packet) :
    ∀ (fuel : Nat) (rules : List Nftables.Rule),
      Nftables.jumpFreeRules rules = true →
      Nftables.evalAux chains p fuel [] rules = Nftables.Outcome.accept →
      ∃ r : Nftables.Rule, r ∈ rules ∧ r.action = Nftables.Action.accept ∧
        r.hits p = true := by
  intro fuel
  induction fuel with
  | zero =>
      intro rules _hjf h
      simp [Nftables.evalAux] at h
  | succ fuel ih =>
      intro rules
      cases rules with
      | nil =>
          intro _hjf h
          simp [Nftables.evalAux] at h
      | cons r rs =>
          intro hjf h
          have hparts :
              Nftables.actionJumpFree r.action = true ∧
                Nftables.jumpFreeRules rs = true := by
            simpa only [Nftables.jumpFreeRules, Bool.and_eq_true] using hjf
          have htail : Nftables.jumpFreeRules rs = true := hparts.2
          by_cases hhit : r.hits p = true
          · cases hra : r.action with
            | accept =>
                exact ⟨r, by simp, hra, hhit⟩
            | drop =>
                simp [Nftables.evalAux, hhit, hra] at h
            | jump _target =>
                have ha : Nftables.actionJumpFree r.action = true := hparts.1
                simp [hra, Nftables.actionJumpFree] at ha
            | ret =>
                simp [Nftables.evalAux, hhit, hra] at h
            | cont =>
                simp [Nftables.evalAux, hhit, hra] at h
                obtain ⟨w, hw, hwa, hwh⟩ := ih rs htail h
                exact ⟨w, by simp [hw], hwa, hwh⟩
          · simp [Nftables.evalAux, hhit] at h
            obtain ⟨w, hw, hwa, hwh⟩ := ih rs htail h
            exact ⟨w, by simp [hw], hwa, hwh⟩

theorem Nftables.default_drop_accept_witness (chains : List Nftables.Chain) (p : Nftables.Packet) (fuel : Nat) (rules : List Nftables.Rule) (hjf : Nftables.jumpFreeRules rules = true) (hacc : Nftables.decideWith chains p fuel Nftables.Policy.drop rules = Nftables.Decision.accept) : ∃ r : Nftables.Rule, r ∈ rules ∧ r.action = Nftables.Action.accept ∧ r.hits p = true := by
  have hEval : Nftables.evalRules chains p fuel rules = Nftables.Outcome.accept := by
    unfold Nftables.decideWith at hacc
    cases hres : Nftables.evalRules chains p fuel rules with
    | accept => rfl
    | drop => simp [hres] at hacc
    | fallthrough => simp [hres] at hacc
  have hAux : Nftables.evalAux chains p fuel [] rules = Nftables.Outcome.accept := by
    simpa only [Nftables.evalRules] using hEval
  exact evalAux_accept_witness chains p fuel rules hjf hAux

end Result1

namespace Result2

private theorem evalAux_empty_jumpFree_not_accept
    (chains : List Nftables.Chain) (p : Nftables.Packet) :
    ∀ (fuel : Nat) (rules : List Nftables.Rule),
      Nftables.jumpFreeRules rules = true →
      (∀ r : Nftables.Rule, r ∈ rules →
        r.action = Nftables.Action.accept → r.hits p = false) →
      Nftables.evalAux chains p fuel [] rules ≠ Nftables.Outcome.accept := by
  intro fuel
  induction fuel with
  | zero =>
      intro rules _ _
      simp [Nftables.evalAux]
  | succ fuel ih =>
      intro rules hjf hna
      cases rules with
      | nil =>
          simp [Nftables.evalAux]
      | cons r rs =>
          have hjf_parts :
              Nftables.actionJumpFree r.action = true ∧
                Nftables.jumpFreeRules rs = true := by
            simpa [Nftables.jumpFreeRules] using hjf
          have hna_rs :
              ∀ s : Nftables.Rule, s ∈ rs →
                s.action = Nftables.Action.accept → s.hits p = false := by
            intro s hs hacc
            exact hna s (by simp [hs]) hacc
          by_cases hhit : r.hits p = true
          · cases haction : r.action with
            | accept =>
                have hf := hna r (by simp) haction
                simp [hhit] at hf
            | drop =>
                simp [Nftables.evalAux, hhit, haction]
            | jump target =>
                have hja := hjf_parts.1
                simp [haction, Nftables.actionJumpFree] at hja
            | ret =>
                simp [Nftables.evalAux, hhit, haction]
            | cont =>
                simpa [Nftables.evalAux, hhit, haction] using
                  (ih rs hjf_parts.2 hna_rs)
          · simpa [Nftables.evalAux, hhit] using
              (ih rs hjf_parts.2 hna_rs)

theorem Nftables.default_drop_without_matching_accept (chains : List Nftables.Chain) (p : Nftables.Packet) (fuel : Nat) (rules : List Nftables.Rule) (hjf : Nftables.jumpFreeRules rules = true) (hna : ∀ r : Nftables.Rule, r ∈ rules → r.action = Nftables.Action.accept → r.hits p = false) : Nftables.decideWith chains p fuel Nftables.Policy.drop rules = Nftables.Decision.drop := by
  have hno :=
    evalAux_empty_jumpFree_not_accept chains p fuel rules hjf hna
  unfold Nftables.decideWith Nftables.evalRules
  cases h : Nftables.evalAux chains p fuel [] rules with
  | accept => exact (hno h).elim
  | drop => rfl
  | fallthrough => rfl

end Result2

namespace Result3

theorem Nftables.drop_base_absorbs_suffix (chains : List Nftables.Chain) (p : Nftables.Packet) (fuel : Nat) (pre post : List Nftables.BaseChain) (b : Nftables.BaseChain) (hdrop : Nftables.decideBase chains p fuel b = Nftables.Decision.drop) : Nftables.evalBases chains p fuel (pre ++ (b :: post)) = Nftables.Decision.drop := by
  induction pre with
  | nil =>
      simp [Nftables.evalBases, hdrop]
  | cons a pre ih =>
      simp only [List.cons_append, Nftables.evalBases]
      cases h : Nftables.decideBase chains p fuel a with
      | accept => exact ih
      | drop => rfl

end Result3

namespace Result4

theorem Nftables.matching_drop_rule_forces_base_drop (chains : List Nftables.Chain) (p : Nftables.Packet) (fuel : Nat) (policy : Nftables.Policy) (pre post : List Nftables.Rule) (r : Nftables.Rule) (hmiss : ∀ q : Nftables.Rule, q ∈ pre → q.hits p = false) (hhit : r.hits p = true) (haction : r.action = Nftables.Action.drop) : Nftables.decideWith chains p fuel policy (pre ++ (r :: post)) = Nftables.Decision.drop := by
  have key : ∀ (pre : List Nftables.Rule) (fuel : Nat)
      (stack : List (List Nftables.Rule)),
      (∀ q ∈ pre, q.hits p = false) →
      Nftables.evalAux chains p fuel stack (pre ++ r :: post) =
        Nftables.Outcome.drop := by
    intro pre
    induction pre with
    | nil =>
        intro fuel stack _hmiss
        cases fuel with
        | zero => rfl
        | succ fuel =>
            simp [Nftables.evalAux, hhit, haction]
    | cons q pre ih =>
        intro fuel stack hmiss
        cases fuel with
        | zero => rfl
        | succ fuel =>
            have hq : q.hits p = false := hmiss q (by simp)
            have hpre : ∀ q' ∈ pre, q'.hits p = false := by
              intro q' hq'
              exact hmiss q' (by simp [hq'])
            simpa [Nftables.evalAux, hq] using ih fuel stack hpre
  have h := key pre fuel [] hmiss
  simp [Nftables.decideWith, Nftables.evalRules, h]

end Result4

end LhLinuxNftablesChainModel

namespace LhLinuxNftablesChainModel.Check

open Nftables

abbrev Input := Policy × List Rule

def denies (i : Input) (ct : CtState) : Bool :=
  decide (decideWith [] ⟨ct, 0, 0, 0⟩ (i.2.length + 1) i.1 i.2 = Decision.drop)

def compliant (i : Input) : Bool :=
  decide (i.1 = Policy.drop) && jumpFreeRules i.2 && denies i .new && denies i .invalid

theorem accepted_has_rule (i : Input) (ok : compliant i = true) (p : Packet)
    (acc : decideWith [] p (i.2.length + 1) .drop i.2 = Decision.accept) :
    ∃ r ∈ i.2, r.action = Action.accept ∧ r.hits p = true := by
  simp only [compliant, Bool.and_eq_true] at ok
  exact Result1.Nftables.default_drop_accept_witness [] p _ i.2 ok.1.1.2 acc

end LhLinuxNftablesChainModel.Check
