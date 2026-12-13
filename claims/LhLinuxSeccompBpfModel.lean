/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_c/linux-seccomp-bpf.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
67e590f8ac8e35484d5d58609bca7d7675c77a0c40e4cd4c23367f86b36722e1.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhLinuxSeccompBpfModel

namespace Seccomp

abbrev Syscall := Nat
abbrev Trace := List Syscall

inductive Action where
  | killProcess
  | killThread
  | trap
  | errno
  | userNotif
  | trace
  | log
  | allow

def rank : Action -> Nat
  | Action.killProcess => 0
  | Action.killThread => 1
  | Action.trap => 2
  | Action.errno => 3
  | Action.userNotif => 4
  | Action.trace => 5
  | Action.log => 6
  | Action.allow => 7

def combine (a b : Action) : Action :=
  if rank a <= rank b then a else b

def actionRefines (candidate current : Action) : Prop :=
  rank candidate <= rank current

def actionListRefines : List Action -> List Action -> Prop
  | [], [] => True
  | [], _ :: _ => False
  | _ :: _, [] => False
  | a :: as, b :: bs => actionRefines a b /\ actionListRefines as bs

structure Filter where
  name : String
  evaluate : Syscall -> Action

def stackVerdict : List Filter -> Syscall -> Action
  | [], _ => Action.allow
  | f :: fs, s => combine (f.evaluate s) (stackVerdict fs s)

def traceVerdicts (fs : List Filter) : Trace -> List Action
  | [] => []
  | s :: t => stackVerdict fs s :: traceVerdicts fs t

def constantTrace (a : Action) : Trace -> List Action
  | [] => []
  | _ :: t => a :: constantTrace a t

def traceAllowed (fs : List Filter) : Trace -> Prop
  | [] => True
  | s :: t => stackVerdict fs s = Action.allow /\ traceAllowed fs t

structure Process where
  filters : List Filter

def install (p : Process) (f : Filter) : Process :=
  { filters := p.filters ++ [f] }

def fork (p : Process) : Process :=
  { filters := p.filters }

def exec (p : Process) : Process :=
  { filters := p.filters }

inductive Step : Process -> Process -> Prop where
  | install (p : Process) (f : Filter) : Step p (install p f)
  | fork (p : Process) : Step p (fork p)
  | exec (p : Process) : Step p (exec p)

inductive Reachable : Process -> Process -> Prop where
  | refl (p : Process) : Reachable p p
  | step (p q r : Process) : Step p q -> Reachable q r -> Reachable p r

end Seccomp

namespace Result1

private theorem rank_le_seven (a : Seccomp.Action) : Seccomp.rank a ≤ 7 := by
  cases a <;> decide

theorem stackVerdict_append_refines (fs : List Seccomp.Filter) (gs : List Seccomp.Filter) (s : Seccomp.Syscall) : Seccomp.actionRefines (Seccomp.stackVerdict (fs ++ gs) s) (Seccomp.stackVerdict fs s) := by
  induction fs with
  | nil =>
      change Seccomp.rank (Seccomp.stackVerdict gs s) ≤ 7
      exact rank_le_seven _
  | cons f fs ih =>
      change Seccomp.rank
          (Seccomp.combine (f.evaluate s) (Seccomp.stackVerdict (fs ++ gs) s)) ≤
        Seccomp.rank
          (Seccomp.combine (f.evaluate s) (Seccomp.stackVerdict fs s))
      change Seccomp.rank (Seccomp.stackVerdict (fs ++ gs) s) ≤
        Seccomp.rank (Seccomp.stackVerdict fs s) at ih
      simp only [Seccomp.combine]
      split <;> split <;> omega

end Result1

namespace Result2

theorem stackVerdict_killProcess_of_mem (fs : List Seccomp.Filter) (f : Seccomp.Filter) (s : Seccomp.Syscall) (hf : f.evaluate s = Seccomp.Action.killProcess) (hmem : f ∈ fs) : Seccomp.stackVerdict fs s = Seccomp.Action.killProcess := by
  induction fs with
  | nil => simp at hmem
  | cons g gs ih =>
      simp only [List.mem_cons] at hmem
      rcases hmem with rfl | hmem
      · simp [Seccomp.stackVerdict, hf, Seccomp.combine, Seccomp.rank]
      · rw [Seccomp.stackVerdict, ih hmem]
        generalize g.evaluate s = a
        cases a <;> rfl

end Result2

namespace Result3

theorem stackVerdict_rank_le_of_mem (fs : List Seccomp.Filter) (f : Seccomp.Filter) (s : Seccomp.Syscall) (hmem : f ∈ fs) : Seccomp.rank (Seccomp.stackVerdict fs s) <= Seccomp.rank (f.evaluate s) := by
  have rank_combine_le_left (a b : Seccomp.Action) :
      Seccomp.rank (Seccomp.combine a b) <= Seccomp.rank a := by
    unfold Seccomp.combine
    split
    · exact Nat.le_refl _
    · omega
  have rank_combine_le_right (a b : Seccomp.Action) :
      Seccomp.rank (Seccomp.combine a b) <= Seccomp.rank b := by
    unfold Seccomp.combine
    split
    · assumption
    · exact Nat.le_refl _
  induction fs with
  | nil => cases hmem
  | cons g gs ih =>
      simp only [List.mem_cons] at hmem
      cases hmem with
      | inl hfg =>
          subst f
          simpa only [Seccomp.stackVerdict] using
            rank_combine_le_left (g.evaluate s) (Seccomp.stackVerdict gs s)
      | inr hmem =>
          exact Nat.le_trans
            (rank_combine_le_right (g.evaluate s) (Seccomp.stackVerdict gs s))
            (ih hmem)

end Result3

namespace Result4

theorem stackVerdict_result_mem_or_allow (fs : List Seccomp.Filter) (s : Seccomp.Syscall) : Seccomp.stackVerdict fs s = Seccomp.Action.allow \/ Exists (fun f : Seccomp.Filter => f ∈ fs /\ f.evaluate s = Seccomp.stackVerdict fs s) := by
  induction fs with
  | nil =>
      exact Or.inl rfl
  | cons f fs ih =>
      simp only [Seccomp.stackVerdict]
      by_cases h : Seccomp.rank (f.evaluate s) <= Seccomp.rank (Seccomp.stackVerdict fs s)
      · have hcomb : Seccomp.combine (f.evaluate s) (Seccomp.stackVerdict fs s) = f.evaluate s := by
          simp [Seccomp.combine, h]
        rw [hcomb]
        exact Or.inr ⟨f, by simp, rfl⟩
      · have hcomb : Seccomp.combine (f.evaluate s) (Seccomp.stackVerdict fs s) = Seccomp.stackVerdict fs s := by
          simp [Seccomp.combine, h]
        rw [hcomb]
        rcases ih with hallow | ⟨g, hgmem, hgeval⟩
        · exact Or.inl hallow
        · exact Or.inr ⟨g, by simp [hgmem], hgeval⟩

end Result4

end LhLinuxSeccompBpfModel

namespace LhLinuxSeccompBpfModel.Check

open Seccomp

-- Ordinals in the closed name table, independent of the machine ABI.
abbrev Input := Action × List Syscall

def filterFor (i : Input) : Filter :=
  ⟨"baseline", fun n => if n ∈ i.2 then .allow else i.1⟩

def compliant (i : Input) : Bool :=
  decide (rank i.1 ≤ rank .errno) && i.2.all (fun n => decide (n < 11))

theorem beyond_baseline (i : Input) (ok : compliant i = true)
    (rest : List Filter) (n : Syscall) (outside : 11 ≤ n) :
    rank (stackVerdict (filterFor i :: rest) n) ≤ rank .errno := by
  simp only [compliant, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at ok
  have absent : n ∉ i.2 := fun h => Nat.not_lt_of_ge outside (ok.2 n h)
  have bound := Result3.stackVerdict_rank_le_of_mem (filterFor i :: rest) (filterFor i) n (by simp)
  simp [filterFor, absent] at bound
  exact Nat.le_trans bound ok.1

end LhLinuxSeccompBpfModel.Check
