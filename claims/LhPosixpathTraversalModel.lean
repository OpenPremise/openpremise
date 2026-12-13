/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model wave_d/py-posixpath-jail.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
03d21e58eba3a8fbf70a7829b473d0718a4e0cf34311c9373813709c16562bfd.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhPosixpathTraversalModel

namespace PosixJail

def initialSlashes (path : String) : Nat :=
  if path.startsWith "/" then
    if path.startsWith "//" && !(path.startsWith "///") then 2 else 1
  else
    0

structure PathInfo where
  slashCount : Nat
  components : List String

def parsePath (path : String) : PathInfo :=
  { slashCount := initialSlashes path
    components := path.splitOn "/" }

def step (absolute : Bool) (stack : List String) (comp : String) : List String :=
  if comp = "" ∨ comp = "." then
    stack
  else if comp = ".." then
    match stack with
    | [] => if absolute then [] else [".."]
    | top :: rest => if top = ".." then comp :: stack else rest
  else
    comp :: stack

def normFrom (absolute : Bool) (stack : List String) : List String → List String
  | [] => stack
  | comp :: rest => normFrom absolute (step absolute stack comp) rest

def normalizeSegments (absolute : Bool) (components : List String) : List String :=
  (normFrom absolute [] components).reverse

def render (slashCount : Nat) (segments : List String) : String :=
  let body := String.intercalate "/" segments
  match slashCount with
  | 0 => if body = "" then "." else body
  | 1 => "/" ++ body
  | _ => "//" ++ body

def normPath (path : String) : String :=
  let info := parsePath path
  render info.slashCount
    (normalizeSegments (info.slashCount != 0) info.components)

def prefixOf : List String → List String → Bool
  | [], _ => true
  | _ :: _, [] => false
  | a :: as, b :: bs => if a = b then prefixOf as bs else false

def isJailed (root path : String) : Bool :=
  let r := parsePath root
  let p := parsePath path
  (r.slashCount != 0) && (p.slashCount != 0) &&
    prefixOf (normalizeSegments true r.components)
      (normalizeSegments true p.components)

def processLine (line : String) : String :=
  match line.splitOn "\t" with
  | root :: path :: _ =>
      normPath path ++ "\t" ++ (if isJailed root path then "1" else "0")
  | _ =>
      normPath line ++ "\t" ++ (if isJailed "/" line then "1" else "0")

def NoDotDot (segments : List String) : Prop :=
  ∀ segment, segment ∈ segments → segment ≠ ".."

theorem noDotDot_nil : NoDotDot [] := by
  intro segment hmem
  nomatch hmem

theorem noDotDot_tail {segment : String} {segments : List String}
    (h : NoDotDot (segment :: segments)) : NoDotDot segments := by
  intro item hmem
  exact h item (by simp [hmem])

theorem noDotDot_cons {segment : String} {segments : List String}
    (hsegment : segment ≠ "..") (hsegments : NoDotDot segments) :
    NoDotDot (segment :: segments) := by
  intro item hmem
  simp only [List.mem_cons] at hmem
  cases hmem with
  | inl heq =>
      subst item
      exact hsegment
  | inr hmemTail =>
      exact hsegments item hmemTail

theorem step_true_noDotDot (stack : List String) (comp : String)
    (h : NoDotDot stack) : NoDotDot (step true stack comp) := by
  by_cases hempty : comp = ""
  · simpa [step, hempty] using h
  by_cases hdot : comp = "."
  · simpa [step, hempty, hdot] using h
  by_cases hdotdot : comp = ".."
  · subst comp
    cases stack with
    | nil =>
        simpa [step] using noDotDot_nil
    | cons top rest =>
        by_cases htop : top = ".."
        · have htopNe : top ≠ ".." := h top (by simp)
          exact (htopNe htop).elim
        · have hrest : NoDotDot rest := by
            intro item hmem
            exact h item (by simp [hmem])
          simpa [step, htop] using hrest
  · have hcons : NoDotDot (comp :: stack) :=
      noDotDot_cons hdotdot h
    simpa [step, hempty, hdot, hdotdot] using hcons

theorem normFrom_true_noDotDot (components : List String) :
    ∀ stack : List String, NoDotDot stack →
      NoDotDot (normFrom true stack components) := by
  induction components with
  | nil =>
      intro stack h
      exact h
  | cons comp rest ih =>
      intro stack h
      exact ih (step true stack comp) (step_true_noDotDot stack comp h)

theorem normalizeSegments_true_noDotDot (components : List String) :
    NoDotDot (normalizeSegments true components) := by
  have hstack : NoDotDot (normFrom true [] components) :=
    normFrom_true_noDotDot components [] noDotDot_nil
  intro item hmem
  apply hstack item
  simpa [normalizeSegments] using hmem

def CleanSegment (segment : String) : Prop :=
  segment ≠ "" ∧ segment ≠ "." ∧ segment ≠ ".."

def Clean (segments : List String) : Prop :=
  ∀ segment, segment ∈ segments → CleanSegment segment

theorem clean_nil : Clean [] := by
  intro item hmem
  nomatch hmem

theorem clean_tail {segment : String} {segments : List String}
    (h : Clean (segment :: segments)) : Clean segments := by
  intro item hmem
  exact h item (by simp [hmem])

theorem clean_cons {segment : String} {segments : List String}
    (hsegment : CleanSegment segment) (hsegments : Clean segments) :
    Clean (segment :: segments) := by
  intro item hmem
  simp only [List.mem_cons] at hmem
  cases hmem with
  | inl heq =>
      subst item
      exact hsegment
  | inr hmemTail =>
      exact hsegments item hmemTail

theorem step_true_clean (stack : List String) (comp : String)
    (h : Clean stack) : Clean (step true stack comp) := by
  by_cases hempty : comp = ""
  · simpa [step, hempty] using h
  by_cases hdot : comp = "."
  · simpa [step, hempty, hdot] using h
  by_cases hdotdot : comp = ".."
  · subst comp
    cases stack with
    | nil =>
        simpa [step] using (clean_nil : Clean [])
    | cons top rest =>
        have htopNe : top ≠ ".." := by
          have htopClean : CleanSegment top := h top (by simp)
          exact htopClean.2.2
        have hrest : Clean rest := by
          intro item hmem
          exact h item (by simp [hmem])
        simpa [step, htopNe] using hrest
  · have hcomp : CleanSegment comp := ⟨hempty, hdot, hdotdot⟩
    have hcons : Clean (comp :: stack) := clean_cons hcomp h
    simpa [step, hempty, hdot, hdotdot] using hcons

theorem normFrom_true_clean (components : List String) :
    ∀ stack : List String, Clean stack →
      Clean (normFrom true stack components) := by
  induction components with
  | nil =>
      intro stack h
      exact h
  | cons comp rest ih =>
      intro stack h
      exact ih (step true stack comp) (step_true_clean stack comp h)

theorem normalizeSegments_true_clean (components : List String) :
    Clean (normalizeSegments true components) := by
  have hstack : Clean (normFrom true [] components) :=
    normFrom_true_clean components [] clean_nil
  intro item hmem
  apply hstack item
  simpa [normalizeSegments] using hmem

theorem normFrom_true_of_clean (components : List String) :
    ∀ stack : List String, Clean components →
      normFrom true stack components = components.reverse ++ stack := by
  induction components with
  | nil =>
      intro stack _hclean
      rfl
  | cons comp rest ih =>
      intro stack hclean
      have hcomp : CleanSegment comp := hclean comp (by simp)
      have hrest : Clean rest := by
        intro item hmem
        exact hclean item (by simp [hmem])
      have hstep : step true stack comp = comp :: stack := by
        simp [step, hcomp.1, hcomp.2.1, hcomp.2.2]
      change normFrom true (step true stack comp) rest =
        (comp :: rest).reverse ++ stack
      rw [hstep, ih (comp :: stack) hrest]
      simp [List.reverse_cons, List.append_assoc]

theorem normalizeSegments_true_idempotent (components : List String) :
    normalizeSegments true (normalizeSegments true components) =
      normalizeSegments true components := by
  have hclean : Clean (normalizeSegments true components) :=
    normalizeSegments_true_clean components
  have hrun : normFrom true [] (normalizeSegments true components) =
      (normalizeSegments true components).reverse := by
    simpa using
      (normFrom_true_of_clean (normalizeSegments true components) [] hclean)
  change (normFrom true [] (normalizeSegments true components)).reverse =
    normalizeSegments true components
  rw [hrun]
  simp

theorem prefixOf_append_ne (pre : List String) (a b : String)
    (rest : List String) (h : a ≠ b) :
    prefixOf (pre ++ [a]) (pre ++ (b :: rest)) = false := by
  induction pre with
  | nil =>
      simp [prefixOf, h]
  | cons segment pre ih =>
      simp [prefixOf, ih]

theorem srv_www_sibling_rejected :
    prefixOf ["srv", "www"] ["srv", "www2"] = false := by
  have h : "www" ≠ "www2" := by decide
  simpa using (prefixOf_append_ne ["srv"] "www" "www2" [] h)

end PosixJail

end LhPosixpathTraversalModel

namespace LhPosixpathTraversalModel.Check

open PosixJail

abbrev Input := String × String

def compliant (input : Input) : Bool := isJailed input.1 input.2

theorem normalized_segments (input : Input) (ok : compliant input = true) :
    let r := normalizeSegments true (parsePath input.1).components
    let p := normalizeSegments true (parsePath input.2).components
    NoDotDot p ∧ prefixOf r p = true := by
  simp only [compliant, isJailed, Bool.and_eq_true] at ok
  exact ⟨normalizeSegments_true_noDotDot _, ok.2⟩

end LhPosixpathTraversalModel.Check
