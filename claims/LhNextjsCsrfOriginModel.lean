/-
SPDX-License-Identifier: Apache-2.0
Symbolia, OpenPremise formal corpus. Source model top50/next.js.
Dataset revision 9f7946fb979154433c375a062040ef366fdf737e. Source SHA-256
aeda00d1d26ed8e299e9dfe8bd3d828b8886d353092d3727c4fc27ac69826c18.
Adapted for the core module namespace and import policy. The executable
entry point, where present, is omitted. Proof selection and scope are
recorded with the corresponding differential in the premise ledger.
-/
namespace LhNextjsCsrfOriginModel

-- Model of next.js 15.3.0: the Server Actions CSRF defence
-- (packages/next/src/server/app-render/csrf-protection.ts:
-- matchWildcardDomain and isCsrfOriginAllowed; action-handler.ts:
-- parseHostHeader and the origin/host comparison before an action runs),
-- and the middleware matcher list (shared/lib/router/utils/
-- middleware-route-matcher.ts with matchHas of prepare-destination.ts).
--
-- Abstracted away: a host name is the list of its dot-separated labels,
-- each label a number with 0 for '' , 1 for '*' and 2 for '**' (so
-- split('.') and string equality are list operations); new URL(origin).host
-- is given as the origin's labels; a matcher's compiled regexp, and a has
-- item's value regexp, are the lists of strings they accept; request
-- headers, cookies and query values are numbers (0 is '' and a missing
-- value is absent); the params matchHas collects are left out. What
-- happens after a rejected action (500 or thrown error) is one outcome.

-- footing: F1
/-- The while (patternParts.length) loop of matchWildcardDomain, on the
pattern and domain labels in pop order (last label first). -/
def t50_nextjs_wildLoop : List Nat → List Nat → Bool
  | [], ds => ds.isEmpty
  | p :: ps, ds =>
    let dpart := ds.head?
    let drest := ds.tail
    if p = 0 then false
    else if p = 1 then
      (match dpart with
       | some d => if d = 0 then false else t50_nextjs_wildLoop ps drest
       | none => false)
    else if p = 2 then
      (if ps.length > 0 then false else dpart.isSome)
    else if dpart = some p then t50_nextjs_wildLoop ps drest
    else false

-- footing: F1
/-- matchWildcardDomain(domain, pattern). -/
def t50_nextjs_matchWild (domain pattern : List Nat) : Bool :=
  if pattern.length < 1 then false
  else if domain.length < pattern.length then false
  else if pattern.length = 1 ∧ (pattern = [1] ∨ pattern = [2]) then false
  else t50_nextjs_wildLoop pattern.reverse domain.reverse

-- footing: F1
/-- isCsrfOriginAllowed: allowedOrigins.some(a => a && (a === origin ||
matchWildcardDomain(origin, a))). The empty string is [0]. -/
def t50_nextjs_csrfOk (origin : List Nat) : List (List Nat) → Bool
  | [] => false
  | a :: as => (a != [0] && (a == origin || t50_nextjs_matchWild origin a)) || t50_nextjs_csrfOk origin as

/-- The headers of a Server Actions request: the origin's host (if an
Origin header was sent), the comma-separated x-forwarded-host values (none
when absent), and the host header. -/
structure t50_nextjs_Hdr where
  origin : Option (List Nat)
  xfh : List (List Nat)
  host : Option (List Nat)
  deriving DecidableEq, Repr

-- footing: F2
/-- parseHostHeader(headers) without originDomain: the first
x-forwarded-host value if it is non-empty, else the host header if
non-empty. -/
def t50_nextjs_parseHost (h : t50_nextjs_Hdr) : Option (List Nat) :=
  match h.xfh with
  | v :: _ => if v != [0] then some v else
      (match h.host with
       | some x => if x != [0] then some x else none
       | none => none)
  | [] => match h.host with
      | some x => if x != [0] then some x else none
      | none => none

-- footing: F3
/-- The CSRF gate before an action runs: a request without Origin, or whose
Origin URL has the empty host ('' is falsy: the source tests
'!originDomain'), goes on with a warning; an Origin that differs from the
effective host goes on only when it is in serverActions.allowedOrigins. -/
def t50_nextjs_actionAllowed (h : t50_nextjs_Hdr) (allowed : List (List Nat)) : Bool :=
  match h.origin with
  | none => true
  | some o =>
    if o == [0] then true else
    match t50_nextjs_parseHost h with
    | some hv => if o == hv then true else t50_nextjs_csrfOk o allowed
    | none => t50_nextjs_csrfOk o allowed

/-- Literal labels only: no '', '*' or '**'. -/
def t50_nextjs_literal (p : List Nat) : Bool := p.all (fun x => decide (3 ≤ x))

-- ------------------------------------------------------------ middleware

/-- Where a has/missing item reads its value. -/
inductive t50_nextjs_HasType where
  | header (k : Nat)
  | cookie (k : Nat)
  | query (k : Nat)
  | host
  deriving DecidableEq, Repr

/-- A has or missing item: its source, and its value pattern (the values
the anchored regexp accepts), absent when only presence is asked. -/
structure t50_nextjs_HasItem where
  ty : t50_nextjs_HasType
  value : Option (List Nat)
  deriving DecidableEq, Repr

/-- A middleware matcher: the paths its regexp accepts, and its has and
missing lists. -/
structure t50_nextjs_Matcher where
  paths : List (List Nat)
  has : List t50_nextjs_HasItem
  missing : List t50_nextjs_HasItem
  deriving DecidableEq, Repr

/-- The matcher with a different has list. -/
def t50_nextjs_setHas (m : t50_nextjs_Matcher) (v : List t50_nextjs_HasItem) : t50_nextjs_Matcher := { m with has := v }
/-- The matcher with a different missing list. -/
def t50_nextjs_setMissing (m : t50_nextjs_Matcher) (v : List t50_nextjs_HasItem) : t50_nextjs_Matcher := { m with missing := v }

-- footing: F4
/-- The request value an item reads (headers, cookies, query, hostname). -/
def t50_nextjs_lookup (t : t50_nextjs_HasType) : List (t50_nextjs_HasType × Nat) → Option Nat
  | [] => none
  | (t', v) :: rest => if t' = t then some v else t50_nextjs_lookup t rest

-- footing: F4
/-- hasMatch: no value pattern and a truthy value matches; a value
pattern needs a truthy value it accepts. -/
def t50_nextjs_hasMatch (req : List (t50_nextjs_HasType × Nat)) (it : t50_nextjs_HasItem) : Bool :=
  match t50_nextjs_lookup it.ty req with
  | none => false
  | some v =>
    if v = 0 then false
    else match it.value with
      | none => true
      | some acc => acc.contains v

-- footing: F4
/-- has.every(hasMatch). -/
def t50_nextjs_every (req : List (t50_nextjs_HasType × Nat)) : List t50_nextjs_HasItem → Bool
  | [] => true
  | it :: its => t50_nextjs_hasMatch req it && t50_nextjs_every req its

-- footing: F4
/-- missing.some(hasMatch). -/
def t50_nextjs_some (req : List (t50_nextjs_HasType × Nat)) : List t50_nextjs_HasItem → Bool
  | [] => false
  | it :: its => t50_nextjs_hasMatch req it || t50_nextjs_some req its

-- footing: F4
def t50_nextjs_matchHas (req : List (t50_nextjs_HasType × Nat)) (has missing : List t50_nextjs_HasItem) : Bool :=
  t50_nextjs_every req has && !t50_nextjs_some req missing

-- footing: F5
/-- getMiddlewareRouteMatcher: the first matcher whose regexp matches the
path and whose has/missing conditions hold runs the middleware. -/
def t50_nextjs_mwMatch (path : List Nat) (req : List (t50_nextjs_HasType × Nat)) : List t50_nextjs_Matcher → Bool
  | [] => false
  | m :: ms =>
    if !m.paths.contains path then t50_nextjs_mwMatch path req ms
    else if (m.has != [] || m.missing != []) && !t50_nextjs_matchHas req m.has m.missing then
      t50_nextjs_mwMatch path req ms
    else true

namespace Result1

theorem t50_nextjs_literal_allowlist_exact : ∀ (h : t50_nextjs_Hdr) (allowed : List (List Nat)), allowed.all t50_nextjs_literal = true → t50_nextjs_actionAllowed h allowed = true → h.origin = none ∨ h.origin = some [0] ∨ h.origin = t50_nextjs_parseHost h ∨ ∃ a, a ∈ allowed ∧ h.origin = some a := by
  have lit_rev : ∀ p : List Nat, t50_nextjs_literal p = true →
      t50_nextjs_literal p.reverse = true := by
    intro p hp
    unfold t50_nextjs_literal at hp ⊢
    rw [List.all_eq_true] at hp ⊢
    intro x hx
    exact hp x (by simpa using hx)
  have loop_eq : ∀ (p d : List Nat), t50_nextjs_literal p = true →
      t50_nextjs_wildLoop p d = true → p = d := by
    intro p
    induction p with
    | nil =>
        intro d _ hw
        cases d with
        | nil => rfl
        | cons _ _ => simp [t50_nextjs_wildLoop] at hw
    | cons p ps ih =>
        intro d hp hw
        have hp' : 3 ≤ p ∧ t50_nextjs_literal ps = true := by
          simpa only [t50_nextjs_literal, List.all_cons, Bool.and_eq_true,
            decide_eq_true_eq] using hp
        have hp3 : 3 ≤ p := hp'.1
        have hps : t50_nextjs_literal ps = true := hp'.2
        have hp0 : p ≠ 0 := by omega
        have hp1 : p ≠ 1 := by omega
        have hp2 : p ≠ 2 := by omega
        cases d with
        | nil => simp [t50_nextjs_wildLoop, hp0, hp1, hp2] at hw
        | cons x xs =>
            by_cases hxp : x = p
            · subst x
              have hw' : t50_nextjs_wildLoop ps xs = true := by
                simpa [t50_nextjs_wildLoop, hp0, hp1, hp2] using hw
              have htail : ps = xs := ih xs hps hw'
              simp [htail]
            · simp [t50_nextjs_wildLoop, hp0, hp1, hp2, hxp] at hw
  have wild_eq : ∀ (d p : List Nat), t50_nextjs_literal p = true →
      t50_nextjs_matchWild d p = true → p = d := by
    intro d p hp hw
    unfold t50_nextjs_matchWild at hw
    by_cases h1 : p.length < 1
    · simp [h1] at hw
    by_cases h2 : d.length < p.length
    · simp [h1, h2] at hw
    have h3 : ¬(p.length = 1 ∧ (p = [1] ∨ p = [2])) := by
      rintro ⟨_, h | h⟩
      · subst p
        simp [t50_nextjs_literal] at hp
      · subst p
        simp [t50_nextjs_literal] at hp
    simp [h1, h2, h3] at hw
    have hpr : t50_nextjs_literal p.reverse = true := lit_rev p hp
    have hprev : p.reverse = d.reverse := loop_eq p.reverse d.reverse hpr hw
    have h := congrArg (fun q : List Nat => q.reverse) hprev
    simpa using h
  have csrf_mem : ∀ (o : List Nat) (as : List (List Nat)),
      as.all t50_nextjs_literal = true →
      t50_nextjs_csrfOk o as = true →
      ∃ a, a ∈ as ∧ o = a := by
    intro o as
    induction as with
    | nil =>
        intro _ h
        simp [t50_nextjs_csrfOk] at h
    | cons a as ih =>
        intro ha h
        have ha' : t50_nextjs_literal a = true ∧
            as.all t50_nextjs_literal = true := by
          simpa only [List.all_cons, Bool.and_eq_true] using ha
        have h' : (a != [0] && (a == o || t50_nextjs_matchWild o a)) = true ∨
            t50_nextjs_csrfOk o as = true := by
          simpa only [t50_nextjs_csrfOk, Bool.or_eq_true] using h
        rcases h' with hh | ht
        · have hh' : (a != [0]) = true ∧
              ((a == o) = true ∨ t50_nextjs_matchWild o a = true) := by
            simpa only [Bool.and_eq_true, Bool.or_eq_true] using hh
          have hao : a = o := by
            rcases hh'.2 with heq | hw
            · exact beq_iff_eq.mp heq
            · exact wild_eq o a ha'.1 hw
          exact ⟨a, by simp, hao.symm⟩
        · obtain ⟨b, hb, hob⟩ := ih ha'.2 ht
          exact ⟨b, by simp [hb], hob⟩
  have opt_cases : ∀ (o : Option (List Nat)), o = none ∨ ∃ x, o = some x := by
    intro o
    cases o with
    | none => exact Or.inl rfl
    | some x => exact Or.inr ⟨x, rfl⟩
  intro h allowed hall hact
  rcases opt_cases h.origin with hn | ⟨o, ho⟩
  · exact Or.inl hn
  · have ha := hact
    unfold t50_nextjs_actionAllowed at ha
    rw [ho] at ha
    change (if (o == [0]) = true then true
        else (match t50_nextjs_parseHost h with
          | some hv => if (o == hv) = true then true else t50_nextjs_csrfOk o allowed
          | none => t50_nextjs_csrfOk o allowed)) = true at ha
    by_cases hz : o = [0]
    · exact Or.inr (Or.inl (by rw [ho, hz]))
    · have hzb : (o == [0]) = false := beq_eq_false_iff_ne.mpr hz
      rw [hzb] at ha
      change (match t50_nextjs_parseHost h with
        | some hv => if (o == hv) = true then true else t50_nextjs_csrfOk o allowed
        | none => t50_nextjs_csrfOk o allowed) = true at ha
      rcases opt_cases (t50_nextjs_parseHost h) with hp | ⟨hv, hp⟩
      · rw [hp] at ha
        change t50_nextjs_csrfOk o allowed = true at ha
        obtain ⟨a, ha_mem, hoa⟩ := csrf_mem o allowed hall ha
        exact Or.inr (Or.inr (Or.inr ⟨a, ha_mem, by rw [ho, hoa]⟩))
      · rw [hp] at ha
        change (if (o == hv) = true then true else t50_nextjs_csrfOk o allowed) = true at ha
        by_cases hcond : (o == hv) = true
        · have hohv : o = hv := beq_iff_eq.mp hcond
          exact Or.inr (Or.inr (Or.inl (by rw [ho, hp, hohv])))
        · simp [hcond] at ha
          obtain ⟨a, ha_mem, hoa⟩ := csrf_mem o allowed hall ha
          exact Or.inr (Or.inr (Or.inr ⟨a, ha_mem, by rw [ho, hoa]⟩))

end Result1

namespace Result2

theorem t50_nextjs_literal_pattern_is_equality : ∀ (d p : List Nat), t50_nextjs_literal p = true → t50_nextjs_matchWild d p = true → d = p := by
  intro d p hlit hmatch
  unfold t50_nextjs_literal at hlit
  have hp : ∀ x ∈ p, 3 ≤ x := by
    intro x hx
    have hx' : decide (3 ≤ x) = true := (List.all_eq_true.mp hlit) x hx
    exact of_decide_eq_true hx'
  have loop_eq : ∀ (ps ds : List Nat), (∀ x ∈ ps, 3 ≤ x) →
      t50_nextjs_wildLoop ps ds = true → ds = ps := by
    intro ps
    induction ps with
    | nil =>
        intro ds _hps h
        cases ds with
        | nil => rfl
        | cons y ys =>
            simp [t50_nextjs_wildLoop] at h
    | cons x xs ih =>
        intro ds hps h
        have hx : 3 ≤ x := hps x (by simp)
        have hxs : ∀ y ∈ xs, 3 ≤ y := by
          intro y hy
          exact hps y (by simp [hy])
        have hx0 : x ≠ 0 := by omega
        have hx1 : x ≠ 1 := by omega
        have hx2 : x ≠ 2 := by omega
        cases ds with
        | nil =>
            simp [t50_nextjs_wildLoop, hx0, hx1, hx2] at h
        | cons y ys =>
            by_cases hyx : y = x
            · subst y
              have h' : t50_nextjs_wildLoop xs ys = true := by
                simpa [t50_nextjs_wildLoop, hx0, hx1, hx2] using h
              have hys : ys = xs := ih ys hxs h'
              rw [hys]
            · simp [t50_nextjs_wildLoop, hx0, hx1, hx2, hyx] at h
  have hloop : t50_nextjs_wildLoop p.reverse d.reverse = true := by
    unfold t50_nextjs_matchWild at hmatch
    split at hmatch
    · simp at hmatch
    · split at hmatch
      · simp at hmatch
      · split at hmatch
        · simp at hmatch
        · exact hmatch
  have hpr : ∀ x ∈ p.reverse, 3 ≤ x := by
    intro x hx
    exact hp x (by simpa using hx)
  have hrev : d.reverse = p.reverse :=
    loop_eq p.reverse d.reverse hpr hloop
  have hfin := congrArg List.reverse hrev
  simpa using hfin

end Result2

namespace Result3

theorem t50_nextjs_origin_must_match_or_be_listed : ∀ (h : t50_nextjs_Hdr) (allowed : List (List Nat)) (o : List Nat), h.origin = some o → t50_nextjs_actionAllowed h allowed = true → o = [0] ∨ some o = t50_nextjs_parseHost h ∨ ∃ a, a ∈ allowed ∧ a ≠ [0] ∧ (a = o ∨ t50_nextjs_matchWild o a = true) := by
  have csrf_witness : ∀ (origin : List Nat) (allowed : List (List Nat)),
      t50_nextjs_csrfOk origin allowed = true →
      ∃ a, a ∈ allowed ∧ a ≠ [0] ∧ (a = origin ∨ t50_nextjs_matchWild origin a = true) := by
    intro origin allowed
    induction allowed with
    | nil =>
        intro hx
        simp [t50_nextjs_csrfOk] at hx
    | cons a xs ih =>
        intro hx
        simp [t50_nextjs_csrfOk] at hx
        rcases hx with hhead | htail
        · rcases hhead with ⟨ha0, ha | hwild⟩
          · exact ⟨a, by simp, ha0, Or.inl ha⟩
          · exact ⟨a, by simp, ha0, Or.inr hwild⟩
        · obtain ⟨b, hbmem, hb0, hb⟩ := ih htail
          exact ⟨b, by simp [hbmem], hb0, hb⟩
  intro h allowed o horigin hallowed
  have hact := hallowed
  unfold t50_nextjs_actionAllowed at hact
  rw [horigin] at hact
  by_cases ho : o = [0]
  · exact Or.inl ho
  · simp [ho] at hact
    right
    generalize hp : t50_nextjs_parseHost h = ph at hact ⊢
    cases ph with
    | none =>
        exact Or.inr (csrf_witness o allowed hact)
    | some hv =>
        by_cases hohv : o = hv
        · exact Or.inl (congrArg some hohv)
        · simp [hohv] at hact
          exact Or.inr (csrf_witness o allowed hact)

end Result3

end LhNextjsCsrfOriginModel

namespace LhNextjsCsrfOriginModel.Check

abbrev Input := t50_nextjs_Hdr × List (List Nat)

def compliant (i : Input) : Bool :=
  decide (i.1.origin ≠ none ∧ i.1.origin ≠ some [0]) &&
    i.2.all t50_nextjs_literal && t50_nextjs_actionAllowed i.1 i.2

theorem approved_host (i : Input) (ok : compliant i = true) :
    i.1.origin = t50_nextjs_parseHost i.1 ∨ ∃ a ∈ i.2, i.1.origin = some a := by
  simp only [compliant, Bool.and_eq_true, decide_eq_true_eq] at ok
  have alternatives := Result1.t50_nextjs_literal_allowlist_exact i.1 i.2 ok.1.2 ok.2
  exact (alternatives.resolve_left ok.1.1.1).resolve_left ok.1.1.2

end LhNextjsCsrfOriginModel.Check
