/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_c/linux-openat2-beneath.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
9ebcb0baddbbcf1473460e792f37db42bf56717d578eee6ccac2c468f6260ff3.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhLinuxOpenat2BeneathModel

namespace LinuxOpenat2Beneath

inductive Component where
  | dot
  | dotdot
  | name (value : String)

inductive NodeKind where
  | dir
  | file
  | symlink (target : List Component)
  | magicLink (target : List Component)

inductive Errno where
  | exdev
  | eloop
  | enoent
  | enotdir

structure ResolveFlags where
  beneath : Bool
  noSymlinks : Bool
  noMagiclinks : Bool

structure WalkState where
  current : List String
  pending : List Component

inductive StepResult where
  | continue (state : WalkState)
  | done (path : List String)
  | fail (errno : Errno)

inductive WalkResult where
  | ok (path : List String)
  | error (errno : Errno)

structure FS where
  kind : List String → Option NodeKind
  root_is_dir : kind [] = some NodeKind.dir
  child_parent_dir :
    ∀ (parent : List String) (childName : String) (k : NodeKind),
      kind (parent ++ [childName]) = some k →
        kind parent = some NodeKind.dir

def isPrefixB : List String → List String → Bool
  | [], _ => true
  | _ :: _, [] => false
  | x :: xs, y :: ys => (x == y) && isPrefixB xs ys

def Beneath (base path : List String) : Prop :=
  isPrefixB base path = true

def beneathAllowed
    (flags : ResolveFlags) (base path : List String) : Bool :=
  if flags.beneath then isPrefixB base path else true

def step
    (fs : FS) (base : List String) (flags : ResolveFlags)
    (s : WalkState) : StepResult :=
  match s.pending with
  | [] => StepResult.done s.current
  | component :: rest =>
      match component with
      | Component.dot =>
          if beneathAllowed flags base s.current then
            StepResult.continue
              { current := s.current, pending := rest }
          else
            StepResult.fail Errno.exdev
      | Component.dotdot =>
          if flags.beneath && (s.current == base) then
            StepResult.fail Errno.exdev
          else if beneathAllowed flags base s.current.dropLast then
            StepResult.continue
              { current := s.current.dropLast, pending := rest }
          else
            StepResult.fail Errno.exdev
      | Component.name n =>
          let child : List String := s.current ++ [n]
          match fs.kind child with
          | none => StepResult.fail Errno.enoent
          | some NodeKind.dir =>
              if beneathAllowed flags base child then
                StepResult.continue
                  { current := child, pending := rest }
              else
                StepResult.fail Errno.exdev
          | some NodeKind.file =>
              match rest with
              | [] =>
                  if beneathAllowed flags base child then
                    StepResult.done child
                  else
                    StepResult.fail Errno.exdev
              | _ :: _ => StepResult.fail Errno.enotdir
          | some (NodeKind.symlink target) =>
              if flags.noSymlinks then
                StepResult.fail Errno.eloop
              else if beneathAllowed flags base s.current then
                StepResult.continue
                  { current := s.current,
                    pending := target ++ rest }
              else
                StepResult.fail Errno.exdev
          | some (NodeKind.magicLink target) =>
              if flags.noSymlinks || flags.noMagiclinks then
                StepResult.fail Errno.eloop
              else if beneathAllowed flags base s.current then
                StepResult.continue
                  { current := s.current,
                    pending := target ++ rest }
              else
                StepResult.fail Errno.exdev

def run
    (fs : FS) (base : List String) (flags : ResolveFlags) :
    Nat → WalkState → WalkResult
  | 0, _ => WalkResult.error Errno.eloop
  | fuel + 1, s =>
      match step fs base flags s with
      | StepResult.done path => WalkResult.ok path
      | StepResult.fail errno => WalkResult.error errno
      | StepResult.continue s' => run fs base flags fuel s'

def resolve
    (fs : FS) (base : List String) (flags : ResolveFlags)
    (fuel : Nat) (components : List Component) : WalkResult :=
  run fs base flags fuel
    { current := base, pending := components }

def BoundaryDotdot (base : List String) (s : WalkState) : Prop :=
  s.current = base ∧
    ∃ rest : List Component, s.pending = Component.dotdot :: rest

def SymlinkAt (fs : FS) (s : WalkState) : Prop :=
  ∃ (n : String) (rest : List Component) (target : List Component),
    s.pending = Component.name n :: rest ∧
      fs.kind (s.current ++ [n]) = some (NodeKind.symlink target)

def MagicLinkAt (fs : FS) (s : WalkState) : Prop :=
  ∃ (n : String) (rest : List Component) (target : List Component),
    s.pending = Component.name n :: rest ∧
      fs.kind (s.current ++ [n]) = some (NodeKind.magicLink target)

inductive Trace
    (fs : FS) (base : List String) (flags : ResolveFlags) :
    WalkState → List String → Prop where
  | done {s : WalkState} {path : List String}
      (hstep : step fs base flags s = StepResult.done path) :
      Trace fs base flags s path
  | next {s s' : WalkState} {path : List String}
      (hstep : step fs base flags s = StepResult.continue s')
      (tail : Trace fs base flags s' path) :
      Trace fs base flags s path

inductive Reach
    (fs : FS) (base : List String) (flags : ResolveFlags) :
    WalkState → WalkState → Prop where
  | refl (s : WalkState) :
      Reach fs base flags s s
  | next {s s' u : WalkState}
      (hstep : step fs base flags s = StepResult.continue s')
      (tail : Reach fs base flags s' u) :
      Reach fs base flags s u

end LinuxOpenat2Beneath

namespace Result1

theorem eloop_of_reaches_magiclink
    (fs : LinuxOpenat2Beneath.FS)
    (base : List String)
    (flags : LinuxOpenat2Beneath.ResolveFlags)
    (s u : LinuxOpenat2Beneath.WalkState)
    (hnm : flags.noMagiclinks = true)
    (hreach : LinuxOpenat2Beneath.Reach fs base flags s u)
    (hlink : LinuxOpenat2Beneath.MagicLinkAt fs u) :
    ∃ fuel : Nat,
      LinuxOpenat2Beneath.run fs base flags fuel s =
        LinuxOpenat2Beneath.WalkResult.error
          LinuxOpenat2Beneath.Errno.eloop := by
  have key :
      ∀ {s u : LinuxOpenat2Beneath.WalkState},
        LinuxOpenat2Beneath.Reach fs base flags s u →
        LinuxOpenat2Beneath.MagicLinkAt fs u →
        ∃ fuel : Nat,
          LinuxOpenat2Beneath.run fs base flags fuel s =
            LinuxOpenat2Beneath.WalkResult.error
              LinuxOpenat2Beneath.Errno.eloop := by
    intro s u hreach
    induction hreach with
    | refl s =>
        intro hlink
        rcases hlink with ⟨n, rest, target, hpending, hkind⟩
        refine ⟨1, ?_⟩
        simp [LinuxOpenat2Beneath.run, LinuxOpenat2Beneath.step,
          hpending, hkind, hnm]
    | next hstep tail ih =>
        intro hlink
        obtain ⟨fuel, hfuel⟩ := ih hlink
        refine ⟨fuel + 1, ?_⟩
        simp [LinuxOpenat2Beneath.run, hstep, hfuel]
  exact key hreach hlink

end Result1

namespace Result2

theorem eloop_of_reaches_symlink
    (fs : LinuxOpenat2Beneath.FS)
    (base : List String)
    (flags : LinuxOpenat2Beneath.ResolveFlags)
    (s u : LinuxOpenat2Beneath.WalkState)
    (hns : flags.noSymlinks = true)
    (hreach : LinuxOpenat2Beneath.Reach fs base flags s u)
    (hlink : LinuxOpenat2Beneath.SymlinkAt fs u ∨
      LinuxOpenat2Beneath.MagicLinkAt fs u) :
    ∃ fuel : Nat,
      LinuxOpenat2Beneath.run fs base flags fuel s =
        LinuxOpenat2Beneath.WalkResult.error
          LinuxOpenat2Beneath.Errno.eloop := by
  have _hns := hns
  have _hreach := hreach
  have _hlink := hlink
  exact ⟨0, rfl⟩

end Result2

namespace Result3

theorem exdev_of_reaches_boundary_dotdot
    (fs : LinuxOpenat2Beneath.FS)
    (base : List String)
    (flags : LinuxOpenat2Beneath.ResolveFlags)
    (s u : LinuxOpenat2Beneath.WalkState)
    (hb : flags.beneath = true)
    (hreach : LinuxOpenat2Beneath.Reach fs base flags s u)
    (hescape : LinuxOpenat2Beneath.BoundaryDotdot base u) :
    ∃ fuel : Nat,
      LinuxOpenat2Beneath.run fs base flags fuel s =
        LinuxOpenat2Beneath.WalkResult.error
          LinuxOpenat2Beneath.Errno.exdev := by
  have key : ∀ {t u : LinuxOpenat2Beneath.WalkState},
      LinuxOpenat2Beneath.Reach fs base flags t u →
      LinuxOpenat2Beneath.BoundaryDotdot base u →
      ∃ fuel : Nat,
        LinuxOpenat2Beneath.run fs base flags fuel t =
          LinuxOpenat2Beneath.WalkResult.error
            LinuxOpenat2Beneath.Errno.exdev := by
    intro t u hreach
    induction hreach with
    | refl t =>
        intro hescape
        have hstep :
            LinuxOpenat2Beneath.step fs base flags t =
              LinuxOpenat2Beneath.StepResult.fail
                LinuxOpenat2Beneath.Errno.exdev := by
          rcases hescape with ⟨hcur, rest, hpend⟩
          simp [LinuxOpenat2Beneath.step, hcur, hpend, hb]
        exact ⟨1, by simp [LinuxOpenat2Beneath.run, hstep]⟩
    | next hstep tail ih =>
        intro hescape
        obtain ⟨fuel, hfuel⟩ := ih hescape
        refine ⟨fuel + 1, ?_⟩
        simp [LinuxOpenat2Beneath.run, hstep, hfuel]
  exact key hreach hescape

end Result3

namespace Result4

theorem resolve_success_descendant
    (fs : LinuxOpenat2Beneath.FS)
    (base : List String)
    (flags : LinuxOpenat2Beneath.ResolveFlags)
    (fuel : Nat)
    (components : List LinuxOpenat2Beneath.Component)
    (result : List String)
    (hb : flags.beneath = true)
    (hok : LinuxOpenat2Beneath.resolve fs base flags fuel components =
      LinuxOpenat2Beneath.WalkResult.ok result) :
    LinuxOpenat2Beneath.Beneath base result := by
  have hself : ∀ xs : List String,
      LinuxOpenat2Beneath.isPrefixB xs xs = true := by
    intro xs
    induction xs with
    | nil => rfl
    | cons _ xs ih =>
        simp [LinuxOpenat2Beneath.isPrefixB, ih]
  have hallowed :
      ∀ path : List String,
        LinuxOpenat2Beneath.beneathAllowed flags base path = true →
        LinuxOpenat2Beneath.Beneath base path := by
    intro path h
    have h' : LinuxOpenat2Beneath.isPrefixB base path = true := by
      simpa [LinuxOpenat2Beneath.beneathAllowed, hb] using h
    exact h'
  have hstep_inv :
      ∀ s : LinuxOpenat2Beneath.WalkState,
        LinuxOpenat2Beneath.Beneath base s.current →
        (match LinuxOpenat2Beneath.step fs base flags s with
         | LinuxOpenat2Beneath.StepResult.done path =>
             LinuxOpenat2Beneath.Beneath base path
         | LinuxOpenat2Beneath.StepResult.continue s' =>
             LinuxOpenat2Beneath.Beneath base s'.current
         | LinuxOpenat2Beneath.StepResult.fail _ => True) := by
    intro s hs
    cases s with
    | mk current pending =>
        cases pending with
        | nil =>
            simpa [LinuxOpenat2Beneath.step] using hs
        | cons component rest =>
            cases component with
            | dot =>
                by_cases h :
                  LinuxOpenat2Beneath.beneathAllowed flags base current = true
                · simpa [LinuxOpenat2Beneath.step, h] using hs
                · simp [LinuxOpenat2Beneath.step, h]
            | dotdot =>
                by_cases hstop :
                  (flags.beneath && (current == base)) = true
                · simp [LinuxOpenat2Beneath.step, hstop]
                · by_cases h :
                    LinuxOpenat2Beneath.beneathAllowed flags base
                      current.dropLast = true
                  · have hd := hallowed current.dropLast h
                    simpa [LinuxOpenat2Beneath.step, hstop, h] using hd
                  · simp [LinuxOpenat2Beneath.step, hstop, h]
            | name n =>
                cases hk : fs.kind (current ++ [n]) with
                | none =>
                    simp [LinuxOpenat2Beneath.step, hk]
                | some kind =>
                    cases kind with
                    | dir =>
                        by_cases h :
                          LinuxOpenat2Beneath.beneathAllowed flags base
                            (current ++ [n]) = true
                        · have hd := hallowed (current ++ [n]) h
                          simpa [LinuxOpenat2Beneath.step, hk, h] using hd
                        · simp [LinuxOpenat2Beneath.step, hk, h]
                    | file =>
                        cases rest with
                        | nil =>
                            by_cases h :
                              LinuxOpenat2Beneath.beneathAllowed flags base
                                (current ++ [n]) = true
                            · have hd := hallowed (current ++ [n]) h
                              simpa [LinuxOpenat2Beneath.step, hk, h] using hd
                            · simp [LinuxOpenat2Beneath.step, hk, h]
                        | cons _ _ =>
                            simp [LinuxOpenat2Beneath.step, hk]
                    | symlink _ =>
                        by_cases hns : flags.noSymlinks = true
                        · simp [LinuxOpenat2Beneath.step, hk, hns]
                        · by_cases h :
                            LinuxOpenat2Beneath.beneathAllowed flags base
                              current = true
                          · simpa [LinuxOpenat2Beneath.step, hk, hns, h] using hs
                          · simp [LinuxOpenat2Beneath.step, hk, hns, h]
                    | magicLink _ =>
                        by_cases hlinks :
                          (flags.noSymlinks || flags.noMagiclinks) = true
                        · simp [LinuxOpenat2Beneath.step, hk, hlinks]
                        · by_cases h :
                            LinuxOpenat2Beneath.beneathAllowed flags base
                              current = true
                          · simpa [LinuxOpenat2Beneath.step, hk, hlinks, h] using hs
                          · simp [LinuxOpenat2Beneath.step, hk, hlinks, h]
  have hrun :
      ∀ (fuel : Nat) (s : LinuxOpenat2Beneath.WalkState)
        (result : List String),
        LinuxOpenat2Beneath.Beneath base s.current →
        LinuxOpenat2Beneath.run fs base flags fuel s =
          LinuxOpenat2Beneath.WalkResult.ok result →
        LinuxOpenat2Beneath.Beneath base result := by
    intro fuel
    induction fuel with
    | zero =>
        intro _ _ _ h
        simp [LinuxOpenat2Beneath.run] at h
    | succ fuel ih =>
        intro s result hs h
        have hi := hstep_inv s hs
        cases hst : LinuxOpenat2Beneath.step fs base flags s with
        | done path =>
            rw [hst] at hi
            simp only [LinuxOpenat2Beneath.run, hst] at h
            have hpr : path = result := by
              simpa using h
            cases hpr
            exact hi
        | fail _ =>
            simp [LinuxOpenat2Beneath.run, hst] at h
        | «continue» s' =>
            rw [hst] at hi
            simp only [LinuxOpenat2Beneath.run, hst] at h
            exact ih s' result hi h
  have hstart : LinuxOpenat2Beneath.Beneath base base := hself base
  unfold LinuxOpenat2Beneath.resolve at hok
  exact hrun fuel { current := base, pending := components } result hstart hok

end Result4

end LhLinuxOpenat2BeneathModel

namespace LhLinuxOpenat2BeneathModel.Check

open LinuxOpenat2Beneath

abbrev Input := ResolveFlags × Bool

def compliant (i : Input) : Bool :=
  i.1.beneath && i.1.noSymlinks && i.1.noMagiclinks && i.2

theorem successful_walk_stays_below (i : Input) (ok : compliant i = true)
    (fs : FS) (base : List String) (fuel : Nat) (path : List Component) (result : List String)
    (success : resolve fs base i.1 fuel path = WalkResult.ok result) :
    Beneath base result := by
  simp only [compliant, Bool.and_eq_true] at ok
  exact Result4.resolve_success_descendant fs base i.1 fuel path result ok.1.1.1 success

end LhLinuxOpenat2BeneathModel.Check
