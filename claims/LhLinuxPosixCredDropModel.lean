/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_c/linux-posix-cred-drop.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
95955412e1b3190b327723c9c101966b0eae0186086ca115be61d89ba6fa5f80.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhLinuxPosixCredDropModel

namespace LinuxCred

/- CAP_SETUID is the only capability bit tracked; the two capability fields
   record its membership in the effective and permitted sets.  The model uses
   default securebits.  `execve` denotes an ordinary image with no setuid bit
   and no file capabilities, while retaining Linux's root-special capability
   handling when the real or effective UID is zero. -/

structure Cred where
  ruid : Nat
  euid : Nat
  suid : Nat
  fsuid : Nat
  cap_effective : Bool
  cap_permitted : Bool
  dumpable : Bool
  deriving Repr, DecidableEq

inductive Op where
  | setuid (target : Nat)
  | seteuid (target : Nat)
  | setresuid (ruidArg euidArg suidArg : Option Nat)
  | execve
  deriving Repr, DecidableEq

abbrev Trace := List Op

def resolveUid (current : Nat) (arg : Option Nat) : Nat :=
  match arg with
  | none => current
  | some uid => uid

/- With no effective CAP_SETUID, each changed setresuid component must name
   one of the three old user IDs; `none` represents the -1 "leave unchanged"
   argument. -/
def uidArgAllowed (c : Cred) (arg : Option Nat) : Bool :=
  match arg with
  | none => true
  | some uid => uid == c.ruid || uid == c.euid || uid == c.suid

def setuid (target : Nat) (c : Cred) : Option Cred :=
  if c.cap_effective then
    some {
      ruid := target,
      euid := target,
      suid := target,
      fsuid := target,
      cap_effective := if target == 0 then c.cap_effective else false,
      cap_permitted := if target == 0 then c.cap_permitted else false,
      dumpable := c.dumpable
    }
  else if target == c.ruid || target == c.suid then
    some { c with euid := target, fsuid := target }
  else
    none

def seteuid (target : Nat) (c : Cred) : Option Cred :=
  if c.cap_effective then
    some { c with
      euid := target,
      fsuid := target,
      cap_effective := if target == 0 then c.cap_effective else false,
      cap_permitted := if target == 0 then c.cap_permitted else false
    }
  else if target == c.ruid || target == c.suid then
    some { c with euid := target, fsuid := target }
  else
    none

def setresuid (rArg eArg sArg : Option Nat) (c : Cred) : Option Cred :=
  let newRuid := resolveUid c.ruid rArg
  let newEuid := resolveUid c.euid eArg
  let newSuid := resolveUid c.suid sArg
  if c.cap_effective then
    some {
      ruid := newRuid,
      euid := newEuid,
      suid := newSuid,
      fsuid := newEuid,
      cap_effective :=
        if newRuid == 0 || newEuid == 0 || newSuid == 0 then
          c.cap_effective
        else
          false,
      cap_permitted :=
        if newRuid == 0 || newEuid == 0 || newSuid == 0 then
          c.cap_permitted
        else
          false,
      dumpable := c.dumpable
    }
  else if uidArgAllowed c rArg && uidArgAllowed c eArg && uidArgAllowed c sArg then
    some { c with
      ruid := newRuid,
      euid := newEuid,
      suid := newSuid,
      fsuid := newEuid
    }
  else
    none

def execve (c : Cred) : Cred :=
  if c.ruid == 0 || c.euid == 0 then
    { c with
      cap_effective := true,
      cap_permitted := true,
      dumpable := true
    }
  else
    { c with
      cap_effective := false,
      cap_permitted := false,
      dumpable := true
    }

def NoRootUid (c : Cred) : Prop :=
  c.ruid ≠ 0 ∧ c.euid ≠ 0 ∧ c.suid ≠ 0

/- The effective-only invariant is intentionally independent of
   cap_permitted: retaining a permitted bit cannot restore the effective bit
   in this transition system. -/
def EffectiveDropped (c : Cred) : Prop :=
  NoRootUid c ∧ c.cap_effective = false

def CapSetuidDropped (c : Cred) : Prop :=
  c.cap_effective = false ∧ c.cap_permitted = false

def Dropped (c : Cred) : Prop :=
  NoRootUid c ∧ CapSetuidDropped c

def step (c : Cred) (op : Op) : Option Cred :=
  match op with
  | Op.setuid target => setuid target c
  | Op.seteuid target => seteuid target c
  | Op.setresuid rArg eArg sArg => setresuid rArg eArg sArg c
  | Op.execve => some (execve c)

/- `Run c ops c'` is the successful-transition semantics of a complete trace.
   Failed system calls do not produce a successor state. -/
inductive Run : Cred → Trace → Cred → Prop where
  | nil {c : Cred} : Run c [] c
  | cons {c c' c'' : Cred} {op : Op} {ops : Trace} :
      step c op = some c' →
      Run c' ops c'' →
      Run c (op :: ops) c''

def SafeFrom (c : Cred) : Prop :=
  ∀ (ops : Trace) (c' : Cred), Run c ops c' → Dropped c'

end LinuxCred

namespace Result1

theorem root_setresuid_drop_irreversible (c c' c'' : LinuxCred.Cred) (uid : Nat) (ops : LinuxCred.Trace) (huid : uid ≠ 0) (hcap : c.cap_effective = true) (hstep : LinuxCred.setresuid (some uid) (some uid) (some uid) c = some c') (hrun : LinuxCred.Run c' ops c'') : LinuxCred.Dropped c'' := by
  have huid0 : (uid == 0) = false := by
    simp [huid]
  have hdrop0 : LinuxCred.Dropped c' := by
    simp [LinuxCred.setresuid, LinuxCred.resolveUid, hcap, huid0] at hstep
    cases hstep
    exact ⟨⟨huid, huid, huid⟩, ⟨rfl, rfl⟩⟩
  have hmain : ∀ (ops : LinuxCred.Trace) {a b : LinuxCred.Cred},
      LinuxCred.Run a ops b → LinuxCred.Dropped a → LinuxCred.Dropped b := by
    intro ops
    induction ops with
    | nil =>
        intro a b hr hd
        cases hr
        exact hd
    | cons op ops ih =>
        intro a b hr hd
        cases hr with
        | cons hs hr' =>
            refine ih hr' ?_
            have hr : a.ruid ≠ 0 := hd.1.1
            have he : a.euid ≠ 0 := hd.1.2.1
            have hsuid : a.suid ≠ 0 := hd.1.2.2
            have heff : a.cap_effective = false := hd.2.1
            have hperm : a.cap_permitted = false := hd.2.2
            cases op with
            | setuid target =>
                simp only [LinuxCred.step] at hs
                by_cases ht : target = a.ruid ∨ target = a.suid
                · have hcond : (target == a.ruid || target == a.suid) = true := by
                    cases ht with
                    | inl htr => simp [htr]
                    | inr hts => simp [hts]
                  have ht0 : target ≠ 0 := by
                    cases ht with
                    | inl htr => simpa [htr] using hr
                    | inr hts => simpa [hts] using hsuid
                  simp [LinuxCred.setuid, heff, hcond] at hs
                  cases hs
                  exact ⟨⟨hr, ht0, hsuid⟩, ⟨rfl, hperm⟩⟩
                · have htr : target ≠ a.ruid := by
                    intro h
                    exact ht (Or.inl h)
                  have hts : target ≠ a.suid := by
                    intro h
                    exact ht (Or.inr h)
                  have hcond : (target == a.ruid || target == a.suid) = false := by
                    simp [htr, hts]
                  simp [LinuxCred.setuid, heff, hcond] at hs
            | seteuid target =>
                simp only [LinuxCred.step] at hs
                by_cases ht : target = a.ruid ∨ target = a.suid
                · have hcond : (target == a.ruid || target == a.suid) = true := by
                    cases ht with
                    | inl htr => simp [htr]
                    | inr hts => simp [hts]
                  have ht0 : target ≠ 0 := by
                    cases ht with
                    | inl htr => simpa [htr] using hr
                    | inr hts => simpa [hts] using hsuid
                  simp [LinuxCred.seteuid, heff, hcond] at hs
                  cases hs
                  exact ⟨⟨hr, ht0, hsuid⟩, ⟨rfl, hperm⟩⟩
                · have htr : target ≠ a.ruid := by
                    intro h
                    exact ht (Or.inl h)
                  have hts : target ≠ a.suid := by
                    intro h
                    exact ht (Or.inr h)
                  have hcond : (target == a.ruid || target == a.suid) = false := by
                    simp [htr, hts]
                  simp [LinuxCred.seteuid, heff, hcond] at hs
            | setresuid rArg eArg sArg =>
                simp only [LinuxCred.step] at hs
                by_cases ha :
                  (LinuxCred.uidArgAllowed a rArg &&
                    LinuxCred.uidArgAllowed a eArg &&
                    LinuxCred.uidArgAllowed a sArg) = true
                · simp only [Bool.and_eq_true] at ha
                  have har : LinuxCred.uidArgAllowed a rArg = true := ha.1.1
                  have hae : LinuxCred.uidArgAllowed a eArg = true := ha.1.2
                  have has : LinuxCred.uidArgAllowed a sArg = true := ha.2
                  have hcond :
                      (LinuxCred.uidArgAllowed a rArg &&
                        LinuxCred.uidArgAllowed a eArg &&
                        LinuxCred.uidArgAllowed a sArg) = true := by
                    simp [har, hae, has]
                  simp [LinuxCred.setresuid, heff, hcond] at hs
                  cases hs
                  have resolve_ne : ∀ (current : Nat), current ≠ 0 →
                      ∀ (arg : Option Nat),
                        LinuxCred.uidArgAllowed a arg = true →
                        LinuxCred.resolveUid current arg ≠ 0 := by
                    intro current hc arg harg
                    cases arg with
                    | none => exact hc
                    | some x =>
                        simp only [LinuxCred.resolveUid]
                        have hx : (x = a.ruid ∨ x = a.euid) ∨ x = a.suid := by
                          simpa [LinuxCred.uidArgAllowed] using harg
                        rcases hx with (hxr | hxe) | hxs
                        · simpa [hxr] using hr
                        · simpa [hxe] using he
                        · simpa [hxs] using hsuid
                  exact
                    ⟨⟨resolve_ne a.ruid hr rArg har,
                        resolve_ne a.euid he eArg hae,
                        resolve_ne a.suid hsuid sArg has⟩,
                      ⟨rfl, hperm⟩⟩
                · have hcond :
                      (LinuxCred.uidArgAllowed a rArg &&
                        LinuxCred.uidArgAllowed a eArg &&
                        LinuxCred.uidArgAllowed a sArg) = false := by
                    cases hb :
                        (LinuxCred.uidArgAllowed a rArg &&
                          LinuxCred.uidArgAllowed a eArg &&
                          LinuxCred.uidArgAllowed a sArg) with
                    | false => rfl
                    | true => exact (ha hb).elim
                  simp [LinuxCred.setresuid, heff, hcond] at hs
            | execve =>
                have hr0 : (a.ruid == 0) = false := by
                  simp [hr]
                have he0 : (a.euid == 0) = false := by
                  simp [he]
                simp [LinuxCred.step, LinuxCred.execve, hr0, he0] at hs
                cases hs
                exact ⟨⟨hr, he, hsuid⟩, ⟨rfl, rfl⟩⟩
  exact hmain ops hrun hdrop0

end Result1

namespace Result2

private theorem resolveUid_ne_zero_of_allowed {c : LinuxCred.Cred}
    (hc : LinuxCred.NoRootUid c) (arg : Option Nat) (current : Nat)
    (hcur : current ≠ 0)
    (hallowed : LinuxCred.uidArgAllowed c arg = true) :
    LinuxCred.resolveUid current arg ≠ 0 := by
  cases arg with
  | none =>
      simpa [LinuxCred.resolveUid] using hcur
  | some uid =>
      have h : (uid = c.ruid ∨ uid = c.euid) ∨ uid = c.suid := by
        simpa only [LinuxCred.uidArgAllowed, Bool.or_eq_true, beq_iff_eq] using hallowed
      cases h with
      | inl h12 =>
          cases h12 with
          | inl h =>
              simpa [LinuxCred.resolveUid, h] using hc.1
          | inr h =>
              simpa [LinuxCred.resolveUid, h] using hc.2.1
      | inr h =>
          simpa [LinuxCred.resolveUid, h] using hc.2.2

private theorem dropped_step {c d : LinuxCred.Cred} {op : LinuxCred.Op}
    (hd : LinuxCred.Dropped c) (h : LinuxCred.step c op = some d) :
    LinuxCred.Dropped d := by
  have hr : c.ruid ≠ 0 := hd.1.1
  have he : c.euid ≠ 0 := hd.1.2.1
  have hs : c.suid ≠ 0 := hd.1.2.2
  have hce : c.cap_effective = false := hd.2.1
  have hcp : c.cap_permitted = false := hd.2.2
  have hnc : ¬ (c.cap_effective = true) := by
    simp [hce]
  cases op with
  | setuid target =>
      change LinuxCred.setuid target c = some d at h
      unfold LinuxCred.setuid at h
      rw [ite_eq_right hnc] at h
      by_cases hcond : (target == c.ruid || target == c.suid) = true
      · rw [ite_eq_left hcond] at h
        injection h with hEq
        subst d
        have ht : target = c.ruid ∨ target = c.suid := by
          simpa only [Bool.or_eq_true, beq_iff_eq] using hcond
        have ht0 : target ≠ 0 := by
          cases ht with
          | inl htr => simpa [htr] using hr
          | inr hts => simpa [hts] using hs
        exact ⟨⟨hr, ht0, hs⟩, hce, hcp⟩
      · rw [ite_eq_right hcond] at h
        simp at h
  | seteuid target =>
      change LinuxCred.seteuid target c = some d at h
      unfold LinuxCred.seteuid at h
      rw [ite_eq_right hnc] at h
      by_cases hcond : (target == c.ruid || target == c.suid) = true
      · rw [ite_eq_left hcond] at h
        injection h with hEq
        subst d
        have ht : target = c.ruid ∨ target = c.suid := by
          simpa only [Bool.or_eq_true, beq_iff_eq] using hcond
        have ht0 : target ≠ 0 := by
          cases ht with
          | inl htr => simpa [htr] using hr
          | inr hts => simpa [hts] using hs
        exact ⟨⟨hr, ht0, hs⟩, hce, hcp⟩
      · rw [ite_eq_right hcond] at h
        simp at h
  | setresuid rArg eArg sArg =>
      change LinuxCred.setresuid rArg eArg sArg c = some d at h
      unfold LinuxCred.setresuid at h
      dsimp only at h
      rw [ite_eq_right hnc] at h
      by_cases hcond :
          (LinuxCred.uidArgAllowed c rArg && LinuxCred.uidArgAllowed c eArg &&
            LinuxCred.uidArgAllowed c sArg) = true
      · rw [ite_eq_left hcond] at h
        injection h with hEq
        subst d
        have hall :
            (LinuxCred.uidArgAllowed c rArg = true ∧
              LinuxCred.uidArgAllowed c eArg = true) ∧
            LinuxCred.uidArgAllowed c sArg = true := by
          simpa only [Bool.and_eq_true] using hcond
        have hrA : LinuxCred.uidArgAllowed c rArg = true := hall.1.1
        have heA : LinuxCred.uidArgAllowed c eArg = true := hall.1.2
        have hsA : LinuxCred.uidArgAllowed c sArg = true := hall.2
        have hnr : LinuxCred.resolveUid c.ruid rArg ≠ 0 :=
          resolveUid_ne_zero_of_allowed ⟨hr, he, hs⟩ rArg c.ruid hr hrA
        have hne : LinuxCred.resolveUid c.euid eArg ≠ 0 :=
          resolveUid_ne_zero_of_allowed ⟨hr, he, hs⟩ eArg c.euid he heA
        have hns : LinuxCred.resolveUid c.suid sArg ≠ 0 :=
          resolveUid_ne_zero_of_allowed ⟨hr, he, hs⟩ sArg c.suid hs hsA
        exact ⟨⟨hnr, hne, hns⟩, hce, hcp⟩
      · rw [ite_eq_right hcond] at h
        simp at h
  | execve =>
      change some (LinuxCred.execve c) = some d at h
      injection h with hEq
      subst d
      have hr0 : (c.ruid == 0) = false := by
        simpa using hr
      have he0 : (c.euid == 0) = false := by
        simpa using he
      simp [LinuxCred.execve, hr0, he0, LinuxCred.Dropped,
        LinuxCred.NoRootUid, LinuxCred.CapSetuidDropped, hr, he, hs]

private theorem dropped_run {c : LinuxCred.Cred} {ops : LinuxCred.Trace}
    {d : LinuxCred.Cred} (hrun : LinuxCred.Run c ops d) :
    LinuxCred.Dropped c → LinuxCred.Dropped d := by
  induction hrun with
  | nil =>
      intro hd
      exact hd
  | cons hstep hrun ih =>
      intro hd
      exact ih (dropped_step hd hstep)

theorem root_setuid_drop_irreversible (c c' c'' : LinuxCred.Cred) (uid : Nat) (ops : LinuxCred.Trace) (huid : uid ≠ 0) (hcap : c.cap_effective = true) (hstep : LinuxCred.setuid uid c = some c') (hrun : LinuxCred.Run c' ops c'') : LinuxCred.Dropped c'' := by
  have hstart : LinuxCred.Dropped c' := by
    unfold LinuxCred.setuid at hstep
    rw [ite_eq_left hcap] at hstep
    have huid0 : (uid == 0) = false := by
      simpa using huid
    simp only [huid0, Bool.false_eq_true, ite_false] at hstep
    injection hstep with hEq
    subst c'
    exact ⟨⟨huid, huid, huid⟩, rfl, rfl⟩
  exact dropped_run hrun hstart

end Result2

namespace Result3

theorem run_preserves_dropped (c c' : LinuxCred.Cred) (ops : LinuxCred.Trace) (hdrop : LinuxCred.Dropped c) (hrun : LinuxCred.Run c ops c') : LinuxCred.Dropped c' := by
  have step_preserves :
      ∀ {a b : LinuxCred.Cred} (op : LinuxCred.Op),
        LinuxCred.Dropped a → LinuxCred.step a op = some b → LinuxCred.Dropped b := by
    intro a b op hd hstep
    rcases hd with ⟨⟨hr, he, hs⟩, hce, hcp⟩
    have resolve_ne_zero :
        ∀ (cur : Nat) (arg : Option Nat),
          cur ≠ 0 →
          LinuxCred.uidArgAllowed a arg = true →
          LinuxCred.resolveUid cur arg ≠ 0 := by
      intro cur arg hcur hallowed
      cases arg with
      | none =>
          simpa [LinuxCred.resolveUid] using hcur
      | some uid =>
          simp only [LinuxCred.uidArgAllowed, Bool.or_eq_true, beq_iff_eq] at hallowed
          rcases hallowed with (h | h) | h
          · simpa [LinuxCred.resolveUid, h] using hr
          · simpa [LinuxCred.resolveUid, h] using he
          · simpa [LinuxCred.resolveUid, h] using hs
    cases op with
    | setuid target =>
        simp only [LinuxCred.step, LinuxCred.setuid, hce, Bool.false_eq_true,
          ↓reduceIte] at hstep
        split at hstep
        · rename_i hallowed
          simp only [Bool.or_eq_true, beq_iff_eq] at hallowed
          simp only [Option.some.injEq] at hstep
          subst b
          refine ⟨⟨hr, ?_, hs⟩, rfl, hcp⟩
          rcases hallowed with h | h
          · simpa [h] using hr
          · simpa [h] using hs
        · simp at hstep
    | seteuid target =>
        simp only [LinuxCred.step, LinuxCred.seteuid, hce, Bool.false_eq_true,
          ↓reduceIte] at hstep
        split at hstep
        · rename_i hallowed
          simp only [Bool.or_eq_true, beq_iff_eq] at hallowed
          simp only [Option.some.injEq] at hstep
          subst b
          refine ⟨⟨hr, ?_, hs⟩, rfl, hcp⟩
          rcases hallowed with h | h
          · simpa [h] using hr
          · simpa [h] using hs
        · simp at hstep
    | setresuid rArg eArg sArg =>
        simp only [LinuxCred.step, LinuxCred.setresuid, hce, Bool.false_eq_true,
          ↓reduceIte] at hstep
        split at hstep
        · rename_i hallowed
          simp only [Bool.and_eq_true] at hallowed
          rcases hallowed with ⟨⟨hrA, heA⟩, hsA⟩
          simp only [Option.some.injEq] at hstep
          subst b
          exact ⟨⟨resolve_ne_zero a.ruid rArg hr hrA,
            resolve_ne_zero a.euid eArg he heA,
            resolve_ne_zero a.suid sArg hs hsA⟩, rfl, hcp⟩
        · simp at hstep
    | execve =>
        have hcond : (a.ruid == 0 || a.euid == 0) = false := by
          simp [hr, he]
        simp only [LinuxCred.step, LinuxCred.execve, hcond, Bool.false_eq_true,
          ↓reduceIte, Option.some.injEq] at hstep
        subst b
        exact ⟨⟨hr, he, hs⟩, rfl, rfl⟩
  have run_preserves :
      ∀ {a b : LinuxCred.Cred} {ops : LinuxCred.Trace},
        LinuxCred.Run a ops b → LinuxCred.Dropped a → LinuxCred.Dropped b := by
    intro a b ops hrun
    induction hrun with
    | nil =>
        intro hd
        exact hd
    | cons hstep _ ih =>
        intro hd
        exact ih (step_preserves _ hd hstep)
  exact run_preserves hrun hdrop

end Result3

namespace Result4

theorem step_preserves_dropped (c c' : LinuxCred.Cred) (op : LinuxCred.Op) (hdrop : LinuxCred.Dropped c) (hstep : LinuxCred.step c op = some c') : LinuxCred.Dropped c' := by
  have hnr : LinuxCred.NoRootUid c := hdrop.1
  have hce : c.cap_effective = false := hdrop.2.1
  have hcp : c.cap_permitted = false := hdrop.2.2
  have hr : c.ruid ≠ 0 := hnr.1
  have he : c.euid ≠ 0 := hnr.2.1
  have hs : c.suid ≠ 0 := hnr.2.2
  cases op with
  | setuid target =>
      simp only [LinuxCred.step] at hstep
      by_cases hcond : (target == c.ruid || target == c.suid) = true
      · have ht0 : target ≠ 0 := by
          intro hz
          subst target
          simp [Ne.symm hr, Ne.symm hs] at hcond
        simp [LinuxCred.setuid, hce, hcond] at hstep
        cases hstep
        exact ⟨⟨hr, ht0, hs⟩, rfl, hcp⟩
      · simp [LinuxCred.setuid, hce, hcond] at hstep
  | seteuid target =>
      simp only [LinuxCred.step] at hstep
      by_cases hcond : (target == c.ruid || target == c.suid) = true
      · have ht0 : target ≠ 0 := by
          intro hz
          subst target
          simp [Ne.symm hr, Ne.symm hs] at hcond
        simp [LinuxCred.seteuid, hce, hcond] at hstep
        cases hstep
        exact ⟨⟨hr, ht0, hs⟩, rfl, hcp⟩
      · simp [LinuxCred.seteuid, hce, hcond] at hstep
  | setresuid rArg eArg sArg =>
      have resolve_ne_zero : ∀ (cur : Nat) (arg : Option Nat),
          cur ≠ 0 → LinuxCred.uidArgAllowed c arg = true →
            LinuxCred.resolveUid cur arg ≠ 0 := by
        intro cur arg hcur ha
        cases arg with
        | none => exact hcur
        | some uid =>
            intro hzero
            change uid = 0 at hzero
            subst uid
            simp [LinuxCred.uidArgAllowed, Ne.symm hr, Ne.symm he,
              Ne.symm hs] at ha
      simp only [LinuxCred.step] at hstep
      by_cases hall : (LinuxCred.uidArgAllowed c rArg &&
          LinuxCred.uidArgAllowed c eArg &&
          LinuxCred.uidArgAllowed c sArg) = true
      · have hall' :
            LinuxCred.uidArgAllowed c rArg = true ∧
            LinuxCred.uidArgAllowed c eArg = true ∧
            LinuxCred.uidArgAllowed c sArg = true := by
          cases hrA : LinuxCred.uidArgAllowed c rArg <;>
            cases heA : LinuxCred.uidArgAllowed c eArg <;>
            cases hsA : LinuxCred.uidArgAllowed c sArg <;>
              simp_all
        have hrA : LinuxCred.uidArgAllowed c rArg = true := hall'.1
        have heA : LinuxCred.uidArgAllowed c eArg = true := hall'.2.1
        have hsA : LinuxCred.uidArgAllowed c sArg = true := hall'.2.2
        simp [LinuxCred.setresuid, hce, hall] at hstep
        cases hstep
        have hr' : LinuxCred.resolveUid c.ruid rArg ≠ 0 :=
          resolve_ne_zero c.ruid rArg hr hrA
        have he' : LinuxCred.resolveUid c.euid eArg ≠ 0 :=
          resolve_ne_zero c.euid eArg he heA
        have hs' : LinuxCred.resolveUid c.suid sArg ≠ 0 :=
          resolve_ne_zero c.suid sArg hs hsA
        exact ⟨⟨hr', he', hs'⟩, rfl, hcp⟩
      · simp [LinuxCred.setresuid, hce, hall] at hstep
  | execve =>
      simp only [LinuxCred.step] at hstep
      injection hstep with hEq
      cases hEq
      have hz : (c.ruid == 0 || c.euid == 0) = false := by
        simp [hr, he]
      simp [LinuxCred.execve, hz, LinuxCred.Dropped, LinuxCred.NoRootUid,
        LinuxCred.CapSetuidDropped, hr, he, hs]

end Result4

end LhLinuxPosixCredDropModel

namespace LhLinuxPosixCredDropModel.Check

open LinuxCred

abbrev Input := Op

def initial : Cred := ⟨0, 0, 0, 0, true, true, true⟩

def compliant (op : Input) : Bool :=
  match step initial op with
  | none => false
  | some c => decide (c.ruid ≠ 0 ∧ c.euid ≠ 0 ∧ c.suid ≠ 0 ∧
                          c.cap_effective = false ∧ c.cap_permitted = false)

theorem stays_dropped (op : Input) (c : Cred) (h : step initial op = some c)
    (ok : compliant op = true) : SafeFrom c := by
  simp only [compliant, h, decide_eq_true_eq] at ok
  have hd : Dropped c := ⟨⟨ok.1, ok.2.1, ok.2.2.1⟩, ok.2.2.2⟩
  exact fun ops finalState run => Result3.run_preserves_dropped c finalState ops hd run

end LhLinuxPosixCredDropModel.Check
