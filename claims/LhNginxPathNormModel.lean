/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_c/nginx-path-norm.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
2e9187df9e48629c4299786163a01dea8e3b343aafda4748b396a7d8ceef4b4c.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhNginxPathNormModel

namespace NginxPathNorm

abbrev Segment := String
abbrev Path := List Segment

def SafeSegment (s : Segment) : Prop :=
  s ≠ "" ∧ s ≠ "." ∧ s ≠ ".."

def SafePath (p : Path) : Prop :=
  ∀ s : Segment, s ∈ p → SafeSegment s

-- The accumulator is reversed. A parent reference at the empty accumulator is
-- clamped at the root rather than being allowed to escape it.
def normAux (stack : Path) : Path → Path
  | [] => stack.reverse
  | s :: rest =>
      if s == "" then
        normAux stack rest
      else if s == "." then
        normAux stack rest
      else if s == ".." then
        match stack with
        | [] => normAux [] rest
        | _ :: st => normAux st rest
      else
        normAux (s :: stack) rest

def normalize (p : Path) : Path :=
  normAux [] p

-- Paths are represented as slash-separated segment lists, so merging slashes
-- removes empty components.
def mergeSlashes (p : Path) : Path :=
  p.filter (fun s => !(s == ""))

def parentRefs : Nat → Path
  | 0 => []
  | Nat.succ n => ".." :: parentRefs n

def resolveUnder (root : Path) (request : Path) : Path :=
  root ++ normalize request

def Jailed (root : Path) (target : Path) : Prop :=
  SafePath root ∧ ∃ suffix : Path, SafePath suffix ∧ target = root ++ suffix

def IsPrefix (pre : Path) (xs : Path) : Prop :=
  ∃ tail : Path, xs = pre ++ tail

inductive LocationKind where
  | exact
  | prefix

structure Location where
  kind : LocationKind
  pattern : Path
  root : Path
  deny : Bool

def prefixB : Path → Path → Bool
  | [], _ => true
  | _ :: _, [] => false
  | a :: as, b :: bs => (a == b) && prefixB as bs

def exactB (p : Path) (loc : Location) : Bool :=
  match loc.kind with
  | LocationKind.exact => loc.pattern == p
  | LocationKind.prefix => false

def prefixMatchB (p : Path) (loc : Location) : Bool :=
  match loc.kind with
  | LocationKind.exact => false
  | LocationKind.prefix => prefixB loc.pattern p

def findExact (p : Path) : List Location → Option Location
  | [] => none
  | loc :: rest =>
      if exactB p loc then some loc else findExact p rest

-- The selected prefix is the rightmost rule among those of maximum length.
def selectPrefix (p : Path) : List Location → Option Location
  | [] => none
  | loc :: rest =>
      let tail := selectPrefix p rest
      if prefixMatchB p loc then
        match tail with
        | none => some loc
        | some best =>
            if best.pattern.length < loc.pattern.length then some loc else tail
      else
        tail

-- An exact location takes precedence over every prefix location.
def selectLocation (p : Path) (table : List Location) : Option Location :=
  match findExact p table with
  | some loc => some loc
  | none => selectPrefix p table

-- The default policy is deny.
def allowB (table : List Location) (p : Path) : Bool :=
  match selectLocation p table with
  | none => false
  | some loc => !loc.deny

def dropSegments : Nat → Path → Path
  | 0, xs => xs
  | Nat.succ _, [] => []
  | Nat.succ n, _ :: xs => dropSegments n xs

-- Alias substitution removes the matched location prefix before normalizing
-- the remainder. Consequently, no remainder traversal can escape loc.root.
def aliasResolve (loc : Location) (request : Path) : Path :=
  resolveUnder loc.root (dropSegments loc.pattern.length request)

end NginxPathNorm

namespace Result1

private theorem safePath_normAux (stack : NginxPathNorm.Path) (p : NginxPathNorm.Path)
    (hstack : NginxPathNorm.SafePath stack) :
    NginxPathNorm.SafePath (NginxPathNorm.normAux stack p) := by
  induction p generalizing stack with
  | nil =>
      simpa [NginxPathNorm.SafePath, NginxPathNorm.normAux, List.mem_reverse] using hstack
  | cons s rest ih =>
      by_cases hEmpty : s = ""
      · subst s
        simpa [NginxPathNorm.normAux] using ih stack hstack
      by_cases hDot : s = "."
      · subst s
        simpa [NginxPathNorm.normAux] using ih stack hstack
      by_cases hDotDot : s = ".."
      · subst s
        cases stack with
        | nil =>
            have hempty : NginxPathNorm.SafePath ([] : NginxPathNorm.Path) := by
              simp [NginxPathNorm.SafePath]
            simpa [NginxPathNorm.normAux] using ih [] hempty
        | cons top st =>
            have hst : NginxPathNorm.SafePath st := by
              intro x hx
              exact hstack x (List.mem_cons_of_mem top hx)
            simpa [NginxPathNorm.normAux] using ih st hst
      · have hs : NginxPathNorm.SafePath (s :: stack) := by
          intro x hx
          rcases List.mem_cons.mp hx with rfl | hx
          · exact ⟨hEmpty, hDot, hDotDot⟩
          · exact hstack x hx
        simpa [NginxPathNorm.normAux, hEmpty, hDot, hDotDot] using
          ih (s :: stack) hs

private theorem safePath_normalize (p : NginxPathNorm.Path) :
    NginxPathNorm.SafePath (NginxPathNorm.normalize p) := by
  simpa [NginxPathNorm.normalize] using
    safePath_normAux [] p (by simp [NginxPathNorm.SafePath])

theorem alias_resolve_jailed (loc : NginxPathNorm.Location) (request : NginxPathNorm.Path) (hroot : NginxPathNorm.SafePath loc.root) : NginxPathNorm.Jailed loc.root (NginxPathNorm.aliasResolve loc request) := by
  refine ⟨hroot, NginxPathNorm.normalize (NginxPathNorm.dropSegments loc.pattern.length request), ?_, ?_⟩
  · exact safePath_normalize _
  · rfl

end Result1

namespace Result2

private theorem normAux_filter_empty (stack : NginxPathNorm.Path)
    (p : NginxPathNorm.Path) :
    NginxPathNorm.normAux stack (p.filter fun s => !(s == "")) =
      NginxPathNorm.normAux stack p := by
  induction p generalizing stack with
  | nil => rfl
  | cons s rest ih =>
      simp only [List.filter_cons]
      cases hEmpty : (s == "") with
      | true =>
          simp [hEmpty, NginxPathNorm.normAux, ih]
      | false =>
          cases hDot : (s == ".") with
          | true =>
              simp [hEmpty, hDot, NginxPathNorm.normAux, ih]
          | false =>
              cases hDotDot : (s == "..") with
              | true =>
                  cases stack <;>
                    simp [hEmpty, hDot, hDotDot, NginxPathNorm.normAux, ih]
              | false =>
                  simp [hEmpty, hDot, hDotDot, NginxPathNorm.normAux, ih]

theorem mergeSlashes_preserves_normalize (p : NginxPathNorm.Path) : NginxPathNorm.normalize (NginxPathNorm.mergeSlashes p) = NginxPathNorm.normalize p := by
  simpa [NginxPathNorm.normalize, NginxPathNorm.mergeSlashes] using
    normAux_filter_empty [] p

end Result2

namespace Result3

private theorem nginx_beq_false_of_ne {a b : NginxPathNorm.Segment} (h : a ≠ b) :
    (a == b) = false := by
  cases hab : (a == b) with
  | false => rfl
  | true =>
      exact False.elim (h (eq_of_beq hab))

private theorem nginx_safePath_nil : NginxPathNorm.SafePath [] := by
  intro s hs
  simp at hs

private theorem nginx_safePath_reverse {p : NginxPathNorm.Path}
    (hp : NginxPathNorm.SafePath p) : NginxPathNorm.SafePath p.reverse := by
  intro s hs
  exact hp s (List.mem_reverse.mp hs)

private theorem nginx_safePath_tail {s : NginxPathNorm.Segment} {p : NginxPathNorm.Path}
    (hp : NginxPathNorm.SafePath (s :: p)) : NginxPathNorm.SafePath p := by
  intro t ht
  exact hp t (by simp [ht])

private theorem nginx_safePath_cons {s : NginxPathNorm.Segment} {p : NginxPathNorm.Path}
    (hs : NginxPathNorm.SafeSegment s) (hp : NginxPathNorm.SafePath p) :
    NginxPathNorm.SafePath (s :: p) := by
  intro t ht
  simp only [List.mem_cons] at ht
  rcases ht with rfl | ht
  · exact hs
  · exact hp t ht

private theorem nginx_normAux_safe (p : NginxPathNorm.Path) :
    ∀ stack : NginxPathNorm.Path,
      NginxPathNorm.SafePath stack →
      NginxPathNorm.SafePath (NginxPathNorm.normAux stack p) := by
  induction p with
  | nil =>
      intro stack hstack
      simpa [NginxPathNorm.normAux] using nginx_safePath_reverse hstack
  | cons s rest ih =>
      intro stack hstack
      by_cases hEmpty : s = ""
      · subst s
        simpa [NginxPathNorm.normAux] using ih stack hstack
      · by_cases hDot : s = "."
        · subst s
          simpa [NginxPathNorm.normAux] using ih stack hstack
        · by_cases hDotDot : s = ".."
          · subst s
            cases stack with
            | nil =>
                simpa [NginxPathNorm.normAux] using ih [] nginx_safePath_nil
            | cons t st =>
                have hst : NginxPathNorm.SafePath st := nginx_safePath_tail hstack
                simpa [NginxPathNorm.normAux] using ih st hst
          · have hs : NginxPathNorm.SafeSegment s := ⟨hEmpty, hDot, hDotDot⟩
            have h1 : (s == "") = false := nginx_beq_false_of_ne hEmpty
            have h2 : (s == ".") = false := nginx_beq_false_of_ne hDot
            have h3 : (s == "..") = false := nginx_beq_false_of_ne hDotDot
            have hstack' : NginxPathNorm.SafePath (s :: stack) :=
              nginx_safePath_cons hs hstack
            simpa [NginxPathNorm.normAux, h1, h2, h3] using ih (s :: stack) hstack'

private theorem nginx_normAux_of_safe (p : NginxPathNorm.Path) :
    NginxPathNorm.SafePath p →
      ∀ stack : NginxPathNorm.Path,
        NginxPathNorm.normAux stack p = stack.reverse ++ p := by
  induction p with
  | nil =>
      intro hp stack
      simp [NginxPathNorm.normAux]
  | cons s rest ih =>
      intro hp stack
      have hs : NginxPathNorm.SafeSegment s := hp s (by simp)
      have hrest : NginxPathNorm.SafePath rest := nginx_safePath_tail hp
      have h1 : (s == "") = false := nginx_beq_false_of_ne hs.1
      have h2 : (s == ".") = false := nginx_beq_false_of_ne hs.2.1
      have h3 : (s == "..") = false := nginx_beq_false_of_ne hs.2.2
      calc
        NginxPathNorm.normAux stack (s :: rest) =
            NginxPathNorm.normAux (s :: stack) rest := by
              simp [NginxPathNorm.normAux, h1, h2, h3]
        _ = (s :: stack).reverse ++ rest := ih hrest (s :: stack)
        _ = stack.reverse ++ (s :: rest) := by
              simp [List.reverse_cons, List.append_assoc]

theorem normalize_idempotent (p : NginxPathNorm.Path) : NginxPathNorm.normalize (NginxPathNorm.normalize p) = NginxPathNorm.normalize p := by
  have hp0 := nginx_normAux_safe p [] nginx_safePath_nil
  have hp : NginxPathNorm.SafePath (NginxPathNorm.normalize p) := by
    simpa only [NginxPathNorm.normalize] using hp0
  have h := nginx_normAux_of_safe (NginxPathNorm.normalize p) hp []
  simpa only [NginxPathNorm.normalize, List.reverse_nil, List.nil_append] using h

end Result3

namespace Result4

private theorem safePath_nil : NginxPathNorm.SafePath ([] : NginxPathNorm.Path) := by
  intro s hs
  cases hs

private theorem safePath_reverse {p : NginxPathNorm.Path}
    (h : NginxPathNorm.SafePath p) : NginxPathNorm.SafePath p.reverse := by
  intro s hs
  exact h s (List.mem_reverse.mp hs)

private theorem normAux_safe (p : NginxPathNorm.Path) :
    ∀ stack : NginxPathNorm.Path,
      NginxPathNorm.SafePath stack →
        NginxPathNorm.SafePath (NginxPathNorm.normAux stack p) := by
  induction p with
  | nil =>
      intro stack hstack
      exact safePath_reverse hstack
  | cons s rest ih =>
      intro stack hstack
      by_cases hEmpty : (s == "") = true
      · simpa [NginxPathNorm.normAux, hEmpty] using ih stack hstack
      · by_cases hDot : (s == ".") = true
        · simpa [NginxPathNorm.normAux, hEmpty, hDot] using ih stack hstack
        · by_cases hDotDot : (s == "..") = true
          · cases stack with
            | nil =>
                simpa [NginxPathNorm.normAux, hEmpty, hDot, hDotDot] using
                  ih [] safePath_nil
            | cons top st =>
                have hst : NginxPathNorm.SafePath st := by
                  intro x hx
                  exact hstack x (List.mem_cons_of_mem top hx)
                simpa [NginxPathNorm.normAux, hEmpty, hDot, hDotDot] using
                  ih st hst
          · have hneEmpty : s ≠ "" := by
              intro h
              subst s
              simp at hEmpty
            have hneDot : s ≠ "." := by
              intro h
              subst s
              simp at hDot
            have hneDotDot : s ≠ ".." := by
              intro h
              subst s
              simp at hDotDot
            have hseg : NginxPathNorm.SafeSegment s :=
              ⟨hneEmpty, hneDot, hneDotDot⟩
            have hstack' : NginxPathNorm.SafePath (s :: stack) := by
              intro x hx
              rcases List.mem_cons.mp hx with rfl | hx'
              · exact hseg
              · exact hstack x hx'
            simpa [NginxPathNorm.normAux, hEmpty, hDot, hDotDot] using
              ih (s :: stack) hstack'

theorem normalize_safe (p : NginxPathNorm.Path) : NginxPathNorm.SafePath (NginxPathNorm.normalize p) := by
  exact normAux_safe p [] safePath_nil

end Result4

end LhNginxPathNormModel

namespace LhNginxPathNormModel.Check

open NginxPathNorm

abbrev Input := Path × Path × Bool × Bool

def location (i : Input) : Location := ⟨.prefix, i.1, i.2.1, false⟩

def clean (p : Path) : Bool := !p.isEmpty && decide (normalize p = p)

def compliant (i : Input) : Bool :=
  clean i.1 && clean i.2.1 && i.2.2.1 && i.2.2.2

theorem modeled_alias_stays_jailed (i : Input) (ok : compliant i = true) (p : Path) :
    Jailed (location i).root (aliasResolve (location i) p) := by
  apply Result1.alias_resolve_jailed
  simp only [compliant, clean, Bool.and_eq_true, decide_eq_true_eq] at ok
  change SafePath i.2.1
  rw [← ok.1.1.2.2]
  exact Result4.normalize_safe _

end LhNginxPathNormModel.Check
