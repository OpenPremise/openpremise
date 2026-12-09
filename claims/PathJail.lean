/-
PathJail: a model of the POSIX path normaliser of CPython (posixpath.normpath) and a jail
test built on it. A model written for this build by model sessions, for the runtime
differential of tools/diff_oracle_v2.py. The module defines no program entry point: the
differential and the red-team judge each append their own driver, which calls the bound
decision function PathJail.isJailed by name. Core Lean only.
-/
namespace PathJail

/-- One component step of the normaliser. `abs` is true when the path began with a slash.
The stack is reversed: its head is the last component kept. -/
def step (abs : Bool) (acc : List String) (c : String) : List String :=
  if c == "" || c == "." then acc
  else if c == ".." then
    match acc with
    | [] => if abs then [] else [".."]
    | h :: t => if h == ".." then ".." :: h :: t else t
  else c :: acc

/-- The components normpath keeps, in order. -/
def normComps (abs : Bool) (cs : List String) : List String :=
  (cs.foldl (step abs) []).reverse

/-- Leading slashes normpath keeps: two when the path begins with exactly two, one when it
begins with one or with three or more, none otherwise. -/
def leadSlashes (p : String) : Nat :=
  if p.startsWith "//" && !p.startsWith "///" then 2
  else if p.startsWith "/" then 1
  else 0

/-- posixpath.normpath. -/
def normpath (p : String) : String :=
  if p.isEmpty then "."
  else
    let k := leadSlashes p
    let out := "".pushn '/' k ++ String.intercalate "/" (normComps (k != 0) (p.splitOn "/"))
    if out.isEmpty then "." else out

/-- The prefix a path below the normalised root `r` begins with: `r` itself when it already ends
in a slash, else `r` followed by a slash. -/
def jailPrefix (r : String) : String := if r.endsWith "/" then r else r ++ "/"

/-- The first slash-separated component of a string (the whole string when it holds no slash). -/
def firstComp (s : String) : String := (s.splitOn "/").headD ""

theorem step_abs_no_dotdot (acc : List String) (c : String) (h : ".." ∉ acc) :
    ".." ∉ step true acc c := by
  unfold step
  split
  · exact h
  · split
    · cases acc with
      | nil => simp
      | cons x t =>
        simp only []
        split
        · rename_i hx
          exact absurd (by simp at hx; simp [hx]) h
        · intro hm
          exact h (List.mem_cons_of_mem x hm)
    · rename_i _ h2
      intro hm
      cases hm with
      | head => exact h2 (by simp)
      | tail _ ht => exact h ht

theorem foldl_abs_no_dotdot (cs : List String) :
    ∀ (acc : List String), ".." ∉ acc → ".." ∉ cs.foldl (step true) acc := by
  induction cs with
  | nil => intro acc h; exact h
  | cons c rest ih =>
    intro acc h
    exact ih (step true acc c) (step_abs_no_dotdot acc c h)

/-- An absolute path never keeps a parent component after normalisation. -/
theorem normComps_abs_no_dotdot (cs : List String) : ".." ∉ normComps true cs := by
  unfold normComps
  intro hm
  exact foldl_abs_no_dotdot cs [] (by simp) (List.mem_reverse.mp hm)

/-- The jail test: the normalised path equals the normalised root, or it continues the root after a
slash and the first component of what follows is not `..`. The second condition matters only for a
relative root made of leading parent steps (the root of one parent step, and a path of two parent
steps): such a path climbs above the root, so it is outside. -/
def isJailed (root path : String) : Bool :=
  let r := normpath root
  let n := normpath path
  n == r || (n.startsWith (jailPrefix r) && firstComp (n.drop (jailPrefix r).length).toString != "..")

/-- Every path is inside its own jail. -/
theorem isJailed_self (p : String) : isJailed p p = true := by
  simp [isJailed]

/-- A path called inside that is not the root itself never continues the root with a `..` step. -/
theorem isJailed_no_parent_step (root path : String) (h : isJailed root path = true)
    (hne : (normpath path == normpath root) = false) :
    firstComp ((normpath path).drop (jailPrefix (normpath root)).length).toString ≠ ".." := by
  simp only [isJailed, hne, Bool.false_or, Bool.and_eq_true, bne_iff_ne, ne_eq] at h
  exact h.2

end PathJail
