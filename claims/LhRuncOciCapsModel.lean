/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_c/runc-oci-caps.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
e8b51cfb2f9e4381d3ca42a43235bb685791939afa20d1908ade9679125f73c5.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhRuncOciCapsModel

namespace RunCOCI

inductive Cap where
  | chown
  | dacOverride
  | dacReadSearch
  | fowner
  | fsetid
  | kill
  | setgid
  | setuid
  | setpcap
  | netBindService
  | netRaw
  | sysChroot
  | sysAdmin
  | sysPtrace
  | sysBoot
  | sysResource
  | mknod
  | auditWrite
  | setfcap
  deriving DecidableEq, BEq, Repr

abbrev CapSet := List Cap
abbrev Path := List String

inductive MountKind where
  | readWrite
  | readOnly
  | mask
  deriving DecidableEq, BEq, Repr

structure Mount where
  source : Path
  target : Path
  kind : MountKind
  deriving DecidableEq, BEq, Repr

structure ExecRequest where
  filePermitted : CapSet
  fileEffective : Bool
  deriving DecidableEq, BEq, Repr

structure State where
  effective : CapSet
  permitted : CapSet
  inheritable : CapSet
  bounding : CapSet
  ambient : CapSet
  noNewPrivs : Bool
  readOnlyRoot : Bool
  maskedPaths : List Path
  readOnlyPaths : List Path
  mounts : List Mount
  deriving DecidableEq, BEq, Repr

inductive Op where
  | exec (req : ExecRequest)
  | enableNoNewPrivs
  | dropBounding (c : Cap)
  | dropPermitted (c : Cap)
  | dropEffective (c : Cap)
  | dropInheritable (c : Cap)
  | raiseAmbient (c : Cap)
  | clearAmbient
  | maskPath (p : Path)
  | addReadOnlyPath (p : Path)
  | setReadOnlyRoot
  | appendMount (m : Mount)
  deriving DecidableEq, BEq, Repr

def capMem (c : Cap) (s : CapSet) : Bool :=
  s.any (fun x => x == c)

def capSubset (a b : CapSet) : Bool :=
  a.all (fun c => capMem c b)

def capInter (a b : CapSet) : CapSet :=
  a.filter (fun c => capMem c b)

def capUnion (a b : CapSet) : CapSet :=
  a ++ b.filter (fun c => !capMem c a)

def capRemove (c : Cap) (s : CapSet) : CapSet :=
  s.filter (fun x => !(x == c))

def capInsert (c : Cap) (s : CapSet) : CapSet :=
  if capMem c s = true then s else c :: s

def pathPrefix : Path -> Path -> Bool
  | [], _ => true
  | _ :: _, [] => false
  | x :: xs, y :: ys => (x == y) && pathPrefix xs ys

def pathWithin (p root : Path) : Bool :=
  pathPrefix root p

def pathMasked (s : State) (p : Path) : Bool :=
  s.maskedPaths.any (fun root => pathWithin p root)

def pathReadOnly (s : State) (p : Path) : Bool :=
  s.readOnlyPaths.any (fun root => pathWithin p root)

def chainMasks (p : Path) (chain : List Mount) : Bool :=
  chain.any (fun m => pathWithin p m.target && (m.kind == MountKind.mask))

def chainReadOnly (p : Path) (chain : List Mount) : Bool :=
  chain.any (fun m => pathWithin p m.target && (m.kind == MountKind.readOnly))

-- A mask is a permanent deny for the lifetime of the container.  Later mount
-- chain entries may add restrictions, but cannot clear an earlier mask.
def inaccessible (s : State) (p : Path) : Bool :=
  pathMasked s p || chainMasks p s.mounts

def writable (s : State) (p : Path) : Bool :=
  !inaccessible s p && !s.readOnlyRoot && !pathReadOnly s p &&
    !chainReadOnly p s.mounts

-- With noNewPrivs set, execve can only retain the old permitted set.  Without
-- it, file permitted capabilities may be added, still limited by bounding.
def execTransition (s : State) (req : ExecRequest) : State :=
  let requested : CapSet :=
    if s.noNewPrivs = true then s.permitted
    else capUnion s.permitted req.filePermitted
  let permitted' : CapSet := capInter s.bounding requested
  let effective' : CapSet :=
    if req.fileEffective = true then permitted'
    else capInter s.effective permitted'
  let inheritable' : CapSet := capInter s.inheritable s.bounding
  let ambient' : CapSet := capInter s.ambient (capInter permitted' inheritable')
  { s with
      effective := effective'
      permitted := permitted'
      inheritable := inheritable'
      ambient := ambient' }

-- Bounding drops eagerly prune active sets.  This is the safe runc-oriented
-- abstraction that makes effective <= permitted <= bounding an invariant.
def applyOp (op : Op) (s : State) : State :=
  match op with
  | Op.exec req => execTransition s req
  | Op.enableNoNewPrivs => { s with noNewPrivs := true }
  | Op.dropBounding c =>
      let b : CapSet := capRemove c s.bounding
      let p : CapSet := capInter s.permitted b
      let e : CapSet := capInter s.effective p
      let i : CapSet := capInter s.inheritable b
      let a : CapSet := capInter s.ambient p
      { s with
          effective := e
          permitted := p
          inheritable := i
          bounding := b
          ambient := a }
  | Op.dropPermitted c =>
      let p : CapSet := capRemove c s.permitted
      { s with
          permitted := p
          effective := capInter s.effective p
          ambient := capInter s.ambient p }
  | Op.dropEffective c =>
      { s with effective := capRemove c s.effective }
  | Op.dropInheritable c =>
      let i : CapSet := capRemove c s.inheritable
      { s with
          inheritable := i
          ambient := capInter s.ambient i }
  | Op.raiseAmbient c =>
      if (capMem c s.permitted && capMem c s.inheritable && !s.noNewPrivs) = true then
        { s with ambient := capInsert c s.ambient }
      else s
  | Op.clearAmbient => { s with ambient := [] }
  | Op.maskPath p =>
      let m : Mount := { source := [], target := p, kind := MountKind.mask }
      { s with
          maskedPaths := p :: s.maskedPaths
          mounts := s.mounts ++ [m] }
  | Op.addReadOnlyPath p =>
      let m : Mount := { source := [], target := p, kind := MountKind.readOnly }
      { s with
          readOnlyPaths := p :: s.readOnlyPaths
          mounts := s.mounts ++ [m] }
  | Op.setReadOnlyRoot => { s with readOnlyRoot := true }
  | Op.appendMount m => { s with mounts := s.mounts ++ [m] }

structure Inv (s : State) : Prop where
  effective_permitted : capSubset s.effective s.permitted = true
  permitted_bounding : capSubset s.permitted s.bounding = true
  ambient_permitted : capSubset s.ambient s.permitted = true
  ambient_inheritable : capSubset s.ambient s.inheritable = true

def run (s : State) (ops : List Op) : State :=
  ops.foldl (fun current op => applyOp op current) s

end RunCOCI

namespace Result1

private theorem aux_cap_beq_eq (x c : RunCOCI.Cap) :
    (x == c) = true ↔ x = c := by
  cases x <;> cases c <;> decide

private theorem aux_capMem_eq_true_iff (c : RunCOCI.Cap) (s : RunCOCI.CapSet) :
    RunCOCI.capMem c s = true ↔ c ∈ s := by
  induction s with
  | nil =>
      simp [RunCOCI.capMem]
  | cons x xs ih =>
      change ((x == c) || RunCOCI.capMem c xs) = true ↔ c ∈ x :: xs
      rw [Bool.or_eq_true, aux_cap_beq_eq, ih, List.mem_cons]
      constructor
      · intro h
        cases h with
        | inl hxc => exact Or.inl hxc.symm
        | inr hxs => exact Or.inr hxs
      · intro h
        cases h with
        | inl hcx => exact Or.inl hcx.symm
        | inr hxs => exact Or.inr hxs

private theorem aux_capSubset_eq_true_iff (a b : RunCOCI.CapSet) :
    RunCOCI.capSubset a b = true ↔ ∀ c ∈ a, c ∈ b := by
  induction a with
  | nil =>
      simp [RunCOCI.capSubset]
  | cons x xs ih =>
      change (RunCOCI.capMem x b && RunCOCI.capSubset xs b) = true ↔ _
      rw [Bool.and_eq_true, aux_capMem_eq_true_iff, ih]
      constructor
      · intro h c hc
        simp only [List.mem_cons] at hc
        cases hc with
        | inl hcx =>
            cases hcx
            exact h.1
        | inr hcxs =>
            exact h.2 c hcxs
      · intro h
        constructor
        · apply h x
          simp
        · intro c hc
          apply h c
          simp [hc]

private theorem aux_capSubset_refl (a : RunCOCI.CapSet) :
    RunCOCI.capSubset a a = true := by
  rw [aux_capSubset_eq_true_iff]
  intro c hc
  exact hc

private theorem aux_capSubset_trans {a b c : RunCOCI.CapSet}
    (hab : RunCOCI.capSubset a b = true)
    (hbc : RunCOCI.capSubset b c = true) :
    RunCOCI.capSubset a c = true := by
  rw [aux_capSubset_eq_true_iff] at hab hbc ⊢
  intro x hxa
  exact hbc x (hab x hxa)

private theorem aux_mem_capRemove (c : RunCOCI.Cap) (a : RunCOCI.CapSet)
    {x : RunCOCI.Cap} (h : x ∈ RunCOCI.capRemove c a) : x ∈ a := by
  induction a with
  | nil =>
      simp [RunCOCI.capRemove] at h
  | cons y ys ih =>
      by_cases hy : (y == c) = true
      · have h' : x ∈ RunCOCI.capRemove c ys := by
          simpa [RunCOCI.capRemove, hy] using h
        have hxy : x ∈ ys := ih h'
        simp [hxy]
      · have hyf : (y == c) = false := by
          cases hyc : (y == c) <;> simp_all
        have h' : x = y ∨ x ∈ RunCOCI.capRemove c ys := by
          simpa [RunCOCI.capRemove, hyf] using h
        cases h' with
        | inl hxy =>
            simp [hxy]
        | inr h' =>
            have hxy : x ∈ ys := ih h'
            simp [hxy]

private theorem aux_capSubset_capRemove (c : RunCOCI.Cap) (a : RunCOCI.CapSet) :
    RunCOCI.capSubset (RunCOCI.capRemove c a) a = true := by
  rw [aux_capSubset_eq_true_iff]
  intro x hx
  exact aux_mem_capRemove c a hx

private theorem aux_applyOp_bounding_subset
    (op : RunCOCI.Op) (s : RunCOCI.State) :
    RunCOCI.capSubset (RunCOCI.applyOp op s).bounding s.bounding = true := by
  cases op <;>
    simp [RunCOCI.applyOp, RunCOCI.execTransition, aux_capSubset_refl,
      aux_capSubset_capRemove] <;>
    split <;>
    simp [aux_capSubset_refl]

theorem RunCOCI.bounding_run_shrinks (s : RunCOCI.State) (ops : List RunCOCI.Op) : RunCOCI.capSubset (RunCOCI.run s ops).bounding s.bounding = true := by
  induction ops generalizing s with
  | nil =>
      change RunCOCI.capSubset s.bounding s.bounding = true
      exact aux_capSubset_refl s.bounding
  | cons op ops ih =>
      change RunCOCI.capSubset
        (RunCOCI.run (RunCOCI.applyOp op s) ops).bounding s.bounding = true
      exact aux_capSubset_trans
        (ih (RunCOCI.applyOp op s))
        (aux_applyOp_bounding_subset op s)

end Result1

namespace Result2

theorem RunCOCI.effective_permitted_bounding_run (s : RunCOCI.State) (ops : List RunCOCI.Op) (h : RunCOCI.Inv s) (c : RunCOCI.Cap) (hc : RunCOCI.capMem c (RunCOCI.run s ops).effective = true) : RunCOCI.capMem c (RunCOCI.run s ops).permitted = true ∧ RunCOCI.capMem c (RunCOCI.run s ops).bounding = true := by
  set_option maxHeartbeats 1000000 in
  have cap_beq_iff {x y : RunCOCI.Cap} : (x == y) = true ↔ x = y := by
    cases x <;> cases y <;> decide
  have cap_eq_of_beq {x y : RunCOCI.Cap} (h : (x == y) = true) : x = y :=
    cap_beq_iff.mp h
  have cap_beq_refl (x : RunCOCI.Cap) : (x == x) = true :=
    cap_beq_iff.mpr rfl
  have capMem_nil (c : RunCOCI.Cap) : RunCOCI.capMem c [] = false := rfl
  have capMem_cons (c x : RunCOCI.Cap) (xs : RunCOCI.CapSet) :
      RunCOCI.capMem c (x :: xs) = ((x == c) || RunCOCI.capMem c xs) := rfl
  have capSubset_nil (b : RunCOCI.CapSet) : RunCOCI.capSubset [] b = true := rfl
  have capSubset_cons (x : RunCOCI.Cap) (xs b : RunCOCI.CapSet) :
      RunCOCI.capSubset (x :: xs) b =
        (RunCOCI.capMem x b && RunCOCI.capSubset xs b) := rfl
  have capMem_head (x : RunCOCI.Cap) (xs : RunCOCI.CapSet) :
      RunCOCI.capMem x (x :: xs) = true := by
    simp [capMem_cons, cap_beq_refl]
  have capMem_tail {c x : RunCOCI.Cap} {xs : RunCOCI.CapSet}
      (h : RunCOCI.capMem c xs = true) :
      RunCOCI.capMem c (x :: xs) = true := by
    simp [capMem_cons, h]
  have capMem_of_beq {b : RunCOCI.CapSet} {x c : RunCOCI.Cap}
      (hxc : (x == c) = true) (h : RunCOCI.capMem x b = true) :
      RunCOCI.capMem c b = true := by
    have hEq : x = c := cap_eq_of_beq hxc
    simpa [hEq] using h
  have capMem_of_capSubset {a b : RunCOCI.CapSet}
      (h : RunCOCI.capSubset a b = true) {c : RunCOCI.Cap}
      (hc : RunCOCI.capMem c a = true) :
      RunCOCI.capMem c b = true := by
    revert h hc
    induction a with
    | nil =>
        intro _ hc
        rw [capMem_nil] at hc
        cases hc
    | cons x xs ih =>
        intro h hc
        rw [capSubset_cons, Bool.and_eq_true] at h
        rw [capMem_cons, Bool.or_eq_true] at hc
        cases hc with
        | inl hxc => exact capMem_of_beq hxc h.1
        | inr htail => exact ih h.2 htail
  have capSubset_trans {a b d : RunCOCI.CapSet}
      (hab : RunCOCI.capSubset a b = true)
      (hbd : RunCOCI.capSubset b d = true) :
      RunCOCI.capSubset a d = true := by
    revert hab
    induction a with
    | nil =>
        intro _
        exact capSubset_nil d
    | cons x xs ih =>
        intro hab
        rw [capSubset_cons, Bool.and_eq_true] at hab ⊢
        exact ⟨capMem_of_capSubset hbd hab.1, ih hab.2⟩
  have capSubset_weaken_right {a : RunCOCI.CapSet} (x : RunCOCI.Cap)
      {b : RunCOCI.CapSet} (h : RunCOCI.capSubset a b = true) :
      RunCOCI.capSubset a (x :: b) = true := by
    revert h
    induction a with
    | nil =>
        intro _
        exact capSubset_nil (x :: b)
    | cons y ys ih =>
        intro h
        rw [capSubset_cons, Bool.and_eq_true] at h ⊢
        exact ⟨capMem_tail h.1, ih h.2⟩
  have capSubset_refl (a : RunCOCI.CapSet) :
      RunCOCI.capSubset a a = true := by
    induction a with
    | nil => exact capSubset_nil []
    | cons x xs ih =>
        rw [capSubset_cons, Bool.and_eq_true]
        exact ⟨capMem_head x xs, capSubset_weaken_right x ih⟩
  have capSubset_filter_left (a : RunCOCI.CapSet) (p : RunCOCI.Cap → Bool) :
      RunCOCI.capSubset (a.filter p) a = true := by
    induction a with
    | nil => exact capSubset_nil []
    | cons x xs ih =>
        cases hpx : p x with
        | false =>
            have hfilter : (x :: xs).filter p = xs.filter p := by
              simp [hpx]
            rw [hfilter]
            exact capSubset_weaken_right x ih
        | true =>
            have hfilter : (x :: xs).filter p = x :: xs.filter p := by
              simp [hpx]
            rw [hfilter, capSubset_cons, Bool.and_eq_true]
            exact ⟨capMem_head x xs, capSubset_weaken_right x ih⟩
  have capSubset_capInter_left (a b : RunCOCI.CapSet) :
      RunCOCI.capSubset (RunCOCI.capInter a b) a = true := by
    exact capSubset_filter_left a (fun c => RunCOCI.capMem c b)
  have capSubset_capInter_right (a b : RunCOCI.CapSet) :
      RunCOCI.capSubset (RunCOCI.capInter a b) b = true := by
    unfold RunCOCI.capInter
    induction a with
    | nil => exact capSubset_nil b
    | cons x xs ih =>
        cases hpx : RunCOCI.capMem x b with
        | false =>
            have hfilter :
                (x :: xs).filter (fun c => RunCOCI.capMem c b) =
                  xs.filter (fun c => RunCOCI.capMem c b) := by
              simp [hpx]
            rw [hfilter]
            exact ih
        | true =>
            have hfilter :
                (x :: xs).filter (fun c => RunCOCI.capMem c b) =
                  x :: xs.filter (fun c => RunCOCI.capMem c b) := by
              simp [hpx]
            rw [hfilter, capSubset_cons, Bool.and_eq_true]
            exact ⟨hpx, ih⟩
  have capMem_capInter_of_capMem {a b : RunCOCI.CapSet} {c : RunCOCI.Cap}
      (ha : RunCOCI.capMem c a = true) (hb : RunCOCI.capMem c b = true) :
      RunCOCI.capMem c (RunCOCI.capInter a b) = true := by
    unfold RunCOCI.capInter
    revert ha
    induction a with
    | nil =>
        intro ha
        rw [capMem_nil] at ha
        cases ha
    | cons x xs ih =>
        intro ha
        rw [capMem_cons, Bool.or_eq_true] at ha
        cases ha with
        | inl hxc =>
            have hxb : RunCOCI.capMem x b = true := by
              have hEq : x = c := cap_eq_of_beq hxc
              simpa [hEq] using hb
            have hfilter :
                (x :: xs).filter (fun c => RunCOCI.capMem c b) =
                  x :: xs.filter (fun c => RunCOCI.capMem c b) := by
              simp [hxb]
            simp [hfilter, capMem_cons, hxc]
        | inr htail =>
            have hrec :
                RunCOCI.capMem c
                  (xs.filter (fun c => RunCOCI.capMem c b)) = true := ih htail
            cases hpx : RunCOCI.capMem x b with
            | false =>
                have hfilter :
                    (x :: xs).filter (fun c => RunCOCI.capMem c b) =
                      xs.filter (fun c => RunCOCI.capMem c b) := by
                  simp [hpx]
                rw [hfilter]
                exact hrec
            | true =>
                have hfilter :
                    (x :: xs).filter (fun c => RunCOCI.capMem c b) =
                      x :: xs.filter (fun c => RunCOCI.capMem c b) := by
                  simp [hpx]
                rw [hfilter]
                exact capMem_tail hrec
  have capSubset_capInter {x a b : RunCOCI.CapSet}
      (ha : RunCOCI.capSubset x a = true)
      (hb : RunCOCI.capSubset x b = true) :
      RunCOCI.capSubset x (RunCOCI.capInter a b) = true := by
    revert ha hb
    induction x with
    | nil =>
        intro _ _
        exact capSubset_nil (RunCOCI.capInter a b)
    | cons c cs ih =>
        intro ha hb
        rw [capSubset_cons, Bool.and_eq_true] at ha hb ⊢
        exact ⟨capMem_capInter_of_capMem ha.1 hb.1, ih ha.2 hb.2⟩
  have capSubset_capRemove {a b : RunCOCI.CapSet}
      (h : RunCOCI.capSubset a b = true) (c : RunCOCI.Cap) :
      RunCOCI.capSubset (RunCOCI.capRemove c a) b = true := by
    unfold RunCOCI.capRemove
    exact capSubset_trans
      (capSubset_filter_left a (fun x => !(x == c))) h
  have capSubset_capInsert {c : RunCOCI.Cap} {s b : RunCOCI.CapSet}
      (hc : RunCOCI.capMem c b = true)
      (hs : RunCOCI.capSubset s b = true) :
      RunCOCI.capSubset (RunCOCI.capInsert c s) b = true := by
    unfold RunCOCI.capInsert
    by_cases hmem : RunCOCI.capMem c s = true
    · simp [hmem, hs]
    · simp [hmem, capSubset_cons, hc, hs]
  have inv_of_same_caps {s t : RunCOCI.State} (h : RunCOCI.Inv s)
      (he : t.effective = s.effective)
      (hp : t.permitted = s.permitted)
      (hi : t.inheritable = s.inheritable)
      (hb : t.bounding = s.bounding)
      (ha : t.ambient = s.ambient) : RunCOCI.Inv t := by
    exact
      { effective_permitted := by simpa only [he, hp] using h.effective_permitted
        permitted_bounding := by simpa only [hp, hb] using h.permitted_bounding
        ambient_permitted := by simpa only [ha, hp] using h.ambient_permitted
        ambient_inheritable := by simpa only [ha, hi] using h.ambient_inheritable }
  have inv_applyOp (op : RunCOCI.Op) (s : RunCOCI.State) (h : RunCOCI.Inv s) :
      RunCOCI.Inv (RunCOCI.applyOp op s) := by
    cases op with
    | exec req =>
        let requested : RunCOCI.CapSet :=
          if s.noNewPrivs = true then s.permitted
          else RunCOCI.capUnion s.permitted req.filePermitted
        let p : RunCOCI.CapSet := RunCOCI.capInter s.bounding requested
        let e : RunCOCI.CapSet :=
          if req.fileEffective = true then p
          else RunCOCI.capInter s.effective p
        let i : RunCOCI.CapSet := RunCOCI.capInter s.inheritable s.bounding
        let a : RunCOCI.CapSet :=
          RunCOCI.capInter s.ambient (RunCOCI.capInter p i)
        have hp_b : RunCOCI.capSubset p s.bounding = true :=
          capSubset_capInter_left _ _
        have he_p : RunCOCI.capSubset e p = true := by
          by_cases hef : req.fileEffective = true
          · have he : e = p := by simp [e, hef]
            rw [he]
            exact capSubset_refl p
          · have he : e = RunCOCI.capInter s.effective p := by simp [e, hef]
            rw [he]
            exact capSubset_capInter_right _ _
        have ha_p : RunCOCI.capSubset a p = true := by
          exact capSubset_trans
            (capSubset_capInter_right s.ambient (RunCOCI.capInter p i))
            (capSubset_capInter_left p i)
        have ha_i : RunCOCI.capSubset a i = true := by
          exact capSubset_trans
            (capSubset_capInter_right s.ambient (RunCOCI.capInter p i))
            (capSubset_capInter_right p i)
        change RunCOCI.Inv
          { s with effective := e, permitted := p, inheritable := i, ambient := a }
        exact ⟨he_p, hp_b, ha_p, ha_i⟩
    | enableNoNewPrivs =>
        exact inv_of_same_caps h rfl rfl rfl rfl rfl
    | dropBounding c =>
        let b : RunCOCI.CapSet := RunCOCI.capRemove c s.bounding
        let p : RunCOCI.CapSet := RunCOCI.capInter s.permitted b
        let e : RunCOCI.CapSet := RunCOCI.capInter s.effective p
        let i : RunCOCI.CapSet := RunCOCI.capInter s.inheritable b
        let a : RunCOCI.CapSet := RunCOCI.capInter s.ambient p
        have hp_b : RunCOCI.capSubset p b = true :=
          capSubset_capInter_right _ _
        have he_p : RunCOCI.capSubset e p = true :=
          capSubset_capInter_right _ _
        have ha_p : RunCOCI.capSubset a p = true :=
          capSubset_capInter_right _ _
        have ha_i : RunCOCI.capSubset a i = true := by
          change RunCOCI.capSubset a (RunCOCI.capInter s.inheritable b) = true
          apply capSubset_capInter
          · exact capSubset_trans
              (capSubset_capInter_left s.ambient p) h.ambient_inheritable
          · exact capSubset_trans ha_p hp_b
        change RunCOCI.Inv
          { s with
              effective := e
              permitted := p
              inheritable := i
              bounding := b
              ambient := a }
        exact ⟨he_p, hp_b, ha_p, ha_i⟩
    | dropPermitted c =>
        let p : RunCOCI.CapSet := RunCOCI.capRemove c s.permitted
        let e : RunCOCI.CapSet := RunCOCI.capInter s.effective p
        let a : RunCOCI.CapSet := RunCOCI.capInter s.ambient p
        have hp_b : RunCOCI.capSubset p s.bounding = true :=
          capSubset_capRemove h.permitted_bounding c
        have he_p : RunCOCI.capSubset e p = true :=
          capSubset_capInter_right _ _
        have ha_p : RunCOCI.capSubset a p = true :=
          capSubset_capInter_right _ _
        have ha_i : RunCOCI.capSubset a s.inheritable = true :=
          capSubset_trans
            (capSubset_capInter_left s.ambient p) h.ambient_inheritable
        change RunCOCI.Inv { s with effective := e, permitted := p, ambient := a }
        exact ⟨he_p, hp_b, ha_p, ha_i⟩
    | dropEffective c =>
        have he_p :
            RunCOCI.capSubset (RunCOCI.capRemove c s.effective) s.permitted = true :=
          capSubset_capRemove h.effective_permitted c
        change RunCOCI.Inv { s with effective := RunCOCI.capRemove c s.effective }
        exact ⟨he_p, h.permitted_bounding, h.ambient_permitted, h.ambient_inheritable⟩
    | dropInheritable c =>
        let i : RunCOCI.CapSet := RunCOCI.capRemove c s.inheritable
        let a : RunCOCI.CapSet := RunCOCI.capInter s.ambient i
        have ha_p : RunCOCI.capSubset a s.permitted = true :=
          capSubset_trans
            (capSubset_capInter_left s.ambient i) h.ambient_permitted
        have ha_i : RunCOCI.capSubset a i = true :=
          capSubset_capInter_right _ _
        change RunCOCI.Inv { s with inheritable := i, ambient := a }
        exact ⟨h.effective_permitted, h.permitted_bounding, ha_p, ha_i⟩
    | raiseAmbient c =>
        by_cases hcond :
          (RunCOCI.capMem c s.permitted &&
            RunCOCI.capMem c s.inheritable && !s.noNewPrivs) = true
        · have hp : RunCOCI.capMem c s.permitted = true := by
            have hc' := hcond
            simp only [Bool.and_eq_true, and_assoc] at hc'
            exact hc'.1
          have hi : RunCOCI.capMem c s.inheritable = true := by
            have hc' := hcond
            simp only [Bool.and_eq_true, and_assoc] at hc'
            exact hc'.2.1
          have hap :
              RunCOCI.capSubset (RunCOCI.capInsert c s.ambient) s.permitted = true :=
            capSubset_capInsert hp h.ambient_permitted
          have hai :
              RunCOCI.capSubset (RunCOCI.capInsert c s.ambient) s.inheritable = true :=
            capSubset_capInsert hi h.ambient_inheritable
          have hnew :
              RunCOCI.Inv { s with ambient := RunCOCI.capInsert c s.ambient } :=
            ⟨h.effective_permitted, h.permitted_bounding, hap, hai⟩
          change RunCOCI.Inv
            (if (RunCOCI.capMem c s.permitted &&
                  RunCOCI.capMem c s.inheritable && !s.noNewPrivs) = true
              then { s with ambient := RunCOCI.capInsert c s.ambient } else s)
          simpa [hcond] using hnew
        · change RunCOCI.Inv
            (if (RunCOCI.capMem c s.permitted &&
                  RunCOCI.capMem c s.inheritable && !s.noNewPrivs) = true
              then { s with ambient := RunCOCI.capInsert c s.ambient } else s)
          simpa [hcond] using h
    | clearAmbient =>
        change RunCOCI.Inv { s with ambient := [] }
        exact
          ⟨h.effective_permitted, h.permitted_bounding,
            capSubset_nil s.permitted, capSubset_nil s.inheritable⟩
    | maskPath p =>
        exact inv_of_same_caps h rfl rfl rfl rfl rfl
    | addReadOnlyPath p =>
        exact inv_of_same_caps h rfl rfl rfl rfl rfl
    | setReadOnlyRoot =>
        exact inv_of_same_caps h rfl rfl rfl rfl rfl
    | appendMount m =>
        exact inv_of_same_caps h rfl rfl rfl rfl rfl
  have inv_run (s : RunCOCI.State) (ops : List RunCOCI.Op) :
      RunCOCI.Inv s → RunCOCI.Inv (RunCOCI.run s ops) := by
    induction ops generalizing s with
    | nil =>
        intro h
        exact h
    | cons op ops ih =>
        intro h
        change RunCOCI.Inv (RunCOCI.run (RunCOCI.applyOp op s) ops)
        exact ih (RunCOCI.applyOp op s) (inv_applyOp op s h)
  have hi : RunCOCI.Inv (RunCOCI.run s ops) := inv_run s ops h
  have hp : RunCOCI.capMem c (RunCOCI.run s ops).permitted = true :=
    capMem_of_capSubset hi.effective_permitted hc
  have hb : RunCOCI.capMem c (RunCOCI.run s ops).bounding = true :=
    capMem_of_capSubset hi.permitted_bounding hp
  exact ⟨hp, hb⟩

end Result2

namespace Result3

theorem RunCOCI.noNewPrivs_permitted_run_shrinks (s : RunCOCI.State) (ops : List RunCOCI.Op) (h : s.noNewPrivs = true) : RunCOCI.capSubset (RunCOCI.run s ops).permitted s.permitted = true := by
  have cap_beq_true_iff : ∀ {x c : RunCOCI.Cap}, (x == c) = true ↔ x = c := by
    intro x c
    cases x <;> cases c <;> decide
  have capMem_iff : ∀ {c : RunCOCI.Cap} {l : RunCOCI.CapSet},
      RunCOCI.capMem c l = true ↔ c ∈ l := by
    intro c l
    unfold RunCOCI.capMem
    constructor
    · intro hmem
      have h' : ∃ x, x ∈ l ∧ (x == c) = true := List.any_eq_true.mp hmem
      refine Exists.elim h' ?_
      intro x hx
      exact (cap_beq_true_iff.mp hx.2) ▸ hx.1
    · intro hmem
      apply List.any_eq_true.mpr
      exact ⟨c, hmem, cap_beq_true_iff.mpr rfl⟩
  have capSubset_iff : ∀ {a b : RunCOCI.CapSet},
      RunCOCI.capSubset a b = true ↔ ∀ c, c ∈ a → c ∈ b := by
    intro a b
    unfold RunCOCI.capSubset
    constructor
    · intro h c hc
      exact capMem_iff.mp ((List.all_eq_true.mp h) c hc)
    · intro h
      apply List.all_eq_true.mpr
      intro c hc
      exact capMem_iff.mpr (h c hc)
  have capSubset_refl : ∀ a : RunCOCI.CapSet, RunCOCI.capSubset a a = true := by
    intro a
    apply capSubset_iff.mpr
    intro c hc
    exact hc
  have capSubset_trans : ∀ {a b c : RunCOCI.CapSet},
      RunCOCI.capSubset a b = true → RunCOCI.capSubset b c = true →
      RunCOCI.capSubset a c = true := by
    intro a b c hab hbc
    apply capSubset_iff.mpr
    intro x hxa
    exact capSubset_iff.mp hbc x (capSubset_iff.mp hab x hxa)
  have capInter_subset_left : ∀ a b : RunCOCI.CapSet,
      RunCOCI.capSubset (RunCOCI.capInter a b) a = true := by
    intro a b
    apply capSubset_iff.mpr
    intro c hc
    unfold RunCOCI.capInter at hc
    exact (List.mem_filter.mp hc).1
  have capInter_subset_right : ∀ a b : RunCOCI.CapSet,
      RunCOCI.capSubset (RunCOCI.capInter a b) b = true := by
    intro a b
    apply capSubset_iff.mpr
    intro c hc
    unfold RunCOCI.capInter at hc
    have hmem : RunCOCI.capMem c b = true := (List.mem_filter.mp hc).2
    exact capMem_iff.mp hmem
  have capRemove_subset : ∀ (c : RunCOCI.Cap) (a : RunCOCI.CapSet),
      RunCOCI.capSubset (RunCOCI.capRemove c a) a = true := by
    intro c a
    apply capSubset_iff.mpr
    intro x hx
    unfold RunCOCI.capRemove at hx
    exact (List.mem_filter.mp hx).1
  have step_nnp : ∀ (op : RunCOCI.Op) (s : RunCOCI.State),
      s.noNewPrivs = true → (RunCOCI.applyOp op s).noNewPrivs = true := by
    intro op s hs
    cases op <;> simp [RunCOCI.applyOp, RunCOCI.execTransition, hs]
  have step_perm : ∀ (op : RunCOCI.Op) (s : RunCOCI.State),
      s.noNewPrivs = true →
      RunCOCI.capSubset (RunCOCI.applyOp op s).permitted s.permitted = true := by
    intro op s hs
    cases op <;>
      simp [RunCOCI.applyOp, RunCOCI.execTransition, hs, capSubset_refl,
        capInter_subset_left, capInter_subset_right, capRemove_subset]
  have key : ∀ (ops : List RunCOCI.Op) (s : RunCOCI.State),
      s.noNewPrivs = true →
      (RunCOCI.run s ops).noNewPrivs = true ∧
      RunCOCI.capSubset (RunCOCI.run s ops).permitted s.permitted = true := by
    intro ops
    induction ops with
    | nil =>
        intro s hs
        change s.noNewPrivs = true ∧ RunCOCI.capSubset s.permitted s.permitted = true
        exact ⟨hs, capSubset_refl s.permitted⟩
    | cons op ops ih =>
        intro s hs
        have hn : (RunCOCI.applyOp op s).noNewPrivs = true := step_nnp op s hs
        have hp : RunCOCI.capSubset (RunCOCI.applyOp op s).permitted s.permitted = true :=
          step_perm op s hs
        have hrec := ih (RunCOCI.applyOp op s) hn
        change (RunCOCI.run (RunCOCI.applyOp op s) ops).noNewPrivs = true ∧
          RunCOCI.capSubset (RunCOCI.run (RunCOCI.applyOp op s) ops).permitted s.permitted = true
        exact ⟨hrec.1, capSubset_trans hrec.2 hp⟩
  exact (key ops s h).2

end Result3

namespace Result4

theorem RunCOCI.noNewPrivs_run (s : RunCOCI.State) (ops : List RunCOCI.Op) (h : s.noNewPrivs = true) : (RunCOCI.run s ops).noNewPrivs = true := by
  induction ops generalizing s with
  | nil =>
      simpa [RunCOCI.run] using h
  | cons op ops ih =>
      change (RunCOCI.run (RunCOCI.applyOp op s) ops).noNewPrivs = true
      apply ih
      cases op <;>
        simp [RunCOCI.applyOp, RunCOCI.execTransition, h]

end Result4

end LhRuncOciCapsModel

namespace LhRuncOciCapsModel.Check

open RunCOCI

abbrev Input := State

def compliant (s : Input) : Bool :=
  s.noNewPrivs && s.ambient.isEmpty && s.inheritable.isEmpty &&
    capSubset s.effective s.permitted && capSubset s.permitted s.bounding &&
    capSubset s.bounding [.netBindService]

theorem future_permitted_subset (s : Input) (ok : compliant s = true)
    (ops : List Op) : capSubset (run s ops).permitted s.permitted = true := by
  simp only [compliant, Bool.and_eq_true] at ok
  exact Result3.RunCOCI.noNewPrivs_permitted_run_shrinks s ops ok.1.1.1.1.1

end LhRuncOciCapsModel.Check
