/-! The functional spec of K2's two scope-and-binding queries of the old core's FastAPI reader
(assure/checkers/identity/adapters/python_fastapi/extract.py at 343cd51a700ea3a00f4b4943435cfcebc5bb1001),
re-anchored by name at the kernel's K2 unit (kernel/src/k2/view.rs and kernel/src/k2/queries.rs). Two models,
each over an abstract input, with the two theorems K2's acceptance names. Every definition is structural
recursion or a closed conditional, so each is total and the kernel unfolds it on any input; the theorems are
quantified over the model's inputs, never a decide or rfl on a closed constant.

- `gapPath` models `_View.gap_path(dotted, depth)` (extract.py:230-245), the kernel's `View::gap_path`/`gap_path_of`
  in view.rs. Finite maps (gap_modules, modules, defs, module_imports) are association lists; a dotted name is a
  list of segments, re-joined and re-split across a re-export hop exactly as the Python string recursion does. The
  bound is the old core's: `depth > 8` returns none, the top call sits at depth 0, so a chain of h re-export hops
  resolves in the call at depth h — h = 8 resolves and h = 9 is null. `gap_path_depth` states both parts:
  (a) any call past the bound is none; (b) every chain of ≤ 8 re-export hops (an inductive over the maps) resolves
  the top call to its gap file.
- `moduleBindings` models `_module_bindings(tree, name)` (extract.py:3405-3444), the kernel's `module_bindings` in
  queries.rs: the LIFO stack over the module body, none under any reachable star import or def/class whose subtree
  names the name in a `global`, plain dotted imports coalesced to +1. Order does not change the result (any
  reachable none wins, extract.py:3407), so the count and the none test are read off the walk's descent.
  `module_bindings_none_on_star` states that a star import reachable by the walk forces none, for every name. -/

namespace Assure.K2

/-! ## A model of `gap_path` (extract.py:230-245; view.rs `gap_path`) -/

/-- The view's finite maps as the recursion reads them: `gapModules` and `modules` keyed by module prefix (gap file
path, and the last-wins parsed path), `defs` the set of qualified `module.name` keys, `moduleImports` each module's
`_absolute_imports` as local → target. -/
structure View where
  gapModules : List (String × String)
  modules : List (String × String)
  defs : List (String × String)
  moduleImports : List (String × List (String × String))

/-- The prefix loop's verdict at one call: a final answer, or a re-export hop to a new dotted name at depth + 1. -/
inductive Step where
  | done : Option String → Step
  | hop  : List String → Step

/-- `".".join([target] + rest)` re-split on "." (extract.py:244): a dotted target re-segments, so the hop sees the
same string the Python recursion does. -/
def resplit (segs : List String) : List String := (String.intercalate "." segs).splitOn "."

/-- The `for i in range(len(parts), 0, -1)` loop (extract.py:236-244): the longest prefix first; `gap_modules` wins
over `modules` at the same prefix; a parsed module with the whole name consumed, or a `module.next` that is a def,
returns none; otherwise it follows `module_imports[prefix][next]` into a hop. `parts[k+1]? = none` is Python's
`i == len(parts)`. -/
def prefixLoop (v : View) (parts : List String) : Nat → Step
  | 0 => .done none
  | k+1 =>
    let pfx := String.intercalate "." (parts.take (k+1))
    match v.gapModules.lookup pfx with
    | some g => .done (some g)
    | none =>
      if (v.modules.lookup pfx).isSome then
        match parts[k+1]? with
        | none => .done none
        | some seg =>
          if (v.defs.lookup (pfx ++ "." ++ seg)).isSome then .done none
          else match (v.moduleImports.lookup pfx).bind (fun d => d.lookup seg) with
            | some target => if target == "" then .done none else .hop (resplit (target :: parts.drop (k+2)))
            | none => .done none
      else prefixLoop v parts k

/-- `_View.gap_path` (extract.py:230-245): none when the string is empty, when there are no gap modules, or past the
depth bound; otherwise the prefix loop, recursing on a re-export hop at depth + 1. -/
def gapPath (v : View) (dotted : List String) (depth : Nat) : Option String :=
  if 8 < depth then none
  else if String.intercalate "." dotted = "" ∨ v.gapModules = [] then none
  else match prefixLoop v dotted dotted.length with
    | .done r => r
    | .hop next => gapPath v next (depth + 1)
termination_by 9 - depth
decreasing_by omega

/-- A chain over the maps, stated as a hypothesis: `d` resolves at `depth` to the gap file `g`, either directly (the
prefix loop lands on a gap module) or through one re-export hop to `d'` which itself resolves at `depth + 1`. Each
node carries the guard's side conditions (non-empty string, some gap module, `depth ≤ 8`), so a derivation of height
h exists exactly when h ≤ 8: the direct node sits at the accumulated depth. -/
inductive Resolves (v : View) : List String → Nat → String → Prop
  | direct {d depth g} :
      depth ≤ 8 → String.intercalate "." d ≠ "" → v.gapModules ≠ [] →
      prefixLoop v d d.length = Step.done (some g) → Resolves v d depth g
  | hop {d d' depth g} :
      depth ≤ 8 → String.intercalate "." d ≠ "" → v.gapModules ≠ [] →
      prefixLoop v d d.length = Step.hop d' → Resolves v d' (depth + 1) g →
      Resolves v d depth g

/-- Any call past the depth bound is none (extract.py:233, `depth > 8`). -/
theorem gapPath_past_bound (v : View) (d : List String) (depth : Nat) (h : 8 < depth) :
    gapPath v d depth = none := by
  rw [gapPath]; split
  · rfl
  · omega

/-- A chain of ≤ 8 re-export hops resolves to its gap file: the top call at the chain's depth returns `some g`. -/
theorem resolves_sound (v : View) {d : List String} {depth : Nat} {g : String}
    (h : Resolves v d depth g) : gapPath v d depth = some g := by
  induction h with
  | direct hle hne hgm hpl =>
      rw [gapPath]; split
      · omega
      · split
        · rename_i hc; exact (hc.elim hne hgm).elim
        · rw [hpl]
  | hop hle hne hgm hpl _ ih =>
      rw [gapPath]; split
      · omega
      · split
        · rename_i hc; exact (hc.elim hne hgm).elim
        · rw [hpl]; exact ih

/-- K2's acceptance row `Assure.K2.gap_path_depth`, both parts, quantified over the model's inputs:
(a) depth 9 (and beyond) refuses; (b) a chain of ≤ 8 re-export hops resolves the top call at depth 0 to its gap file. -/
theorem gap_path_depth :
    (∀ (v : View) (d : List String) (depth : Nat), 8 < depth → gapPath v d depth = none) ∧
    (∀ (v : View) (d : List String) (g : String), Resolves v d 0 g → gapPath v d 0 = some g) :=
  ⟨fun v d depth h => gapPath_past_bound v d depth h,
   fun v _ _ h => resolves_sound v h⟩

/-! ## A model of `_module_bindings` (extract.py:3405-3444; queries.rs `module_bindings`) -/

/-- One import alias as the branch reads it (extract.py:3429-3438): its local name, whether it is the star local
`"*"`, and whether it is an unaliased dotted import (`asname` is None and the name has a dot), the shape that feeds
`plain_dotted`. -/
structure Alias where
  localName : String
  isStar : Bool
  plainDotted : Bool

/-- The statement-tree node classes `_module_bindings` branches on. `children` for a def/class is the decorators,
defaults, kw_defaults, annotations, bases, keywords and returns the walk pushes (extract.py:3416-3423) — never the
body, which the walk does not enter; `hasGlobalInside` is `any(Global naming name) in ast.walk(node)`
(extract.py:3414). A lambda pushes its defaults and kw_defaults (extract.py:3426-3428). `binder` is an
ExceptHandler/MatchAs/MatchStar `.name` or a MatchMapping `.rest`, counted then descended; `other` is any remaining
node, counted for nothing and descended into. -/
inductive Tree where
  | defcls (name : String) (hasGlobalInside : Bool) (children : List Tree)
  | lam (children : List Tree)
  | imp (aliases : List Alias)
  | nameSD (id : String)
  | binder (name : String) (children : List Tree)
  | other (children : List Tree)

/-! A well-founded measure for the stack walk: the total node count. -/
mutual
def size : Tree → Nat
  | .defcls _ _ ch => 1 + sizes ch
  | .lam ch => 1 + sizes ch
  | .imp _ => 1
  | .nameSD _ => 1
  | .binder _ ch => 1 + sizes ch
  | .other ch => 1 + sizes ch
def sizes : List Tree → Nat
  | [] => 0
  | t :: ts => size t + sizes ts
end

theorem sizes_append (a b : List Tree) : sizes (a ++ b) = sizes a + sizes b := by
  induction a with
  | nil => simp [sizes]
  | cons x xs ih => simp only [List.cons_append, sizes, ih]; omega

theorem size_pos (t : Tree) : 0 < size t := by cases t <;> simp only [size] <;> omega

/-- One import node's aliases (extract.py:3429-3438): none if any alias is the star local; otherwise the count
contributed and whether a plain-dotted alias for the name was seen (which coalesces to +1 at the end). A plain-dotted
alias for the name adds to `plain_dotted`, not to `count`; any other local matching the name adds one. -/
def aliasScan (name : String) : List Alias → Option (Nat × Bool)
  | [] => some (0, false)
  | a :: rest =>
    if a.isStar then none
    else match aliasScan name rest with
      | none => none
      | some (c, pd) =>
        if a.localName == name ∧ a.plainDotted then some (c, true)
        else some (c + (if a.localName == name then 1 else 0), pd)

/-- The scan of one import node is none exactly when a star local is present. -/
theorem aliasScan_cons_none (name : String) (a : Alias) (rest : List Alias) :
    aliasScan name (a :: rest) = none ↔ (a.isStar = true ∨ aliasScan name rest = none) := by
  rw [aliasScan]
  cases h : a.isStar with
  | true => simp
  | false =>
    simp only [Bool.false_eq_true, reduceIte]
    cases aliasScan name rest with
    | none => simp
    | some p => obtain ⟨c, pd⟩ := p; simp only; split <;> simp
theorem aliasScan_none_iff_star (name : String) (as : List Alias) :
    aliasScan name as = none ↔ ∃ a ∈ as, a.isStar := by
  induction as with
  | nil => simp [aliasScan]
  | cons a rest ih =>
    rw [aliasScan_cons_none, ih]
    simp only [List.mem_cons]
    constructor
    · rintro (h | ⟨x, hx, hs⟩)
      · exact ⟨a, Or.inl rfl, h⟩
      · exact ⟨x, Or.inr hx, hs⟩
    · rintro ⟨x, rfl | hx, hs⟩
      · exact Or.inl hs
      · exact Or.inr ⟨x, hx, hs⟩

/-- The LIFO stack walk (extract.py:3408-3444): a def/class with a `global` naming the name forces none and does not
descend into its body; a lambda only pushes its defaults; an import forces none on a star and otherwise adds its
count; a Name Store/Del, a binder name and the children of the remaining nodes are counted and pushed. `plain_dotted`
coalesces to +1 at the end (extract.py:3444). The visit order does not change the result, so children are pushed in
list order. -/
def walk (name : String) : List Tree → Nat → Bool → Option Nat
  | [], count, pd => some (count + (if pd then 1 else 0))
  | t :: rest, count, pd =>
    match t with
    | .defcls nm hg ch => if hg then none else walk name (ch ++ rest) (count + (if nm == name then 1 else 0)) pd
    | .lam ch => walk name (ch ++ rest) count pd
    | .imp aliases =>
        match aliasScan name aliases with
        | none => none
        | some (c, nodePd) => walk name rest (count + c) (pd || nodePd)
    | .nameSD id => walk name rest (count + (if id == name then 1 else 0)) pd
    | .binder nm ch => walk name (ch ++ rest) (count + (if nm == name then 1 else 0)) pd
    | .other ch => walk name (ch ++ rest) count pd
termination_by stack _ _ => sizes stack
decreasing_by all_goals (simp_wf; simp only [sizes_append, sizes, size]; omega)

/-- `_module_bindings(tree, name)` (extract.py:3405): the walk seeded with the module body, here the one input node. -/
def moduleBindings (t : Tree) (name : String) : Option Nat := walk name [t] 0 false

/-! A star import is reachable by the walk's descent: in an import node, in a def/class's or lambda's pushed children
(decorators, defaults, …), or in a binder's or other node's children. It does not enter a def/class/lambda body, as
the walk does not (`hasStar`). -/
mutual
def hasStar : Tree → Bool
  | .defcls _ _ ch => hasStarL ch
  | .lam ch => hasStarL ch
  | .imp aliases => aliases.any (·.isStar)
  | .nameSD _ => false
  | .binder _ ch => hasStarL ch
  | .other ch => hasStarL ch
def hasStarL : List Tree → Bool
  | [] => false
  | t :: ts => hasStar t || hasStarL ts
end

theorem hasStarL_append (a b : List Tree) : hasStarL (a ++ b) = (hasStarL a || hasStarL b) := by
  induction a with
  | nil => simp [hasStarL]
  | cons x xs ih => simp only [List.cons_append, hasStarL, ih, Bool.or_assoc]

theorem walk_defcls_g (name nm : String) (ch rest : List Tree) (count : Nat) (pd : Bool) :
    walk name (.defcls nm true ch :: rest) count pd = none := by rw [walk]; simp
theorem walk_defcls (name nm : String) (ch rest : List Tree) (count : Nat) (pd : Bool) :
    walk name (.defcls nm false ch :: rest) count pd
      = walk name (ch ++ rest) (count + (if nm == name then 1 else 0)) pd := by rw [walk]; simp
theorem walk_lam (name : String) (ch rest : List Tree) (count : Nat) (pd : Bool) :
    walk name (.lam ch :: rest) count pd = walk name (ch ++ rest) count pd := by rw [walk]
theorem walk_nameSD (name id : String) (rest : List Tree) (count : Nat) (pd : Bool) :
    walk name (.nameSD id :: rest) count pd = walk name rest (count + (if id == name then 1 else 0)) pd := by rw [walk]
theorem walk_binder (name nm : String) (ch rest : List Tree) (count : Nat) (pd : Bool) :
    walk name (.binder nm ch :: rest) count pd
      = walk name (ch ++ rest) (count + (if nm == name then 1 else 0)) pd := by rw [walk]
theorem walk_other (name : String) (ch rest : List Tree) (count : Nat) (pd : Bool) :
    walk name (.other ch :: rest) count pd = walk name (ch ++ rest) count pd := by rw [walk]
theorem walk_imp (name : String) (aliases : List Alias) (rest : List Tree) (count : Nat) (pd : Bool) :
    walk name (.imp aliases :: rest) count pd
      = (match aliasScan name aliases with
         | none => none
         | some (c, nodePd) => walk name rest (count + c) (pd || nodePd)) := by rw [walk]

/-- The walk's none result follows reachability: any stack with a reachable star import walks to none. -/
theorem walk_none_of_star (name : String) :
    ∀ (stack : List Tree) (count : Nat) (pd : Bool), hasStarL stack = true → walk name stack count pd = none := by
  have key : ∀ (n : Nat) (stack : List Tree), sizes stack ≤ n → ∀ (count : Nat) (pd : Bool),
      hasStarL stack = true → walk name stack count pd = none := by
    intro n
    induction n with
    | zero =>
      intro stack hle count pd h
      cases stack with
      | nil => simp [hasStarL] at h
      | cons t rest => simp only [sizes] at hle; have := size_pos t; omega
    | succ n IH =>
      intro stack hle count pd h
      cases stack with
      | nil => simp [hasStarL] at h
      | cons t rest =>
        simp only [hasStarL, Bool.or_eq_true] at h
        cases t with
        | defcls nm hg ch =>
            cases hg with
            | true => rw [walk_defcls_g]
            | false =>
                rw [walk_defcls]
                apply IH
                · rw [sizes_append]; simp only [sizes, size] at hle ⊢; omega
                · rw [hasStarL_append, Bool.or_eq_true]
                  rcases h with hc | hr
                  · left; simpa [hasStar] using hc
                  · right; exact hr
        | lam ch =>
            rw [walk_lam]
            apply IH
            · rw [sizes_append]; simp only [sizes, size] at hle ⊢; omega
            · rw [hasStarL_append, Bool.or_eq_true]
              rcases h with hc | hr
              · left; simpa [hasStar] using hc
              · right; exact hr
        | imp aliases =>
            rw [walk_imp]
            cases ha : aliasScan name aliases with
            | none => rfl
            | some p =>
                obtain ⟨c, npd⟩ := p
                apply IH
                · simp only [sizes, size] at hle; omega
                · rcases h with hc | hr
                  · exfalso
                    simp only [hasStar] at hc
                    have hstar : ∃ a ∈ aliases, a.isStar := by simpa using hc
                    have hnone := (aliasScan_none_iff_star name aliases).2 hstar
                    rw [hnone] at ha; exact absurd ha (by simp)
                  · exact hr
        | nameSD id =>
            rw [walk_nameSD]
            apply IH
            · simp only [sizes, size] at hle; omega
            · rcases h with hc | hr
              · simp [hasStar] at hc
              · exact hr
        | binder nm ch =>
            rw [walk_binder]
            apply IH
            · rw [sizes_append]; simp only [sizes, size] at hle ⊢; omega
            · rw [hasStarL_append, Bool.or_eq_true]
              rcases h with hc | hr
              · left; simpa [hasStar] using hc
              · right; exact hr
        | other ch =>
            rw [walk_other]
            apply IH
            · rw [sizes_append]; simp only [sizes, size] at hle ⊢; omega
            · rw [hasStarL_append, Bool.or_eq_true]
              rcases h with hc | hr
              · left; simpa [hasStar] using hc
              · right; exact hr
  intro stack count pd h
  exact key (sizes stack) stack (Nat.le_refl _) count pd h

/-- K2's acceptance row `Assure.K2.module_bindings_none_on_star`, quantified over the model's inputs: for every tree
in which a star import is reachable by the walk, `moduleBindings t n` is none, for every name `n`. -/
theorem module_bindings_none_on_star (t : Tree) (n : String) (h : hasStar t = true) :
    moduleBindings t n = none := by
  unfold moduleBindings
  apply walk_none_of_star
  simp only [hasStarL, h, Bool.true_or]

end Assure.K2
